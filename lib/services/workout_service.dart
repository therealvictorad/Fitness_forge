import '../models/workout_model.dart';

class WorkoutService {
  // Example static list of workouts
  final List<WorkoutModel> _workouts = [
    WorkoutModel(name: 'Push-ups', sets: 3, reps: 12),
    WorkoutModel(name: 'Squats', sets: 3, reps: 15),
    WorkoutModel(name: 'Plank', sets: 2, durationSeconds: 30),
    WorkoutModel(name: 'Lunges', sets: 3, reps: 12),
    WorkoutModel(name: 'Burpees', sets: 3, reps: 10),
  ];

  // Get daily random workout
  List<WorkoutModel> getDailyWorkout({int count = 3}) {
    _workouts.shuffle(); // randomize
    return _workouts.take(count).toList();
  }
}
