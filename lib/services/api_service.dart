import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/cliente.dart';
import '../models/pedido.dart';
import '../models/orden_compra.dart';
import '../models/producto.dart';
import '../models/movimiento.dart';

class ApiService {
  static String? _token;

  // Guardar token
  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Obtener token guardado
  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  // Eliminar token
  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Headers con autenticación
  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  // ==================== AUTENTICACIÓN ====================

  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await saveToken(data['token']);
        return data;
      } else {
        throw Exception('Credenciales inválidas');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: $e');
    }
  }

  static Future<void> logout() async {
    await clearToken();
  }

  // ==================== CLIENTES ====================

  static Future<List<Cliente>> getClientes() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.clientes}'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? data;
        return results.map((json) => Cliente.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar clientes');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==================== PEDIDOS ====================

  static Future<List<Pedido>> getPedidos({String? estado}) async {
    try {
      String url = '${ApiConfig.baseUrl}${ApiConfig.pedidos}';
      if (estado != null && estado.isNotEmpty) {
        url += '?estado=$estado';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? data;
        return results.map((json) => Pedido.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar pedidos');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==================== ÓRDENES DE COMPRA ====================

  static Future<List<OrdenCompra>> getOrdenes({String? estado}) async {
    try {
      String url = '${ApiConfig.baseUrl}${ApiConfig.ordenes}';
      if (estado != null && estado.isNotEmpty) {
        url += '?estado=$estado';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? data;
        return results.map((json) => OrdenCompra.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar órdenes');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==================== PRODUCTOS ====================

  static Future<List<Producto>> getProductos() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productos}'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? data;
        return results.map((json) => Producto.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar productos');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==================== MOVIMIENTOS ====================

  static Future<List<MovimientoInventario>> getMovimientos({String? tipoMovimiento}) async {
    try {
      String url = '${ApiConfig.baseUrl}${ApiConfig.movimientos}';
      if (tipoMovimiento != null && tipoMovimiento.isNotEmpty) {
        url += '?tipo_movimiento=$tipoMovimiento';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? data;
        return results.map((json) => MovimientoInventario.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar movimientos');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}