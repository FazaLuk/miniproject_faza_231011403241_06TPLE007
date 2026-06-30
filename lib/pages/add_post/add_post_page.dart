import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/post/post_cubit.dart';
import '../../models/post_model.dart';
import 'package:image_picker/image_picker.dart';

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  bool isLost = true;
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Laporan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jenis laporan',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Barang Hilang'),
                      selected: isLost,
                      selectedColor: const Color(0xFFFFE082),
                      onSelected: (_) => setState(() => isLost = true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Barang Ditemukan'),
                      selected: !isLost,
                      selectedColor: const Color(0xFFFFE082),
                      onSelected: (_) => setState(() => isLost = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black12),
                ),
                child: GestureDetector(
                  onTap: () async {
                    final XFile? picked = await _picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 70,
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedImage = File(picked.path);
                      });
                    }
                  },
                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.photo_camera_outlined,
                              size: 48,
                              color: Colors.black38,
                            ),
                            SizedBox(height: 14),
                            Text(
                              'Upload foto barang',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            _selectedImage!,
                            width: double.infinity,
                            height: 190,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Nama barang'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Lokasi stasiun'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final location = locationController.text.trim();
                    final description = descriptionController.text.trim();

                    if (title.isEmpty ||
                        location.isEmpty ||
                        description.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pastikan semua kolom terisi.'),
                        ),
                      );
                      return;
                    }

                    final post = Post(
                      title: title,
                      location: location,
                      description: description,
                      status: isLost ? 'Hilang' : 'Ditemukan',
                      station: location,
                      date: 'Hari ini',
                      imageUrl: isLost
                          ? 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=800&q=80'
                          : 'https://images.unsplash.com/photo-1526627116304-49511616f00f?auto=format&fit=crop&w=800&q=80',
                      imagePath: _selectedImage?.path,
                    );

                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(context);
                    await context.read<PostCubit>().addPost(post);
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Posting berhasil disimpan'),
                      ),
                    );
                    navigator.pop();
                  },
                  child: const Text('Posting'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
