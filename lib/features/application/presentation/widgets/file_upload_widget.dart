import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FileUploadWidget extends StatefulWidget {
  final String label;
  final List<PlatformFile> files;
  final Function(List<PlatformFile>) onFilesChanged;
  final int maxFiles;

  const FileUploadWidget({
    super.key,
    required this.label,
    required this.files,
    required this.onFilesChanged,
    this.maxFiles = 5,
  });

  @override
  State<FileUploadWidget> createState() => _FileUploadWidgetState();
}

class _FileUploadWidgetState extends State<FileUploadWidget> {
  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
        withData: true, // Important for Web!
      );

      if (result != null) {
        // PlatformFile is what we get directly
        final newFiles = result.files;

        final totalFiles = widget.files.length + newFiles.length;
        if (totalFiles > widget.maxFiles) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Maximum ${widget.maxFiles} files allowed'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        widget.onFilesChanged([...widget.files, ...newFiles]);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick files: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeFile(int index) {
    final newFiles = List<PlatformFile>.from(widget.files);
    newFiles.removeAt(index);
    widget.onFilesChanged(newFiles);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: widget.files.length < widget.maxFiles ? _pickFiles : null,
          icon: const Icon(Icons.upload_file),
          label: Text(
            'Upload Files (${widget.files.length}/${widget.maxFiles})',
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
        if (widget.files.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...widget.files.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            final fileName = file.name;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  _getFileIcon(fileName),
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _removeFile(index),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }
}
