import 'package:flutter/material.dart';

class ActivityTypeScreen extends StatelessWidget {
  final Function(String) onNext;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  const ActivityTypeScreen({
    super.key,
    required this.onNext,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    String? selectedType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Étape ${currentStep} sur $totalSteps',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 20),
        Text(
          'Type d\'activité',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 10),
        Text(
          'Sélectionnez le domaine d\'activité de votre entreprise.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.grey[200],
          ),
          hint: const Text('Sélectionner un domaine'),
          items: ['Technologie', 'Commerce', 'Finance', 'Santé', 'Éducation'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (value) {
            selectedType = value;
          },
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
            ElevatedButton(
              onPressed: () {
                if (selectedType != null) {
                  onNext(selectedType!);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: selectedType != null ? const Color(0xFF0B356A) : Colors.grey[300],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Suivant', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ],
    );
  }
}