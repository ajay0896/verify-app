import 'package:flutter/material.dart';
import 'package:verify_certif_app/utils/constants.dart';
import 'package:verify_certif_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      _performLogin();
    }
  }

  Future<void> _performLogin() async {
    setState(() => _isLoading = true);
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    try {
      final res = await AuthService.login(username, password);
      if (res['success'] == true) {
        // Login succeeded and user saved in SharedPreferences by AuthService
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Login successful!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Login failed'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: SizedBox(
            height:
                MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top -
                MediaQuery.of(context).padding.bottom,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Spacing
                const SizedBox(height: 40),

                // Center Content
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Shield Icon
                      const Icon(Icons.security, color: Colors.white, size: 80),
                      const SizedBox(height: 30),

                      // Title
                      Text(
                        'CertiVerify',
                        style: AppTextStyles.heading.copyWith(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      Text(
                        'Digital Certificate Verification',
                        style: AppTextStyles.subheading.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 50),

                      // Form Section
                      Form(
                        key: _formKey,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Column(
                            children: [
                              // Username Field
                              TextFormField(
                              controller: _usernameController,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: 'Username',
                                hintStyle: AppTextStyles.body.copyWith(
                                color: AppColors.textSecondary,
                                ),
                                prefixIcon: const Icon(
                                Icons.person,
                                color: AppColors.textSecondary,
                                ),
                                border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                                ),
                              ),
                              style: AppTextStyles.body,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                return 'Please enter your username';
                                }
                                return null;
                              },
                              ),
                              const SizedBox(height: 16),

                              // Password Field
                              ValueListenableBuilder<bool>(
                              valueListenable: ValueNotifier<bool>(true),
                              builder: (context, obscurePassword, _) {
                                return StatefulBuilder(
                                builder: (context, setState) {
                                  return TextFormField(
                                  controller: _passwordController,
                                  obscureText: obscurePassword,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    hintText: 'Password',
                                    hintStyle: AppTextStyles.body.copyWith(
                                    color: AppColors.textSecondary,
                                    ),
                                    prefixIcon: const Icon(
                                    Icons.lock,
                                    color: AppColors.textSecondary,
                                    ),
                                    suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                      obscurePassword = !obscurePassword;
                                      });
                                    },
                                    ),
                                    border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                    ),
                                  ),
                                  style: AppTextStyles.body,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                    }
                                    if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                  );
                                },
                                );
                              },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Login Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF5865F2),
                                  ),
                                )
                              : Text(
                                  'Login',
                                  style: AppTextStyles.button.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Register link for users without account
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account?",
                              style: AppTextStyles.body.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => Navigator.of(
                                      context,
                                    ).pushReplacementNamed('/register'),
                              child: Text(
                                'Register',
                                style: AppTextStyles.button.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Footer
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Text(
                    'Supporting SDG 4 - Quality Education',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
