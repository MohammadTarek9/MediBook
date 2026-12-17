import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';

class HttpDoctorApi implements DoctorApi {
  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );

    if (response.statusCode != 200) {
      throw Exception('Could not load doctors (${response.statusCode})');
    }

    final rows = jsonDecode(response.body) as List<dynamic>;

    return rows
        .map((row) => Doctor.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}