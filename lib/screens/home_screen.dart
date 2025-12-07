import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../models/user_stats.dart';
import '../services/workout_service.dart';
import 'ai_chat_screen.dart';
import '../theme/app_text.dart';
import 'package:fitness_forge/widgets/circular_stat.dart';
import 'package:fitness_forge/widgets/stats_carousel.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final workoutService = WorkoutService();
  late final List<WorkoutModel> todayWorkouts;
  late final UserStats stats;
  bool showWeekly = true;

  String getPartOfDay() {
  final hour = DateTime.now().hour;
  if (hour < 12) return "Morning";
  if (hour < 17) return "Afternoon";
  return "Evening";
}
 final List<String> workoutImages = [
    "assets/images/plank.jpeg",
    "assets/images/workout.jpg", 
    "assets/images/squat.webp",
  ];



  @override
  void initState() {
    super.initState();
    todayWorkouts = workoutService.getDailyWorkout();
    stats = UserStats(steps: 20, calories: 40, water: 1.2);
  }

  List<FlSpot> getChartData() {
    if (showWeekly) {
      return const [
        FlSpot(0, 2),
        FlSpot(1, 3.5),
        FlSpot(2, 4),
        FlSpot(3, 3),
        FlSpot(4, 4.5),
        FlSpot(5, 5),
        FlSpot(6, 4),
      ];
    } else {
      return List.generate(
        30,
        (i) => FlSpot(i.toDouble(), (i % 7 + 1).toDouble()),
      );
    }
  }

  List<String> getLabels() => showWeekly
      ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
      : List.generate(30, (i) => '${i + 1}');

  @override
  Widget build(BuildContext context) {
    final statsList = [
      CircularStat(
        label: "Steps",
        value: stats.steps.toDouble(),
        goal: 50,
        unit: "steps",
        color: Colors.greenAccent,
        size: 130,
      ),
      CircularStat(
        label: "Calories",
        value: stats.calories.toDouble(),
        goal: 20,
        unit: "kcal",
        color: Colors.orangeAccent,
        size: 130,
      ),
      CircularStat(
        label: "Protein",
        value: 8,
        goal: 12,
        unit: "g",
        color: Colors.blueAccent,
        size: 130,
      ),
      CircularStat(
        label: "Fat",
        value: 50,
        goal: 70,
        unit: "g",
        color: Colors.redAccent,
        size: 130,
      ),
      CircularStat(
        label: "Net Carbs",
        value: 10,
        goal: 5,
        unit: "g",
        color: Colors.purpleAccent,
        size: 130,
      ),
      CircularStat(
        label: "Water",
        value: stats.water.toDouble(),
        goal: 3,
        unit: "L",
        color: Colors.cyanAccent,
        size: 130,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E0F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.greenAccent, Colors.green],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Good ${getPartOfDay()}, Victor",
                          style: AppText.header.copyWith(color: Colors.black),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "🔥 5-day workout streak!",
                          style:
                              AppText.sectionTitle.copyWith(color: Colors.black87),
                        ),
                      ],
                    ),
                    const Icon(Icons.local_fire_department,
                        size: 36, color: Colors.orangeAccent),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text("Here’s your daily progress", style: AppText.sectionTitle),
              const SizedBox(height: 22),

              // Quick Add Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  quickAddButton(Icons.local_drink, "Water",
                      () => showSnack("Water added! 💧")),
                  quickAddButton(Icons.restaurant, "Meal",
                      () => showSnack("Meal added! 🍽️")),
                  quickAddButton(Icons.fitness_center, "Exercise", () {}),
                  quickAddButton(Icons.monitor_weight, "Weight", () {}),
                ],
              ),
              const SizedBox(height: 20),

              // Stats Carousel
              StatsCarousel(stats: statsList),
              const SizedBox(height: 20),

              // Grid Cards
              Row(
                children: [
                  Expanded(
                    child: dashboardCard(
                      title: "Workouts",
                      value: "${todayWorkouts.length}",
                      icon: Icons.fitness_center,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: dashboardCard(
                      title: "Weight",
                      value: "70 kg",
                      icon: Icons.monitor_weight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Today's Workout
              Text("Today's Workout", style: AppText.sectionTitle),
              const SizedBox(height: 10),

              SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: todayWorkouts.length,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  itemBuilder: (context, index) {
                    final workout = todayWorkouts[index];
                    return Container(
                      width: 220,
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        image: DecorationImage(
                          image: AssetImage(workoutImages[index % workoutImages.length]),
                          fit: BoxFit.cover, 
                          colorFilter: ColorFilter.mode(
                            Colors.black26,
                            BlendMode.darken,
                          ),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    "assets/images/workout.jpg",
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    workout.name,
                                    style: AppText.workoutItem.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              "${workout.reps} reps",
                              style: AppText.workoutItem.copyWith(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            LinearProgressIndicator(
                              value: (workout.reps / 20).clamp(0.0, 1.0),
                              color: Colors.white,
                              backgroundColor: Colors.white24,
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.greenAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                ),
                                onPressed: () {
                                  showSnack("Started ${workout.name}! 💪");
                                },
                                child: const Text(
                                  "Start",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Progress Chart
              _buildChartSection(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        child: const Icon(Icons.chat_bubble_outline, color: Colors.black),
        onPressed: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => AIChatScreen(
                userName: "Victor",
                todayWorkouts: todayWorkouts,
                stats: stats,
              ),
              transitionsBuilder: (_, animation, __, child) {
                return SlideTransition(
                  position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                      .animate(animation),
                  child: child,
                );
              },
            ),
          );
        },
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  // Components
  void showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Widget quickAddButton(IconData icon, String text, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF161718), Color(0xFF1A1A1A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(.25),
                    blurRadius: 6,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 6),
            Text(text, style: AppText.statLabel),
          ],
        ),
      );

  Widget dashboardCard({
    required String title,
    required String value,
    required IconData icon,
    double? progress,
  }) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF161718), Color(0xFF1A1A1A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 6))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.greenAccent, size: 22),
            ),
            const SizedBox(height: 10),
            Text(value, style: AppText.statValue.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(title, style: AppText.statLabel),
            if (progress != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                  value: progress, color: Colors.greenAccent, backgroundColor: Colors.white12),
            ],
          ],
        ),
      );

  Widget _buildChartSection() {
    final labels = getLabels();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF161718),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                chartToggle("Weekly", true),
                chartToggle("Monthly", false),
              ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 7,
                lineBarsData: [
                  LineChartBarData(
                    spots: getChartData(),
                    isCurved: true,
                    color: Colors.greenAccent,
                    barWidth: 3,
                    belowBarData: BarAreaData(
                        show: true,
                        color: Colors.greenAccent.withOpacity(.2),
                        gradient: const LinearGradient(
                            colors: [Colors.greenAccent, Colors.transparent],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter)),
                    dotData: const FlDotData(show: false),
                  ),
                ],
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) {
                        int i = value.toInt();
                        if (i < 0 || i >= labels.length) return const SizedBox();
                        return Text(labels[i], style: AppText.chartLabel);
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget chartToggle(String text, bool weekly) {
    final active = weekly == showWeekly;
    return GestureDetector(
      onTap: () => setState(() => showWeekly = weekly),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 15,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? Colors.greenAccent : Colors.white54),
      ),
    );
  }

  Widget _bottomNav() => BottomNavigationBar(
        backgroundColor: const Color(0xFF161718),
        selectedItemColor: Colors.greenAccent,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), label: 'Library'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart_outlined), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      );
}
