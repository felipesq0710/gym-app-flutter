import 'package:flutter/material.dart';

enum UserRole { professor, aluno }

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return role == UserRole.professor
        ? const _HomeProfessor()
        : const _HomeAluno();
  }
}
class _HomeAluno extends StatelessWidget {
  const _HomeAluno();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _HomeHeader(
                    title: "Olá, Aluno!",
                    subtitle: "Consultoria ativa • Próxima revisão em breve",
                  ),
                  const SizedBox(height: 16),

                  _SectionTitle(
                    title: "Atalhos",
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text("Ver tudo"),
                    ),
                  ),
                  const SizedBox(height: 10),

                  _ActionGrid(
                    children: [
                      _HomeActionCard(
                        icon: Icons.fitness_center_outlined,
                        title: "Treino de hoje",
                        subtitle: "Ver exercícios",
                        badgeText: "A fazer",
                        onTap: () => _soon(context),
                      ),
                      _HomeActionCard(
                        icon: Icons.restaurant_outlined,
                        title: "Dieta",
                        subtitle: "Ver refeições",
                        onTap: () => _soon(context),
                      ),
                      _HomeActionCard(
                        icon: Icons.photo_camera_outlined,
                        title: "Atualização",
                        subtitle: "Enviar fotos/peso",
                        onTap: () => _soon(context),
                      ),
                      _HomeActionCard(
                        icon: Icons.show_chart_outlined,
                        title: "Evolução",
                        subtitle: "Histórico e gráficos",
                        onTap: () => _soon(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  const _SectionTitle(title: "Resumo"),
                  const SizedBox(height: 10),
                  const _InfoCard(
                    title: "Status do dia",
                    lines: [
                      "• Treino: não iniciado",
                      "• Dieta: 0/4 refeições registradas",
                      "• Última atualização: 7 dias atrás",
                    ],
                  ),

                  const SizedBox(height: 18),

                  const _SectionTitle(title: "Consultoria"),
                  const SizedBox(height: 10),
                  _InfoCard(
                    title: "Plano",
                    lines: const [
                      "• Situação: ativa",
                      "• Vencimento: 10/03/2026",
                      "• Suporte: chat",
                    ],
                    action: TextButton(
                      onPressed: () => _soon(context),
                      child: const Text("Ver detalhes"),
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
}

class _HomeProfessor extends StatelessWidget {
  const _HomeProfessor();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _HomeHeader(
                    title: "Olá, Professor!",
                    subtitle: "Você tem 12 alunos • 2 vencendo esta semana",
                  ),
                  const SizedBox(height: 16),

                  const _SectionTitle(title: "Atalhos"),
                  const SizedBox(height: 10),

                  _ActionGrid(
                    children: [
                      _HomeActionCard(
                        icon: Icons.groups_outlined,
                        title: "Meus alunos",
                        subtitle: "Lista e detalhes",
                        onTap: () => _soon(context),
                      ),
                      _HomeActionCard(
                        icon: Icons.assignment_outlined,
                        title: "Treinos",
                        subtitle: "Criar/editar",
                        onTap: () => _soon(context),
                      ),
                      _HomeActionCard(
                        icon: Icons.restaurant_menu_outlined,
                        title: "Dietas",
                        subtitle: "Montar planos",
                        onTap: () => _soon(context),
                      ),
                      _HomeActionCard(
                        icon: Icons.receipt_long_outlined,
                        title: "Consultorias",
                        subtitle: "Ativos e vencimentos",
                        badgeText: "2 pendentes",
                        onTap: () => _soon(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  const _SectionTitle(title: "Últimas atualizações"),
                  const SizedBox(height: 10),
                  const _UpdatesListMock(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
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
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.15,
      children: children,
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  const _HomeActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeText,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: theme.dividerColor.withOpacity(0.18),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 26),
                  const Spacer(),
                  if (badgeText != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: theme.colorScheme.primary.withOpacity(0.10),
                      ),
                      child: Text(
                        badgeText!,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.lines,
    this.action,
  });

  final String title;
  final List<String> lines;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (action != null) action!,
              ],
            ),
            const SizedBox(height: 10),
            ...lines.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  l,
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
}

class _UpdatesListMock extends StatelessWidget {
  const _UpdatesListMock();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final items = const [
      ("Felipe", "Enviou fotos • hoje"),
      ("Mariana", "Peso atualizado • ontem"),
      ("João", "Check-in feito • 2 dias"),
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++)
            Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    child: Text(items[i].$1.substring(0, 1)),
                  ),
                  title: Text(items[i].$1),
                  subtitle: Text(items[i].$2),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _soon(context),
                ),
                if (i != items.length - 1)
                  Divider(height: 1, color: theme.dividerColor.withOpacity(0.3)),
              ],
            ),
        ],
      ),
    );
  }
}

void _soon(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Em breve")),
  );
}