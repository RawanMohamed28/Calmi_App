import 'dart:async';
import 'package:flutter/material.dart';

class Breathing extends StatefulWidget {
  const Breathing({super.key});

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  Timer? _timer;
  int _remainingSeconds = 60;
  bool _isRunning = false;
  bool _inhale = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnim = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => startBreathing());
  }

  void startBreathing() {
    if (_isRunning) return;
    setState(() {
      _remainingSeconds = 60;
      _isRunning = true;
      _inhale = true;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingSeconds -= 1;
        if (_remainingSeconds <= 0) {
          stopBreathing();
        }
      });
    });

    runCycle();
  }

  void runCycle() {
    if (!_isRunning) return;

    if (_inhale) {
      _controller.forward(from: 0).whenComplete(() {
        if (!_isRunning) return;
        setState(() => _inhale = false);
        runCycle();
      });
    } else {
      _controller.reverse(from: 1).whenComplete(() {
        if (!_isRunning) return;
        setState(() => _inhale = true);
        runCycle();
      });
    }
  }

  void stopBreathing() {
    _timer?.cancel();
    _controller.stop();
    setState(() {
      _isRunning = false;
      _remainingSeconds = 0;
    });
  }

  void resetBreathing() {
    stopBreathing();
    setState(() {
      _remainingSeconds = 60;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color topColor = Color(0xFFA7D8F0);
    const Color bottomColor = Color(0xFF2E86C1);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [topColor, bottomColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Breathing Exercise',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_remainingSeconds}s',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _scaleAnim,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnim.value,
                          child: Container(
                            height: 220,
                            width: 220,
                            decoration: BoxDecoration(
                              gradient: const RadialGradient(
                                colors: [Colors.white70, Colors.white24],
                                center: Alignment(-0.2, -0.2),
                                radius: 0.9,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _isRunning
                                    ? (_inhale ? 'Inhale' : 'Exhale')
                                    : (_remainingSeconds == 0
                                        ? 'Done'
                                        : 'Press Start'),
                                style: const TextStyle(
                                  color: Colors.indigo,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isRunning ? null : startBreathing,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Start (1 min)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isRunning ? stopBreathing : resetBreathing,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.15),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(_isRunning ? 'Stop' : 'Reset'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
