import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/services/storage_service.dart';
import '../../../scholarship/providers/scholarship_provider.dart';

class ManageScholarshipScreen extends ConsumerStatefulWidget {
  final String? scholarshipId;
  const ManageScholarshipScreen({super.key, this.scholarshipId});

  @override
  ConsumerState<ManageScholarshipScreen> createState() =>
      _ManageScholarshipScreenState();
}

class _ManageScholarshipScreenState
    extends ConsumerState<ManageScholarshipScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _eligibilityController = TextEditingController();
  final _benefitsController = TextEditingController();
  DateTime? _deadline;
  PlatformFile? _selectedImage; // From file_picker
  bool _isLoading = false;

  // If editing, we load initial data
  @override
  void initState() {
    super.initState();
    if (widget.scholarshipId != null) {
      // Defer state update to after build
      Future.microtask(() => _loadScholarshipData());
    }
  }

  Future<void> _loadScholarshipData() async {
    setState(() => _isLoading = true);
    try {
      final repository = ref.read(scholarshipRepositoryProvider);
      final scholarship = await repository.getScholarshipById(
        widget.scholarshipId!,
      );

      _titleController.text = scholarship.title;
      _descriptionController.text = scholarship.description;
      _eligibilityController.text = scholarship.eligibility;
      _benefitsController.text = scholarship.benefits;
      setState(() {
        _deadline = scholarship.deadline;
      });
      // Note: We don't download the image back to a File, we just keep the URL in mind
      // but for simplicity in this form, we only allow *new* image uploads to replace it.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load scholarship: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _eligibilityController.dispose();
    _benefitsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null) {
      setState(() => _selectedImage = result.files.first);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_deadline == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a deadline')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(scholarshipRepositoryProvider);
      String? imageUrl;

      // 1. Upload Image if selected
      if (_selectedImage != null) {
        final storage = ref.read(storageServiceProvider);

        if (_selectedImage!.bytes != null) {
          // Web (or valid bytes available)
          imageUrl = await storage.uploadScholarshipImageBytes(
            _selectedImage!.bytes!,
            _selectedImage!.name,
          );
        } else if (_selectedImage!.path != null) {
          // Native (IO)
          imageUrl = await storage.uploadScholarshipImage(
            File(_selectedImage!.path!),
            _selectedImage!.name,
          );
        }
      }

      if (widget.scholarshipId == null) {
        // Create
        await repository.createScholarship(
          title: _titleController.text,
          description: _descriptionController.text,
          eligibility: _eligibilityController.text,
          deadline: _deadline!,
          benefits: _benefitsController.text,
          imageUrl: imageUrl,
        );
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Scholarship Posted!')));
        }
      } else {
        // Update
        // Note: If imageUrl is null (no new image selected), pass null to modify nothing?
        // Method signature usually allows nullable.
        await repository.updateScholarship(
          id: widget.scholarshipId!,
          title: _titleController.text,
          description: _descriptionController.text,
          eligibility: _eligibilityController.text,
          deadline: _deadline!,
          benefits: _benefitsController.text,
          imageUrl:
              imageUrl, // If null, repository might overwrite with null or ignore. Check repo logic.
          // Repo logic: if (imageUrl != null) updateData['image_url'] = imageUrl;
          // So it only updates if we provide a new one. Perfect.
        );
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Scholarship Updated!')));
        }
      }

      if (mounted) {
        ref.invalidate(scholarshipsProvider); // Refresh list
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.scholarshipId == null
              ? 'Post Scholarship'
              : 'Edit Scholarship',
        ),
      ),
      body:
          _isLoading &&
              widget.scholarshipId != null &&
              _titleController.text.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      label: 'Title',
                      controller: _titleController,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Description',
                      controller: _descriptionController,
                      maxLines: 4,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    // Deadline Picker
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _deadline ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365 * 2),
                          ),
                        );
                        if (date != null) {
                          setState(() => _deadline = date);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Deadline',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _deadline == null
                              ? 'Select Date'
                              : DateFormat('MMM dd, yyyy').format(_deadline!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Eligibility',
                      controller: _eligibilityController,
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Benefits',
                      controller: _benefitsController,
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),

                    // Image Upload
                    Text(
                      'Cover Image',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[400]!),
                        ),
                        child: _selectedImage != null
                            ? (_selectedImage!.bytes != null
                                  ? Image.memory(
                                      _selectedImage!.bytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      File(_selectedImage!.path!),
                                      fit: BoxFit.cover,
                                    ))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate,
                                    size: 40,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    widget.scholarshipId != null
                                        ? 'Tap to replace image'
                                        : 'Tap to select image',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    if (_selectedImage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('Selected: ${_selectedImage!.name}'),
                      ),

                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                widget.scholarshipId == null
                                    ? 'Post Scholarship'
                                    : 'Update Scholarship',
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
