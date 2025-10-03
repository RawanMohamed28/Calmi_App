import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HabitTracker extends StatefulWidget {
  @override
  _HabitTrackerState createState() => _HabitTrackerState();
}

class _HabitTrackerState extends State<HabitTracker> {
  final user = FirebaseAuth.instance.currentUser;

  Future<void> addHabit(String title, int goal) async {
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("habits")
        .add({
      "title": title,
      "count": 0,
      "goal": goal,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteHabit(String id) async {
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("habits")
        .doc(id)
        .delete();
  }

  Future<void> updateHabitCount(String id, int newCount) async {
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("habits")
        .doc(id)
        .update({"count": newCount});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Habit Tracker"),
        backgroundColor: const Color(0xFF2E86C1),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFA7D8F0), Color(0xFF2E86C1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: Lottie.asset("assets/images/Schedule.json"),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(user!.uid)
                    .collection("habits")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text("Error loading habits"));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final habits = snapshot.data!.docs;

                  if (habits.isEmpty) {
                    return const Center(
                      child: Text(
                        "No habits yet. Add one!",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      final id = habit.id;
                      final title = habit["title"];
                      final count = habit["count"];
                      final goal = habit["goal"];
                      double progress = goal > 0 ? count / goal : 0;
                      bool isCompleted = count >= goal;

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 6,
                        margin: const EdgeInsets.only(bottom: 16),
                        color: Colors.white.withOpacity(0.9),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.redAccent),
                                    onPressed: () => deleteHabit(id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  if (!isCompleted) ...[
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle,
                                          color: Colors.indigo),
                                      onPressed: () {
                                        if (count > 0) {
                                          updateHabitCount(id, count - 1);
                                        }
                                      },
                                    ),
                                    Text(
                                      "$count",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle,
                                          color: Colors.indigo),
                                      onPressed: () {
                                        if (count < goal) {
                                          updateHabitCount(id, count + 1);
                                        }
                                      },
                                    ),
                                    const SizedBox(width: 10),
                                    Text("/ $goal"),
                                  ] else
                                    const Icon(Icons.check_circle,
                                        color: Colors.green, size: 32),
                                ],
                              ),

                              const SizedBox(height: 10),

                              LinearProgressIndicator(
                                value: progress,
                                color:
                                    isCompleted ? Colors.green : Colors.indigo,
                                backgroundColor: Colors.grey[300],
                                minHeight: 8,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          _showAddHabitDialog(context);
        },
      ),
    );
  }

  void _showAddHabitDialog(BuildContext context) {
    String newTitle = "";
    int newGoal = 1;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add New Habit"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: "Habit Name"),
              onChanged: (value) {
                newTitle = value;
              },
            ),
            TextField(
              decoration: const InputDecoration(labelText: "Goal (per day)"),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                newGoal = int.tryParse(value) ?? 1;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Add"),
            onPressed: () {
              if (newTitle.isNotEmpty) {
                addHabit(newTitle, newGoal);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
