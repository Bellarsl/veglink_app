import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'settings_block.dart';

// ───────────────────────── Shell ─────────────────────────

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final n = context.app.newOrderCount;
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: const [StockTab(), OrdersTab(), StallProfileTab()]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              selectedIcon: const Icon(Icons.inventory_2),
              label: context.t('nav_stock')),
          NavigationDestination(
              icon: Badge(
                isLabelVisible: n > 0,
                label: Text('$n'),
                child: const Icon(Icons.receipt_long_outlined),
              ),
              selectedIcon: const Icon(Icons.receipt_long),
              label: context.t('nav_orders')),
          NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront),
              label: context.t('nav_stall')),
        ],
      ),
    );
  }
}

// ───────────────────────── Stock ─────────────────────────

class StockTab extends StatelessWidget {
  const StockTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final mine = app.myVegs;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [
        Expanded(child: Text(context.t('manage_stock'), style: th.headlineSmall)),
        IconButton(
          iconSize: 34,
          tooltip: context.t('notifications'),
          onPressed: () =>
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          icon: Badge(
            isLabelVisible: app.unreadCount > 0,
            label: Text('${app.unreadCount}'),
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
      ]),
      Text(context.t('stock_sub'), style: th.bodySmall),
      const SizedBox(height: 16),
      // Blue = Add (Phase 3, Problem 5)
      BigButton(
        context.t('add_product'),
        () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddEditProductScreen())),
        color: C.blue,
        icon: Icons.add_circle_outline,
      ),
      const SizedBox(height: 20),
      Text(context.t('my_products'), style: th.titleLarge),
      const SizedBox(height: 12),
      if (mine.isEmpty) Text(context.t('no_products'), style: th.bodyLarge),
      for (final v in mine) _StockCard(v),
      SectionCard(title: context.t('my_stall'), children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('${context.t('stall')} ${pad2(app.myStall.number)}',
              style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text(app.myStall.open ? context.t('stall_open') : context.t('stall_closed')),
          value: app.myStall.open,
          onChanged: (v) {
            app.myStall.open = v;
            context.appR.touch();
          },
        ),
      ]),
    ]);
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard(this.v);
  final Vegetable v;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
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
        ]),
        const SizedBox(height: 12),
        // Quick stock update without opening another screen (scenario 1).
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(context.t('qty_left'), style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
          QtyStepper(
            value: v.qty,
            suffix: app.unitLabel(v.unit),
            onChanged: (q) => context.appR.setQty(v, q),
          ),
        ]),
        const SizedBox(height: 12),
        // Green = Edit (Phase 3, Problem 5)
        BigButton(
          context.t('edit'),
          () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => AddEditProductScreen(vegId: v.id))),
          icon: Icons.edit,
        ),
      ]),
    );
  }
}

// ───────────────────────── Add / Edit product ─────────────────────────

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key, this.vegId});
  final String? vegId;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _desc;
  Vegetable? _v;
  String _cat = 'leafy';
  String _unit = 'bundle';
  int _qty = 10;

  @override
  void initState() {
    super.initState();
    final app = context.appR;
    _v = widget.vegId == null ? null : app.vegById(widget.vegId!);
    _name = TextEditingController(text: _v?.name(app.lang) ?? '');
    _price = TextEditingController(text: _v == null ? '' : _v!.price.toStringAsFixed(2));
    _desc = TextEditingController(text: _v?.description ?? '');
    if (_v != null) {
      _cat = _v!.category;
      _unit = _v!.unit;
      _qty = _v!.qty;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final app = context.appR;
    final messenger = ScaffoldMessenger.of(context);
    final msg = app.t('saved');
    final price = double.parse(_price.text.trim().replaceAll(',', '.'));
    final name = _name.text.trim();
    if (_v == null) {
      app.addVeg(Vegetable(
        id: 'v${DateTime.now().millisecondsSinceEpoch}',
        nameMs: name,
        nameEn: name,
        category: _cat,
        unit: _unit,
        price: price,
        qty: _qty,
        stallId: app.myStall.id,
        description: _desc.text.trim(),
      ));
    } else {
      final v = _v!;
      if (name != v.name(app.lang)) {
        v.nameMs = name;
        v.nameEn = name;
      }
      v
        ..category = _cat
        ..unit = _unit
        ..price = price
        ..qty = _qty
        ..description = _desc.text.trim();
      app.touch();
    }
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _delete() async {
    final app = context.appR;
    final ok = await confirmDialog(context, app.t('delete_title'), app.t('delete_body'));
    if (ok && mounted) {
      app.deleteVeg(_v!);
      Navigator.of(context).pop();
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(text, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    final editing = _v != null;
    final level = _qty <= 0 ? StockLevel.out : (_qty <= 5 ? StockLevel.low : StockLevel.available);
    return Scaffold(
      appBar: AppBar(title: Text(context.t(editing ? 'edit_product' : 'add_product'))),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          InkWell(
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(context.appR.t('coming_soon')))),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 120,
              decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(16)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.add_a_photo, size: 40, color: C.green),
                const SizedBox(height: 6),
                Text(context.t('upload_photo'), style: th.bodyLarge),
              ]),
            ),
          ),
          _label(context.t('product_name')),
          TextFormField(
            controller: _name,
            style: th.bodyLarge,
            decoration: InputDecoration(hintText: context.t('name_hint')),
            validator: (v) => (v == null || v.trim().isEmpty) ? context.appR.t('required') : null,
          ),
          _label(context.t('category')),
          DropdownButtonFormField<String>(
            initialValue: _cat,
            style: th.bodyLarge,
            items: [
              for (final c in const ['leafy', 'fruit'])
                DropdownMenuItem(value: c, child: Text(context.t('cat_$c'))),
            ],
            onChanged: (v) => setState(() => _cat = v ?? _cat),
          ),
          _label(context.t('price_per_unit')),
          TextFormField(
            controller: _price,
            style: th.bodyLarge,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(hintText: context.t('price_hint')),
            validator: (v) {
              final p = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
              return (p == null || p <= 0) ? context.appR.t('invalid_price') : null;
            },
          ),
          _label(context.t('unit')),
          DropdownButtonFormField<String>(
            initialValue: _unit,
            style: th.bodyLarge,
            items: [
              for (final u in const ['kg', 'bundle', 'pack'])
                DropdownMenuItem(value: u, child: Text(context.t('unit_$u'))),
            ],
            onChanged: (v) => setState(() => _unit = v ?? _unit),
          ),
          _label(context.t('stock_qty')),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            QtyStepper(value: _qty, suffix: context.t('unit_$_unit'), onChanged: (q) => setState(() => _qty = q)),
            stockPill(context, level),
          ]),
          _label(context.t('description_opt')),
          TextFormField(
            controller: _desc,
            style: th.bodyLarge,
            maxLines: 3,
            decoration: InputDecoration(hintText: context.t('desc_hint')),
          ),
          const SizedBox(height: 24),
          // Green = Save / Update
          BigButton(context.t(editing ? 'update_publish' : 'save_publish'), _save, icon: Icons.check),
          if (editing) ...[
            const SizedBox(height: 12),
            // Destructive action: red, outlined and separated, with a confirm dialog.
            BigButton(context.t('delete_product'), _delete, color: C.red, outlined: true, icon: Icons.delete_outline),
          ],
        ]),
      ),
    );
  }
}

// ───────────────────────── Orders ─────────────────────────

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  String _f = 'all';

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final list = app.ordersNewestFirst.where((o) => _f == 'all' || o.status.name == _f).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.t('orders_title'), style: th.headlineSmall),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final c in const ['all', 'fresh', 'preparing', 'ready'])
          ChoiceChip(
            label: Text(context.t(c == 'all' ? 'f_all' : 'os_$c')),
            selected: _f == c,
            labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            onSelected: (_) => setState(() => _f = c),
          ),
      ]),
      const SizedBox(height: 16),
      if (list.isEmpty) Text(context.t('no_orders'), style: th.bodyLarge),
      for (final o in list) _OrderCard(o),
    ]);
  }
}

Widget _lineText(BuildContext context, OrderLine l) {
  final app = context.app;
  final th = Theme.of(context).textTheme;
  // Phase 3, Problem 4: quantity right beside the name, e.g. "Tomato 3 kg".
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text.rich(
      TextSpan(children: [
        TextSpan(text: '${l.name(app.lang)}  '),
        TextSpan(
          text: '${l.qty} ${app.unitLabel(l.unit)}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ]),
      style: th.bodyLarge,
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.o);
  final Order o;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: C.line, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('${context.t('order')} #${o.id}', style: th.titleMedium)),
          orderPill(context, o.status),
        ]),
        Text('${context.t('customer')} ${o.customer}', style: th.bodySmall),
        const SizedBox(height: 10),
        for (final l in o.lines) _lineText(context, l),
        const Divider(height: 24),
        Row(children: [
          Expanded(
            child: Text('${context.t('total_qty')}: ${o.totalQty}',
                style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w800)),
          ),
          Text(app.money(o.total), style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 12),
        BigButton(
          context.t('view_details'),
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: o.id))),
          icon: Icons.chevron_right,
        ),
      ]),
    );
  }
}

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.orderId});
  final int orderId;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = context.appR;
      app.markRead(app.orderById(widget.orderId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final o = app.orderById(widget.orderId);

    // Only the next valid step is offered (fewer choices, fewer mistakes).
    final Widget next = switch (o.status) {
      OrderStatus.fresh => BigButton(context.t('to_preparing'),
          () => context.appR.setStatus(o, OrderStatus.preparing),
          color: C.blue, icon: Icons.hourglass_top),
      OrderStatus.preparing => BigButton(context.t('mark_ready'),
          () => context.appR.setStatus(o, OrderStatus.ready),
          icon: Icons.check_circle),
      OrderStatus.ready => BigButton(context.t('mark_delivered'),
          () => context.appR.setStatus(o, OrderStatus.delivered),
          icon: Icons.local_shipping),
      OrderStatus.delivered => const SizedBox.shrink(),
    };

    return Scaffold(
      appBar: AppBar(title: Text('${context.t('order')} #${o.id}')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: Text('${context.t('customer')} ${o.customer}', style: th.titleMedium)),
          orderPill(context, o.status),
        ]),
        const SizedBox(height: 16),
        SectionCard(title: context.t('items'), children: [
          for (final l in o.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(child: _lineText(context, l)),
                Text(app.money(l.subtotal), style: th.bodyLarge),
              ]),
            ),
          const Divider(height: 24),
          InfoRow(context.t('total_qty'), '${o.totalQty}'),
          InfoRow(context.t('total_price'), app.money(o.total)),
        ]),
        next,
        if (o.status != OrderStatus.delivered) const SizedBox(height: 12),
        BigButton(context.t('back_to_orders'), () => Navigator.of(context).pop(),
            outlined: true, icon: Icons.list_alt),
      ]),
    );
  }
}

// ───────────────────────── Notifications ─────────────────────────

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final list = app.ordersNewestFirst.where((o) => o.notified).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.t('notifications'))),
      body: Column(children: [
        Expanded(
          child: list.isEmpty
              ? Center(child: Text(context.t('no_notifs'), style: th.bodyLarge))
              : ListView(padding: const EdgeInsets.all(20), children: [
                  for (final o in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: o.id))),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: o.read ? C.line : C.blue, width: o.read ? 1.5 : 2.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Tooltip(
                              message: o.read ? '' : context.t('unread'),
                              child: Icon(o.read ? Icons.drafts_outlined : Icons.mark_email_unread,
                                  size: 32, color: o.read ? C.grey : C.blue),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(context.t('new_order_received'), style: th.titleMedium),
                                Text('${context.t('order')} #${o.id} • ${context.t('customer')} ${o.customer}',
                                    style: th.bodySmall),
                                const SizedBox(height: 6),
                                for (final l in o.lines) _lineText(context, l),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(children: [
            BigButton(context.t('mark_all_read'), () => context.appR.markAllRead(), icon: Icons.done_all),
            const SizedBox(height: 12),
            BigButton(
              context.t('clear_all'),
              () async {
                final app = context.appR;
                final ok = await confirmDialog(context, app.t('clear_title'), app.t('clear_body'));
                if (ok) app.clearNotifications();
              },
              color: C.red,
              outlined: true,
              icon: Icons.delete_outline,
            ),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── Stall profile ─────────────────────────

class StallProfileTab extends StatefulWidget {
  const StallProfileTab({super.key});

  @override
  State<StallProfileTab> createState() => _StallProfileTabState();
}

class _StallProfileTabState extends State<StallProfileTab> {
  late final TextEditingController _owner;
  late TimeOfDay _opens;
  late TimeOfDay _closes;

  @override
  void initState() {
    super.initState();
    final s = context.appR.myStall;
    _owner = TextEditingController(text: s.owner);
    _opens = s.opens;
    _closes = s.closes;
  }

  @override
  void dispose() {
    _owner.dispose();
    super.dispose();
  }

  Future<void> _pick(bool opens) async {
    final t = await showTimePicker(context: context, initialTime: opens ? _opens : _closes);
    if (t == null) return;
    setState(() {
      if (opens) {
        _opens = t;
      } else {
        _closes = t;
      }
    });
  }

  void _save() {
    final app = context.appR;
    final s = app.myStall;
    final name = _owner.text.trim();
    if (name.isNotEmpty) s.owner = name;
    s.opens = _opens;
    s.closes = _closes;
    app.touch();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.t('saved'))));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final th = Theme.of(context).textTheme;
    final s = app.myStall;
    final bold = th.bodyLarge!.copyWith(fontWeight: FontWeight.w700);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.t('stall_profile'), style: th.headlineSmall),
      const SizedBox(height: 16),
      SectionCard(title: context.t('stall_details'), children: [
        Text(context.t('owner_name'), style: bold),
        const SizedBox(height: 6),
        TextField(controller: _owner, style: th.bodyLarge),
        const SizedBox(height: 8),
        InfoRow(context.t('row'), '${s.row}'),
        InfoRow(context.t('stall_no'), pad2(s.number)),
        InfoRow(context.t('market'), s.market),
      ]),
      SectionCard(title: context.t('op_hours'), children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('opens_at'), style: bold),
          trailing: TextButton(
            onPressed: () => _pick(true),
            child: Text(_opens.format(context), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('closes_at'), style: bold),
          trailing: TextButton(
            onPressed: () => _pick(false),
            child: Text(_closes.format(context), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t('active_status'), style: bold),
          subtitle: Text(s.open ? context.t('stall_open') : context.t('stall_closed')),
          value: s.open,
          onChanged: (v) {
            s.open = v;
            context.appR.touch();
          },
        ),
      ]),
      BigButton(context.t('save_profile'), _save, icon: Icons.check),
      const SizedBox(height: 24),
      const SettingsBlock(seller: true),
    ]);
  }
}
