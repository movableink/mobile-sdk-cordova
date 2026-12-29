import Foundation
import MovableInk
#if canImport(Cordova)
import Cordova
#endif

@objc(MovableInkClient)
class MovableInkClient: CDVPlugin {
  enum Errors: Error {
    case invalidArguments
  }
  
  private var deeplinkListener: String?
  
  override func pluginInitialize() {
    super.pluginInitialize()
    
    Task { @MainActor [weak self] in
      MIClient.start { [weak self] result in
        guard let self, let deeplinkListener = self.deeplinkListener else { return }
        
        switch result {
        case let .success(url):
          let pluginResult = CDVPluginResult(
            status: .ok,
            messageAs: url
          )
          
          pluginResult.setKeepCallbackAs(true)
          self.commandDelegate?.send(pluginResult, callbackId: deeplinkListener)
          
        default:
          break
        }
      }
    }

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleContinueUserActivity(_:)),
      name: .CDVPluginContinueUserActivity,
      object: nil
    )
  }

  override func handleOpenURL(_ notification: Notification) {
    super.handleOpenURL(notification)

    guard let url = notification.object as? URL else { return }

    Task { @MainActor in
      _ = MIClient.handleUniversalLink(url: url)
    }
  }

  @objc private func handleContinueUserActivity(_ notification: Notification) {
    guard let userActivity = notification.object as? NSUserActivity else { return }

    Task { @MainActor in
      _ = MIClient.handleUniversalLink(from: userActivity)
    }
  }
  
  @objc(start:)
  func start(command: CDVInvokedUrlCommand) {
    deeplinkListener = command.callbackId
  }

  @objc(retrieveStoredDeeplink:)
  func retrieveStoredDeeplink(command: CDVInvokedUrlCommand) {
    Task { @MainActor in
      let pluginResult = CDVPluginResult(
        status: .ok,
        messageAs: MIClient.storedDeeplink ?? ""
      )
      
      self.commandDelegate?.send(pluginResult, callbackId: command.callbackId)
    }
  }
  
  @objc(resolveUrl:)
  func resolveUrl(command: CDVInvokedUrlCommand) {
    let callbackId: String = command.callbackId
    
    guard let urlString = command.argument(at: 0) as? String, let url = URL(string: urlString) else {
      let pluginResult = CDVPluginResult(
        status: .error
      )
      
      self.commandDelegate?.send(pluginResult, callbackId: callbackId)
      
      return
    }
                                                        
    Task {
      do {
        let resolved = try await MIClient.resolve(url: url)
        let pluginResult = CDVPluginResult(
          status: .ok,
          messageAs: resolved.absoluteString
        )
        
        self.commandDelegate?.send(pluginResult, callbackId: callbackId)
      } catch {
        let pluginResult = CDVPluginResult(
          status: .error
        )
        
        self.commandDelegate?.send(pluginResult, callbackId: callbackId)
      }
    }
  }

  @objc(showInAppMessage:)
  public func showInAppMessage(command: CDVInvokedUrlCommand) {
    let callbackId: String = command.callbackId
    
    guard let urlString = command.argument(at: 0) as? String, let url = URL(string: urlString) else {
      let pluginResult = CDVPluginResult(
        status: .error
      )

      self.commandDelegate?.send(pluginResult, callbackId: callbackId)

      return
    }

    Task { @MainActor in
      MIClient.showInAppMessage(with: url) { buttonID in
        let pluginResult = CDVPluginResult(
          status: .ok,
          messageAs: buttonID
        )
        
        self.commandDelegate?.send(pluginResult, callbackId: callbackId)
      }
    }
  }

  @objc(checkPasteboardOnInstall:)
  public func checkPasteboardOnInstall(command: CDVInvokedUrlCommand) {
    let callbackId: String = command.callbackId

    Task {
      let value = await MIClient.checkPasteboardOnInstall()
      let pluginResult = if let value {
        CDVPluginResult(status: .ok, messageAs: value.absoluteString)
      } else {
        CDVPluginResult(status: .ok)
      }
      self.commandDelegate.send(pluginResult, callbackId: callbackId)
    }
  }
  
  private func guardProperties(command: CDVInvokedUrlCommand) throws -> [String: Any] {
    guard let properties = command.argument(at: 0) as? [String: Any] else {
      let pluginResult = CDVPluginResult(
        status: .error
      )
      
      self.commandDelegate?.send(pluginResult, callbackId: command.callbackId)
      
      throw Errors.invalidArguments
    }
    
    return properties
  }
  
  @objc(productSearched:)
  public func productSearched(command: CDVInvokedUrlCommand) {
    guard let properties = try? guardProperties(command: command) else {
      return
    }
    
    Task { @MainActor in
      MIClient.productSearched(properties)
    }
  }
  
  @objc(productViewed:)
  public func productViewed(command: CDVInvokedUrlCommand) {
    guard let properties = try? guardProperties(command: command) else {
      return
    }
    
    Task { @MainActor in
      MIClient.productViewed(properties)
    }
  }
  
  @objc(productAdded:)
  public func productAdded(command: CDVInvokedUrlCommand) {
    guard let properties = try? guardProperties(command: command) else {
      return
    }
    
    Task { @MainActor in
      MIClient.productAdded(properties)
    }
  }

  @objc(productRemoved:)
  public func productRemoved(command: CDVInvokedUrlCommand) {
    guard let properties = try? guardProperties(command: command) else {
      return
    }
    
    Task { @MainActor in
      MIClient.productRemoved(properties)
    }
  }
  
  @objc(orderCompleted:)
  public func orderCompleted(command: CDVInvokedUrlCommand) {
    guard let properties = try? guardProperties(command: command) else {
      return
    }
    
    Task { @MainActor in
      MIClient.orderCompleted(properties)
    }
  }
  
  @objc(categoryViewed:)
  public func categoryViewed(command: CDVInvokedUrlCommand) {
    guard let properties = try? guardProperties(command: command) else {
      return
    }
    
    Task { @MainActor in
      MIClient.categoryViewed(properties)
    }
  }
  
  @objc(logEvent:)
  public func logEvent(command: CDVInvokedUrlCommand) {
    guard let name = command.argument(at: 0) as? String,
          let properties = command.argument(at: 1) as? [String: Any]
    else {
      let pluginResult = CDVPluginResult(
        status: .error
      )
      
      self.commandDelegate?.send(pluginResult, callbackId: command.callbackId)
      
      return
    }
    
    Task { @MainActor in
      MIClient.logEvent(name: name, properties: properties)
    }
  }
  
  @objc(identifyUser:)
  public func identifyUser(command: CDVInvokedUrlCommand) {
    
  }
  
  @objc(setMIU:)
  public func setMIU(command: CDVInvokedUrlCommand) {
    guard let value = command.argument(at: 0) as? String
    else {
      let pluginResult = CDVPluginResult(
        status: .error
      )
      
      self.commandDelegate?.send(pluginResult, callbackId: command.callbackId)
      
      return
    }
    
    Task { @MainActor in
      MIClient.setMIU(value)
    }
  }

  @objc(setValidPasteboardValues:)
  public func setValidPasteboardValues(command: CDVInvokedUrlCommand) {
    guard let values = command.argument(at: 0) as? [String] else {
      let pluginResult = CDVPluginResult(
        status: .error
      )

      self.commandDelegate?.send(pluginResult, callbackId: command.callbackId)

      return
    }

    Task { @MainActor in
      MIClient.validPasteboardValues = values
    }
  }

  @objc(setAppInstallEventEnabled:)
  public func setAppInstallEventEnabled(command: CDVInvokedUrlCommand) {
    guard let enabled = command.argument(at: 0) as? Bool else {
      let pluginResult = CDVPluginResult(
        status: .error
      )

      self.commandDelegate?.send(pluginResult, callbackId: command.callbackId)

      return
    }

    Task { @MainActor in
      MIClient.appInstallEventEnabled = enabled
    }
  }
}
