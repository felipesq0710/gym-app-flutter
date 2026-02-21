class FakeDb {
  FakeDb._();

  static final Map<String, List<Map<String, dynamic>>> _updatesByStudent = {
    "Felipe": [
      {
        "dateLabel": "Hoje",
        "createdAt": DateTime.now(),
        "weight": 82.4,
        "note": "Fotos enviadas. Treino ok.",
        "photos": 3,
      },
      {
        "dateLabel": "7 dias",
        "createdAt": DateTime.now().subtract(const Duration(days: 7)),
        "weight": 83.1,
        "note": "Sem fotos, só peso.",
        "photos": 0,
      },
    ],
  };

  static List<Map<String, dynamic>> getUpdates(String studentName) {
    return List<Map<String, dynamic>>.from(_updatesByStudent[studentName] ?? []);
  }

  static void addUpdate(String studentName, Map<String, dynamic> update) {
    final list = _updatesByStudent.putIfAbsent(studentName, () => []);
    list.insert(0, update);
  }

  static Map<String, dynamic>? getLatestUpdate(String studentName) {
    final list = _updatesByStudent[studentName];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  static int countPendingUpdates(String studentName) {
  
    final list = _updatesByStudent[studentName] ?? [];
    return list.where((u) => (u["photos"] ?? 0) == 0).length;
  }

static final Map<String, List<Map<String, dynamic>>> _workoutByStudent = {
  "Felipe": [
    {
      "name": "Supino reto",
      "sets": "4x8",
      "done": false,
    },
    {
      "name": "Supino inclinado",
      "sets": "3x10",
      "done": false,
    },
    {
      "name": "Tríceps corda",
      "sets": "3x12",
      "done": false,
    },
    {
      "name": "Abdominal",
      "sets": "3x20",
      "done": false,
    },
  ],
};

static List<Map<String, dynamic>> getWorkout(String studentName) {
  return List<Map<String, dynamic>>.from(_workoutByStudent[studentName] ?? []);
}

static void saveWorkout(String studentName, List<Map<String, dynamic>> workout) {
  _workoutByStudent[studentName] =
      workout.map((e) => Map<String, dynamic>.from(e)).toList();
}

static void setExerciseDone(String studentName, int index, bool done) {
  final list = _workoutByStudent.putIfAbsent(studentName, () => []);
  if (index < 0 || index >= list.length) return;
  list[index]["done"] = done;
}

static int countDoneExercises(String studentName) {
  final list = _workoutByStudent[studentName] ?? [];
  return list.where((e) => e["done"] == true).length;
}

static final Map<String, DateTime> _lastWorkoutDoneAt = {};

static DateTime? getLastWorkoutDoneAt(String studentName) {
  return _lastWorkoutDoneAt[studentName];
}

static void setLastWorkoutDoneAt(String studentName, DateTime when) {
  _lastWorkoutDoneAt[studentName] = when;
}


}
