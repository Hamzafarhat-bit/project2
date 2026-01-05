import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'answercard.dart';
import 'nextbutton.dart';
import 'resultscreen.dart';

// Question model
class Question {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  Question({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
    );
  }
}

// Quiz Screen
class QuizScreen extends StatefulWidget {
  final int userId;

  const QuizScreen({super.key, required this.userId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> questions = [];
  bool loading = true;
  int? selectedAnswerIndex;
  bool questionConfirmed = false;
  int questionIndex = 0;
  int score = 0;
  bool sendingScore = false;

  @override
  void initState() {
    super.initState();
    fetchQuestions();
  }

  // Fetch questions from API
  Future<void> fetchQuestions() async {
    try {
      var url = Uri.parse(
          "https://onlinedarss.atwebpages.com/quiz_api/get_questions.php");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          questions = List<Question>.from(
              data['questions'].map((q) => Question.fromJson(q)));
        }
      }
    } catch (e) {
      print("Error fetching questions: $e");
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  void pickAnswer(int index) {
    if (!questionConfirmed) {
      setState(() {
        selectedAnswerIndex = index;
      });
    }
  }

  void confirmAnswer() {
    if (selectedAnswerIndex != null && !questionConfirmed) {
      final question = questions[questionIndex];
      if (selectedAnswerIndex == question.correctAnswerIndex) {
        score++;
      }
      setState(() {
        questionConfirmed = true;
      });
    }
  }

  void goToNextQuestion() {
    if (questionIndex < questions.length - 1) {
      setState(() {
        questionIndex++;
        selectedAnswerIndex = null;
        questionConfirmed = false;
      });
    }
  }

  Future<void> submitScore() async {
    setState(() => sendingScore = true);
    try {
      var url = Uri.parse(
          "https://onlinedarss.atwebpages.com/quiz_api/save_result.php");
      await http.post(url,
          body: jsonEncode({"userId": widget.userId, "score": score}));
    } catch (e) {
      print("Error submitting score: $e");
    } finally {
      setState(() => sendingScore = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: score,
            userId: widget.userId,
            totalQuestions: questions.length, // pass total questions
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (questions.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No questions available.")),
      );
    }

    final question = questions[questionIndex];
    bool isLastQuestion = questionIndex == questions.length - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              question.question,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => pickAnswer(index),
                    child: AnswerCard(
                      currentIndex: index,
                      question: question.options[index],
                      isSelected: selectedAnswerIndex == index,
                      selectedAnswerIndex: selectedAnswerIndex,
                      correctAnswerIndex: question.correctAnswerIndex,
                      questionConfirmed: questionConfirmed,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selectedAnswerIndex != null && !questionConfirmed
                  ? confirmAnswer
                  : null,
              child: const Text("Confirm Answer"),
            ),
            const SizedBox(height: 10),
            isLastQuestion
                ? RectangularButton(
              onPressed:
              questionConfirmed && !sendingScore ? submitScore : null,
              label: sendingScore ? 'Submitting...' : 'Finish',
            )
                : RectangularButton(
              onPressed: questionConfirmed ? goToNextQuestion : null,
              label: 'Next',
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: questionConfirmed
                  ? null
                  : () {
                setState(() {
                  selectedAnswerIndex = null;
                });
              },
              child: const Text("Clear Answer"),
            ),
          ],
        ),
      ),
    );
  }
}

