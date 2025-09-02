import Flutter
import UIKit
import CoreMotion
import AVFoundation

public class SensorIosPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private var motionManager: CMMotionManager = CMMotionManager()
  private var eventSink: FlutterEventSink?
  private var torchOn: Bool = false

  public static func register(with registrar: FlutterPluginRegistrar) {
    let methodChannel = FlutterMethodChannel(name: "sensor/device_info", binaryMessenger: registrar.messenger())
    let instance = SensorIosPlugin()
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    let eventChannel = FlutterEventChannel(name: "sensor/gyroscope", binaryMessenger: registrar.messenger())
    eventChannel.setStreamHandler(instance)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getDeviceInfo":
      result(getDeviceInfo())
    case "toggleFlashlight":
      toggleFlashlight(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func getDeviceInfo() -> [String: Any?] {
    UIDevice.current.isBatteryMonitoringEnabled = true
    let batteryLevel = Int((UIDevice.current.batteryLevel >= 0 ? UIDevice.current.batteryLevel : 0) * 100)
    let name = UIDevice.current.name
    let os = UIDevice.current.systemVersion
    return [
      "battery": batteryLevel,
      "deviceName": name,
      "osVersion": os
    ]
  }

  // MARK: FlutterStreamHandler
  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    startGyro()
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stopGyro()
    self.eventSink = nil
    return nil
  }

  private func startGyro() {
    if motionManager.isGyroAvailable {
      motionManager.gyroUpdateInterval = 1.0 / 60.0
      motionManager.startGyroUpdates(to: OperationQueue()) { [weak self] data, error in
        guard let self = self else { return }
        if let e = error {
          self.eventSink?(FlutterError(code: "GYRO_ERROR", message: e.localizedDescription, details: nil))
          return
        }
        if let d = data {
          self.eventSink?([d.rotationRate.x, d.rotationRate.y, d.rotationRate.z])
        }
      }
    } else {
      eventSink?(FlutterError(code: "NO_SENSOR", message: "Gyroscope not available", details: nil))
    }
  }

  private func stopGyro() {
    if motionManager.isGyroActive {
      motionManager.stopGyroUpdates()
    }
  }

  private func toggleFlashlight(result: @escaping FlutterResult) {
    guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else {
      result(FlutterError(code: "NO_FLASH", message: "No camera with torch available", details: nil))
      return
    }
    do {
      try device.lockForConfiguration()
      if device.torchMode == .on {
        device.torchMode = .off
        torchOn = false
      } else {
        try device.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
        torchOn = true
      }
      device.unlockForConfiguration()
      result(torchOn)
    } catch {
      result(FlutterError(code: "TORCH_ERROR", message: error.localizedDescription, details: nil))
    }
  }
}
