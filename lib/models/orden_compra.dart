class OrdenCompra {
  final int id;
  final String numeroOrden;
  final String proveedorNombre;
  final String fechaCreacion;
  final double total;
  final String estado;
  final String estadoDisplay;

  OrdenCompra({
    required this.id,
    required this.numeroOrden,
    required this.proveedorNombre,
    required this.fechaCreacion,
    required this.total,
    required this.estado,
    required this.estadoDisplay,
  });

  factory OrdenCompra.fromJson(Map<String, dynamic> json) {
    return OrdenCompra(
      id: json['id'],
      numeroOrden: json['numero_orden'],
      proveedorNombre: json['proveedor_nombre'],
      fechaCreacion: json['fecha_creacion'],
      total: double.parse(json['total'].toString()),
      estado: json['estado'],
      estadoDisplay: json['estado_display'],
    );
  }
}