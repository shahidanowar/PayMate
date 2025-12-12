import 'dart:async';
import 'package:flutter/services.dart';

class GPayDetectionService {
  static const MethodChannel _channel = MethodChannel(
    'com.paymate.paymate/gpay_detection',
  );

  final StreamController<bool> _gpayClosedController =
      StreamController<bool>.broadcast();

  Stream<bool> get onGPayClosed => _gpayClosedController.stream;

  bool _isMonitoring = false;

  GPayDetectionService() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onGPayClosed':
        _gpayClosedController.add(true);
        break;
    }
  }

  Future<bool> checkInitialAction() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkInitialAction');
      if (result == true) {
        // Give a small delay to ensure listeners are attached
        Future.delayed(const Duration(milliseconds: 500), () {
          _gpayClosedController.add(true);
        });
        return true;
      }
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> hasAccessibilityPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'hasAccessibilityPermission',
      );
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod('requestAccessibilityPermission');
    } on PlatformException {
      // Handle error
    }
  }

  Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } on PlatformException {
      // Handle error
    }
  }

  Future<void> testOverlay() async {
    try {
      await _channel.invokeMethod('testOverlay');
    } on PlatformException {
      // Handle error
    }
  }

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;

    _isMonitoring = true;
    checkInitialAction();
  }

  Future<void> stopMonitoring() async {
    _isMonitoring = false;
  }

  void dispose() {
    stopMonitoring();
    _gpayClosedController.close();
  }
}
