
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  final FirebaseAuth auth = FirebaseAuth.instance;

  bool otpSent = false;
  bool isLoading = false;

  String verificationId = '';
  ConfirmationResult? confirmationResult;

  Future<void> sendOTP() async {
    final phone = phoneController.text.trim();

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      showMessage('Please enter a valid 10-digit mobile number.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final fullPhone = '+91$phone';

      if (kIsWeb) {
        confirmationResult =
            await auth.signInWithPhoneNumber(fullPhone);
      } else {
        await auth.verifyPhoneNumber(
          phoneNumber: fullPhone,
          verificationCompleted: (PhoneAuthCredential credential) async {
            await auth.signInWithCredential(credential);
            showMessage('Login successful!');
          },
          verificationFailed: (FirebaseAuthException e) {
            showMessage(e.message ?? 'OTP verification failed.');
          },
          codeSent: (String id, int? resendToken) {
            verificationId = id;
            setState(() => otpSent = true);
            showMessage('OTP sent successfully!');
          },
          codeAutoRetrievalTimeout: (String id) {
            verificationId = id;
          },
        );
      }

      if (kIsWeb) {
        setState(() => otpSent = true);
        showMessage('OTP sent successfully!');
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Unable to send OTP.');
    } catch (e) {
      showMessage('Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> verifyOTP() async {
    final otp = otpController.text.trim();

    if (otp.length != 6) {
      showMessage('Please enter the 6-digit OTP.');
      return;
    }

    setState(() => isLoading = true);

    try {
      if (kIsWeb) {
        if (confirmationResult == null) {
          showMessage('Please request OTP again.');
          return;
        }

        await confirmationResult!.confirm(otp);
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: otp,
        );

        await auth.signInWithCredential(credential);
      }

      if (mounted) {
        showMessage('Login successful!');
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Invalid OTP.');
    } catch (e) {
      showMessage('Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.directions_car,
                  size: 65,
                  color: Color(0xFF1769AA),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Chavan Tours & Travels',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 30),

                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    prefixText: '+91 ',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),

                if (otpSent) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'Enter 6-digit OTP',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : otpSent ? verifyOTP : sendOTP,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : Text(
                            otpSent ? 'Verify OTP' : 'Send OTP',
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),

                if (otpSent)
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            setState(() {
                              otpSent = false;
                              otpController.clear();
                            });
                          },
                    child: const Text('Change Mobile Number'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
