import 'package:catering_management_app/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'resetpasssheet.dart';

class AuthBottomSheet extends StatefulWidget {
  @override
  _AuthBottomSheetState createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends State<AuthBottomSheet> {
  // Track which form to show
  bool isLogin = true;
  bool isLoading = false;

  // Form key for validation
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String errorMessage = '';

  void toggleForm() {
    setState(() {
      isLogin = !isLogin;
    });
  }

  void register() async {
    try {
      await authService.value.registerUser(
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      // Auto-login after successful registration
      await authService.value.loginUser(
        email: _emailController.text,
        password: _passwordController.text,
      );
      popPage(); // Close the sheet after successful login
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'There was an error during registration.';
      });
    } catch (e) {
      setState(() {
        errorMessage = 'An unexpected error occurred.';
      });
    }
  }

  void login() async {
    try {
      await authService.value.loginUser(
        email: _emailController.text,
        password: _passwordController.text,
      );
      popPage();
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'Login failed.';
      });
    }
  }

  void popPage() {
    Navigator.pop(context);
  }

  void _signInWithGoogle() async {
    print('Google Sign-In button tapped');
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      print('Calling signInWithGoogle...');
      final userCredential = await authService.value.signInWithGoogle();
      print('Google Sign-In result: $userCredential');
      if (userCredential != null) {
        print('User credential received, closing sheet');
        popPage();
      } else {
        setState(() {
          errorMessage = 'Google Sign-In was cancelled by user';
          isLoading = false;
        });
      }
    } catch (e) {
      print('Google Sign-In exception: $e');
      setState(() {
        errorMessage = 'Google Sign-In error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void _signInWithFacebook() async {
    print('Facebook Sign-In button tapped');
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      print('Calling signInWithFacebook...');
      final userCredential = await authService.value.signInWithFacebook();
      print('Facebook Sign-In result: $userCredential');
      if (userCredential != null) {
        print('User credential received, closing sheet');
        popPage();
      } else {
        setState(() {
          errorMessage = 'Facebook Sign-In was cancelled or failed';
          isLoading = false;
        });
      }
    } catch (e) {
      print('Facebook Sign-In error: $e');
      setState(() {
        errorMessage = 'Facebook Sign-In failed: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use MediaQuery to handle keyboard pushing the sheet up
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min, // Sheet only takes required space
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Text(
                  isLogin ? "Or, login with" : "Or, register with email",
                ),
              ),
              const SizedBox(height: 20),

              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _socialIcon(
                      FontAwesomeIcons.google,
                      Colors.red,
                      () => _signInWithGoogle(),
                    ),
                    _socialIcon(
                      FontAwesomeIcons.facebook,
                      Colors.blue,
                      () => _signInWithFacebook(),
                    ),
                  ],
                ),
              Text(
                isLogin ? "Login" : "Sign up",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Show "Username" field ONLY if NOT in login mode
              if (!isLogin) ...[
                TextFormField(
                  controller: _usernameController,
                  decoration: InputDecoration(labelText: 'Username'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a username';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
              ],

              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email address'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),
              Text(errorMessage, style: TextStyle(color: Colors.red)),
              const SizedBox(height: 10),
              if (isLogin) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => ResetPassSheet(),
                      );
                    },
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 15),

              // Main Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      //login
                      if (isLogin) {
                        login();
                      }
                      //register
                      else {
                        register();
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  child: Text(isLogin ? "Login" : "Sign up"),
                ),
              ),

              // Toggle Link
              Center(
                child: TextButton(
                  onPressed: toggleForm,
                  child: Text(
                    isLogin
                        ? "Haven't account? Register now"
                        : "Already have an account? Login",
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _socialIcon(IconData icon, Color iconColor, VoidCallback onTap) {
  return Container(
    width: 90,
    height: 60,
    decoration: BoxDecoration(
      color: Colors.grey[100],
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey[300]!),
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Center(child: FaIcon(icon, color: iconColor, size: 28)),
      ),
    ),
  );
}
