import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:local_flora_app/services/permission_service.dart';
import 'package:local_flora_app/services/flora_service.dart';
import 'package:local_flora_app/utils/url_validator.dart';

/// QR Scanner Screen
/// 
/// Implements:
/// - MobileScanner widget for QR code scanning
/// - Camera permission handling
/// - QR code validation
/// - Navigation to AR WebView on successful scan
class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  final PermissionService _permissionService = PermissionService();
  final FloraService _floraService = FloraService();
  bool _isProcessing = false;
  bool _permissionGranted = false;
  bool _hasCheckedPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final granted = await _permissionService.isCameraPermissionGranted();
    if (mounted) {
      setState(() {
        _permissionGranted = granted;
        _hasCheckedPermission = true;
      });

      if (!granted) {
        _requestPermission();
      }
    }
  }

  Future<void> _requestPermission() async {
    final granted = await _permissionService.requestCameraPermission();
    if (mounted) {
      setState(() {
        _permissionGranted = granted;
      });

      if (!granted) {
        _showPermissionDeniedDialog();
      }
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Required'),
        content: const Text(
          'This app needs camera access to scan QR codes. Please enable it in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _permissionService.openAppSettingsIfNeeded();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    if (barcode.rawValue == null) return;

    setState(() {
      _isProcessing = true;
    });

    // Validate URL
    final url = UrlValidator.extractUrl(barcode.rawValue!);
    if (url == null) {
      _showError('Invalid QR Code', 'The QR code does not contain a valid URL.');
      setState(() {
        _isProcessing = false;
      });
      return;
    }

    // Stop scanning
    _controller.stop();

    // Try to get flora data by URL
    _floraService.getFloraByUrl(url).then((flora) {
      if (mounted) {
        if (flora != null) {
          // Navigate to FloraContentScreen with flora data
          Navigator.pushReplacementNamed(
            context,
            Routes.quiz, // Routes.quiz uses FloraContentScreen
            arguments: flora,
          );
        } else {
          // If no flora found, navigate to AR view directly
          Navigator.pushReplacementNamed(
            context,
            Routes.arView,
            arguments: url,
          );
        }
      }
    }).catchError((error) {
      if (mounted) {
        _showError('Error', 'Failed to load flora data: $error');
        setState(() {
          _isProcessing = false;
        });
      }
    });
  }

  void _showError(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isProcessing = false;
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasCheckedPermission) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_permissionGranted) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Scan QR Code'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 80,
                color: Colors.grey,
              ),
              const SizedBox(height: 24),
              const Text(
                'Camera Permission Required',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Please grant camera permission to scan QR codes.',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _requestPermission,
                child: const Text('Grant Permission'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () {
              // Toggle torch if available
              try {
                _controller.toggleTorch();
              } catch (e) {
                // Torch not available on this device
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleBarcode,
          ),
          // Scanning overlay
          CustomPaint(
            painter: _ScannerOverlay(),
          ),
          // Instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Position QR code within the frame',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          // Loading indicator
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom painter for scanner overlay
class _ScannerOverlay extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Calculate overlay dimensions (square, 70% of screen width)
    final overlaySize = size.width * 0.7;
    final left = (size.width - overlaySize) / 2;
    final top = (size.height - overlaySize) / 2;
    final right = left + overlaySize;
    final bottom = top + overlaySize;

    // Draw darkened overlay
    final overlayPaint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Top
    canvas.drawRect(Rect.fromLTRB(0, 0, size.width, top), overlayPaint);
    // Bottom
    canvas.drawRect(
      Rect.fromLTRB(0, bottom, size.width, size.height),
      overlayPaint,
    );
    // Left
    canvas.drawRect(Rect.fromLTRB(0, top, left, bottom), overlayPaint);
    // Right
    canvas.drawRect(
      Rect.fromLTRB(right, top, size.width, bottom),
      overlayPaint,
    );

    // Draw corner brackets
    final cornerLength = 30.0;
    final cornerWidth = 3.0;
    final cornerPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = cornerWidth;

    // Top-left
    canvas.drawLine(
      Offset(left, top),
      Offset(left + cornerLength, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top),
      Offset(left, top + cornerLength),
      cornerPaint,
    );

    // Top-right
    canvas.drawLine(
      Offset(right, top),
      Offset(right - cornerLength, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(right, top),
      Offset(right, top + cornerLength),
      cornerPaint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(left, bottom),
      Offset(left + cornerLength, bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, bottom),
      Offset(left, bottom - cornerLength),
      cornerPaint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(right, bottom),
      Offset(right - cornerLength, bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(right, bottom),
      Offset(right, bottom - cornerLength),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

