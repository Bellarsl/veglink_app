import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'buyer.dart';
import 'seller.dart';

// ───────────────────────── Shared bits ─────────────────────────

/// Label above the box (easier to read than a floating label).
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    this.validator,
    this.keyboard,
    this.obscure = false,
    this.suffix,
  });

  final String label, hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  final bool obscure;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(label, style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
      ),
      TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        style: th.bodyLarge,
        decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
        validator: validator,
      ),
    ]);
  }
}

String? _required(BuildContext c, String? v) =>
    (v == null || v.trim().isEmpty) ? c.appR.t('required') : null;

String? _validEmail(BuildContext c, String? v) {
  final r = _required(c, v);
  if (r != null) return r;
  final s = v!.trim();
  return (!s.contains('@') || !s.contains('.')) ? c.appR.t('email_invalid') : null;
}

Widget _langToggle(BuildContext context) => SegmentedButton<Lang>(
      segments: const <ButtonSegment<Lang>>[
        ButtonSegment(value: Lang.ms, label: Text('BM')),
        ButtonSegment(value: Lang.en, label: Text('EN')),
      ],
      selected: {context.app.lang},
      onSelectionChanged: (s) => context.appR.setLang(s.first),
    );

Widget _demoHint(BuildContext context, String email) => Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(12)),
      child: Text('${context.t('demo_hint')}: $email / veglink123',
          textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
    );

Widget _eyeButton(BuildContext context, bool hide, VoidCallback onTap) => IconButton(
      iconSize: 28,
      tooltip: context.t(hide ? 'show_password' : 'hide_password'),
      icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
      onPressed: onTap,
    );

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

// ───────────────────────── Buyer sign-in ─────────────────────────

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    if (!_form.currentState!.validate()) return;
    final app = context.appR;
    if (app.login(_email.text, _pass.text, Role.buyer) == null) {
      _snack(context, app.t('login_failed'));
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const BuyerShell()));
  }

  void _guest() {
    context.appR.logout();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const BuyerShell()));
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _langToggle(context),
              const SizedBox(height: 24),
              const Icon(Icons.eco, size: 64, color: C.green),
              Text('VegLink', textAlign: TextAlign.center, style: th.headlineSmall!.copyWith(fontSize: 34)),
              const SizedBox(height: 4),
              Text(context.t('tagline'), textAlign: TextAlign.center, style: th.bodySmall),
              const SizedBox(height: 32),
              Text(context.t('signin'), style: th.titleLarge),
              _Field(
                label: context.t('email_label'),
                hint: context.t('enter_email'),
                controller: _email,
                keyboard: TextInputType.emailAddress,
                validator: (v) => _required(context, v),
              ),
              _Field(
                label: context.t('password_label'),
                hint: context.t('enter_password'),
                controller: _pass,
                obscure: _hide,
                suffix: _eyeButton(context, _hide, () => setState(() => _hide = !_hide)),
                validator: (v) => (v == null || v.isEmpty) ? context.appR.t('required') : null,
              ),
              const SizedBox(height: 24),
              BigButton(context.t('signin_btn'), _login, icon: Icons.login),
              const SizedBox(height: 12),
              BigButton(
                context.t('seller_login'),
                () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const SellerSignInScreen())),
                color: C.blue,
                outlined: true,
                icon: Icons.storefront,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _guest,
                style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(52), textStyle: const TextStyle(fontSize: 18)),
                child: Text(context.t('continue_guest')),
              ),
              TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const RegisterScreen(role: Role.buyer))),
                style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(52), textStyle: const TextStyle(fontSize: 18)),
                child: Text(context.t('register')),
              ),
              _demoHint(context, 'pembeli@veglink.my'),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Seller sign-in (separate look) ─────────────────────────

class SellerSignInScreen extends StatefulWidget {
  const SellerSignInScreen({super.key});

  @override
  State<SellerSignInScreen> createState() => _SellerSignInScreenState();
}

class _SellerSignInScreenState extends State<SellerSignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    if (!_form.currentState!.validate()) return;
    final app = context.appR;
    if (app.login(_email.text, _pass.text, Role.seller) == null) {
      _snack(context, app.t('login_failed'));
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SellerShell()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return Scaffold(
      body: Column(children: [
        // Blue header = "seller side". Buyer side stays white/green.
        Container(
          width: double.infinity,
          color: C.blue,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(children: [
                const Icon(Icons.storefront, size: 64, color: Colors.white),
                const SizedBox(height: 4),
                Text('VegLink', style: th.headlineSmall!.copyWith(fontSize: 34, color: Colors.white)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Text(context.t('seller_badge').toUpperCase(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.blue)),
                ),
                const SizedBox(height: 8),
                Text(context.t('seller_tagline'),
                    textAlign: TextAlign.center, style: th.bodyLarge!.copyWith(color: Colors.white)),
              ]),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _langToggle(context),
                const SizedBox(height: 24),
                Text(context.t('seller_signin_title'), style: th.titleLarge),
                _Field(
                  label: context.t('email_label'),
                  hint: context.t('enter_email'),
                  controller: _email,
                  keyboard: TextInputType.emailAddress,
                  validator: (v) => _required(context, v),
                ),
                _Field(
                  label: context.t('password_label'),
                  hint: context.t('enter_password'),
                  controller: _pass,
                  obscure: _hide,
                  suffix: _eyeButton(context, _hide, () => setState(() => _hide = !_hide)),
                  validator: (v) => (v == null || v.isEmpty) ? context.appR.t('required') : null,
                ),
                const SizedBox(height: 24),
                BigButton(context.t('seller_signin_btn'), _login, color: C.blue, icon: Icons.login),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const RegisterScreen(role: Role.seller))),
                  style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(52), textStyle: const TextStyle(fontSize: 18)),
                  child: Text(context.t('seller_register_link')),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(52), textStyle: const TextStyle(fontSize: 18)),
                  child: Text(context.t('back_to_buyer')),
                ),
                _demoHint(context, 'penjual@veglink.my'),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Register (buyer + seller) ─────────────────────────

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.role});
  final Role role;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _ssm = TextEditingController();
  final _stall = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;

  bool get _seller => widget.role == Role.seller;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _ssm, _stall, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _register() {
    if (!_form.currentState!.validate()) return;
    final app = context.appR;
    if (app.emailTaken(_email.text)) {
      _snack(context, app.t('email_taken'));
      return;
    }
    app.register(Account(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _pass.text,
      role: widget.role,
      phone: _phone.text.trim(),
      ssm: _ssm.text.trim(),
      stallName: _stall.text.trim(),
    ));
    final messenger = ScaffoldMessenger.of(context);
    final msg = app.t('register_ok');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => _seller ? const SellerShell() : const BuyerShell()),
      (r) => false,
    );
    messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    final accent = _seller ? C.blue : C.green;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t(_seller ? 'seller_register_title' : 'register_title')),
        backgroundColor: _seller ? C.blue : Colors.white,
        foregroundColor: _seller ? Colors.white : C.ink,
        titleTextStyle: TextStyle(
            fontSize: 24, fontWeight: FontWeight.w800, color: _seller ? Colors.white : C.ink),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _langToggle(context),
              _Field(
                label: context.t('full_name'),
                hint: context.t('full_name_hint'),
                controller: _name,
                validator: (v) => _required(context, v),
              ),
              _Field(
                label: context.t('email'),
                hint: context.t('enter_email'),
                controller: _email,
                keyboard: TextInputType.emailAddress,
                validator: (v) => _validEmail(context, v),
              ),
              if (_seller) ...[
                _Field(
                  label: context.t('phone'),
                  hint: context.t('phone_hint'),
                  controller: _phone,
                  keyboard: TextInputType.phone,
                  validator: (v) => _required(context, v),
                ),
                _Field(
                  label: context.t('ssm'),
                  hint: context.t('ssm_hint'),
                  controller: _ssm,
                  validator: (v) => _required(context, v),
                ),
                _Field(
                  label: context.t('stall_name'),
                  hint: context.t('stall_name_hint'),
                  controller: _stall,
                  validator: (v) => _required(context, v),
                ),
              ],
              _Field(
                label: context.t('password_label'),
                hint: context.t('enter_password'),
                controller: _pass,
                obscure: _hide,
                suffix: _eyeButton(context, _hide, () => setState(() => _hide = !_hide)),
                validator: (v) => (v == null || v.length < 6) ? context.appR.t('password_short') : null,
              ),
              _Field(
                label: context.t('confirm_password'),
                hint: context.t('confirm_hint'),
                controller: _confirm,
                obscure: _hide,
                validator: (v) => v != _pass.text ? context.appR.t('password_mismatch') : null,
              ),
              const SizedBox(height: 24),
              BigButton(context.t('register_btn'), _register, color: accent, icon: Icons.person_add),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(52), textStyle: const TextStyle(fontSize: 18)),
                child: Text(context.t('have_account')),
              ),
              Text(context.t('terms'), textAlign: TextAlign.center, style: th.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}
