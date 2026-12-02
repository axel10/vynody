import Flutter
import UIKit
import XCTest
@testable import audio_core

private final class InMemoryBookmarkPersistence: BookmarkPersisting {
  var storage: [String: Data] = [:]
  var fileOrder: [String] = []
  var aliases: [String: String] = [:]
  var saveCallCount = 0

  func loadBookmarks() -> [String: Data] {
    storage
  }

  func saveBookmarks(_ bookmarks: [String: Data]) {
    saveCallCount += 1
    storage = bookmarks
  }

  func loadFileBookmarkOrder() -> [String] {
    fileOrder
  }

  func saveFileBookmarkOrder(_ order: [String]) {
    fileOrder = order
  }

  func loadMigratedAliases() -> [String: String] {
    aliases
  }

  func saveMigratedAliases(_ aliases: [String: String]) {
    self.aliases = aliases
  }
}

private final class MockSecurityScopeProvider: SecurityScopeProviding {
  var startCount = 0
  var stopCount = 0
  var resolvedURLByData: [Data: (url: URL, isStale: Bool)] = [:]
  var shouldStartSucceed = true

  func startAccessing(_ url: URL) -> Bool {
    guard shouldStartSucceed else { return false }
    startCount += 1
    return true
  }

  func stopAccessing(_ url: URL) {
    stopCount += 1
  }

  func createBookmarkData(for url: URL) throws -> Data {
    let data = Data(url.path.utf8)
    if resolvedURLByData[data] == nil {
      resolvedURLByData[data] = (url, false)
    }
    return data
  }

  func resolveBookmarkData(_ data: Data) throws -> (url: URL, isStale: Bool) {
    if let mapped = resolvedURLByData[data] {
      return mapped
    }
    let path = String(decoding: data, as: UTF8.self)
    return (URL(fileURLWithPath: path), false)
  }
}

class RunnerTests: XCTestCase {

  /// 场景1：自身沙盒 Documents 下有同名文件时，未授权的其他 App 容器路径不应被误判为自身沙盒。
  func testResolveSandboxInternalPathMustNotHijackOtherAppContainer() throws {
    let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    let localFile = docsURL.appendingPathComponent("_vynody_collision_probe.mp3")
    try Data("local".utf8).write(to: localFile)
    defer { try? FileManager.default.removeItem(at: localFile) }

    let otherAppPath = "/var/mobile/Containers/Data/Application/11111111-2222-3333-4444-555555555555/Documents/_vynody_collision_probe.mp3"
    let resolved = SecurityScopedFileAccessCoordinator.resolveSandboxInternalPath(otherAppPath)

    XCTAssertNil(
      resolved,
      "未授权的其他 App 容器路径不能因为当前沙盒恰好有同名文件而被重写为自身沙盒路径，实际返回: \(String(describing: resolved))"
    )
  }

  /// 场景2：resolveBookmarkPath 在书签未过期时不应冗余写盘；路径迁移后应清理旧 UUID 孤儿 key。
  func testResolveBookmarkPathAvoidsRedundantWritesAndCleansOldKeyOnMigration() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let oldPath = "/var/mobile/Containers/Data/Application/OLD-UUID/Documents/Music"
    let newPath = "/var/mobile/Containers/Data/Application/NEW-UUID/Documents/Music"

    let oldBookmarkData = Data("old-bookmark".utf8)
    persistence.storage[oldPath] = oldBookmarkData
    scopeProvider.resolvedURLByData[oldBookmarkData] = (URL(fileURLWithPath: oldPath), false)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    // 2a. 书签未失效且路径未变化时，不应触发写盘
    let resolvedSame = coordinator.resolveBookmarkPath(for: oldPath)
    XCTAssertEqual(resolvedSame, oldPath)
    XCTAssertEqual(
      persistence.saveCallCount,
      0,
      "书签未失效且路径未变时不应无条件重存 UserDefaults"
    )

    // 2b. 模拟外部 App 更新后容器 UUID 迁移到 newPath
    scopeProvider.resolvedURLByData[oldBookmarkData] = (URL(fileURLWithPath: newPath), false)
    let resolvedMigrated = coordinator.resolveBookmarkPath(for: oldPath)
    XCTAssertEqual(resolvedMigrated, newPath)

    let storedPaths = coordinator.listPersistentAccessPaths()
    XCTAssertFalse(
      storedPaths.contains(oldPath),
      "路径迁移到新容器后，旧 UUID 书签 key 不应继续残留在持久化存储中: \(storedPaths)"
    )
  }

  /// 场景3：isCurrentSandboxPath 的前缀匹配不应把同前缀的兄弟目录误判为自身沙盒。
  func testIsCurrentSandboxPathChecksDirectoryBoundary() {
    let home = URL(fileURLWithPath: NSHomeDirectory()).standardizedFileURL.resolvingSymlinksInPath().path
    let siblingPrefixPath = home + "_other_app/Documents/track.mp3"

    XCTAssertFalse(
      SecurityScopedFileAccessCoordinator.isCurrentSandboxPath(siblingPrefixPath),
      "同前缀兄弟路径不应通过 hasPrefix 被误判为当前 App 沙盒"
    )
  }

  /// 场景4：prepareForFileWrite 并发写同一文件时，先完成的写任务不应提前释放作用域。
  func testConcurrentPrepareForFileWriteMustNotPrematurelyReleaseScope() {
    let plugin = AudioCorePlugin()
    let extPath = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/song.mp3"

    // 模拟两个写任务先后 prepareForFileWrite
    let exp1 = expectation(description: "prepare1")
    plugin.handle(FlutterMethodCall(methodName: "prepareForFileWrite", arguments: ["path": extPath])) { _ in
      exp1.fulfill()
    }
    let exp2 = expectation(description: "prepare2")
    plugin.handle(FlutterMethodCall(methodName: "prepareForFileWrite", arguments: ["path": extPath])) { _ in
      exp2.fulfill()
    }
    wait(for: [exp1, exp2], timeout: 2.0)

    // 仅结束第一个写任务
    let finish1 = expectation(description: "finish1")
    plugin.handle(FlutterMethodCall(methodName: "finishFileWrite", arguments: ["path": extPath])) { _ in
      finish1.fulfill()
    }
    wait(for: [finish1], timeout: 2.0)

    // 再触发一次 finishFileWrite 不应出现计数失衡；检查 preparedAccessPaths 仍有剩余计数
    let mirror = Mirror(reflecting: plugin)
    let prepared = mirror.children.first(where: { $0.label == "preparedAccessPaths" })?.value as? [String: Int]
    XCTAssertEqual(
      prepared?.isEmpty,
      false,
      "第二个写任务尚未结束，preparedAccessPaths 不应被第一个 finishFileWrite 提前清空"
    )
    XCTAssertEqual(prepared?.values.first, 1)

    // 第二个写任务结束，应彻底清空
    let finish2 = expectation(description: "finish2")
    plugin.handle(FlutterMethodCall(methodName: "finishFileWrite", arguments: ["path": extPath])) { _ in
      finish2.fulfill()
    }
    wait(for: [finish2], timeout: 2.0)
    let mirrorAfter = Mirror(reflecting: plugin)
    let preparedAfter = mirrorAfter.children.first(where: { $0.label == "preparedAccessPaths" })?.value as? [String: Int]
    XCTAssertEqual(preparedAfter?.isEmpty, true)
  }

  /// 场景6（B1）：常驻 holder 重复 begin（如热重启）应保持幂等，释放一次即可归零 stopAccessing。
  func testPersistentHolderBeginIsIdempotentAcrossHotRestart() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let folderPath = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/Library"
    persistence.storage[folderPath] = Data(folderPath.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    // 模拟冷启动 + 两次热重启重复 begin 同一目录
    XCTAssertTrue(coordinator.beginScopedAccess(for: folderPath, holder: "scanner"))
    XCTAssertTrue(coordinator.beginScopedAccess(for: folderPath, holder: "scanner"))
    XCTAssertTrue(coordinator.beginScopedAccess(for: folderPath, holder: "scanner"))
    XCTAssertEqual(scopeProvider.startCount, 1)

    // 业务正常释放一次即应真正 stopAccessing
    coordinator.releaseAccess(for: folderPath, holder: "scanner")
    XCTAssertEqual(scopeProvider.stopCount, 1, "常驻 holder 幂等记账后，释放一次应立即归零并 stopAccessing")
  }

  /// 场景7（C1）：外部单文件书签超过上限时按 LRU 淘汰最旧条目，但目录书签不被淘汰。
  func testSingleFileBookmarkEvictionPreservesDirectoryBookmarks() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true },
      maxFileBookmarks: 2
    )

    let dirURL = URL(fileURLWithPath: "/ext/MusicFolder", isDirectory: true)
    let file1 = URL(fileURLWithPath: "/ext/single1.mp3", isDirectory: false)
    let file2 = URL(fileURLWithPath: "/ext/single2.mp3", isDirectory: false)
    let file3 = URL(fileURLWithPath: "/ext/single3.mp3", isDirectory: false)

    XCTAssertTrue(coordinator.registerPersistentAccess(for: dirURL))
    XCTAssertTrue(coordinator.registerPersistentAccess(for: file1))
    XCTAssertTrue(coordinator.registerPersistentAccess(for: file2))
    XCTAssertTrue(coordinator.registerPersistentAccess(for: file3))

    let stored = Set(coordinator.listPersistentAccessPaths())
    XCTAssertTrue(stored.contains("/ext/MusicFolder"), "目录书签不应被单文件 LRU 淘汰")
    XCTAssertFalse(stored.contains("/ext/single1.mp3"), "最旧的单文件书签应被淘汰")
    XCTAssertTrue(stored.contains("/ext/single2.mp3"))
    XCTAssertTrue(stored.contains("/ext/single3.mp3"))
  }

  /// 场景5：pickAndAuthorizeDirectory 重入调用时，前一次请求的 FlutterResult 不应永久挂起。
  func testPickAndAuthorizeDirectoryReentryDoesNotHangFirstCaller() {
    let plugin = AudioCorePlugin()
    var firstCallbackInvoked = false
    var secondCallbackInvoked = false

    plugin.handle(FlutterMethodCall(methodName: "pickAndAuthorizeDirectory", arguments: nil)) { _ in
      firstCallbackInvoked = true
    }
    plugin.handle(FlutterMethodCall(methodName: "pickAndAuthorizeDirectory", arguments: nil)) { _ in
      secondCallbackInvoked = true
    }

    // 无论拒绝第二次还是取消第一次，都不允许其中一个回调被静默覆盖而永久挂起
    XCTAssertTrue(
      firstCallbackInvoked || secondCallbackInvoked,
      "重入调用 pickAndAuthorizeDirectory 时必须立即向其中一个调用方返回结果，不能静默覆盖 pendingPickerResult"
    )
  }

  /// 场景8：多模块先后迁移同一外部容器书签时，第一个模块删掉旧 Key 后，第二个模块拿旧路径仍能命中迁移别名。
  func testMultiConsumerBookmarkMigrationPreservesAliasForSecondCaller() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let oldRoot = "/var/mobile/Containers/Data/Application/OLD-UUID/Documents/Music"
    let newRoot = "/var/mobile/Containers/Data/Application/NEW-UUID/Documents/Music"
    let oldSubFolder = oldRoot + "/Vynody Music"
    let newSubFolder = newRoot + "/Vynody Music"

    let oldBookmarkData = Data("old-root-bookmark".utf8)
    persistence.storage[oldRoot] = oldBookmarkData
    scopeProvider.resolvedURLByData[oldBookmarkData] = (URL(fileURLWithPath: newRoot), false)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    // 第一个模块（如 ScannerService）率先解析并迁移，清掉了 oldRoot 主键
    let firstResolved = coordinator.resolveBookmarkPath(for: oldRoot)
    XCTAssertEqual(firstResolved, newRoot)
    XCTAssertFalse(coordinator.listPersistentAccessPaths().contains(oldRoot))

    // 第二个模块（如 SharingService）随后拿保存的旧根路径及子目录来解析与开启作用域，依然必须成功
    let secondResolvedRoot = coordinator.resolveBookmarkPath(for: oldRoot)
    XCTAssertEqual(secondResolvedRoot, newRoot)

    let secondResolvedSub = coordinator.resolveBookmarkPath(for: oldSubFolder)
    XCTAssertEqual(secondResolvedSub, newSubFolder)

    XCTAssertTrue(coordinator.beginScopedAccess(for: oldSubFolder, holder: "sharing"))
    XCTAssertGreaterThanOrEqual(scopeProvider.startCount, 1)
  }

  /// 场景9：移除父目录持久授权时，应先停掉子文件持有的活跃作用域再删除书签。
  func testForgetPersistentAccessStopsChildFileScopeBeforeDeletingBookmark() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let folderPath = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/Music"
    let childPath = folderPath + "/Album/track.flac"

    persistence.storage[folderPath] = Data(folderPath.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(coordinator.beginScopedAccess(for: childPath, holder: "playback"))
    XCTAssertEqual(scopeProvider.startCount, 1)
    XCTAssertEqual(scopeProvider.stopCount, 0)

    coordinator.forgetPersistentAccess(for: folderPath)

    XCTAssertEqual(scopeProvider.stopCount, 1, "forgetPersistentAccess 必须级联 stopAccessing 子路径/父作用域")
    XCTAssertFalse(coordinator.hasPersistentAccess(for: folderPath))
    XCTAssertFalse(coordinator.hasPersistentAccess(for: childPath))
  }

  /// 场景10：外部 App Documents 目录显示名固定返回 "Documents"，当前应用自身返回应用名。
  func testExternalAppDocumentsDisplayNameReturnsDocuments() {
    let otherAppDocs = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/OTHER-APP-UUID/Documents")
    let name = AudioCorePlugin.resolveDisplayName(for: otherAppDocs)
    XCTAssertEqual(name, "Documents")

    if let ownDocs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
      let ownName = AudioCorePlugin.resolveDisplayName(for: ownDocs)
      let expected = Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String
        ?? Bundle.main.infoDictionary?["CFBundleName"] as? String
        ?? "Vynody"
      XCTAssertEqual(ownName, expected)
    }
  }

  /// 场景11（第四轮）：冷启动或 Dart 尚未调用 getPendingOpenedFiles 前，外部打开 URL 必须落盘书签并暂存队列，避免竞态丢消息。
  func testOpenedFileURLsAreQueuedUntilDartDrainsPendingQueue() {
    AudioCorePlugin.debugResetPendingOpenedPathsForTest()
    defer { AudioCorePlugin.debugResetPendingOpenedPathsForTest() }

    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )
    let plugin = AudioCorePlugin(fileAccess: coordinator)

    let externalURL = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup/EXT/File Provider Storage/incoming.flac")
    let handled = plugin.handleOpenedFileURLs([externalURL])
    XCTAssertEqual(handled.count, 1)
    XCTAssertTrue(coordinator.hasPersistentAccess(for: externalURL.path))

    // Dart 就绪前再次收到第二个文件，同样必须进队而不是丢弃
    let secondURL = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup/EXT/File Provider Storage/incoming2.flac")
    _ = plugin.handleOpenedFileURLs([secondURL])

    // Dart 执行 AppleOpenedFiles.attach() -> getPendingOpenedFiles 一次性完整取回
    let drained = plugin.markOpenedFilesChannelReadyAndDrain()
    XCTAssertEqual(drained.count, 2)
    XCTAssertTrue(drained.contains(externalURL.standardizedFileURL.resolvingSymlinksInPath().path))
    XCTAssertTrue(drained.contains(secondURL.standardizedFileURL.resolvingSymlinksInPath().path))

    // 队列已被清空
    let drainedAgain = plugin.markOpenedFilesChannelReadyAndDrain()
    XCTAssertTrue(drainedAgain.isEmpty)
  }
}
