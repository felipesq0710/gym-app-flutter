import 'package:flutter/material.dart';
import 'package:gym_app_fix/pages/updates_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _isLoading = false;

  bool get _canSubmit {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    return email.isNotEmpty && pass.isNotEmpty && !_isLoading;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Login OK (mock) ✅")));
  }

  void _toggleObscure() => setState(() => _obscure = !_obscure);

  void _showSoon(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    _header(),
                    const SizedBox(height: 24),
                    _loginCard(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          "Bem-vindo de volta",
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          "Entre para continuar",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.65),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _loginCard() {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          onChanged: () => setState(() {}),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _emailField(),
              const SizedBox(height: 12),
              _passwordField(),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showSoon("Em breve: recuperar senha."),
                  child: const Text("Esqueci minha senha"),
                ),
              ),
              const SizedBox(height: 6),
              _submitButton(),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _showSoon("Ir para cadastro (em breve)."),
                child: const Text("Criar conta"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emailField() {
    return TextFormField(
      controller: _emailCtrl,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: "E-mail",
        hintText: "seuemail@exemplo.com",
        prefixIcon: Icon(Icons.mail_outline),
      ),
      validator: (v) {
        final value = (v ?? "").trim();
        final emailRegex = RegExp(r'^\S+@\S+\.\S+$');
        if (value.isEmpty) return "Informe seu e-mail.";
        if (!emailRegex.hasMatch(value)) return "E-mail inválido.";
        return null;
      },
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _passCtrl,
      obscureText: _obscure,
      autofillHints: const [AutofillHints.password],
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _canSubmit ? _submit() : null,
      decoration: InputDecoration(
        labelText: "Senha",
        hintText: "••••••••",
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: _toggleObscure,
          icon: Icon(
            _obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      ),
      validator: (v) {
        final value = (v ?? "");
        if (value.isEmpty) return "Informe sua senha.";
        if (value.length < 6) return "Senha muito curta (mín. 6).";
        return null;
      },
    );
  }

  Widget _submitButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const UpdatesPage(studentName: "Felipe", isProfessor: false),
  ),
);
        },
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text("Entrar"),
      ),
    );
  }
}
