class SignUpEmailDto {
  final String email;

  SignUpEmailDto({required this.email});

  Map<String, dynamic> toJson() => {'email': email};
}