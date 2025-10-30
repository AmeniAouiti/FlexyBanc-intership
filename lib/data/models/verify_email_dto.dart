class VerifyEmailDto {
  final String email;
  final String otp;

  VerifyEmailDto({required this.email, required this.otp});

  Map<String, dynamic> toJson() => {'email': email, 'otp': otp};
}