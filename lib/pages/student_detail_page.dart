import 'package:flutter/material.dart';
import 'package:gym_app_fix/pages/updates_page.dart';
import 'package:gym_app_fix/pages/workout_page.dart';
import '../data/fake_db.dart';

class StudentDetailPage extends StatefulWidget {
  const StudentDetailPage({super.key, required this.studentName});

  final String studentName;

  @override
  State<StudentDetailPage> createState() => _StudentDetailPageState();
}

class _StudentDetailPageState extends State<StudentDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  final Map<String, dynamic> _student = {
    "status": "Ativa",
    "expiresAt": "10/03/2026",
    "lastUpdate": "ontem",
    "pendingUpdates": 1,
  };

  final List<Map<String, dynamic>> _updates = [
    {"date": "Hoje", "note": "Fotos enviadas + peso 82.4kg"},
    {"date": "7 dias", "note": "Peso 83.1kg"},
    {"date": "14 dias", "note": "Fotos enviadas"},
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.studentName),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabs: const [
            Tab(text: "Treino"),
            Tab(text: "Dieta"),
            Tab(text: "Atualizações"),
            Tab(text: "Situação"),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: _header(theme),
                ),
                const Divider(height: 1),

                Expanded(
                  child: TabBarView(
                    controller: _tabCtrl,
                    children: [
                      _tabTreino(),
                      _tabDieta(),
                      _tabAtualizacoes(),
                      _tabSituacao(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(ThemeData theme) {
    final status = (_student["status"] ?? "—") as String;
    final expiresAt = (_student["expiresAt"] ?? "—") as String;
    final latest = FakeDb.getLatestUpdate(widget.studentName);
    final lastUpdateLabel = latest == null
        ? "—"
        : (latest["dateLabel"] as String? ?? "—");

    final pending = FakeDb.countPendingUpdates(widget.studentName);

    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          child: Text(
            widget.studentName.substring(0, 1).toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Consultoria: $status",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Vencimento: $expiresAt • Última atualização: $lastUpdateLabel",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.65),
                ),
              ),
            ],
          ),
        ),
        if (pending > 0) _badge("$pending"),
      ],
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

  Widget _tabTreino() {
  final last = FakeDb.getLastWorkoutDoneAt(widget.studentName);
  final lastLabel = last == null
      ? "—"
      : "${last.day.toString().padLeft(2, '0')}/"
        "${last.month.toString().padLeft(2, '0')}/"
        "${last.year}";

  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _mockListCard(
        title: "Status",
        lines: [
          "Último treino finalizado: $lastLabel",
          "Plano: treino fixo (alteração a cada ~3 meses)",
        ],
      ),
      const SizedBox(height: 12),
      _infoCard(
        title: "Treino do aluno",
        subtitle: "Acesse a lista de exercícios e marque o que foi feito.",
        action: ElevatedButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WorkoutPage(
                  studentName: widget.studentName,
                  isProfessor: true, 
                ),
              ),
            );

            if (mounted) setState(() {});
          },
          child: const Text("Abrir treino"),
        ),
      ),
    ],
  );
}

  Widget _tabDieta() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoCard(
          title: "Dieta do aluno",
          subtitle:
              "Aqui o professor monta o plano alimentar",
          action: ElevatedButton(
            onPressed: () => _soon("Em breve: editar dieta"),
            child: const Text("Editar dieta"),
          ),
        ),
        const SizedBox(height: 12),
        _mockListCard(
          title: "Refeições (exemplo)",
          lines: const [
            "Café: ovos + aveia",
            "Almoço: frango + arroz + salada",
            "Lanche: iogurte + fruta",
            "Janta: carne + batata + legumes",
          ],
        ),
      ],
    );
  }

  Widget _tabAtualizacoes() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoCard(
          title: "Atualizações",
          subtitle:
              "Aqui o professor vê histórico de fotos/peso/medidas do aluno.",
          action: OutlinedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpdatesPage(
                    studentName: widget.studentName,
                    isProfessor: true,
                  ),
                ),
              );
              if (mounted) setState(() {});
            },
            child: const Text("Abrir atualizações"),
          ),
        ),
        const SizedBox(height: 12),

        if (_updates.isEmpty)
          _emptyState(
            icon: Icons.photo_library_outlined,
            title: "Sem atualizações",
            subtitle: "Quando o aluno enviar fotos/peso, aparece aqui.",
          )
        else
          ..._updates.map(
            (u) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _updateTile(
                date: u["date"] as String,
                note: u["note"] as String,
              ),
            ),
          ),
      ],
    );
  }

  Widget _updateTile({required String date, required String note}) {
    final theme = Theme.of(context);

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
          child: Row(
            children: [
              const Icon(Icons.history),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      note,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.70),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabSituacao() {
    final status = (_student["status"] ?? "—") as String;
    final expiresAt = (_student["expiresAt"] ?? "—") as String;
    final pending = FakeDb.countPendingUpdates(widget.studentName);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _mockListCard(
          title: "Consultoria",
          lines: [
            "Situação: $status",
            "Vencimento: $expiresAt",
            "Pendências: $pending",
          ],
        ),
        const SizedBox(height: 12),
        _infoCard(
          title: "Ações",
          subtitle: "No protótipo, essas ações são placeholders.",
          action: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton(
                onPressed: () => _soon("Em breve: renovar consultoria"),
                child: const Text("Renovar"),
              ),
              OutlinedButton(
                onPressed: () => _soon("Em breve: alterar status"),
                child: const Text("Alterar status"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required String title,
    required String subtitle,
    required Widget action,
  }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.65),
              ),
            ),
            const SizedBox(height: 12),
            action,
          ],
        ),
      ),
    );
  }

  Widget _mockListCard({required String title, required List<String> lines}) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...lines.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  "• $l",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.75),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 52,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.65),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _soon(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
