class ApiConfig {

  
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  
  // Endpoints
  static const String login = '/auth/login/';
  static const String clientes = '/ventas/clientes/';
  static const String pedidos = '/ventas/pedidos/';
  static const String proveedores = '/compras/proveedores/';
  static const String ordenes = '/compras/ordenes/';
  static const String categorias = '/inventario/categorias/';
  static const String productos = '/inventario/productos/';
  static const String movimientos = '/inventario/movimientos/';
}