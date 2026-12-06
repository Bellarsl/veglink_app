import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'settings_block.dart';

// ───────────────────────── Shell ─────────────────────────

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});

  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  int _tab = 0;
  final ValueNotifier<String> _query = ValueNotifier<String>('');

  void _goSearch() {
    _query.value = '';
    setState(() => _tab = 1);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: [
          HomeTab(onSearch: _goSearch),
          SearchTab(query: _query),
          const ProfileTab(),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.t('nav_home')),
          NavigationDestination(
              icon: const Icon(Icons.search), selectedIcon: const Icon(Icons.search), label: context.t('nav_search')),
          NavigationDestination(
              icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: context.t('nav_profile')),
        ],
      ),
    );
  }
}

// ───────────────────────── Shared card ─────────────────────────

class VegCard extends StatelessWidget {
  const VegCard(this.v, {super.key, this.heart = true});
  final Vegetable v;
  final bool heart;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final fav = app.isFav(v.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: C.line, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          VegThumb(v.image),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.name(app.lang), style: th.titleMedium),
              Text('${app.money(v.price)} / ${app.unitLabel(v.unit)}',
                  style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              stockPill(context, v.level),
            ]),
          ),
          if (heart)
            IconButton(
              iconSize: 32,
              tooltip: context.t(fav ? 'fav_remove' : 'fav_add'),
              onPressed: () => context.appR.toggleFav(v.id),
              icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? C.red : C.grey),
            ),
        ]),
        const SizedBox(height: 12),
        BigButton(
          context.t('view'),
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(vegId: v.id))),
          icon: Icons.visibility,
        ),
      ]),
    );
  }
}

// ───────────────────────── Home ─────────────────────────

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onSearch});
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.t('home_title'), style: th.headlineSmall),
      const SizedBox(height: 4),
      Text(context.t('home_sub'), style: th.bodySmall),
      const SizedBox(height: 16),
      TextField(
        readOnly: true,
        onTap: onSearch,
        style: th.bodyLarge,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 28),
          hintText: context.t('search_hint'),
        ),
      ),
      const SizedBox(height: 24),
      Text(context.t('popular'), style: th.titleLarge),
      const SizedBox(height: 12),
      for (final v in app.popular) VegCard(v),
      const SizedBox(height: 8),
      Text(context.t('nearby'), style: th.titleLarge),
      const SizedBox(height: 12),
      InkWell(
        onTap: onSearch,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: C.line, width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const Icon(Icons.store, size: 36, color: C.green),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Pasar Samarahan', style: th.titleMedium),
                Text(context.t('market_sub'), style: th.bodySmall),
              ]),
            ),
            const Icon(Icons.chevron_right, size: 32),
          ]),
        ),
      ),
    ]);
  }
}

// ───────────────────────── Search ─────────────────────────

class SearchTab extends StatefulWidget {
  const SearchTab({super.key, required this.query});
  final ValueNotifier<String> query;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _c = TextEditingController();
  String _cat = 'all';

  @override
  void initState() {
    super.initState();
    _c.text = widget.query.value;
    widget.query.addListener(_sync);
  }

  void _sync() {
    final q = widget.query.value;
    if (_c.text != q) {
      _c.value = TextEditingValue(text: q, selection: TextSelection.collapsed(offset: q.length));
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.query.removeListener(_sync);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final raw = widget.query.value.trim();
    final q = raw.toLowerCase();
    final results = app.vegs.where((v) {
      if (!app.stallOf(v).open) return false;
      final okQ = q.isEmpty || v.nameMs.toLowerCase().contains(q) || v.nameEn.toLowerCase().contains(q);
      final okC = _cat == 'all' || v.category == _cat;
      return okQ && okC;
    }).toList();

    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.t('search_title'), style: th.headlineSmall),
      const SizedBox(height: 4),
      Text(context.t('search_sub'), style: th.bodySmall),
      const SizedBox(height: 16),
      TextField(
        controller: _c,
        style: th.bodyLarge,
        textInputAction: TextInputAction.search,
        onChanged: (v) => widget.query.value = v,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 28),
          hintText: context.t('search_hint'),
          suffixIcon: _c.text.isEmpty
              ? null
              : IconButton(
                  iconSize: 28,
                  tooltip: context.t('clear_text'),
                  icon: const Icon(Icons.close),
                  onPressed: () => widget.query.value = '',
                ),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final c in const ['all', 'leafy', 'fruit'])
          ChoiceChip(
            label: Text(context.t('cat_$c')),
            selected: _cat == c,
            labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            onSelected: (_) => setState(() => _cat = c),
          ),
      ]),
      const SizedBox(height: 16),
      if (results.isEmpty)
        _NoResults(
          query: raw,
          onReset: () {
            setState(() => _cat = 'all');
            widget.query.value = '';
          },
        )
      else ...[
        Text('${context.t('results_count')} (${results.length})', style: th.titleMedium),
        const SizedBox(height: 12),
        for (final v in results) VegCard(v),
        Text(context.t('tip_check'), style: th.bodySmall),
      ],
    ]);
  }
}

/// Phase 3, Problem 3: the dead end is replaced by suggestions the user can
/// tap directly, plus one-tap recovery.
class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.onReset});
  final String query;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final title = query.isEmpty ? context.t('no_in_category') : '${context.t('no_results_for')} "$query"';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: C.tint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: [
          const Icon(Icons.search_off, size: 48, color: C.green),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: th.titleMedium),
          const SizedBox(height: 6),
          Text(context.t('no_results_hint'), textAlign: TextAlign.center, style: th.bodyLarge),
        ]),
      ),
      const SizedBox(height: 20),
      Text(context.t('try_these'), style: th.titleMedium),
      const SizedBox(height: 12),
      for (final v in app.popular) VegCard(v),
      BigButton(context.t('clear_search'), onReset, outlined: true, icon: Icons.refresh),
    ]);
  }
}

// ───────────────────────── Product ─────────────────────────

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.vegId});
  final String vegId;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final v = app.vegById(vegId);
    if (v == null) return Scaffold(appBar: AppBar());
    final s = app.stallOf(v);
    final fav = app.isFav(v.id);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('product_info'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: VegThumb(v.image, size: 160)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text(v.name(app.lang), style: th.headlineSmall)),
          IconButton(
            iconSize: 36,
            tooltip: context.t(fav ? 'fav_remove' : 'fav_add'),
            onPressed: () => context.appR.toggleFav(v.id),
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? C.red : C.grey),
          ),
        ]),
        Text('${app.money(v.price)} / ${app.unitLabel(v.unit)}',
            style: th.headlineSmall!.copyWith(color: C.green)),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerLeft, child: stockPill(context, v.level)),
        const SizedBox(height: 20),
        SectionCard(title: context.t('seller_stall'), children: [
          Text('${s.market} • ${context.t('row')} ${s.row}, ${context.t('stall')} ${pad2(s.number)}',
              style: th.bodyLarge),
        ]),
        BigButton(
          context.t('view_stall'),
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StallScreen(vegId: v.id))),
          icon: Icons.storefront,
        ),
        const SizedBox(height: 12),
        BigButton(context.t('back_results'), () => Navigator.of(context).pop(), outlined: true, icon: Icons.arrow_back),
      ]),
    );
  }
}

// ───────────────────────── Stall ─────────────────────────

/// Phase 3, Problem 6: a banner that stays pinned above the scrolling content
/// so the user never forgets which product they came for.
class ViewingBanner extends StatelessWidget {
  const ViewingBanner({super.key, required this.v});
  final Vegetable v;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Container(
      width: double.infinity,
      color: C.tint,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(children: [
        const Icon(Icons.shopping_basket, color: C.green),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '${context.t('viewing_stall_for')} ${v.name(app.lang)} ${app.money(v.price)}/${app.unitLabel(v.unit)}',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ]),
    );
  }
}

class StallScreen extends StatelessWidget {
  const StallScreen({super.key, required this.vegId});
  final String vegId;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final v = app.vegById(vegId);
    if (v == null) return Scaffold(appBar: AppBar());
    final s = app.stallOf(v);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('stall_info'))),
      body: Column(children: [
        ViewingBanner(v: v),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            SectionCard(title: context.t('stall_details'), children: [
              InfoRow(context.t('owner'), s.owner), // actual owner name
              InfoRow(context.t('stall_no'), pad2(s.number)),
              InfoRow(context.t('market'), s.market),
            ]),
            SectionCard(title: context.t('product'), children: [
              InfoRow(context.t('name'), v.name(app.lang)),
              Row(children: [
                Expanded(child: Text(context.t('availability'), style: th.bodySmall)),
                stockPill(context, v.level),
              ]),
            ]),
            SectionCard(title: context.t('price'), children: [
              Text('${app.money(v.price)} / ${app.unitLabel(v.unit)}',
                  style: th.headlineSmall!.copyWith(color: C.green)),
            ]),
            SectionCard(title: context.t('location'), children: [
              InfoRow(context.t('row'), '${s.row}'),
              InfoRow(context.t('stall'), pad2(s.number)),
            ]),
            BigButton(
              context.t('view_stall_map'),
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StallMapScreen(vegId: v.id))),
              icon: Icons.map,
            ),
            const SizedBox(height: 12),
            BigButton(context.t('back_product'), () => Navigator.of(context).pop(), outlined: true, icon: Icons.arrow_back),
            const SizedBox(height: 12),
            BigButton(context.t('back_results'), () => Navigator.of(context).popUntil((r) => r.isFirst),
                outlined: true, icon: Icons.list),
          ]),
        ),
      ]),
    );
  }
}

class StallMapScreen extends StatelessWidget {
  const StallMapScreen({super.key, required this.vegId});
  final String vegId;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final v = app.vegById(vegId);
    if (v == null) return Scaffold(appBar: AppBar());
    final s = app.stallOf(v);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('stall_nav'))),
      body: Column(children: [
        ViewingBanner(v: v),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Text('${s.market} • ${context.t('row')} ${s.row}, ${context.t('stall')} ${pad2(s.number)}',
                style: th.titleMedium),
            const SizedBox(height: 4),
            Text(context.t('map_legend'), style: th.bodySmall),
            const SizedBox(height: 16),
            _StallMap(row: s.row, number: s.number),
            Text(context.t('map_note'), style: th.bodySmall),
            const SizedBox(height: 20),
            BigButton(context.t('back_product'), () => Navigator.of(context).pop(), outlined: true, icon: Icons.arrow_back),
            const SizedBox(height: 12),
            BigButton(context.t('back_home'), () => Navigator.of(context).popUntil((r) => r.isFirst),
                outlined: true, icon: Icons.home),
          ]),
        ),
      ]),
    );
  }
}

class _StallMap extends StatelessWidget {
  const _StallMap({required this.row, required this.number});
  final int row, number;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (var r = 1; r <= 3; r++)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: r == row ? C.tint : const Color(0xFFF4F4F4),
            border: Border.all(color: r == row ? C.green : C.line, width: r == row ? 2.5 : 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.t('row')} $r', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (var n = 1; n <= 12; n++) _StallBox(n, selected: r == row && n == number),
            ]),
          ]),
        ),
    ]);
  }
}

class _StallBox extends StatelessWidget {
  const _StallBox(this.n, {required this.selected});
  final int n;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? C.green : Colors.white,
        border: Border.all(color: selected ? C.green : C.line, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: selected
          ? const Icon(Icons.location_on, color: Colors.white, size: 28)
          : Text('$n', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink)),
    );
  }
}

// ───────────────────────── Profile / Favourites ─────────────────────────

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _info(BuildContext context) {
    final app = context.appR;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.t('personal_info')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          InfoRow(ctx.t('name'), app.userName.isEmpty ? ctx.t('customer_name') : app.userName),
          InfoRow(ctx.t('email'), app.email.isEmpty ? ctx.t('guest') : app.email),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.t('close')))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.t('profile'), style: th.headlineSmall),
      const SizedBox(height: 16),
      Row(children: [
        const CircleAvatar(
          radius: 32,
          backgroundColor: C.tint,
          child: Icon(Icons.person, size: 36, color: C.green),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.userName.isEmpty ? context.t('customer_name') : app.userName, style: th.titleMedium),
            Text(app.email.isEmpty ? context.t('guest') : app.email, style: th.bodySmall),
          ]),
        ),
      ]),
      const SizedBox(height: 24),
      _MenuTile(
        icon: Icons.badge_outlined,
        title: context.t('personal_info'),
        subtitle: context.t('personal_info_sub'),
        onTap: () => _info(context),
      ),
      _MenuTile(
        icon: Icons.favorite,
        title: context.t('favourites'),
        subtitle: '${app.favourites.length} ${context.t('saved_items')}',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavouritesScreen())),
      ),
      const SizedBox(height: 8),
      const SettingsBlock(),
    ]);
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: C.line, width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Icon(icon, size: 32, color: C.green),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: th.titleMedium),
                Text(subtitle, style: th.bodySmall),
              ]),
            ),
            const Icon(Icons.chevron_right, size: 32),
          ]),
        ),
      ),
    );
  }
}

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final favs = app.vegs.where((v) => app.isFav(v.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.t('favourites'))),
      body: favs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(context.t('no_favs'),
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
              ),
            )
          : ListView(padding: const EdgeInsets.all(20), children: [for (final v in favs) VegCard(v)]),
    );
  }
}
