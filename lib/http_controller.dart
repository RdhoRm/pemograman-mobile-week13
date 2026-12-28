import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:week13/user_model.dart';

class HttpController {
  static final String _baseUrl =
      'https://6b0e70949c7de9cee406358e.mockapi.io/kuda-api';

  // CRUD create, read, update, delete
  static Future<void> createuser({String? title, String? description}) async {
    final response = await http.post(
      Uri.parse("${_baseUrl}user"),
      headers: {'Content-Type': "application/json"},
      body: jsonEncode({'title': title, 'description': description}),
    );
    if (response.statusCode != 201) {
      throw Exception("Gagal membuat data");
    }
  }

  static Future<List<UserModel>> getUsers() async {
    final response = await http.get(Uri.parse("${_baseUrl}user")
    );
    
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      List<UserModel> ListUser = data.map((user) => UserModel.fromJson(user)
      ).toList();

      return ListUser;
    } else {
      throw Exception("Gagal mengambil data");
    }
  }

  static Future<void> updateUser(UserModel user) async {
    final response = await http.put(
       Uri.parse("${_baseUrl}user/${user.id}"),
      headers: {'Content-Type': "application/json"},
      body: jsonEncode(user.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception("Gagal mengupdate data");
    }
  }

  static Future<void> deleteUser(String id) async {
    final response = await http.delete(
      Uri.parse("${_baseUrl}user/$id"),
    );
    if (response.statusCode != 200) {
      throw Exception("Gagal menghapus data");
    }
  }
}