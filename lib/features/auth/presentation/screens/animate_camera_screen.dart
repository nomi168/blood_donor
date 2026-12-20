import 'dart:io';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Camera for the profile photo, framed by a drop the face has to fill.
class FaceScanCamera extends StatefulWidget {
  const FaceScanCamera({super.key});

  @override
  State<FaceScanCamera> createState() => _FaceScanCameraState();
}

class _FaceScanCameraState extends State<FaceScanCamera>
    with SingleTickerProviderStateMixin, LoopingAnimation {
  CameraController? controller;
  bool isFrontCamera = true;
  bool isFlashOn = false;
  bool _taking = false;

  @override
  Duration get loopDuration => const Duration(milliseconds: 3200);

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    try {
      await _openCamera();
    } catch (e) {
      logError('Camera failed: $e');
      if (!mounted) return;
      Navigator.pop(context);
      AppSnack.error(
          'The camera could not be opened. Allow it in your phone settings.');
    }
  }

  Future<void> _openCamera() async {
    final List<CameraDescription> cameras = await availableCameras();
    if (cameras.isEmpty) return;
    final CameraDescription selected = cameras.firstWhere(
      (camera) =>
          camera.lensDirection ==
          (isFrontCamera
              ? CameraLensDirection.front
              : CameraLensDirection.back),
      orElse: () => cameras.first,
    );
    final CameraController next = CameraController(
        selected, ResolutionPreset.medium,
        enableAudio: false);
    controller = next;
    await next.initialize();
    if (mounted) setState(() {});
  }

  Future<void> switchCamera() async {
    final CameraController? old = controller;
    setState(() {
      isFrontCamera = !isFrontCamera;
      isFlashOn = false;
      controller = null;
    });
    await old?.dispose();
    await initCamera();
  }

  Future<void> toggleFlash() async {
    if (controller == null) return;
    isFlashOn = !isFlashOn;
    await controller!.setFlashMode(isFlashOn ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  Future<void> _takePhoto() async {
    if (_taking || controller == null) return;
    _taking = true;
    try {
      final XFile file = await controller!.takePicture();
      if (mounted) Navigator.pop(context, File(file.path));
    } finally {
      _taking = false;
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool ready = controller?.value.isInitialized ?? false;
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        if (ready)
          ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller!.value.previewSize!.height,
                height: controller!.value.previewSize!.width,
                child: CameraPreview(controller!),
              ),
            ),
          ),
        IgnorePointer(child: CustomPaint(painter: FaceFramePainter(loop))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(children: [
              Row(children: [
                DropIcon(Icons.close_rounded,
                    tooltip: 'Close', onTap: () => Navigator.pop(context)),
                const Spacer(),
                DropIcon(
                    isFlashOn
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    tooltip: 'Flash',
                    filled: isFlashOn,
                    onTap: toggleFlash),
                const SizedBox(width: 10),
                DropIcon(Icons.cameraswitch_outlined,
                    tooltip: 'Switch camera', onTap: switchCamera),
              ]),
              const Spacer(),
              Text(ready ? 'Fit your face inside the drop' : 'Starting camera',
                  textAlign: TextAlign.center, style: AppText.title),
              const SizedBox(height: 6),
              const Text('Look straight ahead and remove sunglasses.',
                  textAlign: TextAlign.center, style: AppText.caption),
              const SizedBox(height: 20),
              Pressable(
                semanticLabel: 'Take photo',
                onTap: ready ? _takePhoto : null,
                child: Container(
                  width: 80,
                  height: 80,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: dropRadius(40),
                    border: Border.all(color: AppColors.red, width: 3),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: ready ? AppColors.red : AppColors.blushStrong,
                        borderRadius: dropRadius(34)),
                    child: const Icon(Icons.photo_camera_rounded,
                        color: AppColors.white, size: 30),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// White everywhere except a drop-shaped window, with a line moving over it.
class FaceFramePainter extends CustomPainter {
  final Animation<double> progress;
  FaceFramePainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final double height = size.height * .52;
    final double width = (height * .78).clamp(0, size.width * .86).toDouble();
    final Rect frame = Rect.fromLTWH(
        (size.width - width) / 2, size.height * .11, width, height);
    final Path drop = bloodDropPath(frame.size).shift(frame.topLeft);
    canvas.drawPath(
      Path.combine(PathOperation.difference,
          Path()..addRect(Offset.zero & size), drop),
      Paint()..color = AppColors.white,
    );
    canvas.save();
    canvas.clipPath(drop);
    final double t = 1 - (progress.value * 2 - 1).abs();
    final double y = frame.top + frame.height * t;
    canvas.drawRect(Rect.fromLTWH(frame.left, y - 22, frame.width, 44),
        Paint()..color = AppColors.red.withValues(alpha: .14));
    canvas.drawLine(
        Offset(frame.left, y),
        Offset(frame.right, y),
        Paint()
          ..strokeWidth = 2
          ..color = AppColors.red);
    canvas.restore();
    canvas.drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = AppColors.red);
  }

  @override
  bool shouldRepaint(FaceFramePainter oldDelegate) => false;
}
