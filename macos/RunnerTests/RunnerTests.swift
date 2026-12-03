import Cocoa
import FlutterMacOS
import XCTest
@testable import scoped_file_access

private final class MacInMemoryBookmarkPersistence: BookmarkPersisting {
  var storage: [String: Data] = [:]
  var fileOrder: [String] = []
  var aliases: [String: String] = [:]

  func loadBookmarks() -> [String: Data] { storage }
  func saveBookmarks(_ bookmarks: [String: Data]) { storage = bookmarks }
  func loadFileBookmarkOrder() -> [String] { fileOrder }
  func saveFileBookmarkOrder(_ order: [String]) { fileOrder = order }
  func loadMigratedAliases() -> [String: String] { aliases }
  func saveMigratedAliases(_ aliases: [String: String]) { self.aliases = aliases }
}

/// 模拟 macOS App Sandbox 行为：
/// - 对普通 `URL(fileURLWithPath:)` 调用 `startAccessingSecurityScopedResource()` 永远返回 `false`；
/// - 只有从书签解析出来的 URL（带 `resolvedPrefix`）调用 `startAccessing` 才会返回 `true`。
private final class MacSandboxScopeProvider: SecurityScopeProviding {
  var allowedBookmarkCreationPaths: Set<String> = []
  var resolvedTokens: Set<URL> = []
  var startCount = 0
  var stopCount = 0

  func startAccessing(_ url: URL) -> Bool {
    guard resolvedTokens.contains(url) else {
      return false
    }
    startCount += 1
    return true
  }

  func stopAccessing(_ url: URL) {
    stopCount += 1
  }

  func createBookmarkData(for url: URL) throws -> Data {
    guard allowedBookmarkCreationPaths.contains(url.path) else {
      throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoPermissionError)
    }
    return Data(url.path.utf8)
  }

  func resolveBookmarkData(_ data: Data) throws -> (url: URL, isStale: Bool) {
    let path = String(decoding: data, as: UTF8.self)
    let resolved = URL(fileURLWithPath: path)
    resolvedTokens.insert(resolved)
    return (resolved, false)
  }
}

class RunnerTests: XCTestCase {

  /// 场景1（P0）：macOS 沙盒下 NSOpenPanel 授予进程权限后，普通 fileURL 的 startAccessing 为 false，
  /// registerPersistentAccess 仍必须成功创建安全作用域书签，重启后依然可用。
  func testMacOSSandboxRegisterPersistentAccessPersistsBookmarkWithoutPlainStartAccessing() {
    let persistence = MacInMemoryBookmarkPersistence()
    let scopeProvider = MacSandboxScopeProvider()
    let pickedDir = "/Users/tester/Downloads/MusicLibrary"
    scopeProvider.allowedBookmarkCreationPaths.insert(pickedDir)

    let coordinator1 = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(
      coordinator1.registerPersistentAccess(for: pickedDir),
      "macOS 沙盒下 Powerbox 已授权目录应能直接创建并持久化书签"
    )
    XCTAssertTrue(coordinator1.hasPersistentAccess(for: pickedDir))

    // 模拟 App 重启：新 coordinator 从 persistence 恢复书签并激活作用域
    let coordinator2 = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )
    XCTAssertTrue(coordinator2.hasPersistentAccess(for: pickedDir))
    XCTAssertTrue(coordinator2.beginScopedAccess(for: pickedDir, holder: "scanner"))
    coordinator2.releaseAccess(for: pickedDir, holder: "scanner")
    XCTAssertEqual(scopeProvider.startCount, scopeProvider.stopCount)
  }

  /// 场景2：macOS 沙盒下未授权路径创建书签失败时，必须返回 false 且不写入脏书签。
  func testMacOSSandboxUnauthorizedPathDoesNotPersistInvalidBookmark() {
    let persistence = MacInMemoryBookmarkPersistence()
    let scopeProvider = MacSandboxScopeProvider()
    let deniedDir = "/Users/tester/Desktop/PrivateFolder"

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertFalse(coordinator.registerPersistentAccess(for: deniedDir))
    XCTAssertFalse(coordinator.hasPersistentAccess(for: deniedDir))
    XCTAssertTrue(persistence.storage.isEmpty)
  }

  /// 场景3：macOS 已有父目录书签覆盖时，不写冗余子文件书签。
  func testMacOSParentBookmarkPreventsRedundantChildBookmark() {
    let persistence = MacInMemoryBookmarkPersistence()
    let scopeProvider = MacSandboxScopeProvider()
    let parentDir = "/Users/tester/Music/Albums"
    let childFile = "/Users/tester/Music/Albums/01.flac"
    scopeProvider.allowedBookmarkCreationPaths.insert(parentDir)
    scopeProvider.allowedBookmarkCreationPaths.insert(childFile)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )

    XCTAssertTrue(coordinator.registerPersistentAccess(for: parentDir))
    XCTAssertTrue(coordinator.registerPersistentAccess(for: childFile))
    XCTAssertEqual(
      coordinator.listPersistentAccessPaths(),
      [parentDir],
      "父目录书签已生效时，不应为子文件写入冗余书签"
    )
  }

  /// 场景4：macOS 沙盒宿主下，当前 App 容器内路径应被识别为自身沙盒路径。
  func testMacOSSandboxDetectsOwnContainerPath() {
    let home = NSHomeDirectory()
    let isSandboxed = ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil
      || home.contains("/Library/Containers/")
    if isSandboxed {
      let ownPath = (home as NSString).appendingPathComponent("Documents/sample.mp3")
      XCTAssertTrue(SecurityScopedFileAccessCoordinator.isCurrentSandboxPath(ownPath))
      XCTAssertNotNil(SecurityScopedFileAccessCoordinator.resolveSandboxInternalPath(ownPath))
    }
    XCTAssertFalse(
      SecurityScopedFileAccessCoordinator.isCurrentSandboxPath("/Users/other/Music/sample.mp3")
    )
  }

  /// 场景5（P1 多窗口隔离）：副窗口插件实例销毁时，不能释放主窗口共享的曲库作用域。
  func testMultiWindowPluginDeinitDoesNotReleaseSharedActiveScopes() {
    let persistence = MacInMemoryBookmarkPersistence()
    let scopeProvider = MacSandboxScopeProvider()
    let libraryDir = "/Users/tester/Music/SharedLibrary"
    scopeProvider.allowedBookmarkCreationPaths.insert(libraryDir)

    let sharedCoordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )
    XCTAssertTrue(sharedCoordinator.registerPersistentAccess(for: libraryDir))

    let mainWindowPlugin = ScopedFileAccessPlugin(fileAccess: sharedCoordinator)
    XCTAssertTrue(mainWindowPlugin.fileAccess.beginScopedAccess(for: libraryDir, holder: "scanner"))
    let startsBeforeSubWindow = scopeProvider.startCount
    let stopsBeforeSubWindow = scopeProvider.stopCount

    autoreleasepool {
      let subWindowPlugin = ScopedFileAccessPlugin(fileAccess: sharedCoordinator)
      XCTAssertTrue(subWindowPlugin.fileAccess === mainWindowPlugin.fileAccess)
    }

    // 副窗口销毁后，主窗口持有的 scanner 作用域不能被 stopAccessing
    XCTAssertEqual(scopeProvider.startCount, startsBeforeSubWindow)
    XCTAssertEqual(
      scopeProvider.stopCount,
      stopsBeforeSubWindow,
      "副窗口 ScopedFileAccessPlugin 销毁时绝不能调用 sharedCoordinator.releaseAllAccess()"
    )

    mainWindowPlugin.fileAccess.releaseAccess(for: libraryDir, holder: "scanner")
    XCTAssertEqual(scopeProvider.stopCount, stopsBeforeSubWindow + 1)
  }

  /// 场景6：macOS 下 syncHolderPaths 原子切换与过期 generation 丢弃。
  func testMacOSSyncHolderPathsAtomicSwapAndStaleGenerationDrop() {
    let persistence = MacInMemoryBookmarkPersistence()
    let scopeProvider = MacSandboxScopeProvider()
    let dirA = "/Users/tester/Music/AlbumA"
    let dirB = "/Users/tester/Music/AlbumB"
    scopeProvider.allowedBookmarkCreationPaths.insert(dirA)
    scopeProvider.allowedBookmarkCreationPaths.insert(dirB)

    let coordinator = SecurityScopedFileAccessCoordinator(
      persistence: persistence,
      scopeProvider: scopeProvider,
      sandboxChecker: { _ in false },
      sandboxPathResolver: { _ in nil },
      fileExistsChecker: { _ in true }
    )
    XCTAssertTrue(coordinator.registerPersistentAccess(for: dirA))
    XCTAssertTrue(coordinator.registerPersistentAccess(for: dirB))

    let startsBase = scopeProvider.startCount
    let stopsBase = scopeProvider.stopCount

    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirA + "/1.flac"], generation: 1).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, startsBase + 1)
    XCTAssertEqual(scopeProvider.stopCount, stopsBase)

    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirB + "/2.flac"], generation: 2).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, startsBase + 2)
    XCTAssertEqual(scopeProvider.stopCount, stopsBase + 1)

    // 过期 generation=1 不得触发切换
    XCTAssertTrue(coordinator.syncHolderPaths(holder: "playback", paths: [dirA + "/1.flac"], generation: 1).isEmpty)
    XCTAssertEqual(scopeProvider.startCount, startsBase + 2)
    XCTAssertEqual(scopeProvider.stopCount, stopsBase + 1)
  }
}
