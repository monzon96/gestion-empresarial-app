class Producto {
  final int id;
  final String codigo;
  final String nombre;
  final String categoriaNombre;
  final double precioVenta;
  final double precioCompra;
  final int cantidadInventario;

  Producto({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.categoriaNombre,
    required this.precioVenta,
    required this.precioCompra,
    required this.cantidadInventario,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      categoriaNombre: json['categoria_nombre'],
      precioVenta: double.parse(json['precio_venta'].toString()),
      precioCompra: double.parse(json['precio_compra'].toString()),
      cantidadInventario: json['cantidad_inventario'],
    );
  }
}