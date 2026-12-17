import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/skill_provider.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class AddSkillScreen extends StatefulWidget {
  const AddSkillScreen({super.key});
  @override
  State<AddSkillScreen> createState() => _AddSkillScreenState();
}

class _AddSkillScreenState extends State<AddSkillScreen> {
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _teaching = true;
  String _level = 'beginner';
  bool _saving = false;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await context.read<SkillProvider>().add(
            userId: user.id,
            name: _name.text,
            category: _teaching ? 'teaching' : 'learning',
            level: _level,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().contains('UNIQUE')
                  ? 'Այս հմտությունն արդեն ավելացված է'
                  : 'Չհաջողվեց պահպանել հմտությունը',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('< Հետ'),
          ),
          title: const Text('Նոր հմտություն'),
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
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                              value: true, label: Text('Սովորեցնում եմ')),
                          ButtonSegment(
                            value: false,
                            label: Text('Ուզում եմ սովորել'),
                          ),
                        ],
                        selected: {_teaching},
                        onSelectionChanged: (v) =>
                            setState(() => _teaching = v.first),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _name,
                        hint: 'Հմտության անվանում',
                        validator: (v) =>
                            Validators.required(v, 'Հմտության անվանում'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _level,
                        decoration: const InputDecoration(hintText: 'Մակարդակ'),
                        items: const [
                          DropdownMenuItem(
                            value: 'beginner',
                            child: Text('Սկսնակ'),
                          ),
                          DropdownMenuItem(
                            value: 'intermediate',
                            child: Text('Միջին'),
                          ),
                          DropdownMenuItem(
                            value: 'advanced',
                            child: Text('Առաջադեմ'),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _level = v ?? 'beginner'),
                      ),
                      SizedBox(height: constraints.maxHeight * 0.53),
                      CustomButton(
                        label: _saving ? 'Պահպանվում է...' : 'Պահպանել',
                        onPressed: _saving ? null : _save,
                      ),
                      const SizedBox(height: 10),
                      CustomButton(
                        label: 'Չեղարկել',
                        outlined: true,
                        onPressed: () => Navigator.pop(context),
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
