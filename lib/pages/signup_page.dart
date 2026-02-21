import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {

  bool _isProfessor = false;


  bool _obscure = true;
  bool _isLoading = false;
  bool get _canSubmit => !_isLoading;


  String? _gender;
  String? _serviceType; 
  DateTime? _birthDate;


  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  final _birthDateCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  final _professionCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cpfCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _birthDateCtrl.dispose();
    _weightCtrl.dispose();
    _professionCtrl.dispose();
    _noteCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _toggleObscure() => setState(() => _obscure = !_obscure);

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();

    final now = DateTime.now();
    final initial = _birthDate ?? DateTime(now.year - 20, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
    );

    if (picked == null) return;

    setState(() {
      _birthDate = picked;
      _birthDateCtrl.text = _formatDate(picked);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cadastro OK ✅')),
    );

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
                    _signupCard(),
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
    return Text(
      "Criar Conta",
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _signupCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _roleSelector(),
              const SizedBox(height: 12),
              _nameField(),
              const SizedBox(height: 12),
              _cpfField(),
              const SizedBox(height: 12),
              _emailField(),
              const SizedBox(height: 12),
              _phoneField(),
              const SizedBox(height: 12),
              _birthDateField(),
              const SizedBox(height: 12),
              _genderField(),
              const SizedBox(height: 12),
              _weightField(),
              const SizedBox(height: 12),
              _professionField(),
              const SizedBox(height: 12),
              _serviceTypeField(),
              const SizedBox(height: 12),
              _noteField(),
              const SizedBox(height: 12),
              _passwordField(),
              const SizedBox(height: 16),
              _submitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleSelector() {
    return Column(
      children: [
        RadioListTile<bool>(
          title: const Text('Aluno'),
          value: false,
          groupValue: _isProfessor,
          visualDensity: VisualDensity.compact,
          onChanged: (v) => setState(() => _isProfessor = v ?? false),
        ),
        RadioListTile<bool>(
          title: const Text('Professor'),
          value: true,
          groupValue: _isProfessor,
          visualDensity: VisualDensity.compact,
          onChanged: (v) => setState(() => _isProfessor = v ?? false),
        ),
      ],
    );
  }

  Widget _nameField() {
    return TextFormField(
      controller: _nameCtrl,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Nome completo'),
      validator: (v) {
        if ((v ?? '').trim().isEmpty) return 'Informe seu nome.';
        return null;
      },
    );
  }

  Widget _cpfField() {
    return TextFormField(
      controller: _cpfCtrl,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'CPF'),
      validator: (v) {
        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
        if (digits.isEmpty) return 'Informe seu CPF.';
        if (digits.length != 11) return 'CPF deve ter 11 dígitos.';
        return null;
      },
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

  Widget _phoneField() {
    return TextFormField(
      controller: _phoneCtrl,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Número de telefone'),
      validator: (v) {
        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
        if (digits.isEmpty) return 'Informe seu telefone.';
        if (digits.length < 10 || digits.length > 11) {
          return 'Telefone deve ter 10 ou 11 dígitos.';
        }
        return null;
      },
    );
  }

  Widget _birthDateField() {
    return TextFormField(
      controller: _birthDateCtrl,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Data de nascimento',
        suffixIcon: Icon(Icons.calendar_today_outlined),
      ),
      onTap: _pickBirthDate,
      validator: (v) {
        if ((v ?? '').trim().isEmpty) return 'Informe sua data de nascimento.';
        return null;
      },
    );
  }

  Widget _genderField() {
    return DropdownButtonFormField<String>(
      value: _gender,
      decoration: const InputDecoration(labelText: 'Gênero'),
      items: const [
        DropdownMenuItem(value: 'masculino', child: Text('Masculino')),
        DropdownMenuItem(value: 'feminino', child: Text('Feminino')),
        DropdownMenuItem(value: 'outro', child: Text('Outro')),
        DropdownMenuItem(value: 'nao_informar', child: Text('Prefiro não dizer')),
      ],
      onChanged: (v) => setState(() => _gender = v),
      validator: (v) => v == null ? 'Selecione um gênero.' : null,
    );
  }

  Widget _weightField() {
    return TextFormField(
      controller: _weightCtrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Peso (kg)'),
      validator: (v) {
        final text = (v ?? '').trim();
        if (text.isEmpty) return 'Informe seu peso.';

        final normalized = text.replaceAll(',', '.');
        final weight = double.tryParse(normalized);

        if (weight == null) return 'Peso inválido.';
        if (weight < 20 || weight > 400) return 'Peso deve estar entre 20 e 400 kg.';
        return null;
      },
    );
  }

  Widget _professionField() {
    return TextFormField(
      controller: _professionCtrl,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Profissão'),
      validator: (v) {
        if ((v ?? '').trim().isEmpty) return 'Informe sua profissão.';
        return null;
      },
    );
  }

  Widget _serviceTypeField() {
    return DropdownButtonFormField<String>(
      value: _serviceType,
      decoration: const InputDecoration(labelText: 'Atendimento'),
      items: const [
        DropdownMenuItem(value: 'presencial', child: Text('Presencial')),
        DropdownMenuItem(value: 'online', child: Text('Online')),
        DropdownMenuItem(value: 'domiciliar', child: Text('Domiciliar')),
      ],
      onChanged: (v) => setState(() => _serviceType = v),
      validator: (v) => v == null ? 'Selecione o tipo de atendimento.' : null,
    );
  }

  Widget _noteField() {
    return TextFormField(
      controller: _noteCtrl,
      maxLines: 4,
      textInputAction: TextInputAction.newline,
      decoration: const InputDecoration(
        labelText: 'Observação',
        alignLabelWithHint: true,
        hintText: 'Ex.: restrições, objetivos, preferências...',
      ),
      validator: (v) => null,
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
        labelText: "Crie sua senha",
        hintText: "••••••••",
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: _toggleObscure,
          icon: Icon(
            _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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
        onPressed: _canSubmit ? _submit : null,
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text("Criar Conta"),
      ),
    );
  }
}
