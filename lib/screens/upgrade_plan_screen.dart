import 'dart:io';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/language_service.dart';
import '../models/user_model.dart';
import '../models/app_language.dart';
import '../utils/app_strings.dart';

class UpgradePlanScreen extends StatefulWidget {
  const UpgradePlanScreen({super.key});

  @override
  State<UpgradePlanScreen> createState() => _UpgradePlanScreenState();
}

class _UpgradePlanScreenState extends State<UpgradePlanScreen> {
  UserModel? _user;
  AppLanguage _currentLanguage = AppLanguage.english;
  final LanguageService _languageService = LanguageService();

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadLanguage();
  }

  Future<void> _loadUser() async {
    final storageService = StorageService();
    final user = await storageService.getUser();
    setState(() {
      _user = user;
    });
  }

  Future<void> _loadLanguage() async {
    final language = await _languageService.getLanguage();
    setState(() {
      _currentLanguage = language;
    });
  }

  void _showPaymentToast(String plan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.paymentComingSoon(_currentLanguage, plan)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.upgradeTitle(_currentLanguage)),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Premium preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade700, Colors.purple.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage: _user?.profileImagePath != null
                        ? FileImage(File(_user!.profileImagePath!))
                        : null,
                    child: _user?.profileImagePath == null
                        ? const Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.purple,
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _user?.purpose == UserPurpose.personal
                        ? (_user?.name ?? AppStrings.yourName(_currentLanguage))
                        : (_user?.businessName ??
                              AppStrings.businessNamePlaceholder(
                                _currentLanguage,
                              )),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.premiumPreview(_currentLanguage),
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.chooseYourPlan(_currentLanguage),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Monthly Plan
                  InkWell(
                    onTap: () => _showPaymentToast(
                      AppStrings.monthlyPlan(_currentLanguage),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.purple, width: 2),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.purple.shade50,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppStrings.monthlyPlan(_currentLanguage),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.purple,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  '₹199/month',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.perfectForTrying(_currentLanguage),
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Yearly Plan (Recommended)
                  InkWell(
                    onTap: () => _showPaymentToast(
                      AppStrings.yearlyPlan(_currentLanguage),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green, width: 2),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.green.shade50,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    AppStrings.yearlyPlan(_currentLanguage),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      AppStrings.bestValue(_currentLanguage),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      '₹999/year',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹83/month',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.saveAmount(_currentLanguage),
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Free Version section
                  Text(
                    AppStrings.freeVersion(_currentLanguage),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade50,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFeatureRow(
                          AppStrings.shareQuotes(_currentLanguage),
                          true,
                        ),
                        _buildFeatureRow(
                          AppStrings.downloadQuotesNoBranding(_currentLanguage),
                          true,
                        ),
                        _buildFeatureRow(
                          AppStrings.basicCustomization(_currentLanguage),
                          true,
                        ),
                        _buildFeatureRow(
                          AppStrings.aboutYourself(_currentLanguage),
                          false,
                        ),
                        _buildFeatureRow(
                          AppStrings.contactDetails(_currentLanguage),
                          false,
                        ),
                        _buildFeatureRow(
                          AppStrings.organizationDetails(_currentLanguage),
                          false,
                        ),
                        _buildFeatureRow(
                          AppStrings.brandedDownloads(_currentLanguage),
                          false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String feature, bool available) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            available ? Icons.check_circle : Icons.cancel,
            color: available ? Colors.green : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            feature,
            style: TextStyle(
              color: available ? Colors.black : Colors.grey,
              decoration: available ? null : TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}
