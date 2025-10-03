import 'package:calmi/breathing_exercise.dart';
import 'package:calmi/meditation_exercise.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class Exercises extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercises'),
        backgroundColor: const Color(0xFF2E86C1), 
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFA7D8F0), Color(0xFF2E86C1)], 
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              buildExerciseCard(
                context,
                title: 'Breathing Exercise',
                lottieAsset: 'assets/images/Breathing.json',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Breathing()),
                  );
                },
              ),
              const SizedBox(height: 20),
              buildExerciseCard(
                context,
                title: 'Meditation',
                lottieAsset: 'assets/images/Meditation.json', 
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Meditation()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildExerciseCard(BuildContext context,
      {required String title,
      required String lottieAsset,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 140,
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Lottie.asset(
                lottieAsset,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 20),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ),

            const Icon(Icons.arrow_forward_ios, color: Colors.indigo),
          ],
        ),
      ),
    );
  }
}
