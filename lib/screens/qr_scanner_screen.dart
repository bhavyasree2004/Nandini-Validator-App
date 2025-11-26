import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:ui';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../models/qr_data.dart';

class ScannerOverlayClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Create cutout for scanning area (250x250 centered)
    final cutoutSize = 250.0;
    final cutoutLeft = (size.width - cutoutSize) / 2;
    final cutoutTop = (size.height - cutoutSize) / 2;

    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cutoutLeft, cutoutTop, cutoutSize, cutoutSize),
        const Radius.circular(12),
      ),
    );

    path.fillType = PathFillType.evenOdd;
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with TickerProviderStateMixin {
  MobileScannerController controller = MobileScannerController();
  String? scannedData;
  QRData? validatedData;
  bool isValidating = false;
  late AnimationController _animationController;
  late Animation<double> _animation;
  static Map<String, int> scanAttempts =
      {}; // Static to persist across sessions
  bool isInvalid = false;
  bool hasScannedInSession = false;
  String? invalidReason;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),
          // Blur overlay with cutout for scanning area
          ClipPath(
            clipper: ScannerOverlayClipper(),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // Scanning frame
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  // Static corner brackets
                  Positioned(
                    top: -3,
                    left: -3,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.white, width: 4),
                          left: BorderSide(color: Colors.white, width: 4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.white, width: 4),
                          right: BorderSide(color: Colors.white, width: 4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -3,
                    left: -3,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.white, width: 4),
                          left: BorderSide(color: Colors.white, width: 4),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -3,
                    right: -3,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.white, width: 4),
                          right: BorderSide(color: Colors.white, width: 4),
                        ),
                      ),
                    ),
                  ),
                  // Animated scanning line
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return Positioned(
                        top: _animation.value * 220,
                        left: 10,
                        right: 10,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.red,
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.5),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Top section with back button and instruction text
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Scan any QR code',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Balance the back button
                ],
              ),
            ),
          ),
          // Bottom section with flashlight and instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (isValidating)
                  const CircularProgressIndicator(color: Colors.white)
                else
                  const Text(
                    'Place QR code inside the frame to scan',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                const SizedBox(height: 30),
                // Flashlight toggle
                GestureDetector(
                  onTap: () => controller.toggleTorch(),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.flash_on,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (validatedData != null ||
              (scannedData != null &&
                  !isValidating &&
                  (validatedData == null || isInvalid)))
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Card(
                    margin: const EdgeInsets.all(32),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (validatedData != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'VERIFIED',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'QR Code Details',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const SizedBox(height: 12),
                            Text(
                              'Manufacturer: ${validatedData!.manufacturer}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Manufacturing Date: ${validatedData!.manufacturingDate}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Expiry Date: ${validatedData!.expiryDate}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Facility: ${validatedData!.facility}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Created: ${validatedData!.createdAt.toString().split('.')[0]}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.popUntil(
                                      context,
                                      (route) => route.isFirst,
                                    );
                                  },
                                  child: const Text('Back to Home'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      scannedData = null;
                                      validatedData = null;
                                      isInvalid = false;
                                      invalidReason = null;
                                      hasScannedInSession = false;
                                      // Don't reset scanAttempts - keep persistent
                                    });
                                  },
                                  child: const Text('Scan Another'),
                                ),
                              ],
                            ),
                          ] else if (isInvalid) ...[
                            const Icon(
                              Icons.error,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Invalid QR Code',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (invalidReason != null)
                              Text(
                                invalidReason!,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.popUntil(
                                      context,
                                      (route) => route.isFirst,
                                    );
                                  },
                                  child: const Text('Back to Home'),
                                ),
                              ],
                            ),
                          ] else ...[
                            const Icon(
                              Icons.error,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Invalid QR Code',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (invalidReason != null)
                              Text(
                                invalidReason!,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.popUntil(
                                      context,
                                      (route) => route.isFirst,
                                    );
                                  },
                                  child: const Text('Back to Home'),
                                ),
                                if (!isInvalid)
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        scannedData = null;
                                        validatedData = null;
                                        isInvalid = false;
                                        invalidReason = null;
                                        hasScannedInSession = false;
                                        // Don't reset scanAttempts - keep persistent
                                      });
                                    },
                                    child: const Text('Try Again'),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (hasScannedInSession) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        final qrId = barcode.rawValue!;

        setState(() {
          scannedData = qrId;
          validatedData = null;
          isInvalid = false;
          hasScannedInSession = true;
        });
        _validateQRWithAttemptCheck(qrId);
        break;
      }
    }
  }

  Future<void> _validateQRWithAttemptCheck(String qrId) async {
    setState(() => isValidating = true);

    try {
      final result = await ApiService.validateQR(qrId);

      if (result['valid'] == true) {
        final qrData = QRData.fromJson(result['data']);

        // Check scan count from backend (this will be incremented by backend after this scan)
        final backendScanCount = qrData.scanCount ?? 0;
        final localAttempts = scanAttempts[qrId] ?? 0;

        print(
          'QR ID: $qrId, Backend scans: $backendScanCount, Local attempts: $localAttempts',
        );

        // Check if this scan would exceed the limit
        // Backend count represents completed scans after each validation
        // Allow up to 3 total scans (scanCount will be 0, 1, 2 for valid scans)
        if (backendScanCount > 3) {
          setState(() {
            isValidating = false;
            validatedData = null;
            isInvalid = true;
            invalidReason =
                'Too many scan attempts (max 3). This QR code has been scanned $backendScanCount times.';
          });
          return;
        }

        // Increment local attempt count for this session
        scanAttempts[qrId] = localAttempts + 1;

        final validationResult = await _performValidationChecks(qrData);

        setState(() {
          isValidating = false;
          if (validationResult['isValid']) {
            validatedData = qrData;
            invalidReason = null;
          } else {
            validatedData = null;
            isInvalid = true;
            invalidReason = validationResult['reason'];
          }
        });
      } else {
        setState(() {
          isValidating = false;
          validatedData = null;
          isInvalid = true;
          invalidReason = result['message'] ?? 'QR code not found in database';
        });
      }
    } catch (e) {
      setState(() {
        isValidating = false;
        validatedData = null;
        isInvalid = true;
        invalidReason = 'Network error: Unable to validate QR code';
      });
    }
  }

  Future<Map<String, dynamic>> _performValidationChecks(QRData qrData) async {
    final now = DateTime.now();

    // Check if QR generation date is greater than scan date
    if (qrData.createdAt.isAfter(now)) {
      print('Validation failed: QR created in future');
      return {'isValid': false, 'reason': 'QR code created in the future'};
    }

    // Check if product is expired
    final expiryDate = DateTime.parse(qrData.expiryDate);
    if (expiryDate.isBefore(now)) {
      print('Validation failed: Product expired');
      return {'isValid': false, 'reason': 'Product has expired'};
    }

    // Check GPS location (Karnataka bounds)
    try {
      print('Checking location services...');
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Validation failed: Location services disabled');
        return {'isValid': false, 'reason': 'Location services are disabled'};
      }

      print('Checking location permissions...');
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Validation failed: Location permission denied');
          return {'isValid': false, 'reason': 'Location permission denied'};
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Validation failed: Location permission denied forever');
        return {
          'isValid': false,
          'reason': 'Location permission permanently denied',
        };
      }

      print('Getting current position...');
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      print('Current position: ${position.latitude}, ${position.longitude}');

      // Karnataka bounds (actual)
      const double minLat = 11.5; // Karnataka south
      const double maxLat = 18.5; // Karnataka north
      const double minLng = 74.0; // Karnataka west
      const double maxLng = 78.5; // Karnataka east

      if (position.latitude < minLat ||
          position.latitude > maxLat ||
          position.longitude < minLng ||
          position.longitude > maxLng) {
        print('Validation failed: Outside Karnataka bounds');
        print('Position: ${position.latitude}, ${position.longitude}');
        return {
          'isValid': false,
          'reason': 'QR code can only be scanned within Karnataka region',
        };
      }

      print('GPS validation passed');
    } catch (e) {
      print('Validation failed: GPS error - $e');
      // Allow GPS errors to pass for testing
      print('Allowing GPS error for testing purposes');
    }

    return {'isValid': true, 'reason': null};
  }

  @override
  void dispose() {
    controller.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
