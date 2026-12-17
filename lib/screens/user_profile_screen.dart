import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/user.dart';
import '../models/skill.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../widgets/skill_tag.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key, required this.userId});
  final int userId;
  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late Future<User?> _user;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _user = context.read<UserService>().getUser(widget.userId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('< Հետ'),
          ),
          title: const Text('Պրոֆիլ'),
        ),
        body: FutureBuilder<User?>(
          future: _user,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final user = snapshot.data;
            if (user == null) {
              return const Center(child: Text('Օգտատերը չի գտնվել'));
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: AppColors.input,
                      foregroundImage: user.avatarPath != null &&
                              File(user.avatarPath!).existsSync()
                          ? FileImage(File(user.avatarPath!))
                          : null,
                      child: user.avatarPath == null ||
                              !File(user.avatarPath!).existsSync()
                          ? const Icon(
                              Icons.person_outline,
                              color: AppColors.primary,
                              size: 40,
                            )
                          : null,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            user.city,
                            style: const TextStyle(color: AppColors.text),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.input,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    user.bio.isEmpty ? 'Կարճ նկարագրություն չկա' : user.bio,
                    style: const TextStyle(color: AppColors.text),
                  ),
                ),
                _Section(title: 'Կարող է սովորեցնել', skills: user.teaching),
                _Section(title: 'Ուզում է սովորել', skills: user.learning),
                const Padding(
                  padding: EdgeInsets.only(top: 2, bottom: 6),
                  child: Text(
                    'Կապ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                if (user.telegram.isNotEmpty)
                  _Contact(
                    title: 'Telegram',
                    value: user.telegram,
                    onTap: () => _open(
                      'https://t.me/${user.telegram.replaceFirst('@', '')}',
                    ),
                  ),
                if (user.viber.isNotEmpty)
                  _Contact(
                    title: 'Viber',
                    value: user.viber,
                    onTap: () => _open(
                      'viber://chat?number=${Uri.encodeComponent(user.viber)}',
                    ),
                  ),
                if (user.whatsapp.isNotEmpty)
                  _Contact(
                    title: 'WhatsApp',
                    value: user.whatsapp,
                    onTap: () => _open(
                      'https://wa.me/${user.whatsapp.replaceAll(RegExp(r'[^0-9]'), '')}',
                    ),
                  ),
              ],
            );
          },
        ),
      );
  Future<void> _open(String value) async {
    final uri = Uri.parse(value);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Չհաջողվեց բացել կապի հավելվածը')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Չհաջողվեց բացել կապի հավելվածը')),
        );
      }
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.skills});
  final String title;
  final List<Skill> skills;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          Wrap(children: skills.map((s) => SkillTag(skill: s)).toList()),
        ],
      );
}

class _Contact extends StatelessWidget {
  const _Contact({
    required this.title,
    required this.value,
    required this.onTap,
  });
  final String title, value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.input,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              Expanded(
                child:
                    Text(value, style: const TextStyle(color: AppColors.text)),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.primary, size: 18),
            ],
          ),
        ),
      );
}
