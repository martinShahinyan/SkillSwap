import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
  final int currentIndex;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => NavigationBar(
        backgroundColor: AppColors.background,
        indicatorColor: AppColors.input,
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Գլխավոր',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Որոնում'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Իմ պրոֆիլը',
          ),
        ],
      );
}
