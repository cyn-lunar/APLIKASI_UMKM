import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Untuk Android Emulator
  static const String baseUrl = 'https://atk-store.onrender.com';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // REGISTER
  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (result is Map) {
      return {
        ...Map<String, dynamic>.from(result),
        'success': response.statusCode >= 200 &&
            response.statusCode < 300 &&
            result['success'] != false,
      };
    }

    return {
      'success': false,
      'message': 'Respons server tidak sesuai.',
    };
  }

  // LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['token'] != null) {
      final user = result['user'];

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', result['token']);
      await prefs.setString('role', user['role']);
      await prefs.setString('username', user['username']);

      print('ROLE LOGIN: ${user['role']}');

      return {
        'success': true,
        'message': result['message'],
        'token': result['token'],
        'user': user,
      };
    }

    return {
      'success': false,
      'message': result['message'] ?? 'Login gagal',
    };
  }


  // LOGOUT
  static Future<void> logout() async {
    final headers = await getHeaders();

    try {
      await http.post(
        Uri.parse('$baseUrl/api/logout'),
        headers: headers,
      );
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('role');
      await prefs.remove('username');
    }
  }

  // MEMBACA DATA LIST DARI BACKEND
  static List<dynamic> ambilDataList(
    http.Response response,
    String pesanError,
  ) {
    if (response.statusCode != 200) {
      throw Exception(pesanError);
    }

    final result = jsonDecode(response.body);

    // Jika backend langsung mengirim List
    if (result is List) {
      return result;
    }

    // Jika backend mengirim data di dalam object
    if (result is Map) {
      if (result['data'] is List) {
        return result['data'];
      }

      if (result['produk'] is List) {
        return result['produk'];
      }

      if (result['pesanan'] is List) {
        return result['pesanan'];
      }
    }

    throw Exception('Format data dari server tidak sesuai.');
  }

  // GET PRODUCTS
  static Future<List<dynamic>> getProduk() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/produk'),
    );

    return ambilDataList(
      response,
      'Gagal mengambil data produk',
    );
  }

  // GET PRODUCT DETAIL
  static Future<Map<String, dynamic>> getProdukDetail(
    int id,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/produk/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Produk tidak ditemukan');
    }

    return jsonDecode(response.body);
  }

  // ADD PRODUCT
  static Future<Map<String, dynamic>> tambahProduk({
    required String nama,
    required String harga,
    required String stok,
    required String deskripsi,
    Uint8List? gambar,
    String? namaFileGambar,
  }) async {
    final token = await getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/produk'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['nama_produk'] = nama;
    request.fields['harga'] = harga;
    request.fields['stok'] = stok;
    request.fields['deskripsi'] = deskripsi;

    if (gambar != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambar,
          filename: namaFileGambar ?? 'produk.jpg',
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    return jsonDecode(response.body);
  }

  // UPDATE PRODUCT
  static Future<Map<String, dynamic>> updateProduk({
    required int id,
    required String nama,
    required String harga,
    required String stok,
    required String deskripsi,
    Uint8List? gambar,
    String? namaFileGambar,
  }) async {
    final token = await getToken();

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl/api/produk/$id'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['nama_produk'] = nama;
    request.fields['harga'] = harga;
    request.fields['stok'] = stok;
    request.fields['deskripsi'] = deskripsi;

    if (gambar != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambar,
          filename: namaFileGambar ?? 'produk.jpg',
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    return jsonDecode(response.body);
  }

  // DELETE PRODUCT
  static Future<Map<String, dynamic>> hapusProduk(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/produk/$id'),
      headers: await getHeaders(),
    );

    return jsonDecode(response.body);
  }

  // CREATE ORDER
  static Future<Map<String, dynamic>> tambahPesanan(
    int idProduk,
    int jumlah,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/pesanan'),
      headers: await getHeaders(),
      body: jsonEncode({
        'id_produk': idProduk,
        'jumlah': jumlah,
      }),
    );

    return jsonDecode(response.body);
  }

  // GET ORDERS
  static Future<List<dynamic>> getPesanan() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/pesanan'),
      headers: await getHeaders(),
    );

    return ambilDataList(
      response,
      'Gagal mengambil data pesanan',
    );
  }

  // UPDATE ORDER STATUS
  static Future<Map<String, dynamic>> updateStatus(
    int id,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/pesanan/$id/status'),
      headers: await getHeaders(),
      body: jsonEncode({'status': status}),
    );

    return jsonDecode(response.body);
  }

  // DELETE ORDER
  static Future<Map<String, dynamic>> hapusPesanan(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/pesanan/$id'),
      headers: await getHeaders(),
    );

    return jsonDecode(response.body);
  }
}
