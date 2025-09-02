package com.example.sensor

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.BatteryManager
import android.os.Build
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class SensorAndroidPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
  private lateinit var methodChannel: MethodChannel
  private lateinit var eventChannel: EventChannel
  private lateinit var applicationContext: Context
  private var sensorManager: SensorManager? = null
  private var gyroListener: SensorEventListener? = null
  private var cameraManager: CameraManager? = null
  private var torchOn: Boolean = false
  private var torchCameraId: String? = null

  override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    applicationContext = binding.applicationContext
    methodChannel = MethodChannel(binding.binaryMessenger, "sensor/device_info")
    methodChannel.setMethodCallHandler(this)

    eventChannel = EventChannel(binding.binaryMessenger, "sensor/gyroscope")
    eventChannel.setStreamHandler(this)

    sensorManager = applicationContext.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    cameraManager = applicationContext.getSystemService(Context.CAMERA_SERVICE) as CameraManager
  }

  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    methodChannel.setMethodCallHandler(null)
    eventChannel.setStreamHandler(null)
    stopGyro()
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "getDeviceInfo" -> result.success(getDeviceInfo())
      "toggleFlashlight" -> toggleFlashlight(result)
      else -> result.notImplemented()
    }
  }

  private fun getDeviceInfo(): Map<String, Any?> {
    val battery = getBatteryPercent()
    val name = Build.MANUFACTURER + " " + Build.MODEL
    val os = Build.VERSION.RELEASE ?: Build.VERSION.SDK_INT.toString()
    return mapOf(
      "battery" to battery,
      "deviceName" to name,
      "osVersion" to os
    )
  }

  private fun getBatteryPercent(): Int {
    val bm = applicationContext.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
    val level = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    return if (level >= 0) level else 0
  }

  override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
    startGyro(events)
  }

  override fun onCancel(arguments: Any?) {
    stopGyro()
  }

  private fun startGyro(events: EventChannel.EventSink?) {
    val mgr = sensorManager ?: return
    val sensor = mgr.getDefaultSensor(Sensor.TYPE_GYROSCOPE) ?: run {
      events?.error("NO_SENSOR", "Gyroscope not available", null)
      return
    }
    gyroListener = object : SensorEventListener {
      override fun onSensorChanged(ev: SensorEvent) {
        events?.success(listOf(ev.values[0].toDouble(), ev.values[1].toDouble(), ev.values[2].toDouble()))
      }
      override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
    }
    mgr.registerListener(gyroListener, sensor, SensorManager.SENSOR_DELAY_GAME)
  }

  private fun stopGyro() {
    val mgr = sensorManager
    val listener = gyroListener
    if (mgr != null && listener != null) {
      mgr.unregisterListener(listener)
    }
    gyroListener = null
  }

  private fun toggleFlashlight(result: MethodChannel.Result) {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
      result.error("UNSUPPORTED", "Torch requires API 23+", null)
      return
    }
    val cm = cameraManager ?: run {
      result.error("NO_CAMERA", "CameraManager unavailable", null)
      return
    }
    try {
      var id = torchCameraId
      if (id == null) {
        for (cameraId in cm.cameraIdList) {
          val chars = cm.getCameraCharacteristics(cameraId)
          val hasFlash = chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
          if (hasFlash) {
            id = cameraId
            break
          }
        }
        if (id == null) {
          result.error("NO_FLASH", "No camera with flash available", null)
          return
        }
        torchCameraId = id
      }
      torchOn = !torchOn
      cm.setTorchMode(id!!, torchOn)
      result.success(torchOn)
    } catch (e: SecurityException) {
      result.error("PERMISSION_DENIED", "Camera permission required: ${e.message}", null)
    } catch (e: Exception) {
      result.error("TORCH_ERROR", e.message, null)
    }
  }
}
