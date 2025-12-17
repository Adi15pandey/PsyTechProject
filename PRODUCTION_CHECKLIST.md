# Production-Ready Checklist for Play Store

## 🚀 Pre-Launch Checklist

### 1. **Payment Integration** 💳

#### Choose Payment Gateway:
- **Razorpay** (Recommended for India)
- **Paytm**
- **Stripe** (International)

#### Implementation Steps:

**A. Setup Razorpay:**
1. Create account: https://razorpay.com
2. Get API keys (Test & Live)
3. Add to backend environment variables
4. Create checkout API endpoint

**B. Backend API Needed:**
```
POST /api/payment/create-order
POST /api/payment/verify-payment
POST /api/user/upgrade-premium (after payment verified)
```

**C. Flutter Integration:**
- Add package: `razorpay_flutter: ^1.3.0`
- Integrate Razorpay SDK
- Handle payment callbacks
- Update premium status after successful payment

**D. Test Payment Flow:**
- [ ] Test with test credentials
- [ ] Test all payment methods (Card, UPI, Net Banking)
- [ ] Verify premium upgrade after payment
- [ ] Handle payment failures

---

### 2. **Real OTP Integration** 📱

#### Replace Mock OTP:

**Option A: Firebase Authentication (Recommended)**
- Already set up if using Firebase
- Free tier: 10K verifications/month
- Easy integration
- Built-in phone verification

**Option B: SMS Gateway**
- MSG91 (India - ₹0.10-0.20 per SMS)
- Twilio (International - $0.0075 per SMS)

**Implementation:**
- [ ] Remove mock OTP code
- [ ] Integrate Firebase Auth or SMS service
- [ ] Test OTP send/receive
- [ ] Handle OTP expiry
- [ ] Handle wrong OTP attempts

---

### 3. **Backend Setup** 🔧

#### Required Backend Services:
- [ ] User authentication API
- [ ] User profile CRUD APIs
- [ ] Payment processing APIs
- [ ] Image upload to cloud storage
- [ ] Database setup (Firestore/PostgreSQL/MongoDB)

#### Backend Checklist:
- [ ] Production database configured
- [ ] Cloud storage for images (S3/Firebase Storage)
- [ ] API endpoints secured (HTTPS)
- [ ] Rate limiting implemented
- [ ] Error logging setup
- [ ] Backup system in place

---

### 4. **Security Improvements** 🔒

#### Required:
- [ ] Use HTTPS for all API calls
- [ ] Implement JWT token authentication
- [ ] Secure token storage (use flutter_secure_storage)
- [ ] Input validation on all fields
- [ ] SQL injection prevention (if using SQL)
- [ ] Rate limiting on OTP requests
- [ ] Remove debug logs from production build

#### Code Security:
- [ ] No hardcoded API keys
- [ ] Use environment variables for config
- [ ] Enable ProGuard/R8 for Android
- [ ] Code obfuscation enabled

---

### 5. **Firebase Setup (If Using)** 🔥

#### Required:
- [ ] Create production Firebase project
- [ ] Enable Authentication → Phone provider
- [ ] Enable Firestore Database
- [ ] Enable Firebase Storage (for images)
- [ ] Set up security rules
- [ ] Add SHA-1 fingerprint for Android
- [ ] Configure billing (if needed)

#### Files to Update:
- [ ] `android/app/google-services.json` (production)
- [ ] `ios/Runner/GoogleService-Info.plist` (production)

---

### 6. **App Configuration** ⚙️

#### Update App Details:

**A. Package Name:**
```gradle
// android/app/build.gradle.kts
applicationId = "com.yourcompany.suvichar" // Change from com.example
```

**B. App Version:**
```yaml
# pubspec.yaml
version: 1.0.0+1  # version+buildNumber
```

**C. App Name & Icons:**
- [ ] Create app icon (1024x1024)
- [ ] Update app name in AndroidManifest.xml
- [ ] Create feature graphics for Play Store

**D. Permissions:**
- [ ] Review all permissions in AndroidManifest.xml
- [ ] Add permission descriptions
- [ ] Request permissions at runtime

---

### 7. **Play Store Requirements** 📱

#### Store Listing:
- [ ] App title (max 50 characters)
- [ ] Short description (max 80 characters)
- [ ] Full description (max 4000 characters)
- [ ] Screenshots (at least 2, max 8)
- [ ] Feature graphic (1024x500)
- [ ] App icon (512x512)
- [ ] Promotional video (optional)

#### Content Rating:
- [ ] Complete content rating questionnaire
- [ ] Get rating certificate

#### Privacy Policy:
- [ ] Create privacy policy (required for payment apps)
- [ ] Host on website
- [ ] Add link in Play Console

#### Terms of Service:
- [ ] Create terms of service
- [ ] Add link in app settings

---

### 8. **Testing** ✅

#### Functional Testing:
- [ ] Test all user flows
- [ ] Test on different Android versions (8.0+)
- [ ] Test on different screen sizes
- [ ] Test offline functionality
- [ ] Test with slow internet connection
- [ ] Test payment flow end-to-end
- [ ] Test OTP verification
- [ ] Test image uploads

#### Device Testing:
- [ ] Test on at least 3-5 real devices
- [ ] Test on different brands (Samsung, Xiaomi, etc.)
- [ ] Test on low-end devices

#### Performance Testing:
- [ ] App startup time (< 3 seconds)
- [ ] Memory usage (check for leaks)
- [ ] Battery consumption
- [ ] Network usage optimization

---

### 9. **Analytics & Crash Reporting** 📊

#### Setup Analytics:
- [ ] Integrate Firebase Analytics
- [ ] Track key events (signups, payments, downloads)
- [ ] Track user behavior

#### Crash Reporting:
- [ ] Integrate Firebase Crashlytics
- [ ] Or use Sentry
- [ ] Test crash reporting

---

### 10. **Build Configuration** 🔨

#### Release Build:

**A. Update build.gradle:**
```kotlin
// android/app/build.gradle.kts
signingConfigs {
    create("release") {
        storeFile = file("keystore.jks")
        storePassword = "your-password"
        keyAlias = "your-key-alias"
        keyPassword = "your-key-password"
    }
}

buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
        minifyEnabled = true
        shrinkResources = true
    }
}
```

**B. Create Keystore:**
```bash
keytool -genkey -v -keystore keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias your-key-alias
```

**C. Create key.properties:**
```
storePassword=your-password
keyPassword=your-key-password
keyAlias=your-key-alias
storeFile=keystore.jks
```

**D. Build Release APK:**
```bash
flutter build appbundle --release
```

---

### 11. **Code Cleanup** 🧹

#### Before Production:
- [ ] Remove all console.log/debug prints
- [ ] Remove test data
- [ ] Remove commented code
- [ ] Update app strings (no placeholders)
- [ ] Remove unused dependencies
- [ ] Code formatting (run `dart format lib/`)
- [ ] Run `flutter analyze` and fix issues
- [ ] Remove debug mode flags

---

### 12. **Performance Optimization** ⚡

#### Optimization Checklist:
- [ ] Optimize images (compress quote images)
- [ ] Enable image caching
- [ ] Lazy load images
- [ ] Reduce app size
- [ ] Optimize database queries
- [ ] Implement pagination if needed
- [ ] Cache API responses where appropriate

---

### 13. **Legal Requirements** ⚖️

#### Required Documents:
- [ ] Privacy Policy (required)
- [ ] Terms of Service (recommended)
- [ ] Refund Policy (for payments)
- [ ] Data Protection compliance (GDPR if serving EU)

#### Content:
- [ ] No copyrighted content without permission
- [ ] All images are original or licensed
- [ ] No misleading claims

---

### 14. **Payment-Specific Requirements** 💰

#### Payment Gateway Setup:
- [ ] Complete merchant verification
- [ ] Set up webhooks for payment callbacks
- [ ] Implement refund mechanism
- [ ] Set up invoice generation
- [ ] Tax calculation (if applicable)

#### Subscription Management:
- [ ] Track subscription expiry
- [ ] Handle subscription renewals
- [ ] Handle subscription cancellations
- [ ] Prorate upgrades/downgrades

---

### 15. **Backend Production Setup** 🖥️

#### Server Requirements:
- [ ] Production server (AWS, Google Cloud, etc.)
- [ ] SSL certificate (HTTPS)
- [ ] Domain name
- [ ] Database backups automated
- [ ] Monitoring setup
- [ ] Error alerting

#### API Security:
- [ ] API rate limiting
- [ ] Input validation
- [ ] SQL injection prevention
- [ ] CORS configuration
- [ ] API versioning

---

### 16. **Pre-Launch Testing** 🧪

#### Beta Testing:
- [ ] Create closed beta test group
- [ ] Upload to Play Console internal testing
- [ ] Test with real users
- [ ] Collect feedback
- [ ] Fix critical bugs

#### Checklist:
- [ ] No crashes in normal usage
- [ ] All features working
- [ ] Payment flow tested
- [ ] OTP working correctly
- [ ] Images loading properly
- [ ] App works offline (where intended)

---

### 17. **Play Console Setup** 📲

#### Account Setup:
- [ ] Create Google Play Developer account ($25 one-time)
- [ ] Complete developer profile
- [ ] Set up merchant account (for payments)

#### App Setup:
- [ ] Create new app in Play Console
- [ ] Complete store listing
- [ ] Upload app bundle
- [ ] Set up pricing (free with in-app purchases)
- [ ] Configure in-app products (premium plans)
- [ ] Set content rating
- [ ] Complete store listing

---

### 18. **In-App Products Configuration** 💳

#### In Play Console:
- [ ] Create subscription product: "Monthly Premium" (₹199/month)
- [ ] Create subscription product: "Yearly Premium" (₹999/year)
- [ ] Set billing periods
- [ ] Set free trial (optional)
- [ ] Set grace period for failed payments

#### Flutter Integration:
- [ ] Add `in_app_purchase` package
- [ ] Implement subscription purchase flow
- [ ] Handle subscription status
- [ ] Sync with backend

---

## Priority Order for Implementation

### Phase 1: Critical (Must Have)
1. ✅ Real OTP integration (Firebase Auth or SMS)
2. ✅ Payment integration (Razorpay/Paytm)
3. ✅ Backend APIs (if not using Firebase)
4. ✅ App signing & release build
5. ✅ Privacy policy

### Phase 2: Important
6. ✅ Security improvements
7. ✅ Analytics & crash reporting
8. ✅ Testing on multiple devices
9. ✅ Play Store assets (screenshots, descriptions)

### Phase 3: Nice to Have
10. ✅ Performance optimization
11. ✅ Advanced analytics
12. ✅ A/B testing setup

---

## Quick Start Guide

### 1. Payment Integration (Razorpay):

```yaml
# pubspec.yaml
dependencies:
  razorpay_flutter: ^1.3.0
```

```dart
// Example implementation
import 'package:razorpay_flutter/razorpay_flutter.dart';

final _razorpay = Razorpay();
_razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
_razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);

_razorpay.open({
  'key': 'YOUR_KEY',
  'amount': 19900, // ₹199 in paise
  'name': 'Suvichar Premium',
  'description': 'Monthly Premium Subscription',
  'prefill': {'contact': phoneNumber, 'email': email}
});
```

### 2. Firebase Auth Integration:

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
```

### 3. Release Build:

```bash
# Create keystore
keytool -genkey -v -keystore keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias suvichar

# Build release
flutter build appbundle --release
```

---

## Timeline Estimate

- **Payment Integration:** 2-3 days
- **Real OTP:** 1-2 days (if Firebase) or 2-3 days (SMS gateway)
- **Backend Setup:** 3-5 days (if new backend)
- **Testing & Bug Fixes:** 3-5 days
- **Play Store Setup:** 1-2 days
- **Total:** ~2-3 weeks for production-ready app

---

## Cost Estimate

- **Google Play Developer Account:** $25 (one-time)
- **Payment Gateway:** ~2-3% transaction fee
- **SMS Service (if not Firebase):** ₹0.10-0.20 per OTP
- **Backend Hosting:** $5-20/month (AWS/Google Cloud)
- **Firebase (if using):** Free tier usually sufficient for MVP

---

## Final Checklist Before Upload

- [ ] All features working
- [ ] Payment tested and working
- [ ] OTP working correctly
- [ ] No crashes
- [ ] Release build created
- [ ] App signed
- [ ] Store listing complete
- [ ] Privacy policy added
- [ ] Screenshots uploaded
- [ ] Content rating completed
- [ ] In-app products configured
- [ ] Beta tested with real users

---

## Support Email

Make sure you have:
- [ ] Support email address
- [ ] Support email added in Play Console
- [ ] Support email displayed in app (Settings/About)

---

Good luck with your launch! 🚀

