class SubmitAboutDto {
  final String email;
  final String firstName;
  final String lastName;
  final DateTime birthDate;
  final String password;
  final String cinNumber;
  final String? cinImagePath; // Nullable
  final String? profileImagePath; // Nullable
  final String role;
  final String? domainActivity;

  SubmitAboutDto({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.password,
    required this.cinNumber,
    this.cinImagePath,
    this.profileImagePath,
    required this.role,
    this.domainActivity,
  });
}