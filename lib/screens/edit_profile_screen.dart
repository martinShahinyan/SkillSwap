import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _bio = TextEditingController();
  final _telegram = TextEditingController();
  final _viber = TextEditingController();
  final _whatsapp = TextEditingController();
  String? _photo;
  bool _saving = false;
  bool _initialized = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _name.text = user.name;
      _city.text = user.city;
      _bio.text = user.bio;
      _telegram.text = user.telegram;
      _viber.text = user.viber;
      _whatsapp.text = user.whatsapp;
      _photo = user.avatarPath;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _bio.dispose();
    _telegram.dispose();
    _viber.dispose();
    _whatsapp.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final extension =
        p.extension(file.path).isEmpty ? '.jpg' : p.extension(file.path);
    final saved = await File(file.path)
        .copy(p.join(directory.path, 'profile-$userId$extension'));
    if (mounted) setState(() => _photo = saved.path);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await context.read<UserService>().updateProfile(user.id, {
        'name': _name.text.trim(),
        'city': _city.text.trim(),
        'bio': _bio.text.trim(),
        'telegram': _telegram.text.trim(),
        'viber': _viber.text.trim(),
        'whatsapp': _whatsapp.text.trim(),
        'avatar_path': _photo,
      });
      await context.read<AuthProvider>().refresh();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Չհաջողվեց պահպանել տվյալները: $e')),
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
          title: const Text('Խմբագրել պրոֆիլը'),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: TextButton.icon(
                          onPressed: _pickPhoto,
                          icon: CircleAvatar(
                            radius: 32,
                            backgroundColor: AppColors.input,
                            foregroundImage: _photo == null
                                ? null
                                : FileImage(File(_photo!)),
                            child: _photo == null
                                ? const Icon(
                                    Icons.person_outline,
                                    color: AppColors.primary,
                                  )
                                : null,
                          ),
                          label: const Text('Փոխել լուսանկարը'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _name,
                        hint: 'Անուն',
                        validator: (v) => Validators.required(v, 'Անուն'),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _city, hint: 'Քաղաք'),
                      const SizedBox(height: 12),
                      CustomTextField(
                          controller: _bio, hint: 'Բիո', maxLines: 3),
                      const Padding(
                        padding: EdgeInsets.only(top: 10, bottom: 8),
                        child: Text(
                          'Կապ՝ մեսենջերներ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      CustomTextField(
                        controller: _telegram,
                        hint: 'Telegram՝ @...',
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                          controller: _viber, hint: 'Viber՝ +374...'),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _whatsapp,
                        hint: 'WhatsApp՝ +374...',
                      ),
                      const SizedBox(height: 28),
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
