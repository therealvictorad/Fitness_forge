import '../models/workout_model.dart';
import '../models/user_stats.dart';
import 'dart:math';

class AICoachService {
  final List<String> _tips = [
    "Push yourself today! 💪 Every rep counts.",
    "Remember to hydrate! Drink at least 1 glass of water.",
    "Keep your back straight during exercises to avoid injury.",
    "Consistency beats intensity. Small steps daily = big results.",
    "Fun isn't something one considers when balancing the universe! 🪐",
    "Challenge yourself today, but listen to your body.",
    "Stretch after your workout to improve flexibility.",
    "Protein is your friend! Fuel those muscles.",
    "Set a small goal today and crush it! 🚀",
    "Good form > heavy weights. Master the technique first.",
  ];

  String _lastTip = "";
  String _lastWorkout = "";

  // RANDOM TIP (avoids immediate repeats)
  String getRandomTip() {
    final random = Random();
    String tip;
    do {
      tip = _tips[random.nextInt(_tips.length)];
    } while (tip == _lastTip && _tips.length > 1);
    _lastTip = tip;
    return tip;
  }

  // PERSONALIZED TIP (avoids repeating last workout)
  String getPersonalizedTip(
    String userName,
    List<WorkoutModel> todayWorkouts,
    UserStats stats,
  ) {
    if (todayWorkouts.isEmpty) {
      return "Rest day today, $userName — you've earned it! 🌿 Kick back and vibe.";
    }

    // Filter out last workout to avoid repeat
    List<WorkoutModel> options =
        todayWorkouts.where((w) => w.name != _lastWorkout).toList();
    final workout =
        (options.isEmpty ? todayWorkouts : options)[Random().nextInt(options.length)];

    final workload = workout.reps > 0
        ? "${workout.sets} sets • ${workout.reps} reps"
        : "${workout.durationSeconds}s session";

    _lastWorkout = workout.name;

    return "Yo $userName! Today’s focus is **${workout.name}**. You’ve got $workload — stay sharp and crush it! 💪🔥";
  }

  // QUESTION/ANSWERING LOGIC
  String answerUserQuestion(
    String question,
    String userName,
    List<WorkoutModel> todayWorkouts,
    UserStats stats,
  ) {
    final q = question.toLowerCase().trim();

    final Map<RegExp, String Function()> keywordResponses = {
      RegExp(r'\bchest\b'): () =>
          "Chest day? Say less, $userName! Hit push-ups, bench press, and chest flys. Keep your form tight 🔥.",
      RegExp(r'\bback\b'): () =>
          "Back gains loading, $userName! Rows, pull-ups, deadlifts — clean reps, controlled movement. 💪",
      RegExp(r'\bleg(s)?\b'): () =>
          "Leg day? Omo 😭 but we move! Squats, lunges, and leg press. Don’t skip it, king 👑.",
      RegExp(r'\b(abs|core)\b'): () =>
          "Abs incoming! Planks, crunches, leg raises — consistency is the real 6-pack secret. ⭐",
      RegExp(r'\b(food|eat|protein)\b'): () =>
          "Fuel up right, $userName! Go for lean protein (eggs, chicken, beans), whole carbs, and hydrate well. 🍗💧",
      RegExp(r'\b(calorie|burn)\b'): () =>
          "You've burned about ${stats.calories.toInt()} kcal today, $userName. Light work! Keep it steady 🔥.",
      RegExp(r'\b(tired|sore|rest)\b'): () =>
          "Your body’s talking, $userName — listen. Stretch, hydrate, maybe take a light walk. Recovery >>> burnout. 💆‍♂️🌿",
      RegExp(r'\b(motivate|motivation)\b'): () =>
          "Look, $userName… future you will thank you for not slacking today. Lock in. 🔥🚀",
    };

    for (final entry in keywordResponses.entries) {
      if (entry.key.hasMatch(q)) return entry.value();
    }

    // fallback to personalized tip
    return getPersonalizedTip(userName, todayWorkouts, stats);
  }
}
