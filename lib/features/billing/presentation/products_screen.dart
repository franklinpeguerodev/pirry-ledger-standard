import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/features/media/product_image_sync.dart';
import 'package:pirry_ledger_core/features/media/product_image_thumbnail.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  static const _unclassified = 'unclassified';

  List<Product> _products = const [];
  List<ProductCategory>? _categories;
  String? _categoryId;
  String? _subcategoryId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _syncImages();
  }

  /// Trae las fotos del catalogo. La pantalla no espera a que terminen: si
  /// la sincronizacion falla, el catalogo se muestra igual, sin imagenes.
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
      final categories =
          _categories ?? await repository.listProductCategories();
      final unclassified = _categoryId == _unclassified;
      final list = await repository.listProducts(
        categoryId: unclassified ? null : _categoryId,
        subcategoryId: _subcategoryId,
        unclassified: unclassified,
      );
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _products = list;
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

  Future<void> _refreshCatalog() async {
    _categories = null;
    await _load();
    await _syncImages();
  }

  Widget _buildFilters(List<ProductCategory> categories) {
    final subcategories = [
      for (final category in categories)
        if (category.id == _categoryId) ...category.subcategories,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButton<String>(
            isExpanded: true,
            value: _categoryId ?? '',
            items: [
              const DropdownMenuItem(
                value: '',
                child: Text('Todas las categorías'),
              ),
              const DropdownMenuItem(
                value: _unclassified,
                child: Text('Sin categoría'),
              ),
              for (final category in categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _loading
                ? null
                : (value) {
                    _categoryId = value == '' ? null : value;
                    _subcategoryId = null;
                    _load();
                  },
          ),
          if (subcategories.isNotEmpty)
            DropdownButton<String>(
              isExpanded: true,
              value: _subcategoryId ?? '',
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('Todas las subcategorías'),
                ),
                for (final subcategory in subcategories)
                  DropdownMenuItem(
                    value: subcategory.id,
                    child: Text(
                      subcategory.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _loading
                  ? null
                  : (value) {
                      _subcategoryId = value == '' ? null : value;
                      _load();
                    },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: RefreshableContent(
        onRefresh: _refreshCatalog,
        child: StandardContent(
          child: Column(
            children: [
              if (_categories case final categories?) _buildFilters(categories),
              Expanded(child: _buildResults()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [Text(_error!), const SizedBox(height: 12)],
            ),
          )
        : _products.isEmpty
        ? const StandardFeedback(Icons.inventory_2_outlined, 'Sin productos.')
        : _buildGroupedProducts(_categories ?? const []);
  }

  Widget _buildGroupedProducts(List<ProductCategory> categories) {
    final categoryBySubcategory = {
      for (final category in categories)
        for (final subcategory in category.subcategories)
          subcategory.id: category.id,
    };
    final productsByCategory = <String?, List<Product>>{};
    for (final product in _products) {
      final categoryId = categoryBySubcategory[product.subcategoryId];
      (productsByCategory[categoryId] ??= []).add(product);
    }

    final rows = <Object>[
      for (final category in categories)
        if (productsByCategory[category.id] case final products?) ...[
          category.name,
          ...products,
        ],
      if (productsByCategory[null] case final products?) ...[
        'Sin categoría',
        ...products,
      ],
    ];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Semantics(
              header: true,
              child: Text(row, style: Theme.of(context).textTheme.titleMedium),
            ),
          );
        }
        final product = row as Product;
        final description = product.description?.trim();
        return Card(
          child: ListTile(
            leading: ProductImageThumbnail(imageKey: product.imageKey),
            title: Text(product.name),
            subtitle: description == null || description.isEmpty
                ? null
                : Text(description),
            trailing: Text(
              'RD\$ ${product.price.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        );
      },
    );
  }
}
