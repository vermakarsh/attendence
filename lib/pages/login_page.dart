import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        context.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 900;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isDesktop ? 48 : isTablet ? 32 : 24),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 500 : isTablet ? 450 : double.infinity,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo Section
                  Container(
                    width: isDesktop ? 140 : isTablet ? 130 : 120,
                    height: isDesktop ? 140 : isTablet ? 130 : 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0A192F).withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(8),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        width: isDesktop ? 124 : isTablet ? 114 : 104,
                        height: isDesktop ? 124 : isTablet ? 114 : 104,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('Error loading image: $error');
                          return Icon(
                            Icons.image,
                            size: isDesktop ? 70 : isTablet ? 65 : 60,
                            color: const Color(0xFF0A192F),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: isDesktop ? 40 : isTablet ? 36 : 32),

                  // Login Form Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isDesktop ? 24 : 20),
                      border: Border.all(color: const Color(0xFFD9DCE3), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isDesktop ? 40 : isTablet ? 36 : 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Welcome Back',
                              style: TextStyle(
                                fontSize: isDesktop ? 28 : isTablet ? 26 : 24,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2B3544),
                              ),
                            ),
                            SizedBox(height: isTablet ? 12 : 8),
                            Text(
                              'Sign in to continue to your account',
                              style: TextStyle(
                                fontSize: isDesktop ? 16 : isTablet ? 15 : 14,
                                color: const Color(0xFF7D8897),
                              ),
                            ),
                            SizedBox(height: isDesktop ? 40 : isTablet ? 36 : 32),
                            
                            // Email Field
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Email Address',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 16 : isTablet ? 15 : 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2B3544),
                                  ),
                                ),
                                SizedBox(height: isTablet ? 12 : 8),
                                TextFormField(
                                  controller: _emailController,
                                  decoration: InputDecoration(
                                    hintText: 'Enter your email',
                                    hintStyle: TextStyle(
                                      color: const Color(0xFF7D8897),
                                      fontSize: isDesktop ? 16 : isTablet ? 15 : 14,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      color: const Color(0xFF0A192F),
                                      size: isDesktop ? 24 : isTablet ? 22 : 20,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF0F4F8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD9DCE3),
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD9DCE3),
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF0A192F),
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE84545),
                                        width: 1,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: isDesktop ? 20 : isTablet ? 18 : 16,
                                      vertical: isDesktop ? 20 : isTablet ? 18 : 16,
                                    ),
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(
                                    fontSize: isDesktop ? 17 : isTablet ? 16 : 15,
                                    color: const Color(0xFF2B3544),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!value.contains('@')) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: isDesktop ? 28 : isTablet ? 24 : 20),
                            
                            // Password Field
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Password',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 16 : isTablet ? 15 : 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2B3544),
                                  ),
                                ),
                                SizedBox(height: isTablet ? 12 : 8),
                                TextFormField(
                                  controller: _passwordController,
                                  decoration: InputDecoration(
                                    hintText: 'Enter your password',
                                    hintStyle: TextStyle(
                                      color: const Color(0xFF7D8897),
                                      fontSize: isDesktop ? 16 : isTablet ? 15 : 14,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.lock_outline,
                                      color: const Color(0xFF0A192F),
                                      size: isDesktop ? 24 : isTablet ? 22 : 20,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF0F4F8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD9DCE3),
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFD9DCE3),
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF0A192F),
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE84545),
                                        width: 1,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: isDesktop ? 20 : isTablet ? 18 : 16,
                                      vertical: isDesktop ? 20 : isTablet ? 18 : 16,
                                    ),
                                  ),
                                  obscureText: true,
                                  style: TextStyle(
                                    fontSize: isDesktop ? 17 : isTablet ? 16 : 15,
                                    color: const Color(0xFF2B3544),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    if (value.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                            
                            SizedBox(height: isTablet ? 16 : 12),
                            
                            // Forgot Password Link
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFFFC107),
                                  padding: EdgeInsets.zero,
                                ),
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 15 : isTablet ? 14 : 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            
                            SizedBox(height: isDesktop ? 32 : isTablet ? 28 : 24),
                            
                            // Login Button
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF0A192F), Color(0xFF1E3A5F)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0A192F).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.symmetric(vertical: isDesktop ? 22 : isTablet ? 20 : 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(isDesktop ? 16 : isTablet ? 14 : 12),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      height: isDesktop ? 24 : isTablet ? 22 : 20,
                                      width: isDesktop ? 24 : isTablet ? 22 : 20,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Sign In',
                                      style: TextStyle(
                                        fontSize: isDesktop ? 18 : isTablet ? 17 : 16,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: isDesktop ? 32 : isTablet ? 28 : 24),
                  
                  // Footer Text
                  Text(
                    '© 2025 UPASTHIT. All rights reserved.',
                    style: TextStyle(
                      fontSize: isDesktop ? 14 : isTablet ? 13 : 12,
                      color: const Color(0xFF7D8897).withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
