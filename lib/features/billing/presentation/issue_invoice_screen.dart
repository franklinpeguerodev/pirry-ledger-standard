import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/features/media/product_image_sync.dart';
import 'package:pirry_ledger_core/features/media/product_image_thumbnail.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class IssueInvoiceScreen extends ConsumerStatefulWidget {
  const IssueInvoiceScreen({super.key});

  @override
  ConsumerState<IssueInvoiceScreen> createState() => _IssueInvoiceScreenState();
}

class _IssueInvoiceScreenState extends ConsumerState<IssueInvoiceScreen> {
  List<Product> _products = const [];
  final Map<String, int> _quantities = {};
  bool _isDelivery = false;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _syncImages();
  }

  /// Trae las fotos del catalogo para mostrarlas junto al producto. No
  /// bloquea la pantalla: si falla, la factura se emite igual.
  Future<void> _syncImages() async {
    final ok = await syncProductImages(ref);
    if (!mounted || !ok) return;
    setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref.read(billingRepositoryProvider).listProducts();
      if (!mounted) return;
      setState(() {
        _products = list.where((p) => p.isActive).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'No se pudo cargar.';
        _loading = false;
      });
    }
  }

  Future<void> _issue() async {
    final items = _quantities.entries
        .where((e) => e.value > 0)
        .map((e) => {'productId': e.key, 'quantity': e.value})
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref
          .read(billingRepositoryProvider)
          .issueInvoice(isDelivery: _isDelivery, items: items);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Factura emitida.')));
      setState(() {
        _quantities.clear();
        _isDelivery = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e is ApiException ? e.message : 'Error.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _change(Product product, int delta) {
    if (_submitting) return;
    setState(() {
      final quantity = (_quantities[product.id] ?? 0) + delta;
      if (quantity <= 0) {
        _quantities.remove(product.id);
      } else {
        _quantities[product.id] = quantity;
      }
    });
  }

  int get _totalCents => _products.fold(
    0,
    (total, product) =>
        total + (product.price * 100).round() * (_quantities[product.id] ?? 0),
  );

  String _money(int cents) => 'RD\$ ${(cents / 100).toStringAsFixed(2)}';

  Future<void> _review() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, redraw) => FractionallySizedBox(
          heightFactor: .8,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Borrador de factura',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final product in _products)
                        if (_quantities.containsKey(product.id))
                          ListTile(
                            title: Text(product.name),
                            subtitle: Text(
                              _money((product.price * 100).round()),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Quitar una unidad',
                                  onPressed: () =>
                                      redraw(() => _change(product, -1)),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('${_quantities[product.id]}'),
                                IconButton(
                                  tooltip: 'Agregar una unidad',
                                  onPressed: () =>
                                      redraw(() => _change(product, 1)),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          ),
                      if (_quantities.isEmpty)
                        const ListTile(title: Text('El borrador está vacío.')),
                    ],
                  ),
                ),
                SwitchListTile(
                  title: const Text('Delivery'),
                  value: _isDelivery,
                  onChanged: (value) =>
                      redraw(() => setState(() => _isDelivery = value)),
                ),
                FilledButton.icon(
                  onPressed: _quantities.isEmpty
                      ? null
                      : () => Navigator.pop(sheetContext, true),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: Text('Emitir factura · ${_money(_totalCents)}'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted && confirmed == true) await _issue();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            tooltip: 'Facturas',
            onPressed: _submitting ? null : () => context.push('/invoices'),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'Más opciones',
            enabled: !_submitting,
            onSelected: (route) => context.push(route),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: '/permissions',
                child: Text('Mis solicitudes'),
              ),
              PopupMenuItem(
                value: '/change-password',
                child: Text('Cambiar contraseña'),
              ),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: TextButton(
                onPressed: _load,
                child: Text('$_error · Reintentar'),
              ),
            )
          : _products.isEmpty
          ? const Center(child: Text('No hay productos disponibles.'))
          : LayoutBuilder(
              builder: (context, constraints) => GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth < 340
                      ? 1
                      : (constraints.maxWidth / 190).floor().clamp(2, 5),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent:
                      255 +
                      (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(
                            0,
                            50,
                          ) *
                          6,
                ),
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  final quantity = _quantities[product.id] ?? 0;
                  final description = product.description?.trim() ?? '';
                  final colors = Theme.of(context).colorScheme;
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    margin: EdgeInsets.zero,
                    child: InkWell(
                      onTap: _submitting ? null : () => _change(product, 1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 112,
                            child: ColoredBox(
                              color: colors.surfaceContainerHighest,
                              child: product.imageKey?.isNotEmpty == true
                                  ? SizedBox.expand(
                                      child: ProductImageThumbnail(
                                        imageKey: product.imageKey,
                                        size: 90,
                                      ),
                                    )
                                  : Icon(
                                      Icons.lunch_dining_outlined,
                                      color: colors.primary,
                                      size: 40,
                                    ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  if (description.isNotEmpty)
                                    Expanded(
                                      child: SingleChildScrollView(
                                        child: Text(
                                          description,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                  Text(
                                    _money((product.price * 100).round()),
                                    style: TextStyle(
                                      color: colors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                tooltip: 'Quitar ${product.name}',
                                onPressed: quantity == 0 || _submitting
                                    ? null
                                    : () => _change(product, -1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$quantity'),
                              IconButton(
                                tooltip: 'Agregar ${product.name}',
                                onPressed: _submitting
                                    ? null
                                    : () => _change(product, 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: FilledButton.icon(
          onPressed: _quantities.isEmpty || _submitting ? null : _review,
          icon: const Icon(Icons.shopping_basket_outlined),
          label: Text(
            _submitting
                ? 'Emitiendo…'
                : 'Ver borrador · ${_money(_totalCents)}',
          ),
        ),
      ),
    );
  }
}
