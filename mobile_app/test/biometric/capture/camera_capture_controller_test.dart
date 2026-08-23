import 'dart:async';
import 'dart:typed_data';
import '../../../lib/biometric/interfaces/biometric_types.dart';
import '../../../lib/biometric/capture/frame_buffer.dart';
import '../../../lib/biometric/capture/camera_capture_controller.dart';

void assertTrue(bool condition, String testName) {
  if (!condition) {
    throw Exception('فشل الاختبار: $testName - الشرط ليس true');
  }
}

void assertEquals(dynamic actual, dynamic expected, String testName) {
  if (actual != expected) {
    throw Exception('فشل الاختبار: $testName - المتوقع: $expected لكن الفعلي: $actual');
  }
}

Future<void> main() async {
  int passedTests = 0;
  print('بدء تشغيل اختبارات الوحدة لطبقة التقاط الصورة الحيوية (Biometric Capture Layer)...');

  // ==========================================
  // 1. اختبارات BiometricFrame
  // ==========================================
  final frameBytes = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
  final frame = BiometricFrame(
    bytes: frameBytes,
    width: 640,
    height: 480,
    rotationDegrees: 90,
    timestamp: DateTime.utc(2026, 8, 23, 14, 0, 0),
  );

  assertEquals(frame.width, 640, 'frame.width');
  assertEquals(frame.height, 480, 'frame.height');
  assertEquals(frame.rotationDegrees, 90, 'frame.rotationDegrees');
  assertEquals(frame.byteLength, 8, 'frame.byteLength');
  assertTrue(frame.isNotEmpty, 'frame.isNotEmpty');
  assertTrue(!frame.isEmpty, 'frame.isEmpty is false');
  assertEquals(frame.aspectRatio, 640 / 480, 'frame.aspectRatio');

  final rawSample = frame.toRawSample(sensorType: BiometricSensorType.face);
  assertEquals(rawSample.sensorType, BiometricSensorType.face, 'rawSample sensorType');
  assertEquals(rawSample.sampleData.length, 8, 'rawSample length');
  assertEquals(rawSample.metadata['width'], 640, 'rawSample metadata width');
  assertEquals(rawSample.metadata['rotation'], 90, 'rawSample metadata rotation');

  // اختبار تصفير بايتات الإطار في الذاكرة (zeroOut)
  frame.zeroOut();
  for (int i = 0; i < frame.bytes.length; i++) {
    assertEquals(frame.bytes[i], 0, 'frame byte zeroed at $i');
  }
  passedTests++;

  // ==========================================
  // 2. اختبارات FrameBufferManager وإدارة الذاكرة
  // ==========================================
  final bufferManager = FrameBufferManager(maxCapacity: 3);
  assertEquals(bufferManager.count, 0, 'initial buffer count');
  assertTrue(bufferManager.isEmpty, 'buffer is empty');
  assertTrue(!bufferManager.isFull, 'buffer is not full');

  final frame1 = BiometricFrame(
    bytes: Uint8List.fromList([10, 10]),
    width: 640,
    height: 480,
    timestamp: DateTime.now(),
  );
  final frame2 = BiometricFrame(
    bytes: Uint8List.fromList([20, 20]),
    width: 640,
    height: 480,
    timestamp: DateTime.now(),
  );
  final frame3 = BiometricFrame(
    bytes: Uint8List.fromList([30, 30]),
    width: 640,
    height: 480,
    timestamp: DateTime.now(),
  );
  final frame4 = BiometricFrame(
    bytes: Uint8List.fromList([40, 40]),
    width: 640,
    height: 480,
    timestamp: DateTime.now(),
  );

  bufferManager.push(frame1);
  bufferManager.push(frame2);
  assertEquals(bufferManager.count, 2, 'buffer count 2');

  bufferManager.push(frame3);
  assertTrue(bufferManager.isFull, 'buffer is full at 3');
  assertEquals(bufferManager.getLatest()?.bytes[0], 30, 'latest frame is frame3');

  // عند إضافة frame4، يجب طرد frame1 وتصفير بايتاته تلقائياً (FIFO)
  bufferManager.push(frame4);
  assertEquals(bufferManager.count, 3, 'buffer count still 3 after eviction');
  assertEquals(bufferManager.getLatest()?.bytes[0], 40, 'latest frame is frame4');
  assertEquals(frame1.bytes[0], 0, 'evicted frame1 bytes were zeroed out');

  // تفريغ المخزن بالكامل وتصفير كافة الإطارات
  bufferManager.clearAndZero();
  assertEquals(bufferManager.count, 0, 'buffer count 0 after clearAndZero');
  assertTrue(bufferManager.isEmpty, 'buffer is empty after clearAndZero');
  assertEquals(frame2.bytes[0], 0, 'cleared frame2 bytes were zeroed out');
  assertEquals(frame3.bytes[0], 0, 'cleared frame3 bytes were zeroed out');
  assertEquals(frame4.bytes[0], 0, 'cleared frame4 bytes were zeroed out');
  passedTests++;

  // ==========================================
  // 3. اختبارات CameraCaptureConfig
  // ==========================================
  const config = CameraCaptureConfig(
    targetWidth: 1280,
    targetHeight: 720,
    preferredSensor: BiometricSensorType.iris,
  );
  assertEquals(config.totalPixels, 1280 * 720, 'config.totalPixels');
  assertTrue(config.isValidResolution, 'config.isValidResolution');
  assertEquals(config.preferredSensor, BiometricSensorType.iris, 'config.preferredSensor');
  passedTests++;

  // ==========================================
  // 4. اختبارات CameraCaptureController دورة الحياة والبث
  // ==========================================
  final controller = CameraCaptureController(
    config: const CameraCaptureConfig(
      targetWidth: 640,
      targetHeight: 480,
      captureTimeout: Duration(milliseconds: 200),
    ),
  );

  assertEquals(controller.state, CameraCaptureState.uninitialized, 'initial controller state');
  await controller.initialize();
  assertEquals(controller.state, CameraCaptureState.paused, 'state after init');

  await controller.startStreaming();
  assertTrue(controller.isStreaming, 'controller isStreaming true');
  assertEquals(controller.state, CameraCaptureState.streaming, 'state streaming');

  // استقبال الإطارات عبر Stream
  BiometricFrame? streamReceivedFrame;
  final subscription = controller.frameStream.listen((f) {
    streamReceivedFrame = f;
  });

  final testFrame = BiometricFrame(
    bytes: Uint8List.fromList([100, 101, 102]),
    width: 640,
    height: 480,
    timestamp: DateTime.now(),
  );

  controller.emitFrame(testFrame);
  await Future<void>.delayed(const Duration(milliseconds: 20));

  assertEquals(controller.latestFrame?.bytes[0], 100, 'controller latestFrame');
  assertEquals(streamReceivedFrame?.bytes[0], 100, 'streamReceivedFrame bytes');
  await subscription.cancel();
  passedTests++;

  // ==========================================
  // 5. اختبار captureSingleFrame
  // ==========================================
  final singleFrameSample = await controller.captureSingleFrame();
  assertTrue(singleFrameSample.hasData, 'singleFrameSample hasData');
  assertEquals(singleFrameSample.sampleData[0], 100, 'singleFrameSample byte 0');
  assertEquals(singleFrameSample.sensorType, BiometricSensorType.face, 'singleFrameSample sensorType');
  passedTests++;

  // ==========================================
  // 6. اختبار إيقاف واستئناف وتفريغ البث
  // ==========================================
  controller.pauseStreaming();
  assertEquals(controller.state, CameraCaptureState.paused, 'state paused');
  assertTrue(!controller.isStreaming, 'isStreaming false when paused');

  controller.resumeStreaming();
  assertTrue(controller.isStreaming, 'isStreaming true after resume');

  await controller.stopStreaming();
  assertEquals(controller.state, CameraCaptureState.paused, 'state after stopStreaming');
  assertEquals(controller.latestFrame, null, 'buffer empty after stopStreaming');
  passedTests++;

  // ==========================================
  // 7. اختبار انتهاء المهلة الزمنية للالتقاط (Timeout)
  // ==========================================
  final emptyController = CameraCaptureController(
    config: const CameraCaptureConfig(
      captureTimeout: Duration(milliseconds: 50),
    ),
  );
  await emptyController.initialize();
  await emptyController.startStreaming();

  bool timeoutThrown = false;
  try {
    // لا نقوم ببث أي إطار لاختبار التايم آوت
    await emptyController.captureSingleFrame(timeout: const Duration(milliseconds: 50));
  } on BiometricSensorException catch (e) {
    if (e.code == 'SENSOR_TIMEOUT') {
      timeoutThrown = true;
    }
  }
  assertTrue(timeoutThrown, 'timeoutThrown on capture timeout');
  await emptyController.dispose();
  assertEquals(emptyController.state, CameraCaptureState.disposed, 'disposed state');
  passedTests++;

  // ==========================================
  // 8. اختبار التخلص من الموارد (dispose)
  // ==========================================
  await controller.dispose();
  assertEquals(controller.state, CameraCaptureState.disposed, 'controller disposed');

  print('==================================================');
  print('جميع اختبارات الوحدة لطبقة الالتقاط ($passedTests اختبارات) اجتازت بنجاح بنسبة 100%!');
  print('==================================================');
}
