import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/orden_compra.dart';
import '../services/api_service.dart';
import '../widgets/loading_widget.dart';

class OrdenesScreen extends StatefulWidget {
  const OrdenesScreen({Key? key}) : super(key: key);

  @override
  State<OrdenesScreen> createState() => _OrdenesScreenState();
}

class _OrdenesScreenState extends State<OrdenesScreen> {
  List<OrdenCompra> _ordenes = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _estadoFiltro = '';

  final List<Map<String, String>> _estadosDisponibles = [
    {'value': '', 'label': 'Todos'},
    {'value': 'PENDIENTE', 'label': 'Pendientes'},
    {'value': 'RECIBIDA', 'label': 'Recibidas'},
    {'value': 'CANCELADA', 'label': 'Canceladas'},
  ];

  @override
  void initState() {
    super.initState();
    _loadOrdenes();
  }

  Future<void> _loadOrdenes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ordenes = await ApiService.getOrdenes(
        estado: _estadoFiltro.isEmpty ? null : _estadoFiltro,
      );
      setState(() {
        _ordenes = ordenes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return Colors.orange;
      case 'RECIBIDA':
        return Colors.green;
      case 'CANCELADA':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'es_GT', symbol: 'Q ', decimalDigits: 2);
    return formatter.format(amount);
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Órdenes de Compra'),
        backgroundColor: Colors.orange.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrdenes,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtro de estado
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Row(
              children: [
                const Icon(Icons.filter_list),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _estadoFiltro,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por estado',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _estadosDisponibles.map((estado) {
                      return DropdownMenuItem<String>(
                        value: estado['value'],
                        child: Text(estado['label']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _estadoFiltro = value ?? '';
                      });
                      _loadOrdenes();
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
      return const LoadingWidget(message: 'Cargando órdenes...');
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Error al cargar órdenes',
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
              onPressed: _loadOrdenes,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_ordenes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No hay órdenes de compra',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrdenes,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _ordenes.length,
        itemBuilder: (context, index) {
          final orden = _ordenes[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getEstadoColor(orden.estado),
                child: const Icon(Icons.receipt_long, color: Colors.white),
              ),
              title: Text(
                orden.numeroOrden,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('Proveedor: ${orden.proveedorNombre}'),
                  Text('Fecha: ${_formatDate(orden.fechaCreacion)}'),
                  Text(
                    'Total: ${_formatCurrency(orden.total)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
              trailing: Chip(
                label: Text(
                  orden.estadoDisplay,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
                backgroundColor: _getEstadoColor(orden.estado),
              ),
            ),
          );
        },
      ),
    );
  }
}