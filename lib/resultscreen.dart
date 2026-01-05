import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'quizscreen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int userId;
  final int totalQuestions; // total questions passed from QuizScreen

  const ResultScreen({
    super.key,
    required this.score,
    required this.userId,
    required this.totalQuestions,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  List<Map<String, dynamic>> leaderboard = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchLeaderboard();
  }

  Future<void> fetchLeaderboard() async {
    setState(() => loading = true);
    try {
      var url = Uri.parse(
          "https://onlinedarss.atwebpages.com/quiz_api/get_leaderboard.php");
      var response = await http.post(
        url,
        body: jsonEncode({"userId": widget.userId}),
      );

      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        leaderboard = List<Map<String, dynamic>>.from(data['scores']);
      }
    } catch (e) {
      print("Error fetching leaderboard: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double percentage = (widget.score / widget.totalQuestions) * 100;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Your Score',
                style: TextStyle(
                    fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 20),
              Text(
                '${widget.score} / ${widget.totalQuestions} (${percentage.round()}%)',
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const SizedBox(height: 30),
              const Text(
                'Leaderboard',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              loading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                width: 350,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: leaderboard.length,
                  itemBuilder: (context, index) {
                    final user = leaderboard[index];
                    return ListTile(
                      leading: Text(
                        '${index + 1}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      title: Text(
                        user['name'],
                        style: const TextStyle(fontSize: 20),
                      ),
                      trailing: Text(
                        '${user['score']}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            QuizScreen(userId: widget.userId)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                ),
                child: const Text(
                  'Restart Quiz',
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
