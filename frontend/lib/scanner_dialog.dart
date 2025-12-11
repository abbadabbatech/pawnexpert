import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb

class ScannerDialog extends StatefulWidget {
  const ScannerDialog({super.key});

  @override
  State<ScannerDialog> createState() => _ScannerDialogState();
}

class _ScannerDialogState extends State<ScannerDialog> {
  late MobileScannerController _controller;
  double _zoomLevel = 0.0;

  @override
  void initState() {
    super.initState();
    // Initialize controller without format restrictions to start
    // Initialize controller
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back, 
      // formats: const [BarcodeFormat.pdf417, BarcodeFormat.qrCode], // RESTRICTION REMOVED for better hit rate
      // returnImage: false,
    );
    // Explicitly start? Widget should handle it, but sometimes explicit start helps reset state if reused?
    // _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 500,
        height: 500,
        child: Column(
          children: [
            AppBar(
              title: const Text('Scan Back of ID'),
              leading: const CloseButton(),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.flash_on),
                  tooltip: 'Toggle Flash',
                  onPressed: () => _controller.toggleTorch(),
                ),
                IconButton(
                  icon: const Icon(Icons.cameraswitch),
                  tooltip: 'Switch Camera',
                  onPressed: () => _controller.switchCamera(),
                ),
                IconButton(
                  icon: const Icon(Icons.image),
                  tooltip: 'Scan from Image',
                  onPressed: () async {
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      final barcodes = await _controller.analyzeImage(image.path);
                      if (barcodes != null) {
                        for (final barcode in barcodes.barcodes) {
                           if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
                             if (mounted) Navigator.pop(context, barcode.rawValue);
                             return;
                           }
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No barcode found in image')));
                        }
                      }
                    }
                  },
                ),
              ],
            ),
            Expanded(
              child: Stack(
                children: [
                  MobileScanner(
                    controller: _controller,
                    errorBuilder: (context, error) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text('Camera Error: ${error.errorCode}', 
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white)
                            ),
                          ],
                        ),
                      );
                    },
                    onDetect: (capture) {
                      final List<Barcode> barcodes = capture.barcodes;
                      for (final barcode in barcodes) {
                        if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
                          // Valid scan found
                          Navigator.pop(context, barcode.rawValue);
                          return;
                        }
                      }
                    },
                  ),
                  // Red Box Overlay
                  Center(
                    child: Container(
                      width: 320,
                      height: 220,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red, width: 3),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                  // Zoom Slider & Help Text
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!kIsWeb)
                            Row(
                              children: [
                                const Icon(Icons.zoom_out, color: Colors.white),
                                Expanded(
                                  child: Slider(
                                    value: _zoomLevel,
                                    min: 0.0,
                                    max: 1.0,
                                    onChanged: (value) {
                                      setState(() => _zoomLevel = value);
                                      try {
                                        _controller.setZoomScale(value);
                                      } catch (e) {
                                        // Ignore zoom errors if controller not ready
                                      }
                                    },
                                  ),
                                ),
                                const Icon(Icons.zoom_in, color: Colors.white),
                              ],
                            ),
                          const Text(
                            'Align the PDF417 barcode (back of ID) within the red box.',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            kIsWeb 
                                ? 'Webcam zoom not supported. Use "Scan from Image" if blurry.'
                                : 'Use Zoom slider if image is blurry. Move ID further away then zoom in.',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
