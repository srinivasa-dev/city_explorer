import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    let controller = window?.rootViewController as! FlutterViewController
    
    // ── Hardware Method Channel ──
    let hardwareChannel = FlutterMethodChannel(
      name: "com.example.city_explorer/hardware",
      binaryMessenger: controller.binaryMessenger
    )
    
    hardwareChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "getBatteryLevel" {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let batteryLevel = UIDevice.current.batteryLevel
        if batteryLevel == -1.0 {
          result(FlutterError(code: "UNAVAILABLE", message: "Battery level not available.", details: nil))
        } else {
          result(Int(batteryLevel * 100))
        }
      } else if call.method == "toggleFlashlight" {
        guard let args = call.arguments as? [String: Any],
              let isOn = args["on"] as? Bool else {
          result(FlutterError(code: "INVALID_ARGS", message: "Missing 'on' parameter", details: nil))
          return
        }
        
        guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else {
          result(FlutterError(code: "UNAVAILABLE", message: "Flashlight not available", details: nil))
          return
        }
        
        do {
          try device.lockForConfiguration()
          device.torchMode = isOn ? .on : .off
          device.unlockForConfiguration()
          result(nil)
        } catch {
          result(FlutterError(code: "ERROR", message: "Could not lock device", details: nil))
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    
    // ── Battery State Event Channel ──
    let batteryStateChannel = FlutterEventChannel(
      name: "com.example.city_explorer/battery_state",
      binaryMessenger: controller.binaryMessenger
    )
    batteryStateChannel.setStreamHandler(BatteryStreamHandler())

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

class BatteryStreamHandler: NSObject, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    UIDevice.current.isBatteryMonitoringEnabled = true
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(onBatteryStateDidChange),
      name: UIDevice.batteryStateDidChangeNotification,
      object: nil
    )
    sendBatteryState()
    return nil
  }
  
  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    NotificationCenter.default.removeObserver(self)
    eventSink = nil
    return nil
  }
  
  @objc private func onBatteryStateDidChange(notification: Notification) {
    sendBatteryState()
  }
  
  private func sendBatteryState() {
    guard let sink = eventSink else { return }
    let state = UIDevice.current.batteryState
    switch state {
    case .charging: sink("Charging")
    case .full: sink("Full")
    case .unplugged: sink("Discharging")
    case .unknown: fallthrough
    @unknown default: sink("Unknown")
    }
  }
}
