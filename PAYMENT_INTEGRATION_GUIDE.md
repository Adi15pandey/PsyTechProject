# Payment Integration Guide - Razorpay

## Quick Setup for Production

### Step 1: Razorpay Account Setup

1. **Create Account:**
   - Go to https://razorpay.com
   - Sign up for merchant account
   - Complete KYC verification

2. **Get API Keys:**
   - Go to Dashboard → Settings → API Keys
   - Get `Key ID` and `Key Secret`
   - Keep these secure (use environment variables)

---

### Step 2: Flutter Integration

#### Add Package:
```yaml
# pubspec.yaml
dependencies:
  razorpay_flutter: ^1.3.0
```

#### Update Android:
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<application>
    <activity>
        ...
    </activity>
    
    <!-- Add this -->
    <activity
        android:name="com.razorpay.CheckoutActivity"
        android:exported="true">
        <intent-filter>
            <action android:name="android.intent.action.VIEW" />
            <category android:name="android.intent.category.DEFAULT" />
            <category android:name="android.intent.category.BROWSABLE" />
            <data android:scheme="razorpay" />
        </intent-filter>
    </activity>
</application>
```

---

### Step 3: Backend API Endpoints Needed

#### 1. Create Order API
```
POST /api/payment/create-order

Request:
{
  "amount": 19900,  // ₹199 in paise
  "currency": "INR",
  "receipt": "order_receipt_123",
  "plan": "monthly"  // or "yearly"
}

Response:
{
  "success": true,
  "orderId": "order_ABC123",
  "amount": 19900,
  "currency": "INR"
}
```

#### 2. Verify Payment API
```
POST /api/payment/verify-payment

Request:
{
  "orderId": "order_ABC123",
  "paymentId": "pay_XYZ789",
  "signature": "signature_string"
}

Response:
{
  "success": true,
  "message": "Payment verified",
  "paymentId": "pay_XYZ789"
}
```

#### 3. Upgrade Premium API (after verification)
```
POST /api/user/upgrade-premium

Request:
{
  "paymentId": "pay_XYZ789",
  "plan": "monthly"
}

Response:
{
  "success": true,
  "user": {
    "isPremium": true,
    "premiumPlan": "monthly"
  }
}
```

---

### Step 4: Flutter Implementation

Create `lib/services/payment_service.dart`:

```dart
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  static const String _razorpayKey = 'YOUR_RAZORPAY_KEY_ID';
  final Razorpay _razorpay = Razorpay();
  
  String? _currentOrderId;
  String? _currentPlan;
  Function(bool success)? _onPaymentComplete;

  void initPaymentListener(Function(bool) onComplete) {
    _onPaymentComplete = onComplete;
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<void> initiatePayment(String plan, String phoneNumber) async {
    try {
      // Create order on backend
      final orderResponse = await http.post(
        Uri.parse('YOUR_BACKEND_URL/api/payment/create-order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amount': plan == 'monthly' ? 19900 : 99900,
          'currency': 'INR',
          'receipt': 'receipt_${DateTime.now().millisecondsSinceEpoch}',
          'plan': plan,
        }),
      );

      if (orderResponse.statusCode == 200) {
        final orderData = jsonDecode(orderResponse.body);
        _currentOrderId = orderData['orderId'];
        _currentPlan = plan;

        // Open Razorpay checkout
        var options = {
          'key': _razorpayKey,
          'amount': orderData['amount'],
          'name': 'Suvichar Premium',
          'description': '${plan == 'monthly' ? 'Monthly' : 'Yearly'} Premium Subscription',
          'order_id': _currentOrderId,
          'prefill': {
            'contact': phoneNumber.replaceAll('+91', ''),
            'email': 'user@example.com'
          },
          'external': {
            'wallets': ['paytm']
          }
        };

        _razorpay.open(options);
      }
    } catch (e) {
      print('Error initiating payment: $e');
      _onPaymentComplete?.call(false);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      // Verify payment on backend
      final verifyResponse = await http.post(
        Uri.parse('YOUR_BACKEND_URL/api/payment/verify-payment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'orderId': _currentOrderId,
          'paymentId': response.paymentId,
          'signature': response.signature,
        }),
      );

      if (verifyResponse.statusCode == 200) {
        // Upgrade user to premium
        final upgradeResponse = await http.post(
          Uri.parse('YOUR_BACKEND_URL/api/user/upgrade-premium'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'paymentId': response.paymentId,
            'plan': _currentPlan,
          }),
        );

        if (upgradeResponse.statusCode == 200) {
          _onPaymentComplete?.call(true);
        } else {
          _onPaymentComplete?.call(false);
        }
      } else {
        _onPaymentComplete?.call(false);
      }
    } catch (e) {
      print('Error verifying payment: $e');
      _onPaymentComplete?.call(false);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('Payment failed: ${response.message}');
    _onPaymentComplete?.call(false);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External wallet: ${response.walletName}');
  }

  void dispose() {
    _razorpay.clear();
  }
}
```

---

### Step 5: Update Upgrade Plan Screen

In `lib/screens/upgrade_plan_screen.dart`:

```dart
final _paymentService = PaymentService();

@override
void initState() {
  super.initState();
  _paymentService.initPaymentListener((success) {
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment successful! Premium activated.'),
          backgroundColor: Colors.green,
        ),
      );
      _loadUser(); // Reload user data
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  });
}

void _handleUpgrade(String plan) {
  if (_user == null) return;
  
  _paymentService.initiatePayment(plan, _user!.phoneNumber);
}
```

---

### Step 6: Backend Implementation (Node.js Example)

```javascript
const Razorpay = require('razorpay');
const crypto = require('crypto');

const razorpay = new Razorpay({
  key_id: process.env.RAZORPAY_KEY_ID,
  key_secret: process.env.RAZORPAY_KEY_SECRET,
});

// Create order
app.post('/api/payment/create-order', async (req, res) => {
  try {
    const { amount, currency, receipt, plan } = req.body;
    
    const options = {
      amount: amount,
      currency: currency || 'INR',
      receipt: receipt,
    };

    const order = await razorpay.orders.create(options);
    
    res.json({
      success: true,
      orderId: order.id,
      amount: order.amount,
      currency: order.currency,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Verify payment
app.post('/api/payment/verify-payment', (req, res) => {
  try {
    const { orderId, paymentId, signature } = req.body;
    
    const generatedSignature = crypto
      .createHmac('sha256', process.env.RAZORPAY_KEY_SECRET)
      .update(`${orderId}|${paymentId}`)
      .digest('hex');

    if (generatedSignature === signature) {
      res.json({
        success: true,
        message: 'Payment verified',
        paymentId: paymentId,
      });
    } else {
      res.status(400).json({ error: 'Invalid signature' });
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Upgrade to premium
app.post('/api/user/:phoneNumber/upgrade-premium', async (req, res) => {
  try {
    const { phoneNumber } = req.params;
    const { paymentId, plan } = req.body;
    
    // Update user in database
    await updateUserPremium(phoneNumber, plan, paymentId);
    
    res.json({
      success: true,
      message: 'Premium activated',
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});
```

---

### Step 7: Testing

#### Test Mode:
- Use Razorpay test keys
- Use test cards: https://razorpay.com/docs/payments/test-cards/
- Test all payment methods

#### Production:
- Switch to live keys
- Complete KYC verification
- Test with small amount first

---

### Important Notes:

1. **Security:**
   - Never store Razorpay secret key in app
   - Always verify payment signature on backend
   - Use HTTPS for all API calls

2. **Error Handling:**
   - Handle payment failures gracefully
   - Show user-friendly error messages
   - Log errors for debugging

3. **Refunds:**
   - Implement refund API if needed
   - Handle subscription cancellations

4. **Webhooks:**
   - Set up Razorpay webhooks for payment events
   - Handle payment.authorized, payment.captured events

---

This setup will enable real payments in your app! 💳

