import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/app_language.dart';
import '../services/storage_service.dart';
import '../services/language_service.dart';
import '../utils/app_strings.dart';
import 'edit_design_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LanguageService _languageService = LanguageService();
  UserModel? _user;
  List<String> _downloadedQuotes = [];
  AppLanguage _currentLanguage = AppLanguage.english;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final storageService = StorageService();
    final user = await storageService.getUser();
    final quotes = await storageService.getDownloadedQuotes();
    final language = await _languageService.getLanguage();
    setState(() {
      _user = user;
      _downloadedQuotes = quotes;
      _currentLanguage = language;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.profileScreenTitle(_currentLanguage)),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Info Section
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.purple.shade100,
                    backgroundImage: _user!.purpose == UserPurpose.personal
                        ? (_user!.profileImagePath != null
                              ? FileImage(File(_user!.profileImagePath!))
                              : null)
                        : (_user!.logoPath != null
                              ? FileImage(File(_user!.logoPath!))
                              : null),
                    child: _user!.purpose == UserPurpose.personal
                        ? (_user!.profileImagePath == null
                              ? const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.purple,
                                )
                              : null)
                        : (_user!.logoPath == null
                              ? const Icon(
                                  Icons.business,
                                  size: 60,
                                  color: Colors.purple,
                                )
                              : null),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _user!.purpose == UserPurpose.personal
                        ? (_user!.name ?? AppStrings.noName(_currentLanguage))
                        : (_user!.businessName ??
                              AppStrings.noBusinessName(_currentLanguage)),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _user!.phoneNumber,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditDesignScreen(),
                        ),
                      ).then((_) => _loadData());
                    },
                    icon: const Icon(Icons.edit),
                    label: Text(AppStrings.editProfileButton(_currentLanguage)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Downloaded Quotes Section
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.downloadedQuotes(_currentLanguage),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _downloadedQuotes.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.image_outlined,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  AppStrings.noDownloads(_currentLanguage),
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 9 / 16,
                              ),
                          itemCount: _downloadedQuotes.length,
                          itemBuilder: (context, index) {
                            final quotePath = _downloadedQuotes[index];
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(quotePath),
                                fit: BoxFit.cover,
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
