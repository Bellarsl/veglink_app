import 'package:material_ui/material_ui.dart';

import 'strings.dart';

enum Lang { ms, en }

enum StockLevel { available, low, out }

enum OrderStatus { fresh, preparing, ready, delivered }

enum Role { buyer, seller }

class Account {
  Account({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone = '',
    this.ssm = '',
    this.stallName = '',
  });
  final String name, email, password, phone, ssm, stallName;
  final Role role;
}

String pad2(int n) => n.toString().padLeft(2, '0');

class Vegetable {
  Vegetable({
    required this.id,
    required this.nameMs,
    required this.nameEn,
    required this.category,
    required this.unit,
    required this.price,
    required this.qty,
    required this.stallId,
    this.description = '',
    this.image,
  });

  final String id;
  final String stallId;
  /// File name (without extension) in assets/images/, e.g. 'tomato'. null = icon.
  String? image;
  String nameMs, nameEn, category, unit, description;
  double price;
  int qty;

  String name(Lang l) => l == Lang.ms ? nameMs : nameEn;

  /// Stock status is derived from quantity so the two can never disagree.
  StockLevel get level =>
      qty <= 0 ? StockLevel.out : (qty <= 5 ? StockLevel.low : StockLevel.available);
}

class Stall {
  Stall({
    required this.id,
    required this.owner,
    required this.row,
    required this.number,
    this.open = true,
  });

  final String id;
  String owner;
  int row, number;
  bool open;
  String market = 'Pasar Samarahan';
  TimeOfDay opens = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay closes = const TimeOfDay(hour: 17, minute: 0);
}

class OrderLine {
  const OrderLine(this.nameMs, this.nameEn, this.unit, this.price, this.qty);
  final String nameMs, nameEn, unit;
  final double price;
  final int qty;
  String name(Lang l) => l == Lang.ms ? nameMs : nameEn;
  double get subtotal => price * qty;
}

class Order {
  Order({
    required this.id,
    required this.customer,
    required this.lines,
    this.status = OrderStatus.fresh,
  });

  final int id;
  final String customer;
  final List<OrderLine> lines;
  OrderStatus status;
  bool read = false;
  bool notified = true;

  double get total => lines.fold(0.0, (s, l) => s + l.subtotal);
  int get totalQty => lines.fold(0, (s, l) => s + l.qty);
}

class AppState extends ChangeNotifier {
  // Phase 3, Problem 1: Bahasa Melayu is the default language.
  Lang lang = Lang.ms;
  bool largeText = false;
  Account? currentUser; // null = guest

  /// Accounts live in memory only (they disappear when the app restarts).
  /// Two demo accounts are included so the app can be tested straight away.
  final List<Account> accounts = [
    Account(name: 'Pelanggan Demo', email: 'pembeli@veglink.my', password: 'veglink123', role: Role.buyer),
    Account(name: 'Patricia Anak Matthew', email: 'penjual@veglink.my', password: 'veglink123', role: Role.seller),
  ];

  String get email => currentUser?.email ?? '';
  String get userName => currentUser?.name ?? '';

  static const popularIds = ['kangkung1', 'tomato1', 'bayam1', 'midin1'];

  final List<Stall> stalls = [
    Stall(id: 's1', owner: 'Patricia Anak Matthew', row: 2, number: 8),
    Stall(id: 's2', owner: 'Hajah Salmah binti Ahmad', row: 1, number: 3),
    Stall(id: 's3', owner: 'Ujang bin Kassim', row: 3, number: 12),
  ];

  final List<Vegetable> vegs = [
    Vegetable(id: 'kangkung1', nameMs: 'Kangkung', nameEn: 'Water spinach', category: 'leafy', unit: 'bundle', price: 3, qty: 20, stallId: 's1', image: 'kangkung'),
    Vegetable(id: 'tomato1', nameMs: 'Tomato', nameEn: 'Tomato', category: 'fruit', unit: 'kg', price: 5, qty: 4, stallId: 's1', image: 'tomato'),
    Vegetable(id: 'bayam1', nameMs: 'Bayam', nameEn: 'Spinach', category: 'leafy', unit: 'bundle', price: 4, qty: 0, stallId: 's1', image: 'bayam'),
    Vegetable(id: 'tomato2', nameMs: 'Tomato', nameEn: 'Tomato', category: 'fruit', unit: 'kg', price: 4.5, qty: 15, stallId: 's2', image: 'tomato'),
    Vegetable(id: 'cili2', nameMs: 'Cili', nameEn: 'Chilli', category: 'fruit', unit: 'kg', price: 12, qty: 8, stallId: 's2', image: 'cili'),
    Vegetable(id: 'sawi2', nameMs: 'Sawi', nameEn: 'Mustard greens', category: 'leafy', unit: 'bundle', price: 3, qty: 12, stallId: 's2', image: 'sawi'),
    Vegetable(id: 'tomatoceri3', nameMs: 'Tomato ceri', nameEn: 'Cherry tomato', category: 'fruit', unit: 'pack', price: 7, qty: 3, stallId: 's3', image: 'tomato_ceri'),
    Vegetable(id: 'kacang3', nameMs: 'Kacang panjang', nameEn: 'Long beans', category: 'fruit', unit: 'bundle', price: 4, qty: 10, stallId: 's3', image: 'kacang_panjang'),
    Vegetable(id: 'midin1', nameMs: 'Midin', nameEn: 'Jungle fern', category: 'leafy', unit: 'bundle', price: 5, qty: 15, stallId: 's1', image: 'midin'),
  ];

  final List<Order> orders = [
    Order(id: 1024, customer: 'A', status: OrderStatus.ready, lines: const [
      OrderLine('Bayam', 'Spinach', 'bundle', 4, 3),
    ]),
    Order(id: 1025, customer: 'B', status: OrderStatus.preparing, lines: const [
      OrderLine('Tomato', 'Tomato', 'kg', 5, 3),
    ]),
    Order(id: 1026, customer: 'C', lines: const [
      OrderLine('Kangkung', 'Water spinach', 'bundle', 3, 3),
      OrderLine('Tomato', 'Tomato', 'kg', 5, 3),
      OrderLine('Bayam', 'Spinach', 'bundle', 4, 3),
    ]),
  ];

  final Set<String> favourites = {};

  // ---- helpers ----
  String t(String key) => tr(key, lang.index);
  String money(double p) => 'RM${p.toStringAsFixed(2)}';
  String unitLabel(String u) => t('unit_$u');

  Stall get myStall => stalls.first;
  Stall stallOf(Vegetable v) => stalls.firstWhere((s) => s.id == v.stallId);
  List<Vegetable> get popular => vegs.where((v) => popularIds.contains(v.id)).toList();
  List<Vegetable> get myVegs => vegs.where((v) => v.stallId == myStall.id).toList();

  Vegetable? vegById(String id) {
    for (final v in vegs) {
      if (v.id == id) return v;
    }
    return null;
  }

  Order orderById(int id) => orders.firstWhere((o) => o.id == id);
  List<Order> get ordersNewestFirst => [...orders]..sort((a, b) => b.id.compareTo(a.id));
  int get unreadCount => orders.where((o) => o.notified && !o.read).length;
  int get newOrderCount => orders.where((o) => o.status == OrderStatus.fresh).length;

  // ---- accounts ----
  Account? login(String email, String password, Role role) {
    final e = email.trim().toLowerCase();
    for (final a in accounts) {
      if (a.role == role && a.email.toLowerCase() == e && a.password == password) {
        currentUser = a;
        if (role == Role.seller) myStall.owner = a.name;
        return a;
      }
    }
    return null;
  }

  bool emailTaken(String email) =>
      accounts.any((a) => a.email.toLowerCase() == email.trim().toLowerCase());

  void register(Account a) {
    accounts.add(a);
    currentUser = a;
    if (a.role == Role.seller) myStall.owner = a.name;
  }

  void logout() => currentUser = null;

  // ---- mutations (all notify listeners) ----
  void touch() => notifyListeners();

  void setLang(Lang l) {
    lang = l;
    notifyListeners();
  }

  void setLargeText(bool v) {
    largeText = v;
    notifyListeners();
  }

  bool isFav(String id) => favourites.contains(id);

  void toggleFav(String id) {
    if (!favourites.remove(id)) favourites.add(id);
    notifyListeners();
  }

  void setQty(Vegetable v, int q) {
    v.qty = q < 0 ? 0 : q;
    notifyListeners();
  }

  void addVeg(Vegetable v) {
    vegs.add(v);
    notifyListeners();
  }

  void deleteVeg(Vegetable v) {
    vegs.remove(v);
    favourites.remove(v.id);
    notifyListeners();
  }

  void markRead(Order o) {
    if (!o.read) {
      o.read = true;
      notifyListeners();
    }
  }

  void markAllRead() {
    for (final o in orders) {
      o.read = true;
    }
    notifyListeners();
  }

  void clearNotifications() {
    for (final o in orders) {
      o.notified = false;
    }
    notifyListeners();
  }

  void setStatus(Order o, OrderStatus s) {
    o.status = s;
    notifyListeners();
  }

}

/// Makes [AppState] available everywhere; widgets that call `context.app`
/// or `context.t(...)` rebuild automatically when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);
}

extension AppCtx on BuildContext {
  /// Use inside build(): rebuilds this widget when state changes.
  AppState get app => dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Use inside callbacks / initState: does NOT subscribe to changes.
  AppState get appR => getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  String t(String key) => app.t(key);
}
