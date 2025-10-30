import 'dart:async';
import 'dart:io';
import 'package:flexybank_intership/Views/AuthViews/SignUp/SuccessScreen.dart';
import 'package:flexybank_intership/Views/core/extensions/string_extensions.dart';
import 'package:flexybank_intership/data/models/submit_about_dto.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final ImagePicker _picker = ImagePicker();

  String _accountType = 'personal';
  String get accountType => _accountType;
  void setAccountType(String type) {
    _accountType = type;
    notifyListeners();
  }

  String? _emailError;
  bool _isEmailValid = false;
  String _email = '';
  String _emailOtp = '';
  int _emailTimerSeconds = 60;
  Timer? _emailTimer;

  String? _phoneError;
  bool _isPhoneValid = false;
  String _phone = '';
  String _phoneOtp = '';
  int _phoneTimerSeconds = 60;
  String _selectedCountryCode = '+216';
  Timer? _phoneTimer;

  String? _firstNameError;
  String? _lastNameError;
  String? _birthDateError;
  String? _cinError;
  String? _passwordError;
  bool _isPersonalInfoValid = false;
  String _firstName = '';
  String _lastName = '';
  DateTime? _birthDate;
  String _cinNumber = '';
  String _password = '';
  File? _profileImage;
  File? _cinImage;

  String _selectedActivityType = '';
  bool _isActivityTypeValid = false;

  bool _isLoading = false;
  String? _generalError;

  // Getters
  String get email => _email;
  String? get emailError => _emailError;
  bool get isEmailValid => _isEmailValid;
  int get emailTimerSeconds => _emailTimerSeconds;
  String get phone => _phone;
  String? get phoneError => _phoneError;
  bool get isPhoneValid => _isPhoneValid;
  int get phoneTimerSeconds => _phoneTimerSeconds;
  String get selectedCountryCode => _selectedCountryCode;
  String? get firstNameError => _firstNameError;
  String? get lastNameError => _lastNameError;
  String? get birthDateError => _birthDateError;
  String? get cinError => _cinError;
  String? get passwordError => _passwordError;
  bool get isPersonalInfoValid => _isPersonalInfoValid;
  File? get profileImage => _profileImage;
  File? get cinImage => _cinImage;
  bool get isActivityTypeValid => _isActivityTypeValid;
  bool get isLoading => _isLoading;
  String? get generalError => _generalError;

  // Validation methods
  void validateEmail(String email) {
    _email = email.trim();
    _isEmailValid = email.isValidEmail;
    _emailError = _isEmailValid ? null : 'Veuillez entrer un email valide';
    notifyListeners();
  }

  void updateEmailOtp(String otp) {
    _emailOtp = otp;
    notifyListeners();
  }

  Future<bool> startEmailVerification() async {
    if (!_isEmailValid) return false;
    _isLoading = true;
    _generalError = null;
    notifyListeners();

    try {
      print('Début de startEmailVerification pour: $_email'); // Débogage
      await _authRepository.startEmailVerification(_email);
      _startEmailTimer();
      return true;
    } catch (e) {
      _generalError = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyEmail() async {
    if (_emailOtp.length != 4) return false;
    _isLoading = true;
    _generalError = null;
    notifyListeners();

    try {
      await _authRepository.verifyEmail(_email, _emailOtp);
      _emailTimer?.cancel();
      return true;
    } catch (e) {
      _generalError = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startEmailTimer() {
    _emailTimer?.cancel();
    _emailTimerSeconds = 60;
    notifyListeners();
    _emailTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_emailTimerSeconds > 0) {
        _emailTimerSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendEmailCode() async {
    await startEmailVerification();
  }

  void validatePhone(String phone) {
    _phone = phone.trim();
    _isPhoneValid = phone.isValidPhone;
    _phoneError = _isPhoneValid ? null : 'Veuillez entrer un numéro valide';
    notifyListeners();
  }

  void updatePhoneOtp(String otp) {
    _phoneOtp = otp;
    notifyListeners();
  }

  Future<bool> startPhoneVerification() async {
    if (!_isPhoneValid) return false;
    _isLoading = true;
    _generalError = null;
    notifyListeners();

    try {
      await _authRepository.startPhoneVerification(
        _email,
        _selectedCountryCode + _phone,
      );
      _startPhoneTimer();
      return true;
    } catch (e) {
      _generalError = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyPhone() async {
    if (_phoneOtp.length != 4) return false;
    _isLoading = true;
    _generalError = null;
    notifyListeners();

    try {
      await _authRepository.verifyPhone(
        _selectedCountryCode + _phone,
        _phoneOtp,
      );
      _phoneTimer?.cancel();
      return true;
    } catch (e) {
      _generalError = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startPhoneTimer() {
    _phoneTimer?.cancel();
    _phoneTimerSeconds = 60;
    notifyListeners();
    _phoneTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_phoneTimerSeconds > 0) {
        _phoneTimerSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendPhoneCode() async {
    await startPhoneVerification();
  }

  void setCountryCode(String code) {
    _selectedCountryCode = code;
    notifyListeners();
  }

  void validateFirstName(String value) {
    _firstName = value.trim();
    _firstNameError = value.isEmpty ? 'Prénom requis' : null;
    _updatePersonalInfoValid();
  }

  void validateLastName(String value) {
    _lastName = value.trim();
    _lastNameError = value.isEmpty ? 'Nom requis' : null;
    _updatePersonalInfoValid();
  }

  void setBirthDate(DateTime? date) {
    _birthDate = date;
    _birthDateError = date == null ? 'Date de naissance requise' : null;
    _updatePersonalInfoValid();
  }

  void validateCinNumber(String value) {
    _cinNumber = value.trim();
    _cinError = value.isEmpty ? 'Numéro CIN requis' : null;
    _updatePersonalInfoValid();
  }

  void validatePassword(String value) {
    _password = value.trim();
    _passwordError = value.length < 6
        ? 'Mot de passe doit avoir au moins 6 caractères'
        : null;
    _updatePersonalInfoValid();
  }

  void _updatePersonalInfoValid() {
    _isPersonalInfoValid =
        _firstNameError == null &&
        _lastNameError == null &&
        _birthDateError == null &&
        _cinError == null &&
        _passwordError == null &&
        _firstName.isNotEmpty &&
        _lastName.isNotEmpty &&
        _birthDate != null &&
        _cinNumber.isNotEmpty &&
        _password.length >= 6 &&
        _cinImage != null;
    notifyListeners();
  }

  Future<void> pickProfileImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _profileImage = File(pickedFile.path);
      notifyListeners();
    }
  }

  Future<void> pickCinImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _cinImage = File(pickedFile.path);
      _updatePersonalInfoValid();
      notifyListeners();
    }
  }

  void selectActivityType(String type) {
    _selectedActivityType = type;
    _isActivityTypeValid = type.isNotEmpty;
    notifyListeners();
  }

  Future<void> submitOnboarding(BuildContext context) async {
    if (!_isPersonalInfoValid ||
        (_accountType == 'enterprise' && !_isActivityTypeValid)) {
      _generalError = 'Veuillez remplir tous les champs obligatoires';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _generalError = null;
    notifyListeners();

    try {
      await _authRepository.signup(
        email: _email,
        firstName: _firstName,
        lastName: _lastName,
        birthDate: _birthDate!,
        password: _password,
        cinNumber: _cinNumber,
        cinImage: _cinImage!,
        profileImage: _profileImage,
        role: _accountType.toUpperCase(),
        domainActivity: _accountType == 'enterprise'
            ? _selectedActivityType
            : null,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SuccessScreen()),
      );
    } catch (e) {
      _generalError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
