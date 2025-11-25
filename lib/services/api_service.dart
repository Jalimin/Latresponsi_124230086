// File: lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo_model.dart'; // Import model dari folder sebelah

class ApiService {
  static const String baseUrl = 'https://www.amiiboapi.com/api/amiibo';

  Future<List<Amiibo>> getAmiibo() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      final List<dynamic> amiiboList = jsonResponse['amiibo'];
      return amiiboList.map((data) => Amiibo.fromJson(data)).toList();
    } else {
      throw Exception('Gagal mengambil data amiibo');
    }
  }
}