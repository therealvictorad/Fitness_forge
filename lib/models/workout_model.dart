class WorkoutModel {
  final String name;
  final int sets;
  final int reps;
  final int durationSeconds; // For planks only,

  WorkoutModel({
    required this.name,
    this.sets = 0,
    this.reps = 0,
    this.durationSeconds = 0,
  });

  String display() {
    if (durationSeconds > 0) {
      return '$sets x $name (${durationSeconds}s)';
    }
    return '$sets x $name ($reps reps)';
  }
}
