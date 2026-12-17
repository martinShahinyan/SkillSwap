import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../models/skill.dart';
import '../providers/auth_provider.dart';
import '../providers/skill_provider.dart';
import '../providers/user_provider.dart';
import '../services/matching_service.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/skill_tag.dart';
import '../widgets/user_card.dart';
import 'add_skill_screen.dart';
import 'edit_profile_screen.dart';
import 'user_profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<UserProvider>().load(),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenProfile: _openUser),
            SearchScreen(onOpenProfile: _openUser),
            const MyProfileScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigation(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
        ),
      );
  void _openUser(User user) => Navigator.of(
        context,
      ).push(MaterialPageRoute(
          builder: (_) => UserProfileScreen(userId: user.id)));
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenProfile});
  final ValueChanged<User> onOpenProfile;
  @override
  Widget build(BuildContext context) {
    final current = context.watch<AuthProvider>().user;
    final state = context.watch<UserProvider>();
    final people = current == null
        ? <User>[]
        : MatchingService.recommendations(current, state.users);
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(17, 18, 17, 4),
            child: Text(
              'Քեզ համար',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 15),
            child: Text(
              'Քո հետաքրքրություններին համապատասխան',
              style: TextStyle(color: AppColors.text),
            ),
          ),
          Expanded(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(
                        child: Text(
                          state.error!,
                          style: const TextStyle(color: AppColors.text),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 17),
                        itemCount: people.length,
                        itemBuilder: (context, index) {
                          final user = people[index];
                          return UserCard(
                            user: user,
                            onTap: () => onOpenProfile(user),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.onOpenProfile});
  final ValueChanged<User> onOpenProfile;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  bool _teaching = true;
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = context.watch<UserProvider>();
    final currentId = context.watch<AuthProvider>().user?.id;
    final results = users
        .search(_query.text, teaching: _teaching)
        .where((user) => user.id != currentId)
        .toList();
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(17, 18, 17, 14),
            child: Text(
              'Որոնում',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: CustomTextField(
              controller: _query,
              hint: 'Որոնել հմտությամբ...',
              prefixIcon: Icons.search,
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 10, 17, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Սովորեցնում են')),
                  ButtonSegment(value: false, label: Text('Ուզում են սովորել')),
                ],
                selected: {_teaching},
                onSelectionChanged: (v) => setState(() => _teaching = v.first),
              ),
            ),
          ),
          Expanded(
            child: users.loading
                ? const Center(child: CircularProgressIndicator())
                : users.error != null
                    ? Center(
                        child: Text(
                          users.error!,
                          style: const TextStyle(color: AppColors.text),
                        ),
                      )
                    : results.isEmpty
                        ? const Center(
                            child: Text(
                              'Արդյունքներ չեն գտնվել',
                              style: TextStyle(color: AppColors.text),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 17),
                            itemCount: results.length,
                            itemBuilder: (context, index) => UserCard(
                              user: results[index],
                              onTap: () => widget.onOpenProfile(results[index]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const Center(child: CircularProgressIndicator());
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Expanded(
                  child: Center(
                    child: Text(
                      'Իմ պրոֆիլը',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz, color: AppColors.text),
                  onSelected: (value) async {
                    if (value == 'logout') {
                      await context.read<AuthProvider>().logout();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'logout', child: Text('Դուրս գալ')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 16),
              children: [
                Row(
                  children: [
                    _Avatar(path: user.avatarPath, radius: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 20,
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
                _BioBox(
                  text:
                      user.bio.isEmpty ? 'Կարճ նկարագրություն (բիո)' : user.bio,
                ),
                _SkillSection(
                  title: 'Սովորեցնում եմ',
                  skills: user.teaching,
                  onDelete: (skill) async {
                    await context.read<SkillProvider>().delete(
                          skill.id,
                          user.id,
                        );
                    await context.read<AuthProvider>().refresh();
                  },
                ),
                _SkillSection(
                  title: 'Ուզում եմ սովորել',
                  skills: user.learning,
                  onDelete: (skill) async {
                    await context.read<SkillProvider>().delete(
                          skill.id,
                          user.id,
                        );
                    await context.read<AuthProvider>().refresh();
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  'Իմ կապերը',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.text,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (user.telegram.isNotEmpty)
                  _ContactRow(
                    title: 'Telegram',
                    value: user.telegram,
                    onTap: () => _edit(context),
                  ),
                if (user.viber.isNotEmpty)
                  _ContactRow(
                    title: 'Viber',
                    value: user.viber,
                    onTap: () => _edit(context),
                  ),
                if (user.whatsapp.isNotEmpty)
                  _ContactRow(
                    title: 'WhatsApp',
                    value: user.whatsapp,
                    onTap: () => _edit(context),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 0, 17, 12),
            child: Column(
              children: [
                CustomButton(
                  label: '+ Ավելացնել հմտություն',
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddSkillScreen()),
                    );
                    await context.read<AuthProvider>().refresh();
                  },
                ),
                const SizedBox(height: 10),
                CustomButton(
                  label: 'Խմբագրել պրոֆիլը',
                  outlined: true,
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                    await context.read<AuthProvider>().refresh();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _edit(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
      );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.path, required this.radius});
  final String? path;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final imagePath = path;
    final hasImage = imagePath != null && File(imagePath).existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.input,
      foregroundImage: hasImage ? FileImage(File(imagePath)) : null,
      child: hasImage
          ? null
          : const Icon(Icons.person_outline,
              color: AppColors.primary, size: 36),
    );
  }
}

class _BioBox extends StatelessWidget {
  const _BioBox({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.input,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(text, style: const TextStyle(color: AppColors.text)),
      );
}

class _SkillSection extends StatelessWidget {
  const _SkillSection({
    required this.title,
    required this.skills,
    required this.onDelete,
  });
  final String title;
  final List<Skill> skills;
  final ValueChanged<Skill> onDelete;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6, top: 2),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          Wrap(
            children: skills
                .map(
                  (skill) =>
                      SkillTag(skill: skill, onDeleted: () => onDelete(skill)),
                )
                .toList(),
          ),
        ],
      );
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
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
