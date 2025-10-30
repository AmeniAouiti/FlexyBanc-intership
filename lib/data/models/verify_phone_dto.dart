class VerifyPhoneDto {
  final String phone;
  final String otp;

  VerifyPhoneDto({required this.phone, required this.otp});

  Map<String, dynamic> toJson() => {'phone': phone, 'otp': otp};
}