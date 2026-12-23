
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/book_model.dart';
import '../../services/book_service.dart';

class AdminAddBookScreen extends StatefulWidget {
  final Book? book;

  const AdminAddBookScreen({
    super.key,
    this.book,
  });

  @override
  State<AdminAddBookScreen> createState() =>
      _AdminAddBookScreenState();
}

class _AdminAddBookScreenState extends State<AdminAddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _categoryController = TextEditingController();
  final _yearController = TextEditingController();
  final _descriptionController = TextEditingController();

  final BookService _bookService = BookService();
  final ImagePicker _imagePicker = ImagePicker();

  final List<String> _documentTypes = [
    'Livre',
    'Magazine',
    'DVD',
    'Revue',
    'Support pédagogique',
  ];

  String _selectedType = 'Livre';
  bool _isAvailable = true;
  bool _isLoading = false;

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  bool get _isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();

    final book = widget.book;

    if (book != null) {
      _titleController.text = book.title;
      _authorController.text = book.author;
      _categoryController.text = book.category;
      _yearController.text = book.year.toString();
      _descriptionController.text = book.description;

      _selectedType = _documentTypes.contains(book.type)
          ? book.type
          : 'Livre';

      _isAvailable = book.isAvailable;
    }
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de sélection : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String> _uploadImage() async {
    final image = _selectedImage!;
    final bytes = _imageBytes!;

    final originalExtension =
        image.name.split('.').last.toLowerCase();

    final extension = ['png', 'webp'].contains(originalExtension)
        ? originalExtension
        : 'jpg';

    final contentType = 'image/$extension';

    final storageRef = FirebaseStorage.instance
        .ref()
        .child(
          'book_covers/${DateTime.now().millisecondsSinceEpoch}.$extension',
        );

    final uploadTask = await storageRef.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );

    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String imageUrl = widget.book?.imageUrl ?? '';

      if (_selectedImage != null) {
        imageUrl = await _uploadImage();
      }

      final book = Book(
        id: widget.book?.id ?? '',
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        type: _selectedType,
        category: _categoryController.text.trim(),
        year: int.parse(_yearController.text.trim()),
        isAvailable: _isAvailable,
        imageUrl: imageUrl,
        description: _descriptionController.text.trim(),
      );

      if (_isEditing) {
        await _bookService.updateBook(book);
      } else {
        await _bookService.addBook(book);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _categoryController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (requiredField &&
              (value == null || value.trim().isEmpty)) {
            return 'Veuillez remplir ce champ';
          }

          if (label == 'Année de publication' &&
              value != null &&
              int.tryParse(value.trim()) == null) {
            return 'Veuillez saisir une année valide';
          }

          return null;
        },
      ),
    );
  }

  Widget _buildImagePicker() {
    final hasExistingImage =
        widget.book?.imageUrl.isNotEmpty == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Image du document',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          height: 190,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _imageBytes != null
                ? Image.memory(
                    _imageBytes!,
                    fit: BoxFit.contain,
                  )
                : hasExistingImage
                    ? Image.network(
                        widget.book!.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) {
                          return const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 55,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text('Aucune image sélectionnée'),
                          ],
                        ),
                      ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _pickImage,
            icon: const Icon(Icons.upload_file),
            label: Text(
              _selectedImage == null
                  ? 'Choisir une image'
                  : 'Changer l’image',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.green,
              padding: const EdgeInsets.all(14),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'Modifier le document'
              : 'Ajouter un document',
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: InputDecoration(
                  labelText: 'Type de document',
                  prefixIcon: const Icon(
                    Icons.library_books,
                    color: Colors.green,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _documentTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              _buildField(
                label: 'Titre du document',
                controller: _titleController,
                icon: Icons.menu_book,
              ),
              _buildField(
                label: 'Auteur',
                controller: _authorController,
                icon: Icons.person,
              ),
              _buildField(
                label: 'Catégorie',
                controller: _categoryController,
                icon: Icons.category,
              ),
              _buildField(
                label: 'Année de publication',
                controller: _yearController,
                icon: Icons.calendar_today,
                keyboardType: TextInputType.number,
              ),
              _buildField(
                label: 'Description',
                controller: _descriptionController,
                icon: Icons.description,
                maxLines: 3,
                requiredField: false,
              ),

              _buildImagePicker(),

              SwitchListTile(
                title: const Text('Document disponible'),
                value: _isAvailable,
                activeThumbColor: Colors.green,
                onChanged: (value) {
                  setState(() => _isAvailable = value);
                },
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveBook,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isLoading
                        ? 'Téléversement...'
                        : _isEditing
                            ? 'Enregistrer les modifications'
                            : 'Ajouter le document',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
