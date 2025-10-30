import 'dart:io';
import 'package:flutter/material.dart';

class PersonalInfoStep extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController birthDateController;
  final TextEditingController idCardController;
  final String? firstNameError;
  final String? lastNameError;
  final String? birthDateError;
  final String? idCardError;
  final bool isPersonalInfoValid;
  final File? idCardImage;
  final VoidCallback onComplete;
  final VoidCallback onSelectDate;
  final VoidCallback onPickImage;
  final Animation<double> buttonScaleAnimation;

  const PersonalInfoStep({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.birthDateController,
    required this.idCardController,
    required this.firstNameError,
    required this.lastNameError,
    required this.birthDateError,
    required this.idCardError,
    required this.isPersonalInfoValid,
    required this.idCardImage,
    required this.onComplete,
    required this.onSelectDate,
    required this.onPickImage,
    required this.buttonScaleAnimation, String? passwordError, required TextEditingController passwordController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations personnelles',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 10),
        Text(
          'Veuillez remplir vos informations personnelles.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: firstNameController,
          decoration: InputDecoration(
            labelText: 'Prénom',
            errorText: firstNameError,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[200],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: lastNameController,
          decoration: InputDecoration(
            labelText: 'Nom',
            errorText: lastNameError,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[200],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: birthDateController,
          readOnly: true,
          onTap: onSelectDate,
          decoration: InputDecoration(
            labelText: 'Date de naissance',
            errorText: birthDateError,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[200],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: idCardController,
          decoration: InputDecoration(
            labelText: 'Numéro de carte d\'identité',
            errorText: idCardError,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[200],
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: idCardImage == null ? onPickImage : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: idCardImage == null ? const Color(0xFF0B356A) : Colors.grey[300],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(
            idCardImage == null ? 'Ajouter une photo de carte d\'identité' : 'Photo ajoutée',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedBuilder(
          animation: buttonScaleAnimation,
          builder: (context, child) {
            return GestureDetector(
              onTap: isPersonalInfoValid ? onComplete : null,
              child: Transform.scale(
                scale: buttonScaleAnimation.value,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  decoration: BoxDecoration(
                    color: isPersonalInfoValid ? const Color(0xFF0B356A) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Compléter',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}