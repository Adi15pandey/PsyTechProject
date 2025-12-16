import '../models/app_language.dart';

class AppStrings {
  // Welcome Screen
  static String welcomeTitle(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'सुविचार' : 'Suvichar';
  static String welcomeSubtitle(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'अपने विचार साझा करें'
      : 'Share your thoughts';
  static String phoneHint(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'मोबाइल नंबर दर्ज करें'
      : 'Enter mobile number';
  static String continueButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'जारी रखें' : 'Continue';
  static String phoneError(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'कृपया 10 अंकों का मोबाइल नंबर दर्ज करें'
      : 'Please enter 10 digit mobile number';

  // OTP Screen
  static String otpTitle(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'OTP सत्यापन' : 'OTP Verification';
  static String otpSubtitle(AppLanguage lang, String phone) =>
      lang == AppLanguage.hindi
      ? '$phone पर भेजा गया OTP दर्ज करें'
      : 'Enter OTP sent to $phone';
  static String resendText(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'फिर से भेजें' : 'Resend';
  static String resendWait(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'OTP प्राप्त नहीं हुआ? '
      : 'Didn\'t receive OTP? ';
  static String verifyButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'सत्यापित करें' : 'Verify';
  static String otpError(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'कृपया 6 अंकों का OTP दर्ज करें'
      : 'Please enter 6 digit OTP';

  // Purpose Selection
  static String purposeTitle(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'उद्देश्य चुनें' : 'Choose Purpose';
  static String purposeSubtitle(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'आप किस उद्देश्य से उपयोग कर रहे हैं?'
      : 'What is your purpose?';
  static String personalLabel(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'व्यक्तिगत' : 'Personal';
  static String businessLabel(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'व्यापार' : 'Business';
  static String purposeError(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'कृपया एक विकल्प चुनें'
      : 'Please select an option';

  // Profile Setup
  static String profileTitle(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal ? 'प्रोफ़ाइल सेटअप' : 'व्यापार प्रोफ़ाइल सेटअप')
      : (isPersonal ? 'Profile Setup' : 'Business Profile Setup');
  static String profileSubtitle(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal
            ? 'अपनी फोटो और नाम जोड़ें'
            : 'अपना लोगो और व्यापार का नाम जोड़ें')
      : (isPersonal
            ? 'Add your photo and name'
            : 'Add your logo and business name');
  static String uploadPhoto(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal ? 'फोटो अपलोड करें' : 'लोगो अपलोड करें')
      : (isPersonal ? 'Upload Photo' : 'Upload Logo');
  static String nameLabel(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal ? 'नाम' : 'व्यापार का नाम')
      : (isPersonal ? 'Name' : 'Business Name');
  static String nameHint(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal ? 'अपना नाम दर्ज करें' : 'व्यापार का नाम दर्ज करें')
      : (isPersonal ? 'Enter your name' : 'Enter business name');
  static String saveContinue(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'सहेजें और जारी रखें' : 'Save & Continue';
  static String skipLater(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'बाद में करेंगे' : 'Skip for now';
  static String nameError(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal
            ? 'कृपया अपना नाम दर्ज करें'
            : 'कृपया व्यापार का नाम दर्ज करें')
      : (isPersonal ? 'Please enter your name' : 'Please enter business name');

  // Main Screen
  static String nextButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'अगला' : 'Next';
  static String shareButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'शेयर करें' : 'Share';
  static String downloadButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'डाउनलोड' : 'Download';
  static String downloadToPhone(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'फोन में सेव करें' : 'Save to Phone';
  static String downloadToApp(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'ऐप में सेव करें' : 'Save to App';
  static String downloadOptionsTitle(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'डाउनलोड विकल्प' : 'Download Options';
  static String editButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'संपादित करें' : 'Edit';

  // Category Labels (Hindi labels stay same, English translations)
  static String getCategoryLabel(String hindiLabel, AppLanguage lang) {
    if (lang == AppLanguage.hindi) return hindiLabel;

    final Map<String, String> translations = {
      'सुप्रभात': 'Good Morning',
      'प्रेरणादायक': 'Motivational',
      'शायरी': 'Shayari',
      'धार्मिक': 'Religious',
      'प्रेम': 'Love',
      'त्योहार': 'Festival',
    };
    return translations[hindiLabel] ?? hindiLabel;
  }

  // Profile Screen
  static String profileScreenTitle(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'प्रोफ़ाइल' : 'Profile';
  static String editProfileButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'प्रोफ़ाइल संपादित करें' : 'EDIT PROFILE';
  static String downloadedQuotes(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'डाउनलोड किए गए सुविचार'
      : 'Downloaded Quotes';
  static String noDownloads(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'अभी तक कोई डाउनलोड नहीं'
      : 'No downloaded quotes yet';
  static String noName(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'नाम नहीं' : 'No Name';
  static String noBusinessName(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'व्यापार का नाम नहीं' : 'No Business Name';

  // Edit Design Screen
  static String editDesignTitle(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'डिज़ाइन संपादित करें' : 'Edit Design';
  static String saveButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'सहेजें' : 'Save';
  static String editNameLabel(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal ? 'नाम' : 'व्यापार का नाम')
      : (isPersonal ? 'Name' : 'Business Name');
  static String editNameHint(AppLanguage lang, bool isPersonal) =>
      lang == AppLanguage.hindi
      ? (isPersonal ? 'अपना नाम दर्ज करें' : 'व्यापार का नाम दर्ज करें')
      : (isPersonal ? 'Enter your name' : 'Enter business name');
  static String photoLabel(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'फोटो' : 'Photo';
  static String logoLabel(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'लोगो' : 'Logo';
  static String showDateLabel(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'दिनांक दिखाएं' : 'Show Date';
  static String aboutYourself(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'अपने बारे में' : 'About Yourself';
  static String aboutYourselfDesc(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'अपने बारे में एक पंक्ति'
      : 'One-liner about yourself';
  static String contactDetails(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'संपर्क विवरण' : 'Contact Details';
  static String contactDetailsDesc(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'फोन, ईमेल, पता' : 'Phone, Email, Address';
  static String organizationDetails(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'संगठन विवरण' : 'Organization Details';
  static String organizationDetailsDesc(AppLanguage lang) =>
      lang == AppLanguage.hindi
      ? 'पंजीकरण, जीएसटी, आदि'
      : 'Registration, GST, etc.';
  static String upgradeTitle(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'प्रीमियम में अपग्रेड करें'
      : 'Upgrade to Premium';
  static String upgradeContent(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'सभी सुविधाओं को अनलॉक करें जिसमें "अपने बारे में", संपर्क विवरण और संगठन विवरण शामिल हैं।'
      : 'Unlock all features including "About Yourself", Contact Details, and Organization Details.';
  static String cancelButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'रद्द करें' : 'Cancel';
  static String upgradeButton(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'अपग्रेड करें' : 'Upgrade';

  // Profile Setup - Additional strings
  static String galleryPermissionError(AppLanguage lang) =>
      lang == AppLanguage.hindi
      ? 'कृपया गैलरी की अनुमति दें'
      : 'Please grant gallery permission';
  static String cameraPermissionError(AppLanguage lang) =>
      lang == AppLanguage.hindi
      ? 'कृपया कैमरा की अनुमति दें'
      : 'Please grant camera permission';
  static String chooseImage(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'छवि चुनें' : 'Choose Image';
  static String chooseFromGallery(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'गैलरी से चुनें' : 'Choose from Gallery';
  static String takeFromCamera(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'कैमरा से लें' : 'Take from Camera';

  // Upgrade Plan Screen
  static String premiumPreview(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'प्रीमियम पूर्वावलोकन' : 'Premium Preview';
  static String chooseYourPlan(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'अपनी योजना चुनें' : 'Choose Your Plan';
  static String monthlyPlan(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'मासिक' : 'Monthly';
  static String yearlyPlan(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'वार्षिक' : 'Yearly';
  static String bestValue(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'सर्वोत्तम मूल्य' : 'BEST VALUE';
  static String perfectForTrying(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'आज़माने के लिए उत्तम'
      : 'Perfect for trying out';
  static String saveAmount(AppLanguage lang) => lang == AppLanguage.hindi
      ? 'प्रति वर्ष ₹1,389 बचाएं'
      : 'Save ₹1,389 per year';
  static String freeVersion(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'मुफ्त संस्करण' : 'Free Version';
  static String shareQuotes(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'सुविचार साझा करें' : 'Share quotes';
  static String downloadQuotesNoBranding(AppLanguage lang) =>
      lang == AppLanguage.hindi
      ? 'सुविचार डाउनलोड करें (बिना ब्रांडिंग)'
      : 'Download quotes (without branding)';
  static String basicCustomization(AppLanguage lang) =>
      lang == AppLanguage.hindi
      ? 'बुनियादी नाम और फोटो अनुकूलन'
      : 'Basic name and photo customization';
  static String brandedDownloads(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'ब्रांडेड डाउनलोड' : 'Branded downloads';
  static String paymentComingSoon(AppLanguage lang, String plan) =>
      lang == AppLanguage.hindi
      ? '$plan योजना के लिए भुगतान प्रवाह जल्द ही आ रहा है'
      : 'Payment flow coming soon for $plan plan';
  static String yourName(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'आपका नाम' : 'Your Name';
  static String businessNamePlaceholder(AppLanguage lang) =>
      lang == AppLanguage.hindi ? 'व्यापार का नाम' : 'Business Name';
}
