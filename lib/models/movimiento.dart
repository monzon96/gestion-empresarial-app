class MovimientoInventario {
  final int id;
  final String productoNombre;
  final String productoCodigo;
  final String tipoMovimiento;
  final String tipoMovimientoDisplay;
  final int cantidad;
  final String fechaMovimiento;
  final String? pedidoNumero;
  final String? ordenNumero;

  MovimientoInventario({
    required this.id,
    required this.productoNombre,
    required this.productoCodigo,
    required this.tipoMovimiento,
    required this.tipoMovimientoDisplay,
    required this.cantidad,
    required this.fechaMovimiento,
    this.pedidoNumero,
    this.ordenNumero,
  });

  factory MovimientoInventario.fromJson(Map<String, dynamic> json) {
    return MovimientoInventario(
      id: json['id'],
      productoNombre: json['producto_nombre'],
      productoCodigo: json['producto_codigo'],
      tipoMovimiento: json['tipo_movimiento'],
      tipoMovimientoDisplay: json['tipo_movimiento_display'],
      cantidad: json['cantidad'],
      fechaMovimiento: json['fecha_movimiento'],
      pedidoNumero: json['pedido_numero'],
      ordenNumero: json['orden_numero'],
    );
  }
}