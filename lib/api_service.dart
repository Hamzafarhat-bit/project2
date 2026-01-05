import 'dart:convert';
import 'package:http/http.dart' as http;
import 'question_module.dart';
import 'dart:math';

class ApiService {
  static Future<List<Question>> fetchQuestions() async {
    final url = Uri.parse('https://opentdb.com/api.php?amount=10&type=multiple');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List results = data['results'];
      List<Question> questions = [];

      for (var item in results) {
        List<String> options = List<String>.from(item['incorrect_answers']);
        options.add(item['correct_answer']);
        options.shuffle(Random());

        int correctIndex = options.indexOf(item['correct_answer']);

        questions.add(Question(
          question: item['question'],
          options: options,
          correctAnswerIndex: correctIndex,
        ));
      }
      return questions;
    } else {
      throw Exception('Failed to load questions');
    }
  }
}
