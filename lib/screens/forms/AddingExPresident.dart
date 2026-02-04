import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ExPresidentDetails extends StatefulWidget {
  const ExPresidentDetails({super.key});

  @override
  _ExPresidentDetailsState createState() => _ExPresidentDetailsState();
}

class _ExPresidentDetailsState extends State<ExPresidentDetails> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  TextEditingController nameController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController tenureStartController = TextEditingController();
  TextEditingController tenureEndController = TextEditingController();

  File? _imageFile;
  String? _uploadedImageUrl;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;

    try {
      String fileName =
          'president_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref =
          FirebaseStorage.instance.ref().child('presidents/$fileName');
      await ref.putFile(_imageFile!);
      String downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // Validate year is between 1947 and current year
  String? _validateYear(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Please enter $fieldName year';
    }

    final year = int.tryParse(value);
    final currentYear = DateTime.now().year;

    if (year == null) {
      return 'Please enter a valid year';
    }
    if (year < 1947 || year > currentYear) {
      return 'Year must be between 1947 and $currentYear';
    }
    return null;
  }

  // Validate tenure end year is after start year
  String? _validateTenureEnd(String? value) {
    final baseValidation = _validateYear(value, 'end');
    if (baseValidation != null) return baseValidation;

    final startYear = int.tryParse(tenureStartController.text);
    final endYear = int.tryParse(value!);

    if (startYear != null && endYear! <= startYear) {
      return 'End year must be after start year';
    }
    return null;
  }

  Future<void> _savePresidentData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String? imageUrl;
      if (_imageFile != null) {
        imageUrl = await _uploadImage();
      }

      await FirebaseFirestore.instance.collection('ExPresident').add({
        'name': nameController.text,
        'contact': int.parse(contactController.text),
        'city': cityController.text,
        'tenureStart': int.parse(tenureStartController.text),
        'tenureEnd': int.parse(tenureEndController.text),
        'image': imageUrl,
      });

      nameController.clear();
      contactController.clear();
      cityController.clear();
      tenureStartController.clear();
      tenureEndController.clear();
      setState(() {
        _imageFile = null;
        _uploadedImageUrl = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('President data saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving data: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ex-President Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _imageFile != null
                      ? Image.file(_imageFile!, fit: BoxFit.cover)
                      : const Center(child: Text('Tap to select image')),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: contactController,
                keyboardType: TextInputType.number,
                maxLength: 10,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Contact',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact number';
                  }
                  if (value.length != 10) {
                    return 'Contact number must be 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter city';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: tenureStartController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Tenure Start Year',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      validator: (value) => _validateYear(value, 'start'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: tenureEndController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Tenure End Year',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      validator: _validateTenureEnd,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _savePresidentData,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Save President Data'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    cityController.dispose();
    tenureStartController.dispose();
    tenureEndController.dispose();
    super.dispose();
  }
}
