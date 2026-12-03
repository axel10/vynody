import Flutter
import UIKit
import XCTest
@testable import scoped_file_access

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
  var createBookmarkCallCount = 0
  var resolvedURLByData: [Data: (url: URL, isStale: Bool)] = [:]
  var shouldStartSucceed = true
  var shouldCreateBookmarkFail = false

  func startAccessing(_ url: URL) -> Bool {
    guard shouldStartSucceed else { return false }
    startCount += 1
    return true
  }

  func stopAccessing(_ url: URL) {
    stopCount += 1
  }

  func createBookmarkData(for url: URL) throws -> Data {
    createBookmarkCallCount += 1
    if shouldCreateBookmarkFail {
      throw NSError(domain: NSCocoaErrorDomain, code: NSFileWriteNoPermissionError)
    }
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

  /// 场景5：pickAndAuthorizeDirectory 重入或无窗口调用时应立刻返回，不应永久挂起。
  @MainActor
  func testPickAndAuthorizeDirectoryReentryDoesNotHangFirstCaller() async {
    let plugin = ScopedFileAccessPlugin()
    async let first = plugin.pickAndAuthorizeDirectory()
    async let second = plugin.pickAndAuthorizeDirectory()
    let results = await [first, second]
    XCTAssertEqual(results.count, 2)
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
    let name = ScopedFileAccessPlugin.resolveDisplayName(for: otherAppDocs)
    XCTAssertEqual(name, "Documents")

    if let ownDocs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
      let ownName = ScopedFileAccessPlugin.resolveDisplayName(for: ownDocs)
      let expected = Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String
        ?? Bundle.main.infoDictionary?["CFBundleName"] as? String
        ?? "App"
      XCTAssertEqual(ownName, expected)
    }
  }

  /// 场景11（第四轮）：冷启动或 Dart 尚未调用 drainPendingOpenedFiles 前，外部打开 URL 必须落盘书签并暂存队列，避免竞态丢消息。
  func testOpenedFileURLsAreQueuedUntilDartDrainsPendingQueue() throws {
    ScopedFileAccessPlugin.debugResetPendingOpenedPathsForTest()
    defer { ScopedFileAccessPlugin.debugResetPendingOpenedPathsForTest() }

    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )
    let plugin = ScopedFileAccessPlugin(fileAccess: coordinator)

    let externalURL = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup/EXT/File Provider Storage/incoming.flac")
    let handled = plugin.handleOpenedFileURLs([externalURL])
    XCTAssertEqual(handled.count, 1)
    XCTAssertTrue(coordinator.hasPersistentAccess(for: externalURL.path))

    // Dart 就绪前再次收到第二个文件，同样必须进队而不是丢弃
    let secondURL = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup/EXT/File Provider Storage/incoming2.flac")
    _ = plugin.handleOpenedFileURLs([secondURL])

    // Dart 执行 ScopedFileAccess.drainPendingOpenedFiles() 一次性完整取回
    let drained = try plugin.drainPendingOpenedFiles()
    XCTAssertEqual(drained.count, 2)
    XCTAssertTrue(drained.contains(externalURL.standardizedFileURL.resolvingSymlinksInPath().path))
    XCTAssertTrue(drained.contains(secondURL.standardizedFileURL.resolvingSymlinksInPath().path))

    // 队列已被清空
    let drainedAgain = try plugin.drainPendingOpenedFiles()
    XCTAssertTrue(drainedAgain.isEmpty)
  }

  /// 场景12：多 Holder（常驻 scanner/playback + 瞬时并发 reader）共享同一父目录作用域时，
  /// 仅调用一次 startAccessing，且在最后一个 Holder 释放前绝不能提前 stopAccessing。
  func testMultiHolderSharedParentScopeDoesNotStopUntilLastHolderReleases() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let folderPath = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/AlbumRoot"
    let childA = folderPath + "/01.flac"
    let childB = folderPath + "/02.flac"
    persistence.storage[folderPath] = Data(folderPath.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(coordinator.beginScopedAccess(for: folderPath, holder: "scanner"))
    XCTAssertTrue(coordinator.beginScopedAccess(for: childA, holder: "playback"))
    XCTAssertTrue(coordinator.beginScopedAccess(for: childA, holder: "reader"))
    XCTAssertTrue(coordinator.beginScopedAccess(for: childB, holder: "reader"))
    XCTAssertEqual(scopeProvider.startCount, 1, "共享父目录作用域只能 startAccessing 一次")
    XCTAssertEqual(scopeProvider.stopCount, 0)

    // 释放一次瞬时 reader 与 playback，尚余一次 reader 和常驻 scanner
    coordinator.releaseAccess(for: childA, holder: "reader")
    XCTAssertEqual(scopeProvider.stopCount, 0)

    coordinator.releaseAccess(for: childA, holder: "playback")
    XCTAssertEqual(scopeProvider.stopCount, 0)

    // 释放最后一次 reader，仍由 scanner 持有
    coordinator.releaseAccess(for: childB, holder: "reader")
    XCTAssertEqual(scopeProvider.stopCount, 0, "scanner 仍在持有时不得提前 stopAccessing")

    // 释放最后一个 holder 后才真正 stopAccessing
    coordinator.releaseAccess(for: folderPath, holder: "scanner")
    XCTAssertEqual(scopeProvider.stopCount, 1)
  }

  /// 场景13：书签处于 stale 状态时应自动重建并落盘；重建失败时不应崩溃或丢弃原有书签。
  func testStaleBookmarkRefreshesPersistedDataAndToleratesRefreshFailure() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let folderPath = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/StaleLib"
    let staleData = Data("stale-bookmark-bytes".utf8)
    persistence.storage[folderPath] = staleData
    scopeProvider.resolvedURLByData[staleData] = (URL(fileURLWithPath: folderPath), true)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    // 13a. 模拟刷新阶段写新书签失败：不应崩溃，且仍保留旧书签并正常返回路径
    scopeProvider.shouldCreateBookmarkFail = true
    let resolvedOnFail = coordinator.resolveBookmarkPath(for: folderPath)
    XCTAssertEqual(resolvedOnFail, folderPath)
    XCTAssertEqual(persistence.storage[folderPath], staleData, "刷新失败时不得覆盖或清空已有书签")

    // 13b. 恢复可创建书签：再次解析应自动刷新为新书签并落盘
    scopeProvider.shouldCreateBookmarkFail = false
    let resolvedOnSuccess = coordinator.resolveBookmarkPath(for: folderPath)
    XCTAssertEqual(resolvedOnSuccess, folderPath)
    XCTAssertEqual(persistence.storage[folderPath], Data(folderPath.utf8))
    XCTAssertGreaterThanOrEqual(persistence.saveCallCount, 1)
  }

  /// 场景14：当系统撤销授权导致 startAccessing 返回 false 时，begin/register 均须返回 false，
  /// 且不留下脏活跃记录，后续 releaseAccess 不触发多余 stopAccessing。
  func testRevokedStartAccessingReturnsFalseWithoutDirtyState() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    scopeProvider.shouldStartSucceed = false
    let folderPath = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/RevokedDir"
    persistence.storage[folderPath] = Data(folderPath.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertFalse(coordinator.registerPersistentAccess(for: folderPath))
    XCTAssertFalse(coordinator.beginScopedAccess(for: folderPath, holder: "scanner"))
    coordinator.releaseAccess(for: folderPath, holder: "scanner")
    XCTAssertEqual(scopeProvider.startCount, 0)
    XCTAssertEqual(scopeProvider.stopCount, 0, "未成功 startAccessing 时不应触发 stopAccessing")
  }

  /// 场景15：syncHolderPaths 原子切换先获取新曲目作用域再释放旧曲目，且自动丢弃过期 generation。
  func testSyncHolderPathsAtomicSwapAndStaleGenerationDrop() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let dirA = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/AlbumA"
    let dirB = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/AlbumB"
    let dirC = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/AlbumC"
    persistence.storage[dirA] = Data(dirA.utf8)
    persistence.storage[dirB] = Data(dirB.utf8)
    persistence.storage[dirC] = Data(dirC.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    // gen=1: 持有 A
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirA + "/1.flac"], generation: 1).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 1)
    XCTAssertEqual(scopeProvider.stopCount, 0)

    // gen=2: crossfade 同时持有 A 和 B（不停止 A）
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirA + "/1.flac", dirB + "/2.flac"], generation: 2).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 2)
    XCTAssertEqual(scopeProvider.stopCount, 0)

    // gen=3: 快速切到 C（停止 A、B，保留 C）
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirC + "/3.flac"], generation: 3).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 3)
    XCTAssertEqual(scopeProvider.stopCount, 2)

    // 迟到的过期请求 gen=2（crossfade cleanup）必须被忽略，不得误释放 C
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirB + "/2.flac"], generation: 2).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 3, "过期 generation 不应触发 startAccessing")
    XCTAssertEqual(scopeProvider.stopCount, 2, "过期 generation 不得误释放当前 C")

    // 清空 playback 后 C 才被释放
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [], generation: 4).isEmpty)
    XCTAssertEqual(scopeProvider.stopCount, 3)
  }

  /// 场景16：refreshActiveScopes 与 forceRefreshScope 刷新活跃作用域并保持引用计数平衡。
  func testRefreshActiveScopesAndForceRefreshScopeKeepRefcountBalanced() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let dir = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/RefreshDir"
    let song = dir + "/track.flac"
    persistence.storage[dir] = Data(dir.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [song], generation: 1).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 1)
    XCTAssertEqual(scopeProvider.stopCount, 0)

    let failed = coordinator.refreshActiveScopes()
    XCTAssertTrue(failed.isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 2)
    XCTAssertEqual(scopeProvider.stopCount, 1, "刷新活跃作用域应停止旧 URL 句柄保持净计数为 1")

    XCTAssertTrue(coordinator.forceRefreshScope(for: song))
    XCTAssertEqual(scopeProvider.startCount, 3)
    XCTAssertEqual(scopeProvider.stopCount, 2)

    // 释放时无需重复解析或残留计数
    coordinator.releaseAccess(for: song, holder: "playback")
    XCTAssertEqual(scopeProvider.stopCount, 3)
  }

  /// 场景17：releaseAccess 使用 activeRequestScopeKeys 缓存定位父目录 scopeKey，
  /// 即使书签临时不可解析也能准确释放父目录作用域。
  func testReleaseAccessUsesCachedScopeKeyWithoutReResolvingBookmark() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let folder = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/CachedFolder"
    let child = folder + "/sub/01.flac"
    persistence.storage[folder] = Data(folder.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(coordinator.beginScopedAccess(for: child, holder: "reader"))
    XCTAssertEqual(scopeProvider.startCount, 1)

    // 模拟书签被移除/暂不可解析，releaseAccess 仍应凭借 activeRequestScopeKeys 正确归还父作用域
    persistence.storage.removeAll()
    coordinator.releaseAccess(for: child, holder: "reader")
    XCTAssertEqual(scopeProvider.stopCount, 1)
  }

  /// 场景18：回前台刷新失败只把作用域标为 stale，不撤销 holder；
  /// 文件恢复可用后下一次 sync 真正重开并保持净计数为 1。
  func testRefreshFailureKeepsHoldersAndHealsOnNextSync() {
    let persistence = InMemoryBookmarkPersistence()
    let scopeProvider = MockSecurityScopeProvider()
    let dir = "/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/StaleDir"
    let song = dir + "/track.flac"
    persistence.storage[dir] = Data(dir.utf8)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [song], generation: 1).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 1)

    // 系统回收了扩展：刷新必然失败
    scopeProvider.shouldStartSucceed = false
    let failed = coordinator.refreshActiveScopes()
    XCTAssertEqual(failed.count, 1)
    XCTAssertEqual(scopeProvider.startCount, 1, "刷新失败不应额外 start")
    XCTAssertEqual(scopeProvider.stopCount, 0, "刷新失败不得撤销 holder 并 stopAccessing")

    // 文件恢复可用：下一次 sync 要真正重开，而不是被「已 start」缓存骗过去
    scopeProvider.shouldStartSucceed = true
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [song], generation: 2).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, 2, "stale 标记必须让下一次 sync 真正 startAccessing")
    XCTAssertEqual(scopeProvider.stopCount, 1, "重开成功后要配对归还上次遗留的句柄")

    // 真正释放时才归零
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [], generation: 3).isEmpty)
    XCTAssertEqual(scopeProvider.stopCount, 2)
  }
}
