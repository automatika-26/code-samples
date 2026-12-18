import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Раздел, которого нет в примере: фирменная шапка и пояснение.
class DemoSection extends StatelessWidget {
  const DemoSection({super.key, required this.title, required this.icon, required this.text});

  final String title;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => StatusBarScrim(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrandHero(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 2, 20, 20),
            child: SizedBox(
              height: 42,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(title, style: AppText.screenTitle.copyWith(color: AppColors.surface)),
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: AppColors.limeSoft, borderRadius: BorderRadius.circular(22)),
                    child: Icon(icon, size: 34, color: AppColors.green),
                  ),
                  const SizedBox(height: 16),
                  Text(text, textAlign: TextAlign.center, style: AppText.body15.copyWith(color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
