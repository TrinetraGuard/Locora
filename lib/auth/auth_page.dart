import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:locora/widgets/navbar.dart';
import 'package:lottie/lottie.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _loading = false;
  bool _showWelcome = false;
  String _userName = "";

  Future<UserCredential?> signInWithGoogle() async {
    try {
      setState(() => _loading = true);

      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _loading = false);
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      final user = userCredential.user;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': user.displayName,
          'email': user.email,
          'profilePic': user.photoURL,
          'appName': 'Locora',
          'lastLogin': DateTime.now(),
        }, SetOptions(merge: true));

        // Save user name for welcome screen
        setState(() {
          _userName = user.displayName ?? "User";
          _loading = false;
          _showWelcome = true;
        });

        // Redirect after short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NavBar()),
            );
          }
        });
      }

      return userCredential;
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => _loading = false);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _showWelcome
          ? _buildWelcomeScreen()
          : Stack(
              children: [
                // Clean White Background
                Container(color: Colors.white),

                // Main Content
                Center(
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.black87)
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Top Lottie animation
                              Lottie.asset(
                                'assets/animations/login.json',
                                height: 220,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 24),

                              // App Title
                              Text(
                                "Locora",
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 10),

                              Text(
                                "Stay connected anywhere 🌍",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 45),

                              // Google Sign-In Button
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 55),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 4,
                                ),
                                icon: Image.asset(
                                  'assets/icons/google.webp',
                                  height: 26,
                                  width: 26,
                                ),
                                label: const Text(
                                  "Continue with Google",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: signInWithGoogle,
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  /// Welcome screen with typing animation & user's name
  Widget _buildWelcomeScreen() {
    return Container(
      color: Colors.white,
      alignment: Alignment.center,
      child: DefaultTextStyle(
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        child: AnimatedTextKit(
          totalRepeatCount: 1,
          animatedTexts: [
            TypewriterAnimatedText(
              "Heyy, $_userName 👋",
              speed: const Duration(milliseconds: 100),
            ),
          ],
        ),
      ),
    );
  }
}
