import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Request camera permission
      final cameraPermission = await Permission.camera.request();
      if (cameraPermission != PermissionStatus.granted) {
        throw Exception('Camera permission denied');
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras available');
      }

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize camera service: $e');
    }
  }

  Future<CameraController> getCameraController({
    CameraLensDirection direction = CameraLensDirection.back,
  }) async {
    if (!_isInitialized) await initialize();

    // Find camera with specified direction
    final camera = _cameras!.firstWhere(
      (camera) => camera.lensDirection == direction,
      orElse: () => _cameras!.first,
    );

    // Dispose existing controller if any
    await _disposeCameraController();

    // Create new controller
    _cameraController = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _cameraController!.initialize();
    return _cameraController!;
  }

  Future<File?> captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      throw Exception('Camera not initialized');
    }

    try {
      final XFile image = await _cameraController!.takePicture();
      return File(image.path);
    } catch (e) {
      throw Exception('Failed to capture image: $e');
    }
  }

  Future<Uint8List?> captureImageBytes() async {
    final imageFile = await captureImage();
    if (imageFile != null) {
      return await imageFile.readAsBytes();
    }
    return null;
  }

  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image from gallery: $e');
    }
  }

  Future<Uint8List?> pickImageBytesFromGallery() async {
    final imageFile = await pickImageFromGallery();
    if (imageFile != null) {
      return await imageFile.readAsBytes();
    }
    return null;
  }

  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to capture image from camera: $e');
    }
  }

  // Show image source selection dialog
  Future<File?> showImageSourceDialog(BuildContext context) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(dialogContext, 'camera'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(dialogContext, 'gallery'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (choice == null) return null;

    try {
      if (choice == 'camera') {
        return await pickImageFromCamera();
      } else if (choice == 'gallery') {
        return await pickImageFromGallery();
      }
    } catch (e) {
      // Handle errors appropriately
      debugPrint('Error picking image: $e');
    }
    
    return null;
  }

  // Check camera permission
  Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status == PermissionStatus.granted;
  }

  // Request camera permission
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status == PermissionStatus.granted;
  }

  // Get camera features
  List<CameraDescription> getAvailableCameras() {
    return _cameras ?? [];
  }

  // Check if flash is available
  bool get isFlashAvailable {
    return _cameraController?.value.flashMode != null;
  }

  // Toggle flash
  Future<void> toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    final currentFlashMode = _cameraController!.value.flashMode;
    final newFlashMode = currentFlashMode == FlashMode.off
        ? FlashMode.auto
        : FlashMode.off;

    await _cameraController!.setFlashMode(newFlashMode);
  }

  // Switch camera (front/back)
  Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    final currentDirection = _cameraController?.description.lensDirection;
    final newDirection = currentDirection == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;

    await getCameraController(direction: newDirection);
  }

  // Dispose camera controller
  Future<void> _disposeCameraController() async {
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
    }
  }

  // Dispose all resources
  Future<void> dispose() async {
    await _disposeCameraController();
  }

  // Get camera preview widget
  Widget buildCameraPreview() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return CameraPreview(_cameraController!);
  }

  // Camera overlay widget with controls
  Widget buildCameraOverlay({
    VoidCallback? onCapture,
    VoidCallback? onSwitchCamera,
    VoidCallback? onToggleFlash,
    VoidCallback? onClose,
  }) {
    return Stack(
      children: [
        // Close button
        Positioned(
          top: 40,
          left: 20,
          child: IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Colors.white, size: 30),
          ),
        ),
        // Flash toggle
        if (isFlashAvailable)
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              onPressed: onToggleFlash,
              icon: Icon(
                _cameraController?.value.flashMode == FlashMode.off
                    ? Icons.flash_off
                    : Icons.flash_on,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        // Bottom controls
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Switch camera
              if (_cameras != null && _cameras!.length > 1)
                IconButton(
                  onPressed: onSwitchCamera,
                  icon: const Icon(
                    Icons.switch_camera,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              // Capture button
              GestureDetector(
                onTap: onCapture,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: Colors.grey, width: 3),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.black,
                    size: 30,
                  ),
                ),
              ),
              // Gallery button
              IconButton(
                onPressed: () {
                  // This would be handled by the parent widget
                },
                icon: const Icon(
                  Icons.photo_library,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
