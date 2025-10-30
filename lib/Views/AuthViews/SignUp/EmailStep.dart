import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../view_model/auth_view_model.dart';

class EmailStep extends StatelessWidget {
  final TextEditingController emailController;
  final String? emailError;
  final bool isEmailValid;
  final VoidCallback onNext;
  final VoidCallback onGoogleSignIn;
  final Animation<double> buttonScaleAnimation;
  final Function(String) onSubmitted;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  const EmailStep({
    super.key,
    required this.emailController,
    required this.emailError,
    required this.isEmailValid,
    required this.onNext,
    required this.onGoogleSignIn,
    required this.buttonScaleAnimation,
    required this.onSubmitted,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Étape ${currentStep} sur $totalSteps',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 20),
        Text(
          'Entrez votre email',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 10),
        Text(
          'Nous vous enverrons un code de vérification.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: emailController,
          decoration: InputDecoration(
            labelText: 'Email',
            errorText: emailError,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[200],
          ),
          keyboardType: TextInputType.emailAddress,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          onChanged: (value) => onSubmitted(value),
          onFieldSubmitted: onSubmitted,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              onPressed: onBack,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Retour', style: TextStyle(color: Colors.black)),
            ),
            AnimatedBuilder(
              animation: buttonScaleAnimation,
              builder: (context, child) {
                return GestureDetector(
                  onTap: isEmailValid ? onNext : null,
                  child: Transform.scale(
                    scale: buttonScaleAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                      decoration: BoxDecoration(
                        color: isEmailValid ? const Color(0xFF0B356A) : Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Suivant',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: onGoogleSignIn,
          child: const Text('Connexion avec Google', style: TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }
}