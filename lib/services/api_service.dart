import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://e1yu941wne.execute-api.us-east-1.amazonaws.com/prod';
  
  static Future<Map<String, dynamic>> generateQR({
    required String manufacturer,
    required String manufacturingDate,
    required String expiryDate,
    required String facility,
  }) async {
    try {
      print('API URL: $baseUrl/generate-qr');
      final requestBody = {
        'manufacturer': manufacturer,
        'manufacturingDate': manufacturingDate,
        'expiryDate': expiryDate,
        'facility': facility,
      };
      print('Request Body: $requestBody');
      
      final response = await http.post(
        Uri.parse('$baseUrl/generate-qr'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      
      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to generate QR code. Status: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      print('API Service Error: $e');
      throw Exception('Error generating QR code: $e');
    }
  }
  
  static Future<Map<String, dynamic>> validateQR(String qrId) async {
    try {
      print('Validating QR ID: $qrId');
      // URL encode the QR ID to handle special characters
      final encodedQrId = Uri.encodeComponent(qrId);
      print('Encoded QR ID: $encodedQrId');
      
      final url = '$baseUrl/validate-qr/$encodedQrId';
      print('Validation URL: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );
      
      print('Validation Response Status: ${response.statusCode}');
      print('Validation Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        return {'valid': false, 'message': 'QR code not found'};
      } else {
        throw Exception('Failed to validate QR code. Status: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      print('Validation Error: $e');
      throw Exception('Error validating QR code: $e');
    }
  }
}