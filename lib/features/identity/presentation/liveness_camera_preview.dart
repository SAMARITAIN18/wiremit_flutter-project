import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Front-camera preview for the mocked liveness interaction. No frames are
/// analysed, streamed, saved or sent anywhere; pose completion remains manual.
class LivenessCameraPreview extends StatefulWidget {
  const LivenessCameraPreview({super.key});
  @override
  State<LivenessCameraPreview> createState() => _LivenessCameraPreviewState();
}

class _LivenessCameraPreviewState extends State<LivenessCameraPreview> {
  CameraController? _controller;
  String? _fallback;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      if (!mounted) return;
      setState(() => _fallback = permission.isPermanentlyDenied
          ? 'Camera access is disabled. You can still complete this simulated check.'
          : 'Camera permission was not granted. You can still complete this simulated check.');
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty)
        throw CameraException('no_camera', 'No camera available');
      final front = cameras
          .where((camera) => camera.lensDirection == CameraLensDirection.front);
      final selected = front.isNotEmpty ? front.first : cameras.first;
      final controller = CameraController(selected, ResolutionPreset.medium,
          enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (_) {
      if (mounted)
        setState(() => _fallback =
            'Camera preview is unavailable on this device. The liveness checks remain simulated.');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(120),
            child: Stack(fit: StackFit.expand, children: [
              if (_controller?.value.isInitialized == true)
                CameraPreview(_controller!)
              else
                ColoredBox(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Center(
                        child: _fallback == null
                            ? const CircularProgressIndicator()
                            : const Icon(Icons.face_retouching_natural_outlined,
                                size: 100))),
              Center(
                  child: Container(
                      width: 190,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 3),
                        borderRadius: BorderRadius.circular(120),
                      ))),
              if (_fallback != null)
                Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.black54,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(_fallback!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        TextButton(
                            onPressed: openAppSettings,
                            child: const Text('Open camera settings',
                                style: TextStyle(color: Colors.white))),
                      ]),
                    )),
            ])),
      );
}
