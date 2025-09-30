import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:percent_indicator/percent_indicator.dart';

void main() {
  runApp(const WorkoutApp());
}

class Exercise {
  final String id;
  final String name;
  final int duration; // seconds
  final String description;

  Exercise({
    required this.id,
    required this.name,
    required this.duration,
    required this.description,
  });
}

String _id(String s) =>
    '${s}_${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

// === Bodyweight Plan ===
final List<Exercise> _bodyweightPlan = [
  Exercise(id: _id('JumpSquats'), name: 'Jump Squats', duration: 45, description: 'Explode up from squat and land softly.'),
  Exercise(id: _id('PushUps'), name: 'Push-Ups', duration: 45, description: 'Lower chest near floor, push back up.'),
  Exercise(id: _id('Plank'), name: 'Plank', duration: 60, description: 'Hold strong core, body straight.'),
  Exercise(id: _id('MountainClimbers'), name: 'Mountain Climbers', duration: 45, description: 'Drive knees quickly toward chest.'),
  Exercise(id: _id('Burpees'), name: 'Burpees', duration: 45, description: 'Drop into push-up, jump explosively.'),
  Exercise(id: _id('Lunges'), name: 'Forward Lunges', duration: 45, description: 'Step forward, lower back knee close to ground.'),
  Exercise(id: _id('GluteBridge'), name: 'Glute Bridge', duration: 45, description: 'Lift hips up, squeeze glutes.'),
  Exercise(id: _id('SupermanHold'), name: 'Superman Hold', duration: 45, description: 'Lift arms and legs off floor, hold.'),
  Exercise(id: _id('RussianTwists'), name: 'Russian Twists', duration: 45, description: 'Twist torso side-to-side.'),
  Exercise(id: _id('LegRaises'), name: 'Leg Raises', duration: 45, description: 'Keep core tight, raise legs up slowly.'),
];

// === Dumbbell Plan ===
final List<Exercise> _dumbbellPlan = [
  Exercise(id: _id('GobletSquat'), name: 'Dumbbell Goblet Squat', duration: 45, description: 'Hold DB at chest, squat deep.'),
  Exercise(id: _id('DBLunges'), name: 'Dumbbell Reverse Lunges', duration: 45, description: 'Step back, alternate legs.'),
  Exercise(id: _id('RDL'), name: 'Dumbbell Deadlifts', duration: 60, description: 'Hinge at hips, back flat.'),
  Exercise(id: _id('DBCurls'), name: 'Bicep Curls', duration: 45, description: 'Controlled full range.'),
  Exercise(id: _id('OHPress'), name: 'Overhead Press', duration: 45, description: 'Press DBs overhead, no arch.'),
  Exercise(id: _id('LateralRaises'), name: 'Lateral Raises', duration: 45, description: 'Lift DBs to shoulder height, arms slightly bent.'),
  Exercise(id: _id('RenegadeRows'), name: 'Renegade Rows', duration: 45, description: 'Row DBs in push-up position, alternate arms.'),
  Exercise(id: _id('DBChestPress'), name: 'Dumbbell Chest Press', duration: 45, description: 'Press DBs upward from chest, controlled.'),
  Exercise(id: _id('HammerCurls'), name: 'Hammer Curls', duration: 45, description: 'Curl with neutral grip for forearms.'),
  Exercise(id: _id('DBSideBend'), name: 'Dumbbell Side Bends', duration: 45, description: 'Hold DB, bend sideways to engage obliques.'),
];


List<Exercise> buildQueue(List<Exercise> plan) {
  const blockSize = 5;
  final queue = <Exercise>[];
  final blocks = (plan.length / blockSize).floor();
  for (var b = 0; b < blocks; b++) {
    final block = plan.sublist(b * blockSize, b * blockSize + blockSize);
    for (var round = 0; round < 3; round++) {
      queue.addAll(block.map((e) =>
          Exercise(id: '${e.id}_r$round', name: e.name, duration: e.duration, description: e.description)));
    }
  }
  return queue;
}

class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Workout Timer",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: Colors.white),
          bodyLarge: TextStyle(fontSize: 18, color: Colors.white70),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pinkAccent, brightness: Brightness.dark),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedPlan = 'Bodyweight';
  late List<Exercise> queue;
  int index = 0;
  int timeLeft = 0;
  bool running = false;
  bool soundOn = true;
  Timer? timer;
  final player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    queue = buildQueue(_bodyweightPlan);
    if (queue.isNotEmpty) timeLeft = queue[0].duration;
  }

  @override
  void dispose() {
    timer?.cancel();
    player.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _beep({bool doubleBeep = false}) async {
    if (!soundOn) return;
    final src = doubleBeep
        ? AssetSource('beep_double.wav')
        : AssetSource('beep_single.wav');
    await player.play(src);
    HapticFeedback.mediumImpact();
  }

  void switchPlan(String plan) {
    setState(() {
      selectedPlan = plan;
      queue = plan == 'Bodyweight'
          ? buildQueue(_bodyweightPlan)
          : buildQueue(_dumbbellPlan);
      index = 0;
      timeLeft = queue.isNotEmpty ? queue[0].duration : 0;
      running = false;
      timer?.cancel();
      WakelockPlus.disable();
    });
  }

  void startPause() {
    setState(() => running = !running);
    if (running) {
      WakelockPlus.enable();
      timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    } else {
      timer?.cancel();
      WakelockPlus.disable();
    }
  }

  void tick() async {
    if (!mounted) return;
    setState(() => timeLeft -= 1);
    if (timeLeft <= 0) {
      await _beep();
      if (index + 1 < queue.length) {
        setState(() {
          index++;
          timeLeft = queue[index].duration;
        });
      } else {
        timer?.cancel();
        WakelockPlus.disable();
        setState(() => running = false);
        await _beep(doubleBeep: true);
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Workout Complete'),
            content: const Text("Great job — you've finished the workout!"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
            ],
          ),
        );
      }
    }
  }

  void skip() {
    if (index + 1 < queue.length) {
      setState(() {
        index++;
        timeLeft = queue[index].duration;
      });
    }
  }

  void reset() {
    timer?.cancel();
    WakelockPlus.disable();
    setState(() {
      running = false;
      index = 0;
      queue = selectedPlan == 'Bodyweight'
          ? buildQueue(_bodyweightPlan)
          : buildQueue(_dumbbellPlan);
      timeLeft = queue.isNotEmpty ? queue[0].duration : 0;
    });
  }

  double percentComplete() {
    final total = queue.fold<int>(0, (p, e) => p + e.duration);
    final done = queue.take(index).fold<int>(0, (p, e) => p + e.duration) +
        (queue.isNotEmpty ? (queue[index].duration - timeLeft) : 0);
    return total > 0 ? done / total : 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final current = queue.isNotEmpty ? queue[index] : null;
    final next = (index + 1 < queue.length) ? queue[index + 1] : null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text("Workout Timer", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              // Plan selector chips
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(label: const Text('Bodyweight'), selected: selectedPlan == 'Bodyweight', onSelected: (_) => switchPlan('Bodyweight')),
                  const SizedBox(width: 8),
                  ChoiceChip(label: const Text('Dumbbell'), selected: selectedPlan == 'Dumbbell', onSelected: (_) => switchPlan('Dumbbell')),
                ],
              ),
              const SizedBox(height: 20),
              // Glassmorphic current exercise card
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  key: ValueKey(index),
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.white.withOpacity(0.1),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 16, offset: const Offset(4, 8))],
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.2),
                  ),
                  child: Column(
                    children: [
                      Text(current?.name ?? "-", style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      Text(formatTime(timeLeft), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(current?.description ?? "-", style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Circular + linear progress
              CircularPercentIndicator(
                radius: 80,
                lineWidth: 12,
                percent: current != null ? (1 - timeLeft / current.duration) : 0,
                center: Text("$timeLeft s", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                progressColor: Colors.pinkAccent,
                backgroundColor: Colors.white24,
                animation: true,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: LinearProgressIndicator(
                  value: percentComplete(),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(12),
                  valueColor: const AlwaysStoppedAnimation(Colors.tealAccent),
                  backgroundColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 20),
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(onPressed: startPause, child: Text(running ? 'Pause' : 'Start')),
                  ElevatedButton(onPressed: skip, child: const Text('Skip')),
                  ElevatedButton(onPressed: reset, child: const Text('Reset')),
                ],
              ),
              const SizedBox(height: 12),
              Text("Next: ${next?.name ?? "-"}", style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }

  String formatTime(int t) {
    final mm = (t ~/ 60).toString().padLeft(2, '0');
    final ss = (t % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }
}
