Pod::Spec.new do |s|
  s.name             = 'sensor_ios'
  s.version          = '0.1.0'
  s.summary          = 'iOS implementation for the sensor federated plugin.'
  s.description      = <<-DESC
    Provides iOS native implementations for device info and gyroscope streaming.
  DESC
  s.homepage         = 'https://example.com'
  s.license          = { :type => 'MIT', :text => 'LICENSE' }
  s.author           = { 'sensor' => 'dev@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.platform         = :ios, '12.0'
  s.swift_version    = '5.0'
  s.static_framework = true

  s.dependency 'Flutter'
end

