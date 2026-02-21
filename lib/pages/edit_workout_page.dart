import 'package:flutter/material.dart';
import '../data/fake_db.dart'; 

class EditWorkoutPage extends StatefulWidget {
  const EditWorkoutPage({super.key, required this.studentName});

  final String studentName;

  @override
  State<EditWorkoutPage> createState() => _EditWorkoutPageState();
}

class _EditWorkoutPageState extends State<EditWorkoutPage> {
  late List<Map<String, dynamic>> _workout;

  @override
  void initState() {
    super.initState();
    _workout = FakeDb.getWorkout(widget.studentName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Editar treino • ${widget.studentName}"),
        actions: [
          TextButton(
            onPressed: _saveAndClose,
            child: const Text("Salvar"),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExercise,
        icon: const Icon(Icons.add),
        label: const Text("Adicionar"),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _workout.isEmpty
                ? _emptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    itemCount: _workout.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _exerciseRow(i),
                  ),
          ),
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
              "Nenhum exercício",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Toque em “Adicionar” para criar o treino.",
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

  Widget _exerciseRow(int index) {
    final theme = Theme.of(context);
    final ex = _workout[index];

    final name = (ex["name"] as String?) ?? "Exercício";
    final sets = (ex["sets"] as String?) ?? "";

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openEditExercise(index),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor.withOpacity(0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.drag_indicator),
              const SizedBox(width: 10),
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
              IconButton(
                onPressed: () => _confirmRemove(index),
                icon: const Icon(Icons.delete_outline),
                tooltip: "Remover",
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }


 Future<void> _openAddExercise() async {
  final result = await _openExerciseDialog(
    title: "Adicionar exercício",
    initialName: "",
    initialSets: "",
  );

  if (result == null) return;

  setState(() {
    _workout.add({
      "name": result["name"],
      "sets": result["sets"],
      "done": false,
    });
  });
}

Future<void> _openEditExercise(int index) async {
  final ex = _workout[index];

  final result = await _openExerciseDialog(
    title: "Editar exercício",
    initialName: (ex["name"] as String?) ?? "",
    initialSets: (ex["sets"] as String?) ?? "",
  );

  if (result == null) return;

  setState(() {
    _workout[index]["name"] = result["name"];
    _workout[index]["sets"] = result["sets"];
  });
}

  Future<Map<String, String>?> _openExerciseDialog({
  required String title,
  required String initialName,
  required String initialSets,
}) async {
  final result = await showDialog<Map<String, String>?>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final nameCtrl = TextEditingController(text: initialName);
      final setsCtrl = TextEditingController(text: initialSets);
      final formKey = GlobalKey<FormState>();

      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: "Nome do exercício",
                        hintText: "ex: Supino reto",
                      ),
                      validator: (v) {
                        final t = (v ?? "").trim();
                        if (t.isEmpty) return "Informe o nome.";
                        if (t.length < 3) return "Muito curto.";
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: setsCtrl,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: "Séries/Reps",
                        hintText: "ex: 4x8",
                      ),
                      onFieldSubmitted: (_) {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.pop<Map<String, String>>(dialogContext, {
                          "name": nameCtrl.text.trim(),
                          "sets": setsCtrl.text.trim(),
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, null),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;

                  Navigator.pop<Map<String, String>>(dialogContext, {
                    "name": nameCtrl.text.trim(),
                    "sets": setsCtrl.text.trim(),
                  });
                },
                child: const Text("Salvar"),
              ),
            ],
          );
        },
      );
    },
  );

  return result;
}

 Future<void> _confirmRemove(int index) async {
  final ex = _workout[index];
  final name = (ex["name"] as String?) ?? "exercício";

  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text("Remover exercício?"),
      content: Text("Deseja remover \"$name\" do treino?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text("Cancelar"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text("Remover"),
        ),
      ],
    ),
  );

  if (ok != true) return;

  setState(() => _workout.removeAt(index));
}

  void _saveAndClose() {
    FakeDb.saveWorkout(widget.studentName, _workout);
    Navigator.pop(context, true); 
  }
}