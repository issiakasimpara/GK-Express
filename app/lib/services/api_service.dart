import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/parcel.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  // Fetch all parcels
  static Future<List<Parcel>> fetchParcels() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/parcels'));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Parcel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load parcels');
      }
    } catch (e) {
      print('Error fetching parcels: $e');
      return [];
    }
  }

  // Create a new parcel
  static Future<Parcel?> createParcel({
    required String senderName,
    required String senderPhone,
    required String receiverName,
    required String receiverPhone,
    required String destination,
    required double price,
    required bool isPaid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/parcels'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'senderName': senderName,
          'senderPhone': senderPhone,
          'receiverName': receiverName,
          'receiverPhone': receiverPhone,
          'destination': destination,
          'price': price,
          'isPaid': isPaid,
        }),
      );

      if (response.statusCode == 201) {
        return Parcel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create parcel');
      }
    } catch (e) {
      print('Error creating parcel: $e');
      return null;
    }
  }

  // Update parcel status
  static Future<bool> updateParcelStatus(String id, String status) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/parcels/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': status}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating parcel status: $e');
      return false;
    }
  }
}
