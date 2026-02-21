import 'package:flutter/material.dart';
import 'package:gym_app_fix/pages/student_detail_page.dart';
import '';
class StudentsListPage extends StatefulWidget {
  const StudentsListPage({super.key});

  @override
  State<StudentsListPage> createState() => _StudentsListPageState();
}

class _StudentsListPageState extends State<StudentsListPage> {
  final _searchCtrl = TextEditingController();

  final List<Map<String, dynamic>> _students = [
    {
      "name": "Felipe",
      "status": "Ativa",
      "lastUpdate": "hoje",
      "pending": 0,
    },
    {
      "name": "Richard",
      "status": "Ativa",
      "lastUpdate": "ontem",
      "pending": 1,
    },
    {
      "name": "Thiago",
      "status": "Vencida",
      "lastUpdate": "7 dias",
      "pending": 0,
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = _students.where((s) {
      final name = (s["name"] as String).toLowerCase();
      return query.isEmpty || name.contains(query);
    }).toList();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Meus alunos"),
          actions: [
            IconButton(
              onPressed: () => _soon("Em breve: adicionar aluno"),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              tooltip: "Adicionar aluno",
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _searchBar(),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? _emptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _studentCard(filtered[i]),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: _searchCtrl,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: "Buscar aluno...",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchCtrl.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close),
                tooltip: "Limpar",
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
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
              Icons.groups_outlined,
              size: 52,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              "Nenhum aluno encontrado",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              "Tente outro nome ou adicione um aluno.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.65),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => _soon("Em breve: adicionar aluno"),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text("Adicionar aluno"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studentCard(Map<String, dynamic> s) {
    final theme = Theme.of(context);

    final name = s["name"] as String;
    final status = s["status"] as String;
    final lastUpdate = s["lastUpdate"] as String;
    final pending = s["pending"] as int;

    final isActive = status.toLowerCase().contains("ativa");

    return InkWell(
      onTap: () => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => StudentDetailPage(studentName: name),
  ),
),
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor.withOpacity(0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                child: Text(
                  name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),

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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _pill(
                          text: status,
                          isPositive: isActive,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Última atualização: $lastUpdate",
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.65),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              if (pending > 0) _badge("$pending"),

              const SizedBox(width: 6),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill({required String text, required bool isPositive}) {
    final theme = Theme.of(context);

    final bg = isPositive
        ? theme.colorScheme.primary.withOpacity(0.10)
        : theme.colorScheme.error.withOpacity(0.10);

    final fg = isPositive ? theme.colorScheme.primary : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  Widget _badge(String text) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w900,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  void _openStudent(String name) {
    _soon("Abrir detalhe do aluno: $name");
  }

  void _soon(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
}