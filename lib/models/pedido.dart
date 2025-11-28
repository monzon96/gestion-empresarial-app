class Pedido {
  final int id;
  final String numeroPedido;
  final String clienteNombre;
  final String fechaPedido;
  final double total;
  final String estado;
  final String estadoDisplay;

  Pedido({
    required this.id,
    required this.numeroPedido,
    required this.clienteNombre,
    required this.fechaPedido,
    required this.total,
    required this.estado,
    required this.estadoDisplay,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'],
      numeroPedido: json['numero_pedido'],
      clienteNombre: json['cliente_nombre'],
      fechaPedido: json['fecha_pedido'],
      total: double.parse(json['total'].toString()),
      estado: json['estado'],
      estadoDisplay: json['estado_display'],
    );
  }
}