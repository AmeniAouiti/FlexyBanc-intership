import 'dart:async';
import 'dart:io';
import 'package:intl/intl.dart'; // Import pour DateFormat
import 'package:flexybank_intership/Views/AuthViews/SignIn/SignInScreen.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/ActivityTypeScreen.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/EmailStep.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/EmailVerificationStep.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/PersonalInfoStep.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/PhoneStep.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/PhoneVerificationStep.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../view_model/auth_view_model.dart';

/// Onboarding flow for user sign-up, conditionally showing ActivityTypeScreen based on account type
class OnboardingSignUp extends StatefulWidget {
  final String accountType; // 'personal' or 'enterprise'

  const OnboardingSignUp({super.key, required this.accountType});

  @override
  _OnboardingSignUpState createState() => _OnboardingSignUpState();
}

class _OnboardingSignUpState extends State<OnboardingSignUp>
    with TickerProviderStateMixin {
  // Controllers and focus nodes
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final List<TextEditingController> _codeControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _phoneCodeControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _phoneFocusNodes = List.generate(4, (_) => FocusNode());
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _birthDateController = TextEditingController();
  final TextEditingController _idCardController = TextEditingController();

  // State variables
  int _currentStep = 1;
  int get _totalSteps => widget.accountType == 'enterprise' ? 6 : 5;
  String? _emailError;
  String? _passwordError;
  String? _phoneError;
  String? _firstNameError;
  String? _lastNameError;
  String? _birthDateError;
  String? _idCardError;
  bool _isEmailValid = false;
  bool _isPhoneValid = false;
  bool _isPersonalInfoValid = false;
  bool _isActivityTypeValid = false;
  int _timerSeconds = 60;
  int _phoneTimerSeconds = 60;
  Timer? _timer;
  Timer? _phoneTimer;
  bool _isCodeValid = true;
  bool _isPhoneCodeValid = true;
  File? _idCardImage;
  final ImagePicker _picker = ImagePicker();
  String? _selectedActivityType;

  // Country selection
  String _selectedCountry = 'TN';
  String _selectedCountryCode = '+216';
  String _selectedCountryName = 'Tunisie';
  final List<Map<String, String>> _countries = [
    {'name': 'Tunisie', 'code': 'TN', 'dialCode': '+216', 'flag': '🇹🇳'},
    {'name': 'France', 'code': 'FR', 'dialCode': '+33', 'flag': '🇫🇷'},
    {'name': 'Maroc', 'code': 'MA', 'dialCode': '+212', 'flag': '🇲🇦'},
    {'name': 'Algérie', 'code': 'DZ', 'dialCode': '+213', 'flag': '🇩🇿'},
  ];

  // Animation controllers
  late AnimationController _buttonAnimationController;
  late AnimationController _codeAnimationController;
  late AnimationController _timerAnimationController;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _codeScaleAnimation;
  late Animation<Color?> _buttonColorAnimation;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
    _passwordController.addListener(_validatePassword);
    _phoneController.addListener(_validatePhone);
    _firstNameController.addListener(_validatePersonalInfo);
    _lastNameController.addListener(_validatePersonalInfo);
    _birthDateController.addListener(_validatePersonalInfo);
    _idCardController.addListener(_validatePersonalInfo);
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _codeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _timerAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _codeScaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _codeAnimationController,
        curve: Curves.elasticOut,
      ),
    );
    _buttonColorAnimation =
        ColorTween(
          begin: const Color(0xFFF5F6FA),
          end: const Color(0xFF0B356A),
        ).animate(
          CurvedAnimation(
            parent: _buttonAnimationController,
            curve: Curves.easeInOut,
          ),
        );
  }

  void _validateEmail() {
    final email = _emailController.text.trim();
    setState(() {
      if (email.isEmpty) {
        _emailError = 'Veuillez entrer votre email';
        _isEmailValid = false;
        _buttonAnimationController.reverse();
      } else if (!RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      ).hasMatch(email)) {
        _emailError = 'Veuillez entrer un email valide';
        _isEmailValid = false;
        _buttonAnimationController.reverse();
      } else {
        _emailError = null;
        _isEmailValid = true;
        _buttonAnimationController.forward();
      }
    });
  }

  void _validatePassword() {
    final password = _passwordController.text.trim();
    setState(() {
      _passwordError = password.length < 6
          ? 'Mot de passe doit avoir au moins 6 caractères'
          : null;
      _buttonAnimationController.forward();
    });
  }

  void _validatePhone() {
    final phone = _phoneController.text.trim();
    setState(() {
      if (phone.isEmpty) {
        _phoneError = 'Veuillez entrer votre numéro de téléphone';
        _isPhoneValid = false;
        _buttonAnimationController.reverse();
      } else if (!RegExp(r'^\d{8,}$').hasMatch(phone)) {
        _phoneError = 'Veuillez entrer un numéro de téléphone valide';
        _isPhoneValid = false;
        _buttonAnimationController.reverse();
      } else {
        _phoneError = null;
        _isPhoneValid = true;
        _buttonAnimationController.forward();
      }
    });
  }

  void _validatePersonalInfo() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final birthDate = _birthDateController.text.trim();
    final idCard = _idCardController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _firstNameError = firstName.isEmpty
          ? 'Veuillez entrer votre prénom'
          : null;
      _lastNameError = lastName.isEmpty ? 'Veuillez entrer votre nom' : null;
      _birthDateError = birthDate.isEmpty
          ? 'Veuillez entrer votre date de naissance'
          : null;
      _idCardError = idCard.isEmpty
          ? 'Veuillez entrer votre numéro de carte d\'identité'
          : null;
      _passwordError = password.length < 6
          ? 'Mot de passe doit avoir au moins 6 caractères'
          : null;
      _isPersonalInfoValid =
          firstName.isNotEmpty &&
          lastName.isNotEmpty &&
          birthDate.isNotEmpty &&
          idCard.isNotEmpty &&
          _idCardImage != null &&
          password.length >= 6;
      if (_isPersonalInfoValid) {
        _buttonAnimationController.forward();
      } else {
        _buttonAnimationController.reverse();
      }
    });
  }

  void _validateActivityType() {
    setState(() {
      _isActivityTypeValid = _selectedActivityType != null;
    });
  }

  void _validateCode() {
    final code = _codeControllers.map((c) => c.text).join();
    setState(() {
      _isCodeValid = code.length == 4 && RegExp(r'^\d{4}$').hasMatch(code);
    });
  }

  void _validatePhoneCode() {
    final code = _phoneCodeControllers.map((c) => c.text).join();
    setState(() {
      _isPhoneCodeValid = code.length == 4 && RegExp(r'^\d{4}$').hasMatch(code);
    });
  }

  Future<void> _startTimer() async {
    _timer?.cancel();
    print('Timer démarré pour email verification');
    setState(() {
      _timerSeconds = 60;
      _isCodeValid = true;
    });
    try {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      authViewModel.validateEmail(_emailController.text);
      await authViewModel.startEmailVerification();
      _timerAnimationController.forward();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_timerSeconds > 0) {
            _timerSeconds--;
          } else {
            _isCodeValid = false;
            _timerAnimationController.stop();
            timer.cancel();
            print('Timer email arrêté');
          }
        });
      });
    } catch (e) {
      print('Erreur lors de l\'envoi du code email: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'envoi du code: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _startPhoneTimer() async {
    _phoneTimer?.cancel();
    print('Timer démarré pour phone verification');
    setState(() {
      _phoneTimerSeconds = 60;
      _isPhoneCodeValid = true;
    });
    try {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      authViewModel.validatePhone(_phoneController.text);
      await authViewModel.startPhoneVerification();
      _timerAnimationController.forward();
      _phoneTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_phoneTimerSeconds > 0) {
            _phoneTimerSeconds--;
          } else {
            _isPhoneCodeValid = false;
            _timerAnimationController.stop();
            timer.cancel();
            print('Timer phone arrêté');
          }
        });
      });
    } catch (e) {
      print('Erreur lors de l\'envoi du code SMS: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'envoi du code: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showCountrySelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView.builder(
          itemCount: _countries.length,
          itemBuilder: (context, index) {
            final country = _countries[index];
            return ListTile(
              leading: Text(
                country['flag']!,
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(
                country['name']!,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 16),
              ),
              subtitle: Text(
                country['dialCode']!,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: Colors.black.withOpacity(0.6),
                ),
              ),
              onTap: () {
                setState(() {
                  _selectedCountry = country['code']!;
                  _selectedCountryCode = country['dialCode']!;
                  _selectedCountryName = country['name']!;
                  final authViewModel = Provider.of<AuthViewModel>(
                    context,
                    listen: false,
                  );
                  authViewModel.setCountryCode(_selectedCountryCode);
                });
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDateController.text =
            '${picked.day}/${picked.month}/${picked.year}';
        _validatePersonalInfo();
        final authViewModel = Provider.of<AuthViewModel>(
          context,
          listen: false,
        );
        authViewModel.setBirthDate(picked);
      });
    }
  }

  void _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _idCardImage = File(image.path);
          _validatePersonalInfo();
          final authViewModel = Provider.of<AuthViewModel>(
            context,
            listen: false,
          );
          authViewModel.pickCinImage();
          print('Picked cinImage path: ${image.path}'); // Débogage
        });
      }
    } catch (e) {
      print('Erreur lors de la sélection de l\'image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la sélection de l\'image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _completeOnboarding() async {
    print('Onboarding terminé');
    if (!mounted) return;

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    authViewModel.validateEmail(_emailController.text);
    authViewModel.validatePassword(_passwordController.text);
    authViewModel.validatePhone(_phoneController.text);
    authViewModel.validateFirstName(_firstNameController.text);
    authViewModel.validateLastName(_lastNameController.text);
    authViewModel.setBirthDate(
      DateFormat('dd/MM/yyyy').parse(_birthDateController.text.trim()),
    );
    authViewModel.validateCinNumber(_idCardController.text);

    if (!authViewModel.isPersonalInfoValid ||
        (widget.accountType == 'enterprise' &&
            !authViewModel.isActivityTypeValid)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs correctement'),
        ),
      );
      return;
    }

    await authViewModel.submitOnboarding(context);
  }

  void _goToPreviousStep() {
    setState(() {
      if (_currentStep > 1) {
        _currentStep--;
        print('Retour à l\'étape $_currentStep');
      } else {
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    print('Disposing OnboardingSignUp');
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _birthDateController.dispose();
    _idCardController.dispose();
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    for (var controller in _phoneCodeControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var node in _phoneFocusNodes) {
      node.dispose();
    }
    _timer?.cancel();
    _phoneTimer?.cancel();
    _buttonAnimationController.dispose();
    _codeAnimationController.dispose();
    _timerAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: _currentStep / _totalSteps,
                backgroundColor: Colors.grey.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF0B356A),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_currentStep == 1)
                        EmailStep(
                          emailController: _emailController,
                          emailError: _emailError,
                          isEmailValid: _isEmailValid,
                          onNext: () {
                            if (_isEmailValid) {
                              setState(() {
                                _currentStep = 2;
                                _startTimer();
                              });
                            }
                          },
                          onGoogleSignIn: () {
                            print('Connexion avec Google');
                          },
                          buttonScaleAnimation: _buttonScaleAnimation,
                          onSubmitted: (_) {
                            if (_isEmailValid) {
                              setState(() {
                                _currentStep = 2;
                                _startTimer();
                              });
                            }
                          },
                          currentStep: _currentStep,
                          totalSteps: _totalSteps,
                          onBack: _goToPreviousStep,
                        ),
                      if (_currentStep == 2)
                        EmailVerificationStep(
                          codeControllers: _codeControllers,
                          focusNodes: _focusNodes,
                          email: _emailController.text,
                          timerSeconds: _timerSeconds,
                          isCodeValid: _isCodeValid,
                          onNext: () {
                            if (_isCodeValid) {
                              setState(() {
                                _currentStep = 3;
                              });
                            }
                          },
                          onResend: _startTimer,
                          buttonScaleAnimation: _buttonScaleAnimation,
                          codeScaleAnimation: _codeScaleAnimation,
                          timerAnimationController: _timerAnimationController,
                          onCodeChanged: (value) {
                            _validateCode();
                            if (value.isNotEmpty) {
                              _codeAnimationController.forward().then((_) {
                                _codeAnimationController.reverse();
                              });
                              final index = _codeControllers.indexWhere(
                                (c) => c.text == value,
                              );
                              if (index < 3) {
                                _focusNodes[index + 1].requestFocus();
                              }
                            } else {
                              final index = _codeControllers.indexWhere(
                                (c) => c.text.isEmpty,
                              );
                              if (index > 0) {
                                _focusNodes[index - 1].requestFocus();
                              }
                            }
                          },
                        ),
                      if (_currentStep == 3)
                        PhoneStep(
                          phoneController: _phoneController,
                          phoneError: _phoneError,
                          isPhoneValid: _isPhoneValid,
                          onNext: () {
                            if (_isPhoneValid) {
                              setState(() {
                                _currentStep = 4;
                                _startPhoneTimer();
                              });
                            }
                          },
                          onCountrySelector: _showCountrySelector,
                          selectedCountry: _selectedCountry,
                          selectedCountryCode: _selectedCountryCode,
                          countries: _countries,
                          buttonScaleAnimation: _buttonScaleAnimation,
                          onSubmitted: (_) {
                            if (_isPhoneValid) {
                              setState(() {
                                _currentStep = 4;
                                _startPhoneTimer();
                              });
                            }
                          },
                        ),
                      if (_currentStep == 4)
                        PhoneVerificationStep(
                          phoneCodeControllers: _phoneCodeControllers,
                          phoneFocusNodes: _phoneFocusNodes,
                          phoneNumber: _phoneController.text,
                          countryCode: _selectedCountryCode,
                          phoneTimerSeconds: _phoneTimerSeconds,
                          isPhoneCodeValid: _isPhoneCodeValid,
                          onNext: () {
                            if (_isPhoneCodeValid) {
                              setState(() {
                                _currentStep = 5;
                              });
                            }
                          },
                          onResend: _startPhoneTimer,
                          buttonScaleAnimation: _buttonScaleAnimation,
                          codeScaleAnimation: _codeScaleAnimation,
                          timerAnimationController: _timerAnimationController,
                          onCodeChanged: (value) {
                            _validatePhoneCode();
                            if (value.isNotEmpty) {
                              _codeAnimationController.forward().then((_) {
                                _codeAnimationController.reverse();
                              });
                              final index = _phoneCodeControllers.indexWhere(
                                (c) => c.text == value,
                              );
                              if (index < 3) {
                                _phoneFocusNodes[index + 1].requestFocus();
                              }
                            } else {
                              final index = _phoneCodeControllers.indexWhere(
                                (c) => c.text.isEmpty,
                              );
                              if (index > 0) {
                                _phoneFocusNodes[index - 1].requestFocus();
                              }
                            }
                          },
                        ),
                      if (_currentStep == 5)
                        PersonalInfoStep(
                          firstNameController: _firstNameController,
                          lastNameController: _lastNameController,
                          birthDateController: _birthDateController,
                          idCardController: _idCardController,
                          passwordController: _passwordController,
                          firstNameError: _firstNameError,
                          lastNameError: _lastNameError,
                          birthDateError: _birthDateError,
                          idCardError: _idCardError,
                          passwordError: _passwordError,
                          isPersonalInfoValid: _isPersonalInfoValid,
                          idCardImage: _idCardImage,
                          onComplete: () {
                            if (_isPersonalInfoValid) {
                              setState(() {
                                _currentStep =
                                    widget.accountType == 'enterprise'
                                    ? 6
                                    : _totalSteps;
                                if (_currentStep == _totalSteps) {
                                  _completeOnboarding();
                                }
                              });
                            }
                          },
                          onSelectDate: _selectDate,
                          onPickImage: _pickImage,
                          buttonScaleAnimation: _buttonScaleAnimation,
                        ),
                      if (_currentStep == 6 &&
                          widget.accountType == 'enterprise')
                        ActivityTypeScreen(
                          onNext: (selectedType) {
                            setState(() {
                              _selectedActivityType = selectedType;
                              _validateActivityType();
                              if (_isActivityTypeValid) {
                                _completeOnboarding();
                              }
                            });
                          },
                          currentStep: _currentStep,
                          totalSteps: _totalSteps,
                          onBack: _goToPreviousStep,
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
