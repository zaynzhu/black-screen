import Foundation
import ServiceManagement

private enum FakeError: Error {
  case refused
}

private final class FakeLaunchAtLoginService: LaunchAtLoginServicing {
  var status: SMAppService.Status = .notRegistered
  var registerCallCount = 0
  var unregisterCallCount = 0
  var error: Error?

  func register() throws {
    registerCallCount += 1
    if let error {
      throw error
    }
  }

  func unregister() throws {
    unregisterCallCount += 1
    if let error {
      throw error
    }
  }
}

private final class TestSuite {
  var failureCount = 0

  func run() {
    testStatusReflectsService()
    testEnableRegistersService()
    testDisableUnregistersService()
    testErrorsArePropagated()
  }

  private func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
    if condition() {
      print("通过：\(message)")
    } else {
      print("失败：\(message)")
      failureCount += 1
    }
  }

  private func testStatusReflectsService() {
    let service = FakeLaunchAtLoginService()
    let manager = LaunchAtLoginManager(service: service)

    service.status = .enabled
    expect(manager.isEnabled, "系统已启用时应显示勾选")

    service.status = .notRegistered
    expect(!manager.isEnabled, "系统未注册时不应显示勾选")

    service.status = .requiresApproval
    expect(!manager.isEnabled, "等待用户批准时不应显示勾选")
  }

  private func testEnableRegistersService() {
    let service = FakeLaunchAtLoginService()
    let manager = LaunchAtLoginManager(service: service)

    try? manager.setEnabled(true)

    expect(service.registerCallCount == 1, "开启时应注册一次登录项")
    expect(service.unregisterCallCount == 0, "开启时不应注销登录项")
  }

  private func testDisableUnregistersService() {
    let service = FakeLaunchAtLoginService()
    let manager = LaunchAtLoginManager(service: service)

    try? manager.setEnabled(false)

    expect(service.unregisterCallCount == 1, "关闭时应注销一次登录项")
    expect(service.registerCallCount == 0, "关闭时不应注册登录项")
  }

  private func testErrorsArePropagated() {
    let service = FakeLaunchAtLoginService()
    let manager = LaunchAtLoginManager(service: service)
    service.error = FakeError.refused

    do {
      try manager.setEnabled(true)
      expect(false, "注册失败时应抛出错误")
    } catch FakeError.refused {
      expect(true, "注册失败时应抛出错误")
    } catch {
      expect(false, "注册失败时应保留原始错误")
    }
  }
}

@main
struct LaunchAtLoginManagerTests {
  static func main() {
    let suite = TestSuite()
    suite.run()

    if suite.failureCount > 0 {
      exit(1)
    }
    print("全部开机自启测试通过")
  }
}
