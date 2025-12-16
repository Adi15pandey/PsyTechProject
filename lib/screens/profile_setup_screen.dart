import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/user_model.dart';
import '../models/app_language.dart';
import '../services/storage_service.dart';
import '../services/language_service.dart';
import '../utils/app_strings.dart';
import 'main_content_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final UserPurpose purpose;
  final String phoneNumber;

  const ProfileSetupScreen({
    super.key,
    required this.purpose,
    required this.phoneNumber,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isLoading = false;
  AppLanguage _currentLanguage = AppLanguage.english;
  final LanguageService _languageService = LanguageService();

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final language = await _languageService.getLanguage();
    setState(() {
      _currentLanguage = language;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    // Request permission
    var status = await Permission.photos.status;
    if (!status.isGranted) {
      status = await Permission.photos.request();
    }

    if (status.isGranted) {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.galleryPermissionError(_currentLanguage)),
          ),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }

    if (status.isGranted) {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.cameraPermissionError(_currentLanguage)),
          ),
        );
      }
    }
  }

  Future<void> _showImageSourceDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.chooseImage(_currentLanguage)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppStrings.chooseFromGallery(_currentLanguage)),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppStrings.takeFromCamera(_currentLanguage)),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAndContinue() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.nameError(
              _currentLanguage,
              widget.purpose == UserPurpose.personal,
            ),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final storageService = StorageService();
    final user = UserModel(
      phoneNumber: widget.phoneNumber,
      purpose: widget.purpose,
      name: widget.purpose == UserPurpose.personal
          ? _nameController.text.trim()
          : null,
      businessName: widget.purpose == UserPurpose.business
          ? _nameController.text.trim()
          : null,
      profileImagePath: widget.purpose == UserPurpose.personal
          ? _selectedImage?.path
          : null,
      logoPath: widget.purpose == UserPurpose.business
          ? _selectedImage?.path
          : null,
    );

    await storageService.saveUser(user);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainContentScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.profileTitle(
                  _currentLanguage,
                  widget.purpose == UserPurpose.personal,
                ),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.profileSubtitle(
                  _currentLanguage,
                  widget.purpose == UserPurpose.personal,
                ),
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 48),
              Center(
                child: GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300, width: 2),
                      color: Colors.grey.shade100,
                    ),
                    child: _selectedImage != null
                        ? ClipOval(
                            child: Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(
                            widget.purpose == UserPurpose.personal
                                ? Icons.person
                                : Icons.business,
                            size: 60,
                            color: Colors.grey.shade400,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: _showImageSourceDialog,
                  child: Text(
                    AppStrings.uploadPhoto(
                      _currentLanguage,
                      widget.purpose == UserPurpose.personal,
                    ),
                    style: const TextStyle(color: Colors.purple),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: AppStrings.nameLabel(
                    _currentLanguage,
                    widget.purpose == UserPurpose.personal,
                  ),
                  hintText: AppStrings.nameHint(
                    _currentLanguage,
                    widget.purpose == UserPurpose.personal,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveAndContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        AppStrings.saveContinue(_currentLanguage),
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
              ),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        // Skip to main screen
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MainContentScreen(),
                          ),
                        );
                      },
                child: Text(AppStrings.skipLater(_currentLanguage)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
