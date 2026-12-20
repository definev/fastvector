Pod::Spec.new do |s|
  s.name             = 'fastlottie'
  s.version          = '2.1.1'
  s.summary          = 'Zero-copy CVPixelBuffer/IOSurface FlutterTexture bridge for FastLottie on iOS.'
  s.description      = <<-DESC
    Provides a synchronous C FFI backed FlutterTexture bridge using a 3-slot
    IOSurface-backed CVPixelBuffer (kCVPixelFormatType_32BGRA) ring with (w, h)
    LIFO surface pooling and idle trimming.
  DESC
  s.homepage         = 'https://github.com/definev/fastvector/tree/main/packages/fastlottie'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'definev' => 'noreply@github.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'fastlottie/Sources/fastlottie/**/*.{h,m}'
  s.public_header_files = 'fastlottie/Sources/fastlottie/include/fastlottie/*.h'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.frameworks       = 'CoreVideo', 'CoreFoundation', 'UIKit'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
