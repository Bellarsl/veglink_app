import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Language switch (Problem 1), text-size switch (Problem 2) and log out.
/// Shown inline so nothing is hidden behind a pop-up (Recognition over recall).
class SettingsBlock extends StatelessWidget {
  const SettingsBlock({super.key, this.seller = false});
  final bool seller;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    return Column(children: [
      SectionCard(title: context.t('settings'), children: [
        Text(context.t('language'), style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<Lang>(
            segments: const <ButtonSegment<Lang>>[
              ButtonSegment(value: Lang.ms, label: Text('Bahasa Melayu')),
              ButtonSegment(value: Lang.en, label: Text('English')),
            ],
            selected: {app.lang},
            onSelectionChanged: (s) => context.appR.setLang(s.first),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('large_text'), style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text(context.t('large_text_sub')),
          value: app.largeText,
          onChanged: (v) => context.appR.setLargeText(v),
        ),
      ]),
      BigButton(
        context.t('logout'),
        () {
          context.appR.logout();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
                builder: (_) => seller ? const SellerSignInScreen() : const SignInScreen()),
            (r) => false,
          );
        },
        color: C.red,
        outlined: true,
        icon: Icons.logout,
      ),
    ]);
  }
}
