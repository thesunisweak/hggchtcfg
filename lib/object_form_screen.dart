import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/utils/constants.dart';
import 'package:realestatepro/models/real_estate_object.dart';

class ObjectFormScreen extends StatefulWidget {
  final RealEstateObject? object;
  const ObjectFormScreen({super.key, this.object});

  @override
  State<ObjectFormScreen> createState() => _ObjectFormScreenState();
}

class _ObjectFormScreenState extends State<ObjectFormScreen> {
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  final _districtController = TextEditingController();
  String _type = ObjectTypes.apartment;
  String _status = ObjectStatus.active;
  List<XFile> _images = [];

  @override
  void initState() {
    super.initState();
    if (widget.object != null) {
      _addressController.text = widget.object!.address;
      _priceController.text = widget.object!.price.toString();
      _districtController.text = widget.object!.district;
      _type = widget.object!.type;
      _status = widget.object!.status;
      // Загрузка изображений не реализована — требует доп. логики хранения путей
    }
  }

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked != null) {
      setState(() {
        _images.addAll(picked);
      });
    }
  }

  void _save() async {
    final address = _addressController.text.trim();
    final priceText = _priceController.text.trim();
    final district = _districtController.text.trim();

    if (address.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Адрес и цена обязательны')),
      );
      return;
    }

    final price = int.tryParse(priceText);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Цена должна быть положительным числом')),
      );
      return;
    }

    final provider = context.read<ObjectProvider>();
    final imagePaths = _images.map((file) => file.path).toList();

    if (widget.object == null) {
      // Создание нового объекта
      await provider.addObject(
        address: address,
        price: price,
        type: _type,
        status: _status,
        photos: imagePaths,
        district: district,
      );
    } else {
      // Обновление существующего объекта
      final updatedObject = RealEstateObject(
        id: widget.object!.id,
        address: address,
        price: price,
        type: _type,
        status: _status,
        photos: imagePaths,
        district: district,
      );
      await provider.updateObject(updatedObject);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.object == null ? 'Добавить объект' : 'Редактировать объект',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Адрес'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _districtController,
              decoration: const InputDecoration(labelText: 'Район'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Цена (₽)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Тип объекта'),
              items: ObjectTypes.all
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _type = value!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Статус объекта'),
              items: ObjectStatus.all
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _status = value!),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.photo_library),
              label: const Text('Добавить фото'),
            ),
            if (_images.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Stack(
                        children: [
                          Image.file(
                            File(_images[index].path),
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => setState(() => _images.removeAt(index)),
                              child: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.red,
                                child: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}