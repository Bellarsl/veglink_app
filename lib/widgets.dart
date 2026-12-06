import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'theme.dart';

/// Large (min 56 px tall) full-width button. Colour meaning is fixed app-wide:
/// blue = add / processing, green = save / edit / ready, red = delete / new.
class BigButton extends StatelessWidget {
  const BigButton(
    this.label,
    this.onPressed, {
    super.key,
    this.color = C.green,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)));
    const textStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    final Widget text = Text(label, textAlign: TextAlign.center);

    if (outlined) {
      final style = OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color, width: 2.5),
        minimumSize: const Size.fromHeight(56),
        textStyle: textStyle,
        shape: shape,
      );
      return icon == null
          ? OutlinedButton(onPressed: onPressed, style: style, child: text)
          : OutlinedButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: 24), label: text);
    }
    final style = FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(56),
      textStyle: textStyle,
      shape: shape,
    );
    return icon == null
        ? FilledButton(onPressed: onPressed, style: style, child: text)
        : FilledButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: 24), label: text);
  }
}

/// Status badge: colour + icon + text, so meaning never relies on colour alone.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, this.color, this.icon, {super.key});
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: Colors.white),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

Widget stockPill(BuildContext c, StockLevel l) => switch (l) {
      StockLevel.available => StatusPill(c.t('stock_available'), C.green, Icons.check_circle),
      StockLevel.low => StatusPill(c.t('stock_low'), C.amber, Icons.warning_amber_rounded),
      StockLevel.out => StatusPill(c.t('stock_out'), C.red, Icons.cancel),
    };

/// Phase 3, Problem 5: New = red, Processing = blue, Ready = green.
Widget orderPill(BuildContext c, OrderStatus s) => switch (s) {
      OrderStatus.fresh => StatusPill(c.t('os_fresh'), C.red, Icons.fiber_new),
      OrderStatus.preparing => StatusPill(c.t('os_preparing'), C.blue, Icons.hourglass_top),
      OrderStatus.ready => StatusPill(c.t('os_ready'), C.green, Icons.check_circle),
      OrderStatus.delivered => StatusPill(c.t('os_delivered'), C.grey, Icons.local_shipping),
    };

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: C.line, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        ...children,
      ]),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 2, child: Text(label, style: th.bodySmall)),
        Expanded(
          flex: 3,
          child: Text(value, textAlign: TextAlign.end, style: th.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

class VegThumb extends StatelessWidget {
  const VegThumb(this.image, {super.key, this.size = 72});

  /// File name without extension, looked up in assets/images/ (.png then .jpg).
  /// If null or the file is missing, a leaf icon is shown instead.
  final String? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(14)),
      child: Icon(Icons.eco, color: C.green, size: size * 0.55),
    );
    if (image == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        'assets/images/$image.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(
          'assets/images/$image.jpg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onChanged, this.suffix = ''});
  final int value;
  final ValueChanged<int> onChanged;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final big = IconButton.styleFrom(minimumSize: const Size(56, 56));
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton.filledTonal(
        style: big,
        iconSize: 28,
        tooltip: context.t('decrease'),
        onPressed: value > 0 ? () => onChanged(value - 1) : null,
        icon: const Icon(Icons.remove),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Text('$value $suffix'.trim(), style: Theme.of(context).textTheme.titleMedium),
      ),
      IconButton.filledTonal(
        style: big,
        iconSize: 28,
        tooltip: context.t('increase'),
        onPressed: () => onChanged(value + 1),
        icon: const Icon(Icons.add),
      ),
    ]);
  }
}

/// Confirmation for destructive actions (error prevention).
Future<bool> confirmDialog(BuildContext context, String title, String body) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body, style: const TextStyle(fontSize: 18)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.t('cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.t('confirm')),
        ),
      ],
    ),
  );
  return r ?? false;
}
