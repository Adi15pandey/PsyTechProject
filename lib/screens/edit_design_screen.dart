import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../models/app_language.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../services/language_service.dart';
import '../utils/app_strings.dart';
import '../utils/image_helper.dart';
import 'upgrade_plan_screen.dart';
import 'main_content_screen.dart';

class EditDesignScreen extends StatefulWidget {
  const EditDesignScreen({super.key});

  @override
  State<EditDesignScreen> createState() => _EditDesignScreenState();
}

class _EditDesignScreenState extends State<EditDesignScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final LanguageService _languageService = LanguageService();
  UserModel? _user;
  bool _showDate = true;
  File? _selectedImage;
  AppLanguage _currentLanguage = AppLanguage.english;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final storageService = StorageService();
    final user = await storageService.getUser();
    final language = await _languageService.getLanguage();
    setState(() {
      _user = user;
      _currentLanguage = language;
      if (user != null) {
        _nameController.text = user.purpose == UserPurpose.personal
            ? (user.name ?? '')
            : (user.businessName ?? '');
        _showDate = user.showDate;
      }
    });
  }

  Future<void> _pickImage() async {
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
  }

  void _showUpgradeModal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.upgradeTitle(_currentLanguage)),
        content: Text(AppStrings.upgradeContent(_currentLanguage)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancelButton(_currentLanguage)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UpgradePlanScreen(),
                ),
              );
            },
            child: Text(AppStrings.upgradeButton(_currentLanguage)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (_user == null) return;

    try {
      UserModel updatedUser;

      if (_user!.purpose == UserPurpose.personal) {
        updatedUser = _user!.copyWith(
          name: _nameController.text.trim(),
          showDate: _showDate,
        );
      } else {
        updatedUser = _user!.copyWith(
          businessName: _nameController.text.trim(),
          showDate: _showDate,
        );
      }

      File? imageFile;
      if (_user!.purpose == UserPurpose.personal) {
        imageFile = _selectedImage;
      } else {
        imageFile = _selectedImage;
      }

      final savedUser = await ApiService.updateUserProfile(
        updatedUser,
        profileImage:
            _user!.purpose == UserPurpose.personal ? imageFile : null,
        logo: _user!.purpose == UserPurpose.business ? imageFile : null,
      );

      if (savedUser != null) {
        final storageService = StorageService();
        await storageService.saveUser(savedUser);
        if (mounted) {
          setState(() {
            _user = savedUser;
            _selectedImage = null;
          });
        }
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainContentScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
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
    if (_user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.editDesignTitle(_currentLanguage)),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'PERSONAL'),
              Tab(text: 'BUSINESS'),
            ],
          ),
        ),
        body: TabBarView(children: [_buildPersonalTab(), _buildBusinessTab()]),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppStrings.saveButton(_currentLanguage),
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: AppStrings.editNameLabel(_currentLanguage, true),
              hintText: AppStrings.editNameHint(_currentLanguage, true),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(
            AppStrings.photoLabel(_currentLanguage),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    )
                  : _user!.profileImagePath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ImageHelper.buildImage(
                        _user!.profileImagePath,
                        fit: BoxFit.cover,
                        placeholder: const Center(
                          child: Icon(Icons.add_photo_alternate, size: 48),
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.add_photo_alternate, size: 48),
                    ),
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.showDateLabel(_currentLanguage),
                style: const TextStyle(fontSize: 16),
              ),
              Switch(
                value: _showDate,
                onChanged: (value) {
                  setState(() {
                    _showDate = value;
                  });
                },
              ),
            ],
          ),
          const Divider(height: 32),

          _buildLockedField(
            AppStrings.aboutYourself(_currentLanguage),
            AppStrings.aboutYourselfDesc(_currentLanguage),
            Icons.person_outline,
          ),
          _buildLockedField(
            AppStrings.contactDetails(_currentLanguage),
            AppStrings.contactDetailsDesc(_currentLanguage),
            Icons.contact_phone,
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: AppStrings.editNameLabel(_currentLanguage, false),
              hintText: AppStrings.editNameHint(_currentLanguage, false),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(
            AppStrings.logoLabel(_currentLanguage),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    )
                  : _user!.logoPath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ImageHelper.buildImage(
                        _user!.logoPath,
                        fit: BoxFit.cover,
                        placeholder: const Center(
                          child: Icon(Icons.business, size: 48),
                        ),
                      ),
                    )
                  : const Center(child: Icon(Icons.business, size: 48)),
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.showDateLabel(_currentLanguage),
                style: const TextStyle(fontSize: 16),
              ),
              Switch(
                value: _showDate,
                onChanged: (value) {
                  setState(() {
                    _showDate = value;
                  });
                },
              ),
            ],
          ),
          const Divider(height: 32),

          _buildLockedField(
            AppStrings.aboutYourself(_currentLanguage),
            AppStrings.aboutYourselfDesc(_currentLanguage),
            Icons.info_outline,
          ),
          _buildLockedField(
            AppStrings.contactDetails(_currentLanguage),
            AppStrings.contactDetailsDesc(_currentLanguage),
            Icons.contact_phone,
          ),
          _buildLockedField(
            AppStrings.organizationDetails(_currentLanguage),
            AppStrings.organizationDetailsDesc(_currentLanguage),
            Icons.business_center,
          ),
        ],
      ),
    );
  }

  Widget _buildLockedField(String title, String subtitle, IconData icon) {
    return InkWell(
      onTap: _showUpgradeModal,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.lock, size: 16, color: Colors.grey),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
