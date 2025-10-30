import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneStep extends StatelessWidget {
  final TextEditingController phoneController;
  final String? phoneError;
  final bool isPhoneValid;
  final VoidCallback onNext;
  final VoidCallback onCountrySelector;
  final String selectedCountry;
  final String selectedCountryCode;
  final List<Map<String, String>> countries;
  final Animation<double> buttonScaleAnimation;
  final Function(String) onSubmitted;

  const PhoneStep({
    super.key,
    required this.phoneController,
    required this.phoneError,
    required this.isPhoneValid,
    required this.onNext,
    required this.onCountrySelector,
    required this.selectedCountry,
    required this.selectedCountryCode,
    required this.countries,
    required this.buttonScaleAnimation,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Entrez votre numéro de téléphone',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 10),
        Text(
          'Nous vous enverrons un code de vérification.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            GestureDetector(
              onTap: onCountrySelector,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$selectedCountryCode (${countries.firstWhere((c) => c['dialCode'] == selectedCountryCode)['flag']})'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'Numéro de téléphone',
                  errorText: phoneError,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (value) => onSubmitted(value),
                onFieldSubmitted: onSubmitted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox.shrink(),
            AnimatedBuilder(
              animation: buttonScaleAnimation,
              builder: (context, child) {
                return GestureDetector(
                  onTap: isPhoneValid ? onNext : null,
                  child: Transform.scale(
                    scale: buttonScaleAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                      decoration: BoxDecoration(
                        color: isPhoneValid ? const Color(0xFF0B356A) : Colors.grey[300],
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
      ],
    );
  }
}