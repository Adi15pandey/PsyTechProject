import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/app_language.dart';
import '../services/language_service.dart';
import '../utils/app_strings.dart';
import '../models/quote_category.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../utils/quote_images.dart';
import '../widgets/quote_display_widget.dart';
import 'edit_design_screen.dart';
import 'profile_screen.dart';

class MainContentScreen extends StatefulWidget {
  const MainContentScreen({super.key});

  @override
  State<MainContentScreen> createState() => _MainContentScreenState();
}

class _MainContentScreenState extends State<MainContentScreen> {
  final GlobalKey _quoteKey = GlobalKey();
  final LanguageService _languageService = LanguageService();
  QuoteCategory _selectedCategory = QuoteCategory.goodMorning;
  int _currentQuoteIndex = 0;
  UserModel? _user;
  AppLanguage _currentLanguage = AppLanguage.english;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final storageService = StorageService();
    final user = await storageService.getUser();
    final language = await _languageService.getLanguage();
    setState(() {
      _user = user;
      _currentLanguage = language;
    });
  }

  void _nextQuote() {
    setState(() {
      final maxQuotes = QuoteImages.getQuoteCountForCategory(_selectedCategory);
      _currentQuoteIndex = (_currentQuoteIndex + 1) % maxQuotes;
    });
  }

  Future<Uint8List?> _captureQuote() async {
    try {
      final RenderRepaintBoundary boundary =
          _quoteKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Future<void> _shareQuote() async {
    if (_user?.isPremium != true) {
      // Free version - share original template without branding
      try {
        final imagePath = QuoteImages.getQuoteForCategory(
          _selectedCategory,
          _currentQuoteIndex,
        );
        final ByteData data = await rootBundle.load(imagePath);
        final Uint8List bytes = data.buffer.asUint8List();
        final tempDir = await getTemporaryDirectory();
        final file = await File(
          '${tempDir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png',
        ).writeAsBytes(bytes);
        await Share.shareXFiles([XFile(file.path)]);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error sharing: $e')));
        }
      }
    } else {
      final bytes = await _captureQuote();
      if (bytes != null) {
        final tempDir = await getTemporaryDirectory();
        final file = await File(
          '${tempDir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png',
        ).writeAsBytes(bytes);
        await Share.shareXFiles([XFile(file.path)]);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to capture quote')),
          );
        }
      }
    }
  }

  void _showDownloadOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.downloadOptionsTitle(_currentLanguage)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.phone_android, color: Colors.purple),
              title: Text(AppStrings.downloadToPhone(_currentLanguage)),
              subtitle: Text(
                _currentLanguage == AppLanguage.hindi
                    ? 'गैलरी में दिखाई देगा'
                    : 'Will appear in gallery',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              onTap: () {
                Navigator.pop(context);
                _downloadToPhone();
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder, color: Colors.purple),
              title: Text(AppStrings.downloadToApp(_currentLanguage)),
              subtitle: Text(
                _currentLanguage == AppLanguage.hindi
                    ? 'ऐप के प्रोफ़ाइल में दिखाई देगा'
                    : 'Will appear in app profile',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              onTap: () {
                Navigator.pop(context);
                _downloadToApp();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<Uint8List> _getQuoteBytes() async {
    if (_user?.isPremium != true) {
      // Free version - download original template without branding
      final imagePath = QuoteImages.getQuoteForCategory(
        _selectedCategory,
        _currentQuoteIndex,
      );
      final ByteData data = await rootBundle.load(imagePath);
      return data.buffer.asUint8List();
    } else {
      // Premium - download with branding
      final capturedBytes = await _captureQuote();
      if (capturedBytes == null) {
        throw Exception('Failed to capture quote');
      }
      return capturedBytes;
    }
  }

  Future<void> _downloadToPhone() async {
    try {
      // Request photos permission
      if (Platform.isAndroid) {
        final status = await Permission.photos.status;
        if (!status.isGranted) {
          final result = await Permission.photos.request();
          if (!result.isGranted) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _currentLanguage == AppLanguage.hindi
                        ? 'गैलरी की अनुमति आवश्यक है'
                        : 'Gallery permission is required',
                  ),
                ),
              );
            }
            return;
          }
        }
      }

      final bytes = await _getQuoteBytes();

      // Save to gallery using gal package
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);

      await Gal.putImage(file.path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _currentLanguage == AppLanguage.hindi
                  ? 'फोन में सेव कर दिया गया'
                  : 'Saved to phone gallery',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _currentLanguage == AppLanguage.hindi
                  ? 'त्रुटि: $e'
                  : 'Error: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> _downloadToApp() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final downloadsDir = Directory('${directory.path}/Downloads');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      final bytes = await _getQuoteBytes();

      final file = File(
        '${downloadsDir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);

      final storageService = StorageService();
      await storageService.saveDownloadedQuote(file.path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _currentLanguage == AppLanguage.hindi
                  ? 'ऐप में सेव कर दिया गया'
                  : 'Saved to app',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _currentLanguage == AppLanguage.hindi
                  ? 'त्रुटि: $e'
                  : 'Error: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> _downloadQuote() async {
    _showDownloadOptions();
  }

  String? _getUserName() {
    if (_user == null) return null;
    return _user!.purpose == UserPurpose.personal
        ? _user!.name
        : _user!.businessName;
  }

  String? _getUserImagePath() {
    if (_user == null) return null;
    return _user!.purpose == UserPurpose.personal
        ? _user!.profileImagePath
        : _user!.logoPath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              ).then((_) => _loadUser());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category pills
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: QuoteCategory.values.length,
              itemBuilder: (context, index) {
                final category = QuoteCategory.values[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilterChip(
                    label: Text(
                      AppStrings.getCategoryLabel(
                        category.hindiLabel,
                        _currentLanguage,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = category;
                          _currentQuoteIndex = 0;
                        });
                      }
                    },
                    selectedColor: Colors.purple,
                    backgroundColor: Colors.grey.shade200,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      fontSize: 14,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    elevation: isSelected ? 4 : 1,
                  ),
                );
              },
            ),
          ),
          // Quote display area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: RepaintBoundary(
                      key: _quoteKey,
                      child: QuoteDisplayWidget(
                        quoteImagePath: QuoteImages.getQuoteForCategory(
                          _selectedCategory,
                          _currentQuoteIndex,
                        ),
                        userName: _getUserName(),
                        userImagePath: _getUserImagePath(),
                        showDate: _user?.showDate ?? true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Next button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: ElevatedButton.icon(
              onPressed: _nextQuote,
              icon: const Icon(Icons.arrow_forward, color: Colors.black),
              label: Text(
                AppStrings.nextButton(_currentLanguage),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 3,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade300, width: 1),
                ),
              ),
            ),
          ),
          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ElevatedButton.icon(
                      onPressed: _shareQuote,
                      icon: const Icon(
                        Icons.share,
                        color: Colors.black,
                        size: 20,
                      ),
                      label: Text(
                        AppStrings.shareButton(_currentLanguage),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ElevatedButton.icon(
                      onPressed: _downloadQuote,
                      icon: const Icon(
                        Icons.download,
                        color: Colors.black,
                        size: 20,
                      ),
                      label: Text(
                        AppStrings.downloadButton(_currentLanguage),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditDesignScreen(),
                          ),
                        ).then((_) => _loadUser());
                      },
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.black,
                        size: 20,
                      ),
                      label: Text(
                        AppStrings.editButton(_currentLanguage),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
