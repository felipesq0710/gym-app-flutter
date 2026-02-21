import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/fake_db.dart';

class UpdatesPage extends StatefulWidget {
  const UpdatesPage({
    super.key,
    required this.studentName,
    this.isProfessor = false,
  });

  final String studentName;
  final bool isProfessor;

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  @override
  Widget build(BuildContext context) {
    final updates = FakeDb.getUpdates(widget.studentName);

    return Scaffold(
      appBar: AppBar(
        title: Text("Atualizações • ${widget.studentName}"),
        actions: [
          IconButton(
            onPressed: () => _soon("Em breve: filtros"),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      floatingActionButton: widget.isProfessor
          ? null
          : FloatingActionButton.extended(
              onPressed: _openCreateUpdate,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text("Nova"),
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: updates.isEmpty
                ? _emptyState(Theme.of(context))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: updates.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _updateCard(updates[i]),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 56,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              "Sem atualizações",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              widget.isProfessor
                  ? "Quando o aluno enviar fotos/peso, aparece aqui."
                  : "Envie sua primeira atualização com fotos e peso.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.65),
              ),
              textAlign: TextAlign.center,
            ),
            if (!widget.isProfessor) ...[
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _openCreateUpdate,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text("Nova atualização"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _updateCard(Map<String, dynamic> u) {
    final theme = Theme.of(context);

    final date = (u["dateLabel"] as String?) ?? "—";
    final weight = u["weight"] as double?;
    final note = (u["note"] as String?) ?? "";
    final photos = (u["photos"] as int?) ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _soon("Em breve: detalhe da atualização"),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor.withOpacity(0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.history),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      date,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _pill("${photos} foto(s)"),
                ],
              ),
              const SizedBox(height: 10),
              if (weight != null)
                Text(
                  "Peso: ${weight.toStringAsFixed(1)} kg",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (note.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  note,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.75),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Future<void> _openCreateUpdate() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateUpdatePage(studentName: widget.studentName),
      ),
    );

    if (result == null) return;

    FakeDb.addUpdate(widget.studentName, result);
    setState(() {});
  }

  void _soon(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class CreateUpdatePage extends StatefulWidget {
  const CreateUpdatePage({super.key, required this.studentName});

  final String studentName;

  @override
  State<CreateUpdatePage> createState() => _CreateUpdatePageState();
}

class _CreateUpdatePageState extends State<CreateUpdatePage> {
  final _formKey = GlobalKey<FormState>();
  final _weightCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();
  final List<XFile> _photos = [];

  Future<void> _pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _photos.add(file));
  }

  Future<void> _takePhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _photos.add(file));
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Nova atualização")),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Aluno: ${widget.studentName}",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _weightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "Peso (kg)",
                                hintText: "ex: 82.4",
                                prefixIcon: Icon(Icons.monitor_weight_outlined),
                              ),
                              validator: (v) {
                                final txt = (v ?? "").trim();
                                if (txt.isEmpty) return null;
                                final parsed = double.tryParse(
                                  txt.replaceAll(",", "."),
                                );
                                if (parsed == null) return "Informe um número válido.";
                                if (parsed <= 0 || parsed > 400) return "Peso inválido.";
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _noteCtrl,
                              minLines: 3,
                              maxLines: 6,
                              decoration: const InputDecoration(
                                labelText: "Observação",
                                hintText: "Como foi o treino, sono, dieta, etc.",
                                prefixIcon: Icon(Icons.notes_outlined),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "Fotos (${_photos.length})",
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _pickFromGallery,
                                  icon: const Icon(Icons.photo_outlined),
                                  label: const Text("Galeria"),
                                ),
                                const SizedBox(width: 6),
                                TextButton.icon(
                                  onPressed: _takePhoto,
                                  icon: const Icon(Icons.photo_camera_outlined),
                                  label: const Text("Câmera"),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            _photos.isEmpty
                                ? Text(
                                    "Nenhuma foto adicionada.",
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurface.withOpacity(0.65),
                                    ),
                                  )
                                : Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: List.generate(_photos.length, (i) {
                                      final file = _photos[i];
                                      return Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.file(
                                              File(file.path),
                                              width: 92,
                                              height: 92,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: InkWell(
                                              onTap: () => _removePhoto(i),
                                              child: Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(999),
                                                  color: Colors.black.withOpacity(0.6),
                                                ),
                                                child: const Icon(
                                                  Icons.close,
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }),
                                  ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _save,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text("Enviar atualização"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() => _isSaving = false);

    if (!mounted) return;

    final wtxt = _weightCtrl.text.trim();
    final weight = wtxt.isEmpty ? null : double.tryParse(wtxt.replaceAll(",", "."));

    Navigator.pop<Map<String, dynamic>>(context, {
      "dateLabel": "Agora",
      "createdAt": DateTime.now(),
      "weight": weight,
      "note": _noteCtrl.text.trim(),
      "photos": _photos.length,
    });
  }
}