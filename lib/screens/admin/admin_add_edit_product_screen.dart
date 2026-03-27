import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/validators.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/services/storage_service.dart';
import '../../providers/product_provider.dart';

class AdminAddEditProductScreen extends StatefulWidget {
  const AdminAddEditProductScreen({super.key});

  @override
  State<AdminAddEditProductScreen> createState() =>
      _AdminAddEditProductScreenState();
}

class _AdminAddEditProductScreenState extends State<AdminAddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  String _category = 'groceries';
  bool _isActive = true;
  bool _loading = false;
  ProductModel? _editProduct;
  final StorageService _storageService = StorageService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is ProductModel && _editProduct == null) {
      _editProduct = arg;
      _nameCtrl.text = arg.name;
      _descCtrl.text = arg.description ?? '';
      _priceCtrl.text = arg.price.toString();
      _stockCtrl.text = arg.stockCount.toString();
      _imageUrlCtrl.text = arg.imageUrl ?? '';
      _category = arg.category;
      _isActive = arg.isActive;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final imageUrl = _imageUrlCtrl.text.trim().isEmpty
        ? null
        : await _storageService.normalizeImageUrl(_imageUrlCtrl.text);

    try {
      final productProv = context.read<ProductProvider>();
      if (_editProduct == null) {
        await productProv.addProduct(
          ProductModel(
            id: '',
            name: _nameCtrl.text.trim(),
            category: _category,
            price: double.parse(_priceCtrl.text),
            description: _descCtrl.text.trim(),
            imageUrl: imageUrl,
            stockCount: int.parse(_stockCtrl.text),
            isActive: _isActive,
          ),
        );
      } else {
        await productProv.updateProduct(_editProduct!.id, {
          'name': _nameCtrl.text.trim(),
          'category': _category,
          'price': double.parse(_priceCtrl.text),
          'description': _descCtrl.text.trim(),
          'stockCount': int.parse(_stockCtrl.text),
          'isActive': _isActive,
          'imageUrl': imageUrl,
        });
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editProduct == null
                ? 'Product added successfully'
                : 'Product updated successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isEditing = _editProduct != null;
    final previewUrl = _imageUrlCtrl.text.trim();
    final normalizedPreviewUrl = previewUrl.isEmpty
        ? ''
        : Uri.tryParse(previewUrl)?.host == 'images.unsplash.com'
            ? Uri.parse(
                previewUrl,
              ).replace(
                queryParameters: {
                  ...Uri.parse(previewUrl).queryParameters,
                  if (!Uri.parse(previewUrl).queryParameters.containsKey('auto'))
                    'auto': 'format',
                  if (!Uri.parse(previewUrl).queryParameters.containsKey('fit'))
                    'fit': 'crop',
                  if (!Uri.parse(previewUrl).queryParameters.containsKey('q'))
                    'q': '80',
                  if (!Uri.parse(previewUrl).queryParameters.containsKey('w'))
                    'w': '1200',
                },
              ).toString()
            : previewUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l.get('editProduct') : l.get('addProduct')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: normalizedPreviewUrl.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.image_outlined,
                            size: 48,
                            color: AppColors.grey,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Paste an image URL to preview it here.',
                            style: const TextStyle(color: AppColors.grey),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          normalizedPreviewUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            final expectedBytes =
                                loadingProgress.expectedTotalBytes;
                            final loadedBytes =
                                loadingProgress.cumulativeBytesLoaded;
                            final progress = expectedBytes == null || expectedBytes == 0
                                ? null
                                : loadedBytes / expectedBytes;
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(value: progress),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Loading image preview...',
                                    style: TextStyle(color: AppColors.grey),
                                  ),
                                ],
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image_outlined,
                                  size: 40,
                                  color: AppColors.grey,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Image preview unavailable',
                                  style: TextStyle(color: AppColors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: l.get('productName')),
                validator: (value) => Validators.required(value, 'Product name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.get('description')),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Image URL',
                  hintText: 'https://example.com/product.jpg',
                ),
                keyboardType: TextInputType.url,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              const Text(
                'Note: one of the Unsplash links you shared returns 404. Raw Unsplash links also load better when resized, so the app now normalizes them automatically.',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l.get('price')),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l.get('stockCount')),
                      validator: Validators.stockCount,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(labelText: l.get('category')),
                items: CategoryModel.defaults
                    .where((category) => category.id != 'all')
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(l.get('inStock')),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
                activeThumbColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              const Text(
                'This form stays local-first and stores product data in SQLite. Replacing image URLs with Firebase Storage later only needs a service-layer change.',
                style: TextStyle(color: AppColors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(l.get('saveChanges')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
