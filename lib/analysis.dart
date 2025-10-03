// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalysisPage extends StatefulWidget {
  @override
  _AnalysisPageState createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  final user = FirebaseAuth.instance.currentUser;

  bool _loading = true;

  int totalHabits = 0;
  int completedHabits = 0;

  int happyCount = 0;
  int sadCount = 0;
  int calmCount = 0;
  int stressedCount = 0;
  String moodSummary = "Unknown";

  Map<String, int> sessionsPerDay = {};

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    if (user == null) return;

    final habitsSnap = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("habits")
        .get();

    totalHabits = habitsSnap.docs.length;
    completedHabits =
        habitsSnap.docs.where((doc) => doc["count"] >= doc["goal"]).length;

    final journalSnap = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("journals")
        .get();

    happyCount = 0;
    sadCount = 0;
    calmCount = 0;
    stressedCount = 0;

    for (var doc in journalSnap.docs) {
      final emotion = doc["emotion"] ?? "Unknown";
      switch (emotion) {
        case "Happy":
          happyCount++;
          break;
        case "Sad":
          sadCount++;
          break;
        case "Calm":
          calmCount++;
          break;
        case "Stressed":
          stressedCount++;
          break;
      }
    }

    // Mood summary
    if (happyCount >= sadCount &&
        happyCount >= calmCount &&
        happyCount >= stressedCount) {
      moodSummary = "😊 Mostly Happy";
    } else if (sadCount >= happyCount &&
        sadCount >= calmCount &&
        sadCount >= stressedCount) {
      moodSummary = "😢 Mostly Sad";
    } else if (calmCount >= happyCount &&
        calmCount >= sadCount &&
        calmCount >= stressedCount) {
      moodSummary = "😌 Mostly Calm";
    } else if (stressedCount >= happyCount &&
        stressedCount >= sadCount &&
        stressedCount >= calmCount) {
      moodSummary = "😰 Mostly Stressed";
    } else {
      moodSummary = "🤔 Mixed Feelings";
    }

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 6));

    final sessionSnap = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("sessions")
        .where("date", isGreaterThanOrEqualTo: weekAgo)
        .get();

    sessionsPerDay = {};
    for (var i = 0; i < 7; i++) {
      final day = weekAgo.add(Duration(days: i));
      final key = "${day.month}/${day.day}";
      sessionsPerDay[key] = 0;
    }

    for (var doc in sessionSnap.docs) {
      final date = (doc["date"] as Timestamp).toDate();
      final key = "${date.month}/${date.day}";
      if (sessionsPerDay.containsKey(key)) {
        sessionsPerDay[key] = sessionsPerDay[key]! + 1;
      }
    }

    setState(() {
      _loading = false;
    });
  }

  Widget _habitCircle() {
    double percent = totalHabits > 0 ? (completedHabits / totalHabits) : 0;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlue.shade200, Colors.lightBlue.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Habits Progress",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 12,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ),
                Text("${(percent * 100).toStringAsFixed(1)}%",
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white))
              ],
            ),
            const SizedBox(height: 12),
            Text(
              "$completedHabits of $totalHabits completed",
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _journalCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.cyan.shade200, Colors.cyan.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Journals Mood",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(moodSummary,
                style: const TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: const [Text("😀", style: TextStyle(color: Colors.white)), Text("Joyful", style: TextStyle(color: Colors.white70))]),
                Column(children: const [Text("😢", style: TextStyle(color: Colors.white)), Text("Sad", style: TextStyle(color: Colors.white70))]),
                Column(children: const [Text("😌", style: TextStyle(color: Colors.white)), Text("Calm", style: TextStyle(color: Colors.white70))]),
                Column(children: const [Text("😰", style: TextStyle(color: Colors.white)), Text("Stressed", style: TextStyle(color: Colors.white70))]),
              ],
            ),
            const SizedBox(height: 8),
            Text("Counts: 😀 $happyCount | 😢 $sadCount | 😌 $calmCount | 😰 $stressedCount",
                style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Widget _sessionChart() {
    final entries = sessionsPerDay.entries.toList();
    final spots = List.generate(
        entries.length, (i) => FlSpot(i.toDouble(), entries[i].value.toDouble()));
    final labels = entries.map((e) => e.key).toList();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade100, Colors.purple.shade300],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Sessions This Week",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: LineChart(LineChartData(
                gridData: FlGridData(show: true, drawHorizontalLine: true, drawVerticalLine: true),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        int idx = value.toInt();
                        if (idx < 0 || idx >= labels.length) return const SizedBox();
                        return Text(labels[idx],
                            style: const TextStyle(fontSize: 12, color: Colors.white));
                      },
                      interval: 1,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        return Text(value.toInt().toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 12));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    barWidth: 3,
                    color: Colors.white,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 4,
                        color: Colors.white,
                        strokeWidth: 0,
                      ),
                    ),
                  )
                ],
              )),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Analysis"),
        backgroundColor: const Color(0xFF2E86C1),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFA7D8F0), Color(0xFF2E86C1)], // نفس لون Habit Card
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _habitCircle(),
                    const SizedBox(height: 20),
                    _journalCard(),
                    const SizedBox(height: 20),
                    _sessionChart(),
                  ],
                ),
              ),
            ),
    );
  }
}
