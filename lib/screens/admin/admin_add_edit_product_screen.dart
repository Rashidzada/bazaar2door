import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/validators.dart';
import '../../data/models/product_model.dart';
import '../../data/models/category_model.dart';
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
  String _category = 'groceries';
  bool _isActive = true;
  File? _imageFile;
  bool _loading = false;

  ProductModel? _editProduct;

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
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      String? imageUrl = _editProduct?.imageUrl;
      if (_imageFile != null) {
        final storage = StorageService();
        imageUrl = await storage.uploadProductImage(
            _imageFile!, DateTime.now().millisecondsSinceEpoch.toString());
      }
      if (!mounted) return;
      final productProv = context.read<ProductProvider>();
      if (_editProduct == null) {
        await productProv.addProduct(ProductModel(
          id: '',
          name: _nameCtrl.text.trim(),
          category: _category,
          price: double.parse(_priceCtrl.text),
          description: _descCtrl.text.trim(),
          imageUrl: imageUrl,
          stockCount: int.parse(_stockCtrl.text),
          isActive: _isActive,
          synced: true,
        ));
      } else {
        await productProv.updateProduct(_editProduct!.id, {
          'name': _nameCtrl.text.trim(),
          'category': _category,
          'price': double.parse(_priceCtrl.text),
          'description': _descCtrl.text.trim(),
          'stockCount': int.parse(_stockCtrl.text),
          'isActive': _isActive,
          if (imageUrl != null) 'imageUrl': imageUrl,
        });
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_editProduct == null
                ? 'Product added successfully'
                : 'Product updated successfully'),
            backgroundColor: AppColors.success),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isEditing = _editProduct != null;

    return Scaffold(
      appBar: AppBar(
          title: Text(isEditing ? l.get('editProduct') : l.get('addProduct'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: _imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_imageFile!, fit: BoxFit.cover))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_photo_alternate_outlined,
                                size: 48, color: AppColors.grey),
                            const SizedBox(height: 8),
                            Text(l.get('selectImage'),
                                style: const TextStyle(color: AppColors.grey)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: l.get('productName')),
                validator: (v) => Validators.required(v, 'Product name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.get('description')),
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
                value: _category,
                decoration: InputDecoration(labelText: l.get('category')),
                items: CategoryModel.defaults
                    .where((c) => c.id != 'all')
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(l.get('inStock')),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(l.get('saveChanges')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
