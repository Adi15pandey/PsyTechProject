import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/user_model.dart';
import '../models/app_language.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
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
        final file = File(image.path);
        final fileName = file.path.split('/').last;
        final extension = fileName.split('.').last.toLowerCase();
        
        if (!['jpeg', 'jpg', 'png', 'gif', 'webp'].contains(extension)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _currentLanguage == AppLanguage.hindi
                      ? 'कृपया एक वैध छवि चुनें (JPEG, PNG, GIF, WEBP)'
                      : 'Please select a valid image (JPEG, PNG, GIF, WEBP)',
                ),
              ),
            );
          }
          return;
        }

        final fileSize = await file.length();
        const maxSize = 5 * 1024 * 1024;
        
        if (fileSize > maxSize) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _currentLanguage == AppLanguage.hindi
                      ? 'फ़ाइल आकार 5MB से कम होना चाहिए'
                      : 'File size must be less than 5MB',
                ),
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedImage = file;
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
        final file = File(image.path);
        final fileName = file.path.split('/').last;
        final extension = fileName.split('.').last.toLowerCase();
        
        if (!['jpeg', 'jpg', 'png', 'gif', 'webp'].contains(extension)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _currentLanguage == AppLanguage.hindi
                      ? 'कृपया एक वैध छवि चुनें (JPEG, PNG, GIF, WEBP)'
                      : 'Please select a valid image (JPEG, PNG, GIF, WEBP)',
                ),
              ),
            );
          }
          return;
        }

        final fileSize = await file.length();
        const maxSize = 5 * 1024 * 1024;
        
        if (fileSize > maxSize) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _currentLanguage == AppLanguage.hindi
                      ? 'फ़ाइल आकार 5MB से कम होना चाहिए'
                      : 'File size must be less than 5MB',
                ),
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedImage = file;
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

    try {
      final user = UserModel(
        phoneNumber: widget.phoneNumber,
        purpose: widget.purpose,
        name: widget.purpose == UserPurpose.personal
            ? _nameController.text.trim()
            : null,
        businessName: widget.purpose == UserPurpose.business
            ? _nameController.text.trim()
            : null,
        profileImagePath: null,
        logoPath: null,
      );

      File? imageFile;
      if (widget.purpose == UserPurpose.personal && _selectedImage != null) {
        imageFile = _selectedImage;
      } else if (widget.purpose == UserPurpose.business &&
          _selectedImage != null) {
        imageFile = _selectedImage;
      }

      final savedUser = await ApiService.registerUser(
        user,
        profileImage:
            widget.purpose == UserPurpose.personal ? imageFile : null,
        logo: widget.purpose == UserPurpose.business ? imageFile : null,
      );

      if (savedUser != null) {
        final storageService = StorageService();
        await storageService.saveUser(savedUser);
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainContentScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _currentLanguage == AppLanguage.hindi
                  ? 'त्रुटि: कृपया पुनः प्रयास करें'
                  : 'Error: Please try again',
            ),
          ),
        );
      }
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
