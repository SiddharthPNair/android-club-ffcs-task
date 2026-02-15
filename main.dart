import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Speed Clicker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: const StartScreen(),
    );
  }
}

// screen 1: start screen
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _highScore = prefs.getInt('high_score') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueAccent,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.touch_app, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              "SPEED CLICKER",
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              "Made by Siddharth Nair",
              style: const TextStyle(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Best Score: $_highScore",
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.yellowAccent),
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GameScreen()),
                ).then((_) => _loadHighScore());
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                backgroundColor: Colors.white,
                foregroundColor: Colors.blueAccent,
              ),
              child: const Text("START GAME", style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}

// screen 2: game screen
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _score = 0;
  int _timeLeft = 10;
  Timer? _timer;
  bool _gameStarted = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _gameStarted = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _timer?.cancel();
          _gameStarted = false;
          _navigateToResult();
        }
      });
    });
  }

  void _incrementScore() {
    if (_timeLeft > 0) {
      setState(() {
        _score++;
      });
    }
  }

  void _navigateToResult() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ResultScreen(score: _score)),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tap Fast!")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text("Time: $_timeLeft", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
          Text("Score: $_score", style: const TextStyle(fontSize: 30, color: Colors.grey)),
          Center(
            child: GestureDetector(
              onTap: _incrementScore,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 20)],
                ),
                child: const Center(
                  child: Text("TAP!", style: TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// screen 3: end screen
class ResultScreen extends StatefulWidget {
  final int score;
  const ResultScreen({super.key, required this.score});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isNewHigh = false;

  @override
  void initState() {
    super.initState();
    _checkAndSaveScore();
  }

  Future<void> _checkAndSaveScore() async {
    final prefs = await SharedPreferences.getInstance();
    final int currentHigh = prefs.getInt('high_score') ?? 0;

    if (widget.score > currentHigh) {
      await prefs.setInt('high_score', widget.score);
      setState(() {
        _isNewHigh = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("GAME OVER", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 20),
            Text("Score: ${widget.score}", style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 10),
            if (_isNewHigh)
              const Text("🏆 NEW HIGH SCORE! 🏆", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange)),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Main Menu"),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const GameScreen()));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                  child: const Text("Play Again"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}