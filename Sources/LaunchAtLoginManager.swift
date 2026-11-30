import ServiceManagement

// 测试时替换系统登录项服务，避免真实修改开机自启设置
protocol LaunchAtLoginServicing {
  var status: SMAppService.Status { get }
  func register() throws
  func unregister() throws
}

extension SMAppService: LaunchAtLoginServicing {}

final class LaunchAtLoginManager {
  private let service: LaunchAtLoginServicing

  init(service: LaunchAtLoginServicing = SMAppService.mainApp) {
    self.service = service
  }

  var isEnabled: Bool {
    service.status == .enabled
  }

  func setEnabled(_ enabled: Bool) throws {
    if enabled {
      try service.register()
    } else {
      try service.unregister()
    }
  }
}
