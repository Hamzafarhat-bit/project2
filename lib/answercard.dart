import 'package:flutter/material.dart';

class AnswerCard extends StatelessWidget {
  const AnswerCard({
    super.key,
    required this.question,
    required this.isSelected,
    required this.currentIndex,
    required this.correctAnswerIndex,
    required this.selectedAnswerIndex,
    required this.questionConfirmed,
  });

  final String question;
  final bool isSelected;
  final int currentIndex;
  final int? correctAnswerIndex;
  final int? selectedAnswerIndex;
  final bool questionConfirmed;

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.blue;
    Color backgroundColor = Colors.blue.shade300;

    if (questionConfirmed) {
    if (currentIndex == correctAnswerIndex) {
    borderColor = Colors.green;
    backgroundColor = Colors.green.shade300;
    } else if (isSelected && currentIndex != correctAnswerIndex) {
    borderColor = Colors.red;
    backgroundColor = Colors.red.shade300;
    }
    } else if (isSelected) {
    borderColor = Colors.blue.shade900;
    backgroundColor = Colors.blue.shade400;
    }

    return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Container(
    height: 70,
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
    color: backgroundColor,
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: borderColor, width: 2),
    ),
    child: Row(
    children: [
    Expanded(
    child: Text(
    question,
    style: const TextStyle(fontSize: 16, color: Colors.white),
    ),
    ),
    if (questionConfirmed && currentIndex == correctAnswerIndex)
    const Icon(Icons.check_circle, color: Colors.green),
    if (questionConfirmed &&
    isSelected &&
    currentIndex != correctAnswerIndex)
    const Icon(Icons.cancel, color: Colors.red),
    ],
    ),
    ),
    );


    }
}
