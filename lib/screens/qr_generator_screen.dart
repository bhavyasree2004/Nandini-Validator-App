import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../services/api_service.dart';

class QRGeneratorScreen extends StatefulWidget {
  const QRGeneratorScreen({super.key});

  @override
  State<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends State<QRGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _manufacturerController = TextEditingController();
  DateTime? _manufacturingDate;
  DateTime? _expiryDate;
  final _facilityController = TextEditingController();
  
  String? _generatedQRId;
  bool _isLoading = false;
  String? _selectedFacility;
  
  final List<String> _facilities = [
    'Nandini Milk Products, KMF Complex, Bangalore',
    'Nandini Ice Cream Plant, Bellary',
    'Nandini Milk dairy at Hadinaru, Mysore',
    'Nandini Hi-Tech Product Plant, Bengaluru',
    'Nandini Mega Dairy, Ramanagara',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(12.0, 2.0, 2.0, 2.0),
          child: Image.network(
            'https://cdn.brandfetch.io/idPV_AJ_Ac/w/617/h/400/theme/light/logo.png?c=1dxbfHSJFAPEGdCLU4o5B',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.business),
          ),
        ),
        title: const Text(
          'Nandini Validator',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
              if (_generatedQRId == null) ...[
                TextFormField(
                  controller: _manufacturerController,
                  decoration: const InputDecoration(
                    labelText: 'Manufacturer',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _manufacturingDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) setState(() => _manufacturingDate = date);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Manufacturing Date',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _manufacturingDate != null
                          ? '${_manufacturingDate!.year}-${_manufacturingDate!.month.toString().padLeft(2, '0')}-${_manufacturingDate!.day.toString().padLeft(2, '0')}'
                          : 'Select date',
                      style: TextStyle(
                        color: _manufacturingDate != null ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) setState(() => _expiryDate = date);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Expiry Date',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _expiryDate != null
                          ? '${_expiryDate!.year}-${_expiryDate!.month.toString().padLeft(2, '0')}-${_expiryDate!.day.toString().padLeft(2, '0')}'
                          : 'Select date',
                      style: TextStyle(
                        color: _expiryDate != null ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedFacility,
                  decoration: const InputDecoration(
                    labelText: 'Facility',
                    border: OutlineInputBorder(),
                  ),
                  items: _facilities.map((facility) => DropdownMenuItem(
                    value: facility,
                    child: SizedBox(
                      width: 250,
                      child: Text(
                        facility,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedFacility = value),
                  validator: (value) => value == null ? 'Required' : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _generateQR,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Generate QR Code'),
                ),
              ],
              if (_generatedQRId != null)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('Generated QR Code:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      QrImageView(
                        data: _generatedQRId!,
                        version: QrVersions.auto,
                        size: 200.0,
                      ),
                      const SizedBox(height: 16),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _shareQRCode,
                            icon: const Icon(Icons.share),
                            label: const Text('Share'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => setState(() => _generatedQRId = null),
                            icon: const Icon(Icons.add),
                            label: const Text('Generate New'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _generateQR() async {
    if (_manufacturerController.text.isEmpty || _selectedFacility == null || _manufacturingDate == null || _expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      print('Starting QR generation...');
      print('Manufacturer: ${_manufacturerController.text}');
      print('Manufacturing Date: ${_manufacturingDate.toString()}');
      print('Expiry Date: ${_expiryDate.toString()}');
      print('Facility: ${_facilityController.text}');
      print('About to call API...');
      
      final manufacturingDateStr = '${_manufacturingDate!.year}-${_manufacturingDate!.month.toString().padLeft(2, '0')}-${_manufacturingDate!.day.toString().padLeft(2, '0')}';
      final expiryDateStr = '${_expiryDate!.year}-${_expiryDate!.month.toString().padLeft(2, '0')}-${_expiryDate!.day.toString().padLeft(2, '0')}';
      
      final result = await ApiService.generateQR(
        manufacturer: _manufacturerController.text,
        manufacturingDate: manufacturingDateStr,
        expiryDate: expiryDateStr,
        facility: _selectedFacility ?? '',
      );

      print('API Response: $result');
      
      setState(() {
        _generatedQRId = result['id'];
        _isLoading = false;
      });

      print('Generated QR ID: $_generatedQRId');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR Code generated successfully!')),
        );
      }
    } catch (e) {
      print('QR Generation Error: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _shareQRCode() async {
    if (_generatedQRId != null) {
      try {
        // Create QR code painter with white background
        final qrPainter = QrPainter(
          data: _generatedQRId!,
          version: QrVersions.auto,
          gapless: false,
          color: Colors.black,
          emptyColor: Colors.white,
        );
        
        // Create image from QR code
        final picRecorder = ui.PictureRecorder();
        final canvas = Canvas(picRecorder);
        
        // Paint white background
        final paint = Paint()..color = Colors.white;
        canvas.drawRect(const Rect.fromLTWH(0, 0, 300, 300), paint);
        
        // Paint QR code on top
        qrPainter.paint(canvas, const Size(300, 300));
        final picture = picRecorder.endRecording();
        final img = await picture.toImage(300, 300);
        final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
        final pngBytes = byteData!.buffer.asUint8List();
        
        // Save to temporary file
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/qr_code.png');
        await file.writeAsBytes(pngBytes);
        
        // Share the image file
        await Share.shareXFiles([XFile(file.path)], text: 'QR Code');
      } catch (e) {
        // Fallback to sharing QR ID as text
        Share.share(_generatedQRId!, subject: 'QR Code');
      }
    }
  }

  @override
  void dispose() {
    _manufacturerController.dispose();
    _facilityController.dispose();
    super.dispose();
  }
}