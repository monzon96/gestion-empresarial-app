import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/movimiento.dart';
import '../services/api_service.dart';
import '../widgets/loading_widget.dart';

class MovimientosScreen extends StatefulWidget {
  const MovimientosScreen({Key? key}) : super(key: key);

  @override
  State<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends State<MovimientosScreen> {
  List<MovimientoInventario> _movimientos = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _tipoFiltro = '';

  final List<Map<String, String>> _tiposDisponibles = [
    {'value': '', 'label': 'Todos'},
    {'value': 'ENTRADA', 'label': 'Entradas'},
    {'value': 'SALIDA', 'label': 'Salidas'},
  ];

  @override
  void initState() {
    super.initState();
    _loadMovimientos();
  }

  Future<void> _loadMovimientos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final movimientos = await ApiService.getMovimientos(
        tipoMovimiento: _tipoFiltro.isEmpty ? null : _tipoFiltro,
      );
      setState(() {
        _movimientos = movimientos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _getTipoColor(String tipo) {
    return tipo == 'ENTRADA' ? Colors.green : Colors.red;
  }

  IconData _getTipoIcon(String tipo) {
    return tipo == 'ENTRADA' ? Icons.arrow_downward : Icons.arrow_upward;
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos de Inventario'),
        backgroundColor: Colors.teal.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMovimientos,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtro de tipo
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Row(
              children: [
                const Icon(Icons.filter_list),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _tipoFiltro,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por tipo',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _tiposDisponibles.map((tipo) {
                      return DropdownMenuItem<String>(
                        value: tipo['value'],
                        child: Text(tipo['label']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _tipoFiltro = value ?? '';
                      });
                      _loadMovimientos();
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

Widget _buildBody() {
  if (_isLoading) {
    return const LoadingWidget(message: 'Cargando movimientos...');
  }

  if (_errorMessage != null) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            'Error al cargar movimientos',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadMovimientos,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  if (_movimientos.isEmpty) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sync_alt_outlined, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No hay movimientos registrados',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  return RefreshIndicator(
    onRefresh: _loadMovimientos,
    child: ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _movimientos.length,
      itemBuilder: (context, index) {
        final movimiento = _movimientos[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Icono del tipo de movimiento
                CircleAvatar(
                  backgroundColor: _getTipoColor(movimiento.tipoMovimiento),
                  child: Icon(
                    _getTipoIcon(movimiento.tipoMovimiento),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Información del movimiento
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movimiento.productoNombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Código: ${movimiento.productoCodigo}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        'Fecha: ${_formatDate(movimiento.fechaMovimiento)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      if (movimiento.pedidoNumero != null)
                        Text(
                          'Pedido: ${movimiento.pedidoNumero}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      if (movimiento.ordenNumero != null)
                        Text(
                          'Orden: ${movimiento.ordenNumero}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Badge y cantidad
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getTipoColor(movimiento.tipoMovimiento),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        movimiento.tipoMovimientoDisplay,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${movimiento.cantidad}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: _getTipoColor(movimiento.tipoMovimiento),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
}