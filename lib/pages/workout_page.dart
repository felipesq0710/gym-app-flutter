import 'package:flutter/material.dart';
import '../data/fake_db.dart';
import 'edit_workout_page.dart';


class WorkoutPage extends StatefulWidget {
  const WorkoutPage({
    super.key,
    required this.studentName,
    this.isProfessor = false,
  });

  final String studentName;
  final bool isProfessor;

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  late List<Map<String, dynamic>> _workout;

  @override
  void initState() {
    super.initState();
    _workout = FakeDb.getWorkout(widget.studentName);
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _workout.where((e) => e["done"] == true).length;
    final total = _workout.length;

    return Scaffold(
      appBar: AppBar(
  title: Text("Treino • ${widget.studentName}"),
  actions: [
    if (widget.isProfessor)
      IconButton(
        icon: const Icon(Icons.edit_outlined),
        onPressed: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  EditWorkoutPage(studentName: widget.studentName),
            ),
          );

          if (changed == true) {
            setState(() {
              _workout =
                  FakeDb.getWorkout(widget.studentName);
            });
          }
        },
      ),
  ],
),
      bottomNavigationBar: _bottomBar(doneCount, total),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _workout.isEmpty
                ? _emptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _workout.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _exerciseTile(i),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(int done, int total) {
    final canFinish = total > 0 && done == total;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                "Feitos: $done/$total",
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (!widget.isProfessor)
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: canFinish ? _finishWorkout : null,
                  child: const Text("Finalizar treino"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center_outlined,
              size: 56,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              "Sem treino cadastrado",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              widget.isProfessor
                  ? "Crie um treino para o aluno."
                  : "Aguarde seu professor cadastrar seu treino.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.65),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _exerciseTile(int index) {
    final theme = Theme.of(context);
    final ex = _workout[index];

    final name = (ex["name"] as String?) ?? "Exercício";
    final sets = (ex["sets"] as String?) ?? "";
    final done = (ex["done"] as bool?) ?? false;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: widget.isProfessor ? null : () => _toggleDone(index),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor.withOpacity(0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Checkbox(
                value: done,
                onChanged: widget.isProfessor
                    ? null
                    : (v) => _setDone(index, v ?? false),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (sets.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        sets,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.65),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? theme.colorScheme.primary : null,
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _toggleDone(int index) {
    final current = (_workout[index]["done"] as bool?) ?? false;
    _setDone(index, !current);
  }

  void _setDone(int index, bool done) {
    setState(() {
      _workout[index]["done"] = done;
    });


    FakeDb.saveWorkout(widget.studentName, _workout);
  }

  void _finishWorkout() {
  FakeDb.setLastWorkoutDoneAt(widget.studentName, DateTime.now());

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Treino finalizado ✅")),
  );


  setState(() {
    for (final ex in _workout) {
      ex["done"] = false;
    }
  });
  FakeDb.saveWorkout(widget.studentName, _workout);
}
  void _soon(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}