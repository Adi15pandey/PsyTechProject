# Feature Implementation Checklist

## ✅ 1. Sign-Up Flow (Required)

### Welcome Screen
- ✅ Phone number input with +91 default (country_code_picker)
- ✅ Hindi labels/UI elements

### OTP Verification
- ✅ 6-digit OTP input (6 separate text fields)
- ✅ Timer (60 seconds countdown)
- ✅ Resend option (enabled after timer expires)
- ✅ Mock OTP flow (any 6-digit code works)

### Purpose Selection
- ✅ PERSONAL vs BUSINESS card selection
- ✅ Visual card design with icons
- ✅ Hindi labels

### Profile Setup
- ✅ If PERSONAL: Upload photo + enter name
- ✅ If BUSINESS: Upload logo + enter business name
- ✅ Camera/Gallery permissions handled
- ✅ Image picker functionality
- ✅ Skip to Main Screen option ("बाद में करेंगे")

---

## ✅ 2. Main Content Screen (Required)

### Top Section
- ✅ Profile icon (top-right) → navigates to Profile Screen

### Category Pills
- ✅ Good Morning (सुप्रभात)
- ✅ Motivational (प्रेरणादायक)
- ✅ Shayari (शायरी)
- ✅ Religious (धार्मिक)
- ✅ Love (प्रेम)
- ✅ Festival (त्योहार)
- ✅ All with Hindi labels
- ✅ Selection state (purple background)

### Content Area
- ✅ Display 1 quote template at a time
- ✅ User's name overlaid on template (center-top with semi-transparent background)
- ✅ User's photo in bottom-left circular frame (64x64px)
- ✅ **Animated pulsing glow effect** on photo frame
- ✅ Date badge (top-left, purple rounded rectangle)
- ✅ Date format: "17 नवंबर" style (day + Hindi month name)

### Navigation
- ✅ "Next" button below content to cycle through quotes

### Action Buttons
- ✅ Share button (green)
- ✅ Download button (blue)
- ✅ EDIT button (orange) → navigates to Edit Design Screen
- ✅ Free version: Share/Download without user branding (original template)
- ✅ Premium version: Share/Download with user branding (screenshot with overlays)

---

## ✅ 3. Edit Design Screen (Required)

### Tabs
- ✅ PERSONAL tab
- ✅ BUSINESS tab

### Editable Fields
- ✅ Name input (always editable)
- ✅ Photo upload (always available, camera/gallery)
- ✅ Show Date toggle switch

### Locked Fields (Premium Only)
- ✅ "About Yourself" one-liner (🔒 icon)
- ✅ Contact Details (🔒 icon)
- ✅ Organization Details (🔒 icon, BUSINESS tab only)
- ✅ Tap locked field → Shows "Upgrade to Premium" modal
- ✅ Modal has button to navigate to Upgrade Plan Screen

### Save Functionality
- ✅ "Save" button at bottom
- ✅ Returns to Main Screen with updated content
- ✅ Persists changes using SharedPreferences

---

## ✅ 4. Upgrade Plan Screen (Required - UI Only)

### Premium Preview
- ✅ Mock photo + styled name display
- ✅ Gradient background (purple)

### Plan Cards
- ✅ Monthly: ₹199/month (purple border)
- ✅ Yearly: ₹999/year (green border, "BEST VALUE" badge)
- ✅ Yearly shows ₹83/month equivalent (strikethrough price)
- ✅ "Save ₹1,389 per year" message

### Free Version Section
- ✅ Shows limited features list
- ✅ Checkmarks for available features
- ✅ X marks for locked features

### Payment Flow
- ✅ Tap plan → Shows "Payment flow coming soon" toast/SnackBar
- ✅ No actual payment integration (as specified)

---

## ✅ 5. Profile Screen (Basic)

### Display
- ✅ Profile photo (circular avatar, 120px radius)
- ✅ Name (or business name)
- ✅ Phone number

### Actions
- ✅ "EDIT PROFILE" button → navigates to Edit Design Screen

### Downloaded Quotes Grid
- ✅ Grid layout (2 columns, 9:16 aspect ratio)
- ✅ Shows downloaded quotes from storage
- ✅ Empty state with icon and message
- ✅ Quotes persisted using SharedPreferences

---

## ✅ Technical Requirements

### Platform
- ✅ Flutter (Android supported)
- ✅ Android permissions configured (Camera, Storage, Internet)

### Backend/Storage
- ✅ Mock API responses (OTP accepts any 6-digit code)
- ✅ Local storage using SharedPreferences
- ✅ User data persistence
- ✅ Downloaded quotes persistence

### OTP
- ✅ Mock OTP flow (any 6-digit code works)
- ✅ Timer functionality
- ✅ Resend option

### Image Overlay
- ✅ Shows user photo + name on quote templates
- ✅ Photo: 64x64px circular frame, bottom-left
- ✅ Name: Overlaid center-top with semi-transparent background
- ✅ Date badge: Top-left, purple rounded rectangle

### Permissions
- ✅ Camera permission handling
- ✅ Gallery permission handling
- ✅ Permission request dialogs

### Responsive
- ✅ Android support properly configured
- ✅ Layout adapts to screen size

### Assets
- ✅ 20 quote template images loaded from assets
- ✅ Images stored in: `assets/images/templates/Quote JPEGS/`

---

## ✅ Design Requirements

### Key Visual Signature
- ✅ Circular photo frame (64x64px) bottom-left on quotes
- ✅ **Animated pulsing glow effect** on photo frame (2-second animation cycle)
- ✅ Date badge top-left (purple rounded rectangle with white text)

---

## 🎨 Additional Features Implemented

- ✅ Splash screen with logo
- ✅ Navigation routing (checks login status)
- ✅ State management (local storage)
- ✅ Screenshot functionality for premium downloads
- ✅ Share functionality (WhatsApp/social media ready)
- ✅ Image caching and optimization
- ✅ Error handling and user feedback (SnackBars)

---

## 📱 Ready to Test

The app is fully functional and ready for testing. All core features from the PRD are implemented.

### To Run:
```bash
cd PsyTechProject
flutter run
```

### Test Flow:
1. Enter phone number → OTP screen
2. Enter any 6-digit OTP → Purpose selection
3. Select PERSONAL or BUSINESS → Profile setup
4. Upload photo & enter name → Main screen
5. View quotes with overlays → Edit/Share/Download
6. Test premium features (locked fields) → Upgrade screen

