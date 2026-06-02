import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const CalculatorGameApp());

class CalculatorGameApp extends StatelessWidget {
  const CalculatorGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  int level = 1;
  int score = 0;
  int timeLeft = 10;
  int num1 = 0;
  int num2 = 1;
  String operator = '+';
  int correctAnswer = 0;
  String userInput = '';
  String feedback = '';
  Color feedbackColor = Colors.green;
  Timer? _timer;
  bool gameOver = false;
  
  // New variables for lives system
  int lives = 3;
  bool isAnswerLocked = false; // Prevents multiple submissions for same question

  @override
  void initState() {
    super.initState();
    _generateQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateQuestion() {
    int maxNum = 5 + (level * 5);

    List<String> availableOps = ['+'];
    if (level >= 2) availableOps.add('-');
    if (level >= 3) availableOps.add('×');
    if (level >= 4) availableOps.add('÷');

    operator = availableOps[_random.nextInt(availableOps.length)];

    if (operator == '+') {
      num1 = _random.nextInt(maxNum) + 1;
      num2 = _random.nextInt(maxNum) + 1;
      correctAnswer = num1 + num2;
    } else if (operator == '-') {
      num1 = _random.nextInt(maxNum) + 1;
      num2 = _random.nextInt(num1) + 1;
      correctAnswer = num1 - num2;
    } else if (operator == '×') {
      num1 = _random.nextInt(10) + 1;
      num2 = _random.nextInt(10) + 1;
      correctAnswer = num1 * num2;
    } else {
      num2 = _random.nextInt(9) + 2;
      correctAnswer = _random.nextInt(10) + 1;
      num1 = num2 * correctAnswer;
    }

    userInput = '';
    feedback = '';
    isAnswerLocked = false; // Unlock for new question
  }

  void _startTimer() {
    _timer?.cancel();
    timeLeft = 10;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft <= 0 && !gameOver) {
        timer.cancel();
        setState(() {
          // Timer ran out - lose a life
          _loseLife(reason: 'Time\'s up!');
        });
      } else if (timeLeft > 0 && !gameOver) {
        setState(() {
          timeLeft--;
        });
      }
    });
  }

  void _loseLife({String reason = 'Wrong answer!'}) {
    if (isAnswerLocked || gameOver) return;
    
    isAnswerLocked = true;
    lives--;
    
    if (lives <= 0) {
      // Game over - no lives left
      _timer?.cancel();
      setState(() {
        gameOver = true;
        feedback = reason;
        feedbackColor = Colors.redAccent;
      });
    } else {
      // Still have lives - show feedback and continue
      setState(() {
        feedback = '✗ $reason $lives ${lives == 1 ? 'life' : 'lives'} left!';
        feedbackColor = Colors.redAccent;
      });
      
      // Wait a bit then generate new question
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted || gameOver) return;
        setState(() {
          _generateQuestion();
          _startTimer();
        });
      });
    }
  }

  void _onKeyPress(String value) {
    if (gameOver || isAnswerLocked) return;
    setState(() {
      if (value == '⌫') {
        if (userInput.isNotEmpty) {
          userInput = userInput.substring(0, userInput.length - 1);
        }
      } else if (value == '-' && userInput.isEmpty) {
        userInput = '-';
      } else {
        userInput += value;
      }
    });
  }

  void _submitAnswer() {
    if (gameOver || userInput.isEmpty || isAnswerLocked) return;
    final entered = int.tryParse(userInput);
    if (entered == null) return;

    if (entered == correctAnswer) {
      // Correct answer - no lives lost
      isAnswerLocked = true;
      score += level * 10;
      
      // Level up condition
      if (score >= level * 30) {
        level++;
        setState(() {
          feedback = '✓ Level Up! +${level * 10} points';
          feedbackColor = Colors.green;
        });
      } else {
        setState(() {
          feedback = '✓ Correct! +${level * 10} points';
          feedbackColor = Colors.green;
        });
      }
      
      // Wait then generate new question
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        setState(() {
          _generateQuestion();
          _startTimer();
        });
      });
    } else {
      // Wrong answer - lose a life
      _loseLife(reason: 'Wrong answer!');
    }
  }

  void _restartGame() {
    setState(() {
      level = 1;
      score = 0;
      lives = 3;
      gameOver = false;
      isAnswerLocked = false;
    });
    _generateQuestion();
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: SingleChildScrollView(
          child: gameOver ? _buildGameOver() : _buildGame(),
        ),
      ),
    );
  }

  Widget _buildGame() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),

          // Top bar with lives
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoChip('Level', '$level', Colors.purpleAccent),
              _livesWidget(),
              _timerWidget(),
              _infoChip('Score', '$score', Colors.amberAccent),
            ],
          ),

          const SizedBox(height: 30),

          // Question box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: const Color(0xFF16213E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.purpleAccent.withOpacity(0.4)),
            ),
            child: Text(
              '$num1  $operator  $num2  =  ?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Answer display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF0F3460),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              userInput.isEmpty ? '?' : userInput,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: userInput.isEmpty ? Colors.white38 : Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Feedback text
          SizedBox(
            height: 40,
            child: Text(
              feedback,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: feedbackColor,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Number pad
          _buildKeypad(),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    final rows = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['-', '0', '⌫'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((k) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _key(k),
              )).toList(),
            ),
          ),
        ),

        const SizedBox(height: 6),

        // Submit button
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _submitAnswer,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purpleAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'SUBMIT',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _key(String label) {
    return GestureDetector(
      onTap: () => _onKeyPress(label),
      child: Container(
        width: 80,
        height: 56,
        decoration: BoxDecoration(
          color: label == '⌫'
              ? Colors.redAccent.withOpacity(0.2)
              : const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _livesWidget() {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return Icon(
              index < lives ? Icons.favorite : Icons.favorite_border,
              color: index < lives ? Colors.redAccent : Colors.white30,
              size: 20,
            );
          }),
        ),
        const Text(
          'LIVES',
          style: TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ],
    );
  }

  Widget _timerWidget() {
    final color = timeLeft <= 3 ? Colors.redAccent : Colors.cyanAccent;
    return Column(
      children: [
        Text(
          '$timeLeft',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const Text(
          'secs',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _infoChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildGameOver() {
    return SizedBox(
      height: 600,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('💀', style: TextStyle(fontSize: 70)),
              const SizedBox(height: 16),
              const Text(
                "Game Over!",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Final Score: $score',
                style: const TextStyle(
                  fontSize: 30,
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Level reached: $level',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.purpleAccent,
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _restartGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 52,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Play Again',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}