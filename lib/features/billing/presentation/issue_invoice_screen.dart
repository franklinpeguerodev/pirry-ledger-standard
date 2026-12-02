import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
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
  List<ProductCategory> _categories = const [];
  Map<String, String> _categoryByProduct = const {};
  Map<String, String> _subcategoryByProduct = const {};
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
      final repository = ref.read(billingRepositoryProvider);
      final categories = await repository.listProductCategories();
      final list = await repository.listProducts();
      final products = list.where((product) => product.isActive).toList();
      final categoryBySubcategory = {
        for (final category in categories)
          for (final subcategory in category.subcategories)
            subcategory.id.toLowerCase(): category.id,
      };
      final categoryByProduct = <String, String>{
        for (final product in products)
          if (categoryBySubcategory[product.subcategoryId?.toLowerCase()]
              case final categoryId?)
            product.id: categoryId,
      };
      final subcategoryByProduct = <String, String>{
        for (final product in products)
          if (categoryByProduct.containsKey(product.id))
            product.id: product.subcategoryId!.toLowerCase(),
      };
      if (categoryByProduct.length < products.length) {
        final matches = await Future.wait([
          for (final category in categories)
            repository.listProducts(categoryId: category.id),
        ]);
        final subcategories = [
          for (final category in categories)
            for (final subcategory in category.subcategories)
              (category.id, subcategory.id),
        ];
        final subcategoryMatches = await Future.wait([
          for (final (categoryId, subcategoryId) in subcategories)
            repository.listProducts(
              categoryId: categoryId,
              subcategoryId: subcategoryId,
            ),
        ]);
        for (var index = 0; index < subcategories.length; index++) {
          final (categoryId, subcategoryId) = subcategories[index];
          for (final product in subcategoryMatches[index]) {
            if (subcategoryByProduct.containsKey(product.id)) continue;
            categoryByProduct[product.id] = categoryId;
            subcategoryByProduct[product.id] = subcategoryId.toLowerCase();
          }
        }
        for (var index = 0; index < categories.length; index++) {
          final category = categories[index];
          for (final product in matches[index]) {
            final categoryId = categoryByProduct.putIfAbsent(
              product.id,
              () => category.id,
            );
            if (categoryId != category.id) continue;
            final subcategoryId = product.subcategoryId?.toLowerCase();
            if (subcategoryId != null &&
                categoryBySubcategory[subcategoryId] == categoryId) {
              subcategoryByProduct.putIfAbsent(product.id, () => subcategoryId);
            } else if (category.subcategories.length == 1) {
              // El filtro de categoría solo devuelve productos de sus subcategorías.
              subcategoryByProduct.putIfAbsent(
                product.id,
                () => category.subcategories.single.id.toLowerCase(),
              );
            }
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _products = products;
        _categories = categories;
        _categoryByProduct = categoryByProduct;
        _subcategoryByProduct = subcategoryByProduct;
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
    if (_submitting) return;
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
      final invoice = await ref
          .read(billingRepositoryProvider)
          .issueInvoice(isDelivery: _isDelivery, items: items);
      if (mounted) {
        ref.read(invoiceHistoryRevisionProvider.notifier).state++;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Factura emitida.')));
      setState(() {
        _quantities.clear();
        _isDelivery = false;
      });
      await context.push('/collect-payment/${invoice.id}');
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException &&
          (e.code == 'ClosingRequired' || e.code == 'ReopenRequired')) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Revisar jornada'),
            content: Text('${e.message}\nEl pedido se conserva en caja.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Volver al pedido'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  context.push('/business-day');
                },
                child: const Text('Ver jornada'),
              ),
            ],
          ),
        );
        return;
      }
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
      showDragHandle: true,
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
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      for (final product in _products)
                        if (_quantities.containsKey(product.id))
                          Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(
                                    '${_money((product.price * 100).round())} por unidad',
                                  ),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 12,
                                    children: [
                                      Text(
                                        _money(
                                          (product.price * 100).round() *
                                              _quantities[product.id]!,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'Quitar una unidad',
                                            onPressed: () => redraw(
                                              () => _change(product, -1),
                                            ),
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                          ),
                                          Text('${_quantities[product.id]}'),
                                          IconButton(
                                            tooltip: 'Agregar una unidad',
                                            onPressed: () => redraw(
                                              () => _change(product, 1),
                                            ),
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      if (_quantities.isEmpty)
                        const ListTile(title: Text('El borrador está vacío.')),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(sheetContext, false),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar más productos'),
                ),
                SwitchListTile(
                  title: const Text('Delivery'),
                  value: _isDelivery,
                  onChanged: (value) =>
                      redraw(() => setState(() => _isDelivery = value)),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total'),
                        Text(
                          _money(_totalCents),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    FilledButton(
                      onPressed: _quantities.isEmpty
                          ? null
                          : () => Navigator.pop(sheetContext, true),
                      child: const Text('Emitir factura'),
                    ),
                  ],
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
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final showOrder = constraints.maxWidth >= 960;
        return Scaffold(
          body: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const StandardHeading(
                      'Catálogo de caja',
                      subtitle: 'Selecciona los productos del pedido',
                    ),
                    Expanded(
                      child: RefreshableContent(
                        onRefresh: () async {
                          if (!_submitting) {
                            await _load();
                            await _syncImages();
                          }
                        },
                        child: _loading
                            ? const Center(child: CircularProgressIndicator())
                            : _error != null
                            ? StandardFeedback(
                                Icons.cloud_off_outlined,
                                '$_error · Desliza hacia abajo para consultar de nuevo.',
                              )
                            : _products.isEmpty
                            ? const StandardFeedback(
                                Icons.restaurant_menu_outlined,
                                'No hay productos disponibles.',
                              )
                            : _buildCatalog(),
                      ),
                    ),
                  ],
                ),
              ),
              if (showOrder) ...[
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 308,
                  child: ColoredBox(
                    color: colors.surfaceContainerLow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const StandardHeading('Pedido actual'),
                        Expanded(
                          child: _quantities.isEmpty
                              ? const StandardFeedback(
                                  Icons.shopping_basket_outlined,
                                  'Agrega productos desde el catálogo.',
                                )
                              : ListView(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  children: [
                                    for (final product in _products)
                                      if (_quantities[product.id]
                                          case final quantity?)
                                        ListTile(
                                          title: Text(product.name),
                                          subtitle: Text(
                                            '$quantity × ${_money((product.price * 100).round())}',
                                          ),
                                          trailing: Text(
                                            _money(
                                              (product.price * 100).round() *
                                                  quantity,
                                            ),
                                          ),
                                        ),
                                  ],
                                ),
                        ),
                        _buildOrderAction(context),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          bottomNavigationBar: showOrder ? null : _buildOrderAction(context),
        );
      },
    );
  }

  Widget _buildOrderAction(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: FilledButton.icon(
        onPressed: _quantities.isEmpty || _submitting ? null : _review,
        icon: const Icon(Icons.shopping_basket_outlined),
        label: Text(
          _submitting
              ? 'Emitiendo…'
              : 'Emitir factura · ${_money(_totalCents)}',
        ),
      ),
    ),
  );

  Widget _buildCatalog() {
    final productsByCategory = <String?, List<Product>>{};
    for (final product in _products) {
      final categoryId = _categoryByProduct[product.id];
      (productsByCategory[categoryId] ??= []).add(product);
    }
    final sections = <(String, List<Product>?)>[];
    for (final category in _categories) {
      final products = productsByCategory[category.id];
      if (products == null) continue;
      sections.add((category.name, null));
      final productsBySubcategory = <String?, List<Product>>{};
      for (final product in products) {
        final subcategoryId = _subcategoryByProduct[product.id];
        (productsBySubcategory[subcategoryId] ??= []).add(product);
      }
      for (final subcategory in category.subcategories) {
        final matches = productsBySubcategory.remove(
          subcategory.id.toLowerCase(),
        );
        if (matches != null) {
          sections.add((subcategory.name, matches));
        }
      }
      if (productsBySubcategory.isNotEmpty) {
        sections.add((
          'Sin subcategoría',
          productsBySubcategory.values.expand((products) => products).toList(),
        ));
      }
    }
    if (productsByCategory[null] case final products?) {
      sections.add(('Sin categoría', null));
      sections.add(('', products));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: constraints.maxWidth < 340
              ? 1
              : (constraints.maxWidth / 190).floor().clamp(2, 5),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent:
              300 +
              (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(0, 50) *
                  6,
        );
        return CustomScrollView(
          slivers: [
            for (final (name, products) in sections) ...[
              if (name.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            name,
                            style: products == null
                                ? Theme.of(context).textTheme.titleLarge
                                : Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (products != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverGrid.builder(
                    gridDelegate: gridDelegate,
                    itemCount: products.length,
                    itemBuilder: (context, index) =>
                        _buildProductCard(context, products[index]),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final quantity = _quantities[product.id] ?? 0;
    final description = product.description?.trim() ?? '';
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: quantity > 0 ? 3 : 1,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: quantity > 0 ? colors.primary : colors.outlineVariant,
          width: quantity > 0 ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: _submitting ? null : () => _change(product, 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 128,
              child: ColoredBox(
                color: colors.surfaceContainerHigh,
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
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (description.isNotEmpty)
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            description,
                            style: Theme.of(context).textTheme.bodySmall,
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
            const Divider(height: 1),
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
                  onPressed: _submitting ? null : () => _change(product, 1),
                  icon: const Icon(Icons.add_circle_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
