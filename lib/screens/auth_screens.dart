import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().login(_email.text, _password.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 17),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'SkillSwap',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 52),
                      CustomTextField(
                        controller: _email,
                        hint: 'Էլ. հասցե',
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _password,
                        hint: 'Գաղտնաբառ',
                        validator: Validators.password,
                        obscure: true,
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: _busy ? 'Մուտք...' : 'Մուտք',
                        onPressed: _busy ? null : _login,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Հաշիվ չունե՞ք',
                        style: TextStyle(color: AppColors.text),
                      ),
                      const SizedBox(height: 8),
                      CustomButton(
                        label: 'Գրանցվել',
                        outlined: true,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const RegisterScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _contact = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            contact: _contact.text,
          );
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('< Հետ'),
          ),
          title: const Text('Գրանցում'),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(17, 0, 17, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: _name,
                        hint: 'Անուն',
                        validator: (v) => Validators.required(v, 'Անուն'),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _email,
                        hint: 'Էլ. հասցե',
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _password,
                        hint: 'Գաղտնաբառ',
                        validator: Validators.password,
                        obscure: true,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _confirm,
                        hint: 'Կրկնել գաղտնաբառը',
                        obscure: true,
                        validator: (v) => v != _password.text
                            ? 'Գաղտնաբառերը չեն համընկնում'
                            : Validators.required(v),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _contact,
                        hint: 'Telegram / Viber (ըստ ցանկության)',
                      ),
                      SizedBox(height: constraints.maxHeight * 0.42),
                      CustomButton(
                        label: _busy ? 'Գրանցում...' : 'Գրանցվել',
                        onPressed: _busy ? null : _register,
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Արդեն ունե՞ք հաշիվ՝ Մուտք'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
