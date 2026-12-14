import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Camera capture is intentionally a capture-only adapter. It returns bytes to
/// the document workflow; persistence/encryption remains in the vault service.
class DocumentCameraScreen extends StatefulWidget {
  const DocumentCameraScreen({super.key});

  @override
  State<DocumentCameraScreen> createState() => _DocumentCameraScreenState();
}

class _DocumentCameraScreenState extends State<DocumentCameraScreen> {
  CameraController? _controller;
  String? _message;
  bool _initializing = true;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _requestAndInitialize();
  }

  Future<void> _requestAndInitialize() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (!mounted) return;
      if (status.isPermanentlyDenied || status.isRestricted) {
        setState(() => _message =
            'Camera access is disabled. Open system settings to allow access, or upload a document instead.');
      } else {
        setState(() => _message =
            'Camera permission was not granted. You can upload a document instead.');
      }
      setState(() => _initializing = false);
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty)
        throw CameraException(
            'no_camera', 'No camera is available on this device.');
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller =
          CameraController(camera, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _message =
            'Camera preview is unavailable (${error.code}). Upload a document to continue.';
        _initializing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _message =
            'This device has no usable camera. Upload a document to continue.';
        _initializing = false;
      });
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing)
      return;
    setState(() => _capturing = true);
    try {
      final image = await controller.takePicture();
      try {
        final bytes = await image.readAsBytes();
        if (mounted) Navigator.of(context).pop<Uint8List>(bytes);
      } finally {
        // camera writes a temporary image; remove it immediately so only the
        // encrypted vault ever persists the customer's document.
        final temporaryFile = File(image.path);
        if (await temporaryFile.exists()) await temporaryFile.delete();
      }
    } catch (_) {
      if (mounted)
        setState(() =>
            _message = 'Capture failed. Hold your phone steady and try again.');
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Capture document')),
        body: SafeArea(
            child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const Text(
                'Place the document on a flat surface. Keep all four corners inside the guide and avoid glare.'),
            const SizedBox(height: 16),
            Expanded(
                child: Center(
                    child: AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(fit: StackFit.expand, children: [
                    if (_controller?.value.isInitialized == true)
                      CameraPreview(_controller!)
                    else
                      ColoredBox(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: Center(
                              child: _initializing
                                  ? const CircularProgressIndicator()
                                  : const Icon(Icons.camera_alt_outlined,
                                      size: 56))),
                    Padding(
                        padding: const EdgeInsets.all(18),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.white, width: 2),
                              borderRadius: BorderRadius.circular(12)),
                        )),
                  ])),
            ))),
            if (_message != null)
              Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_message!, textAlign: TextAlign.center)),
            if (_message != null &&
                (_message!.contains('system settings') ||
                    _message!.contains('settings')))
              TextButton(
                  onPressed: openAppSettings,
                  child: const Text('Open system settings')),
            SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      _controller?.value.isInitialized == true && !_capturing
                          ? _capture
                          : null,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(_capturing ? 'Capturing…' : 'Capture document'),
                )),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
          ]),
        )),
      );
}
