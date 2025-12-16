import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/app_language.dart';
import '../services/language_service.dart';
import '../utils/app_strings.dart';
import 'profile_setup_screen.dart';

class PurposeSelectionScreen extends StatefulWidget {
  final String phoneNumber;

  const PurposeSelectionScreen({super.key, required this.phoneNumber});

  @override
  State<PurposeSelectionScreen> createState() => _PurposeSelectionScreenState();
}

class _PurposeSelectionScreenState extends State<PurposeSelectionScreen> {
  UserPurpose? _selectedPurpose;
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

  void _continue() {
    if (_selectedPurpose != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfileSetupScreen(
            purpose: _selectedPurpose!,
            phoneNumber: widget.phoneNumber,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.purposeError(_currentLanguage))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.purposeTitle(_currentLanguage),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.purposeSubtitle(_currentLanguage),
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 48),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _PurposeCard(
                        title: AppStrings.personalLabel(_currentLanguage),
                        subtitle: 'PERSONAL',
                        icon: Icons.person,
                        isSelected: _selectedPurpose == UserPurpose.personal,
                        onTap: () {
                          setState(() {
                            _selectedPurpose = UserPurpose.personal;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _PurposeCard(
                        title: AppStrings.businessLabel(_currentLanguage),
                        subtitle: 'BUSINESS',
                        icon: Icons.business,
                        isSelected: _selectedPurpose == UserPurpose.business,
                        onTap: () {
                          setState(() {
                            _selectedPurpose = UserPurpose.business;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  AppStrings.continueButton(_currentLanguage),
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PurposeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PurposeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.purple : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
          color: isSelected ? Colors.purple.shade50 : Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: isSelected ? Colors.purple : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.purple : Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: isSelected
                    ? Colors.purple.shade700
                    : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
