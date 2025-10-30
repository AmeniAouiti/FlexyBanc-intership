import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmailVerificationStep extends StatelessWidget {
  final List<TextEditingController> codeControllers;
  final List<FocusNode> focusNodes;
  final String email;
  final int timerSeconds;
  final bool isCodeValid;
  final VoidCallback onNext;
  final VoidCallback onResend;
  final Animation<double> buttonScaleAnimation;
  final Animation<double> codeScaleAnimation;
  final AnimationController timerAnimationController;
  final Function(String) onCodeChanged;

  const EmailVerificationStep({
    super.key,
    required this.codeControllers,
    required this.focusNodes,
    required this.email,
    required this.timerSeconds,
    required this.isCodeValid,
    required this.onNext,
    required this.onResend,
    required this.buttonScaleAnimation,
    required this.codeScaleAnimation,
    required this.timerAnimationController,
    required this.onCodeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vérifiez votre email',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 10),
        Text(
          'Un code a été envoyé à $email',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: AnimatedBuilder(
                animation: codeScaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: codeScaleAnimation.value,
                    child: SizedBox(
                      width: 50,
                      child: TextFormField(
                        controller: codeControllers[index],
                        focusNode: focusNodes[index],
                        decoration: InputDecoration(
                          counterText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(1),
                        ],
                        onChanged: (value) => onCodeChanged(value),
                        textAlign: TextAlign.center,
                        onFieldSubmitted: (_) {
                          if (index < 3) focusNodes[index + 1].requestFocus();
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
        const SizedBox(height: 20),
        Text(
          'Temps restant: $timerSeconds s',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: buttonScaleAnimation,
              builder: (context, child) {
                return GestureDetector(
                  onTap: isCodeValid ? onNext : null,
                  child: Transform.scale(
                    scale: buttonScaleAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                      decoration: BoxDecoration(
                        color: isCodeValid ? const Color(0xFF0B356A) : Colors.grey[300],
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
            const SizedBox(width: 10),
            TextButton(
              onPressed: timerSeconds == 0 ? onResend : null,
              child: Text(
                'Renvoyer',
                style: TextStyle(color: timerSeconds == 0 ? Colors.blue : Colors.grey),
              ),
            ),
          ],
        ),
      ],
    );
  }
}