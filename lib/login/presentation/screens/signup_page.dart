import 'dart:async';
import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:igwe_mobile/login/presentation/screens/signin_page.dart';
import 'package:igwe_mobile/login/presentation/widgets/custom_scaffold.dart';
import 'package:igwe_mobile/themes/theme.dart';
import 'package:provider/provider.dart';
import 'package:igwe_mobile/login/providers/auth_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formSignupKey = GlobalKey<FormState>();
  bool agreePersonalData = true;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // Nouveaux états pour gérer les méthodes d'inscription
  int _selectedSignUpMethod = 0; // 0: Email, 1: Phone, 2: Email + Phone
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  // États pour la vérification OTP
  int _currentStep = 0; // 0: Formulaire, 1: Vérification OTP
  bool _isOtpSent = false;
  bool _isResendEnabled = true;
  int _resendCountdown = 0;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScaffold(
        child: Column(
          children: [
            const Spacer(flex: 1),
            Expanded(
              flex: 9,
              child: Container(
                padding: const EdgeInsets.fromLTRB(25.0, 20.0, 25.0, 20.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40.0),
                    topRight: Radius.circular(40.0),
                  ),
                ),
                child: Form(
                  key: _formSignupKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Icône et titre
                      Icon(
                        _currentStep == 0
                            ? Icons.person_add_rounded
                            : Icons.verified_user_rounded,
                        size: 50,
                        color: lightColorScheme.primary.withOpacity(0.8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentStep == 0 ? 'Create Account' : 'Verify Phone',
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w900,
                          color: lightColorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentStep == 0
                            ? 'Join us today!'
                            : 'Enter the code sent to your phone',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 20.0),

                      // Indicateur de progression
                      _buildProgressIndicator(),
                      const SizedBox(height: 20.0),

                      // FORMULAIRE SCROLLABLE
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(
                            bottom:
                                MediaQuery.of(context).viewInsets.bottom + 20,
                          ),
                          child: _currentStep == 0
                              ? _buildRegistrationForm()
                              : _buildOtpVerificationForm(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Indicateur de progression
  Widget _buildProgressIndicator() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: _currentStep >= 0
                  ? lightColorScheme.primary
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: _currentStep >= 1
                  ? lightColorScheme.primary
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }

  // Formulaire d'inscription
  Widget _buildRegistrationForm() {
    return Column(
      children: [
        // Sélecteur de méthode d'inscription
        _buildSignUpMethodSelector(),
        const SizedBox(height: 20.0),

        // Full name
        TextFormField(
          controller: _fullNameController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your full name';
            }
            return null;
          },
          decoration: InputDecoration(
            label: const Text('Full Name'),
            hintText: 'Enter your full name',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightColorScheme.primary, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: Icon(
              Icons.person_rounded,
              color: lightColorScheme.primary,
              size: 20,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 15.0),

        // Champs conditionnels selon la méthode sélectionnée
        _buildConditionalFields(),
        const SizedBox(height: 15.0),

        // Password
        TextFormField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          obscuringCharacter: '•',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your password';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
            }
            return null;
          },
          decoration: InputDecoration(
            label: const Text('Password'),
            hintText: 'Enter your password',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightColorScheme.primary, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: Icon(
              Icons.lock_rounded,
              color: lightColorScheme.primary,
              size: 20,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                color: lightColorScheme.primary,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 15.0),

        // Confirm Password
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: !_isConfirmPasswordVisible,
          obscuringCharacter: '•',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          decoration: InputDecoration(
            label: const Text('Confirm Password'),
            hintText: 'Confirm your password',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightColorScheme.primary, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              color: lightColorScheme.primary,
              size: 20,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordVisible
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                color: lightColorScheme.primary,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 15.0),

        // Agreement checkbox
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: agreePersonalData,
              onChanged: (bool? value) {
                setState(() {
                  agreePersonalData = value!;
                });
              },
              activeColor: lightColorScheme.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'I agree to the ',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      TextSpan(
                        text: 'Terms of Service',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: lightColorScheme.primary,
                          fontSize: 13,
                        ),
                      ),
                      const TextSpan(
                        text: ' and ',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: lightColorScheme.primary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20.0),

        // Continue button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              _sendOtpAndContinue(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: lightColorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
            child: const Text(
              'Continue',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 25.0),

        // Divider
        Row(
          children: [
            Expanded(
              child: Divider(thickness: 1, color: Colors.grey.withOpacity(0.3)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Or sign up with',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: Divider(thickness: 1, color: Colors.grey.withOpacity(0.3)),
            ),
          ],
        ),
        const SizedBox(height: 20.0),

        // Social media icons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialIcon(Bootstrap.facebook, Colors.blue),
            const SizedBox(width: 12),
            _buildSocialIcon(Bootstrap.twitter, const Color(0xFF1DA1F2)),
            const SizedBox(width: 12),
            _buildSocialIcon(Bootstrap.google, Colors.red),
            const SizedBox(width: 12),
            _buildSocialIcon(Bootstrap.apple, Colors.black),
          ],
        ),
        const SizedBox(height: 20.0),

        // Already have an account
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Already have an account? ',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (e) => const SignInPage()),
                );
              },
              child: Text(
                'Sign in',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: lightColorScheme.primary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15.0),
      ],
    );
  }

  // Formulaire de vérification OTP
  Widget _buildOtpVerificationForm() {
    return Column(
      children: [
        // Numéro de téléphone vérifié
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green[100]!),
          ),
          child: Row(
            children: [
              Icon(
                Icons.phone_iphone_rounded,
                color: Colors.green[600],
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verification code sent to',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    Text(
                      _phoneController.text,
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20.0),

        // Champ OTP
        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter the verification code';
            }
            if (value.length != 6) {
              return 'Code must be 6 digits';
            }
            return null;
          },
          decoration: InputDecoration(
            label: const Text('Verification Code'),
            hintText: 'Enter 6-digit code',
            counterText: '',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightColorScheme.primary, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            prefixIcon: Icon(
              Icons.sms_rounded,
              color: lightColorScheme.primary,
              size: 20,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 15.0),

        // Bouton de renvoi
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Didn\'t receive the code? ',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            if (_isResendEnabled)
              TextButton(
                onPressed: _resendOtp,
                child: Text(
                  'Resend',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: lightColorScheme.primary,
                    fontSize: 13,
                  ),
                ),
              )
            else
              Text(
                'Resend in $_resendCountdown',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
          ],
        ),
        const SizedBox(height: 20.0),

        // Bouton de vérification
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              _verifyOtpAndRegister(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: lightColorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
            child: const Text(
              'Verify & Create Account',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15.0),

        // Bouton retour
        TextButton(
          onPressed: () {
            setState(() {
              _currentStep = 0;
              _isOtpSent = false;
            });
          },
          child: Text(
            'Back to registration',
            style: TextStyle(color: lightColorScheme.primary, fontSize: 13),
          ),
        ),
        const SizedBox(height: 20.0),
      ],
    );
  }

  // [Le reste du code reste inchangé...]
  // Sélecteur de méthode d'inscription
  Widget _buildSignUpMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sign up with:',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              _buildMethodOption(0, 'Email'),
              _buildMethodOption(1, 'Phone'),
              _buildMethodOption(2, 'Both'),
            ],
          ),
        ),
      ],
    );
  }

  // Option de méthode
  Widget _buildMethodOption(int index, String text) {
    bool isSelected = _selectedSignUpMethod == index;
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected ? lightColorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: TextButton(
          onPressed: () {
            setState(() {
              _selectedSignUpMethod = index;
            });
          },
          style: TextButton.styleFrom(
            foregroundColor: isSelected ? Colors.white : Colors.grey[600],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
          child: Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
      ),
    );
  }

  // Champs conditionnels selon la méthode
  Widget _buildConditionalFields() {
    switch (_selectedSignUpMethod) {
      case 0: // Email seulement
        return _buildEmailField();
      case 1: // Téléphone seulement
        return _buildPhoneField();
      case 2: // Email + Téléphone
        return Column(
          children: [
            _buildEmailField(),
            const SizedBox(height: 12),
            _buildPhoneField(),
          ],
        );
      default:
        return _buildEmailField();
    }
  }

  // Champ email
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      validator: (value) {
        if (_selectedSignUpMethod != 1 && (value == null || value.isEmpty)) {
          return 'Please enter your email';
        }
        if (value != null &&
            value.isNotEmpty &&
            !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Please enter a valid email';
        }
        return null;
      },
      decoration: InputDecoration(
        label: const Text('Email Address'),
        hintText: 'Enter your email',
        hintStyle: TextStyle(color: Colors.grey[500]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: lightColorScheme.primary, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        prefixIcon: Icon(
          Icons.email_rounded,
          color: lightColorScheme.primary,
          size: 20,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      keyboardType: TextInputType.emailAddress,
    );
  }

  // Champ téléphone avec validation camerounaise
  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      validator: (value) {
        if (_selectedSignUpMethod != 0 && (value == null || value.isEmpty)) {
          return 'Please enter your phone number';
        }
        if (value != null && value.isNotEmpty) {
          String cleanedValue = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
          String formattedValue = cleanedValue;

          if (RegExp(r'^[67][0-9]{8}$').hasMatch(cleanedValue)) {
            formattedValue = '+237$cleanedValue';
          } else if (RegExp(r'^237[67][0-9]{8}$').hasMatch(cleanedValue)) {
            formattedValue = '+$cleanedValue';
          } else if (RegExp(r'^00237[67][0-9]{8}$').hasMatch(cleanedValue)) {
            formattedValue = '+237${cleanedValue.substring(5)}';
          }

          if (!RegExp(r'^\+237[67][0-9]{8}$').hasMatch(formattedValue)) {
            return 'Please enter a valid Cameroonian phone number\nAccepted formats:\n• +237612345678\n• 237612345678\n• 00237612345678\n• 612345678';
          }

          if (formattedValue != value) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _phoneController.text = formattedValue;
            });
          }
        }
        return null;
      },
      decoration: InputDecoration(
        label: const Text('Phone Number'),
        hintText: 'Enter Cameroonian number (6XXXXXXX or 7XXXXXXX)',
        hintStyle: TextStyle(color: Colors.grey[500]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: lightColorScheme.primary, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        prefixIcon: Icon(
          Icons.phone_rounded,
          color: lightColorScheme.primary,
          size: 20,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      keyboardType: TextInputType.phone,
    );
  }

  // Social icons
  Widget _buildSocialIcon(IconData icon, Color color) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  // Envoyer OTP et continuer
  void _sendOtpAndContinue(BuildContext context) async {
    if (_formSignupKey.currentState!.validate() && agreePersonalData) {
      // Vérifier qu'un numéro de téléphone est fourni
      if (_selectedSignUpMethod != 0 && (_phoneController.text.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phone number is required for verification'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CircularProgressIndicator(color: Colors.white),
              const SizedBox(width: 10),
              const Text('Sending verification code...'),
            ],
          ),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 10),
        ),
      );

      try {
        bool success = await authProvider.sendSmsCode(
          _phoneController.text.trim(),
        );

        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        if (success) {
          setState(() {
            _currentStep = 1;
            _isOtpSent = true;
            _startResendCountdown();
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Verification code sent to ${_phoneController.text}',
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send code: ${authProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send code: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else if (!agreePersonalData) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please agree to the Terms of Service and Privacy Policy',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Vérifier OTP et enregistrer
  void _verifyOtpAndRegister(BuildContext context) async {
    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 6-digit code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.white),
            const SizedBox(width: 10),
            const Text('Verifying code and creating account...'),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 10),
      ),
    );

    try {
      // D'abord vérifier le code OTP
      bool otpVerified = await authProvider.verifySmsCode(
        _phoneController.text.trim(),
        _otpController.text.trim(),
      );

      if (otpVerified) {
        // Ensuite créer le compte
        bool success = await authProvider.registerClient(
          name: _fullNameController.text.trim(),
          password: _passwordController.text,
          passwordConfirmation: _confirmPasswordController.text,
          email: _selectedSignUpMethod == 0 || _selectedSignUpMethod == 2
              ? _emailController.text.trim()
              : null,
          phone: _selectedSignUpMethod == 1 || _selectedSignUpMethod == 2
              ? _phoneController.text.trim()
              : null,
        );

        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Account created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration failed: ${authProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid verification code: ${authProvider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Renvoyer OTP
  void _resendOtp() async {
    if (!_isResendEnabled) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      bool success = await authProvider.sendSmsCode(
        _phoneController.text.trim(),
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Verification code resent to ${_phoneController.text}',
            ),
            backgroundColor: Colors.green,
          ),
        );
        _startResendCountdown();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend code: ${authProvider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to resend code: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Démarrer le compte à rebours pour le renvoi
  void _startResendCountdown() {
    setState(() {
      _isResendEnabled = false;
      _resendCountdown = 60;
    });

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        timer.cancel();
        setState(() {
          _isResendEnabled = true;
        });
      }
    });
  }
}
