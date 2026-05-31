import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';

class ReportPage extends StatefulWidget {
  final String username;
  final String userId;

  const ReportPage({super.key, required this.username, required this.userId});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  File? _image;
  double? _latitude;
  double? _longitude;
  bool _isLoadingGPS = false;
  bool _isSending = false;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: source, imageQuality: 70);
    if (file != null) setState(() => _image = File(file.path));
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF2563EB)),
              title: const Text('Take a photo'),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF2563EB)),
              title: const Text('Choose from gallery'),
              onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _getLocation() async {
    setState(() => _isLoadingGPS = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMsg('Please enable location services', isError: true);
        setState(() => _isLoadingGPS = false);
        return;
      }
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) {
          _showMsg('Permission denied', isError: true);
          setState(() => _isLoadingGPS = false);
          return;
        }
      }
      if (perm == LocationPermission.deniedForever) {
        _showMsg('Permission permanently denied', isError: true);
        setState(() => _isLoadingGPS = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
        _isLoadingGPS = false;
      });
      _showMsg('Location obtained ✓');
    } catch (e) {
      setState(() => _isLoadingGPS = false);
      _showMsg('GPS Error: $e', isError: true);
    }
  }

  Future<void> _sendReport() async {
    if (_titleController.text.trim().isEmpty) {
      _showMsg('Please enter a title', isError: true);
      return;
    }
    if (_descController.text.trim().isEmpty) {
      _showMsg('Please enter a description', isError: true);
      return;
    }

    setState(() => _isSending = true);

    try {
      String imageUrl = '';

      // Upload image to Supabase Storage
      if (_image != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final bytes = await _image!.readAsBytes();

        await supabase.storage
            .from('reports')
            .uploadBinary(fileName, bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));

        imageUrl = supabase.storage.from('reports').getPublicUrl(fileName);
      }

      // Sauvegarder dans Supabase
      await supabase.from('reports').insert({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'image_url': imageUrl,
        'latitude': _latitude,
        'longitude': _longitude,
        'status': 'pending',
        'user_id': widget.userId,
        'username': widget.username,
      });

      _showMsg('Report submitted successfully!');
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showMsg('Error: $e', isError: true);
    }

    if (mounted) setState(() => _isSending = false);
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF059669),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report a Problem')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Label('Problem Title'),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: 'e.g., Damaged road...'),
              ),
              const SizedBox(height: 18),

              _Label('Description'),
              const SizedBox(height: 8),
              TextField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Describe the problem in detail...'),
              ),
              const SizedBox(height: 18),

              if (_image != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_image!, height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 12),
              ],

              _ActionButton(
                icon: Icons.camera_alt_outlined,
                label: 'Add a photo',
                isSuccess: _image != null,
                onTap: _showImagePicker,
              ),
              const SizedBox(height: 12),

              _ActionButton(
                icon: Icons.location_on_outlined,
                label: _isLoadingGPS ? 'Locating...' : _latitude != null ? 'Location obtained ✓' : 'Get my GPS location',
                isLoading: _isLoadingGPS,
                isSuccess: _latitude != null,
                onTap: _isLoadingGPS ? null : _getLocation,
              ),

              if (_latitude != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF6EE7B7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Color(0xFF059669), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Lat: ${_latitude!.toStringAsFixed(4)}, Lon: ${_longitude!.toStringAsFixed(4)}',
                        style: const TextStyle(color: Color(0xFF065F46), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _sendReport,
                  child: _isSending
                      ? const SizedBox(
                          height: 22, width: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : const Text('Submit Report'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF374151)));
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isSuccess;

  const _ActionButton({
    required this.icon, required this.label, required this.onTap,
    this.isLoading = false, this.isSuccess = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSuccess ? const Color(0xFFECFDF5) : const Color(0xFFF0F4FF),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSuccess ? const Color(0xFF6EE7B7) : const Color(0xFFBFD4FF)),
          ),
          child: Row(
            children: [
              isLoading
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2563EB)))
                  : Icon(icon,
                      color: isSuccess ? const Color(0xFF059669) : const Color(0xFF2563EB), size: 22),
              const SizedBox(width: 12),
              Text(label,
                  style: TextStyle(
                      color: isSuccess ? const Color(0xFF059669) : const Color(0xFF2563EB),
                      fontWeight: FontWeight.w500, fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}