# Suvichar - Quote Sharing App
## Complete Feature List

### App Overview
Suvichar is a Flutter-based quote-sharing mobile application designed for tier 2-3 Indian markets. The app allows users to create personalized "Suvichar" (quotes) with their photo, name, and business details, and share branded content on WhatsApp and social media platforms.

---

## Core Features

### 1. **Bilingual Support (English/Hindi)**
- Language selection on first launch
- Complete UI available in both English and Hindi
- Dynamic language switching throughout the app
- All text, labels, and messages localized

### 2. **User Authentication Flow**

#### 2.1 Welcome Screen
- Phone number input with country code picker
- Default country code: +91 (India)
- 10-digit mobile number validation
- Clean, user-friendly interface

#### 2.2 OTP Verification
- 6-digit OTP input with auto-focus
- Mock OTP verification (any 6-digit code works for MVP)
- Resend OTP functionality with 60-second timer
- Timer countdown display

#### 2.3 Purpose Selection
- Choice between PERSONAL and BUSINESS profiles
- Visual card-based selection interface
- Clear differentiation between personal and business use cases

#### 2.4 Profile Setup
- **Personal Profile:**
  - Photo upload (camera or gallery)
  - Name input
  
- **Business Profile:**
  - Logo upload (camera or gallery)
  - Business name input

- Skip option to proceed without setup
- Permission handling for camera and gallery access

### 3. **Main Content Screen**

#### 3.1 Quote Categories
Six categories with Hindi labels:
- सुप्रभात (Good Morning)
- प्रेरणादायक (Motivational)
- शायरी (Shayari)
- धार्मिक (Religious)
- प्रेम (Love)
- त्योहार (Festival)

- Category-based filtering
- Horizontal scrollable category pills
- Visual selection indicator

#### 3.2 Quote Display
- 20 pre-loaded quote templates
- Category-wise quote distribution
- Next button to cycle through quotes
- Full-screen quote preview (9:16 aspect ratio)
- Premium branding overlay with:
  - User's name (draggable positioning)
  - User's photo in circular frame (64x64px)
  - Animated pulsing glow effect on photo
  - Date badge (top-left, Hindi date format)

#### 3.3 Share Functionality
- Share quotes directly to WhatsApp/social media
- Free version: Shares original template without branding
- Premium version: Shares branded quotes with user details
- One-tap sharing via native share sheet

#### 3.4 Download Functionality
**Two Download Options:**
1. **Save to Phone Gallery:**
   - Direct save to device gallery
   - Accessible from phone's photos app
   - Requires gallery permissions

2. **Save to App:**
   - Saves to app's internal storage
   - Visible in Profile screen
   - No additional permissions needed

- Free version: Downloads without user branding
- Premium version: Downloads with full branding

#### 3.5 Edit Design
- Quick access to design customization
- Navigate to Edit Design screen

### 4. **Profile Screen**
- Display user profile photo/logo
- Display user name/business name
- Display phone number
- EDIT PROFILE button
- Downloaded quotes grid view:
  - Shows all quotes saved to app
  - 2-column grid layout
  - Empty state message when no downloads

### 5. **Edit Design Screen**
- Personal and Business tabs
- **Editable Fields:**
  - Name/Business Name input
  - Photo/Logo upload (camera or gallery)
  - Show Date toggle switch

- **Premium Locked Fields (with 🔒 icon):**
  - About Yourself (one-liner)
  - Contact Details (Phone, Email, Address)
  - Organization Details (Registration, GST, etc.)
  
- Tapping locked fields shows upgrade modal
- Save button to update profile
- Returns to Main Screen after saving

### 6. **Premium Subscription (Upgrade Plan Screen)**
- Premium preview with user photo and name
- **Subscription Plans:**
  - Monthly: ₹199/month
  - Yearly: ₹999/year (₹83/month equivalent)
  - "BEST VALUE" badge on yearly plan
  - Savings display (₹1,389 per year)

- **Free Version Features:**
  - ✓ Share quotes
  - ✓ Download quotes (without branding)
  - ✓ Basic name and photo customization
  - ✗ About Yourself field
  - ✗ Contact Details
  - ✗ Organization Details
  - ✗ Branded downloads

- Payment flow placeholder (UI only)
- Toast notification: "Payment flow coming soon"

### 7. **Visual Design Features**

#### 7.1 Key Visual Signatures
- **Circular Photo Frame:**
  - 64x64px size
  - Positioned bottom-left on quotes
  - White border (3px)
  - Animated pulsing glow effect
  - Purple and white glow colors

- **Date Badge:**
  - Top-left positioning
  - Purple rounded rectangle
  - Hindi date format (e.g., "17 नवंबर")
  - White text with shadow

- **Name Overlay:**
  - Draggable positioning
  - White semi-transparent background
  - Black bold text (26px)
  - Rounded corners with shadow

#### 7.2 UI/UX Enhancements
- Vibrant color scheme (Purple theme)
- Gradient backgrounds
- Large, readable text (optimized for tier 2-3 users)
- Clear visual hierarchy
- Smooth animations
- Shadow effects and elevation
- Rounded corners and modern design

### 8. **Technical Features**

#### 8.1 Data Management
- Local storage using SharedPreferences
- User data persistence
- Downloaded quotes tracking
- Language preference storage

#### 8.2 Permissions
- Camera permission
- Gallery/Photos permission
- Storage permission (Android)
- Permission request handling with user-friendly messages

#### 8.3 Image Handling
- Image picker (camera and gallery)
- Image compression and optimization
- Image overlay and composition
- Screenshot/capture functionality using RepaintBoundary

#### 8.4 Date Formatting
- Hindi date format support
- Dynamic date display
- "Day Month" format (e.g., "17 नवंबर")

### 9. **Platform Support**
- Android (Primary platform)
- iOS (Configured)
- Responsive design
- Material Design 3

### 10. **User Flow Summary**

1. **First Launch:**
   - Language Selection → Welcome Screen → OTP → Purpose Selection → Profile Setup → Main Screen

2. **Subsequent Launches:**
   - Splash Screen → Main Screen (if logged in)
   - Or → Language Selection (if not logged in)

3. **Main App Flow:**
   - Browse quotes by category
   - Share/Download quotes
   - Edit profile/design
   - View downloaded quotes
   - Upgrade to premium

---

## Monetization Model
- **Monthly Plan:** ₹199/month
- **Yearly Plan:** ₹999/year (₹83/month)
- Freemium model with premium features locked

---

## Target Audience
- Tier 2-3 Indian users
- Hindi and English speaking users
- Personal and business users
- Social media content creators

---

## Technical Stack
- **Framework:** Flutter (Dart)
- **State Management:** StatefulWidget
- **Storage:** SharedPreferences
- **Image Handling:** image_picker, gal
- **Sharing:** share_plus
- **Permissions:** permission_handler
- **Localization:** Custom AppStrings utility

---

## App Version
- Version: 1.0.0+1
- Flutter SDK: ^3.10.0
- Status: MVP Complete

---

## Notes for Development/Deployment
- Mock OTP verification (any 6-digit code)
- Payment integration pending (UI ready)
- 20 quote templates included
- All screens fully functional
- Code cleaned and formatted
- Ready for testing and deployment

