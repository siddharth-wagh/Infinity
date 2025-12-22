import 'package:flutter/material.dart';

class InfographicTimelineItem {
  final DateTime date;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final String? iconString; // Emoji icon string (e.g., "🎒", "🏫", "🎓", "🎯")
  InfographicTimelineItem({
    required this.date,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.onTap,
    this.iconString,
  });
}

class InfographicTimeline extends StatelessWidget {
  final List<InfographicTimelineItem> items;
  final String? title;

  // Layout tuning
  static const double _itemWidth = 220;
  static const double _gap = 16;
  static const double _connectorHeight = 64;
  static const double _cardPadding = 10;

  const InfographicTimeline({super.key, required this.items, this.title});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _emptyCard(context);
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final itemsPerRow = _computeItemsPerRow(maxWidth);
            final rows = _chunk(items, itemsPerRow);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                ],
                for (int rowIndex = 0; rowIndex < rows.length; rowIndex++)
                  _RowBlock(
                    items: rows[rowIndex],
                    globalStartIndex: rowIndex * itemsPerRow,
                    totalCount: items.length,
                    maxWidth: maxWidth,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  int _computeItemsPerRow(double maxWidth) {
    // Ensure at least 1, prefer 3-4 cards per row if possible
    final perRow = ((maxWidth + _gap) / (_itemWidth + _gap)).floor();
    return perRow.clamp(1, 6);
  }

  List<List<T>> _chunk<T>(List<T> list, int size) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += size) {
      chunks.add(list.sublist(i, (i + size).clamp(0, list.length)));
    }
    return chunks;
  }

  Widget _emptyCard(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.timeline, size: 40, color: Theme.of(context).hintColor),
            const SizedBox(height: 8),
            Text('No timeline items', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _RowBlock extends StatelessWidget {
  final List<InfographicTimelineItem> items;
  final int globalStartIndex;
  final int totalCount;
  final double maxWidth;

  static const double _itemWidth = InfographicTimeline._itemWidth;
  static const double _gap = InfographicTimeline._gap;
  static const double _connectorHeight = InfographicTimeline._connectorHeight;
  static const double _cardPadding = InfographicTimeline._cardPadding;

  const _RowBlock({
    required this.items,
    required this.globalStartIndex,
    required this.totalCount,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final centers = <Offset>[];
    double startX = 0;
    final contentWidth = items.length * _itemWidth + (items.length - 1) * _gap;
    if (contentWidth < maxWidth) {
      startX = (maxWidth - contentWidth) / 2; // center row
    }
    for (int i = 0; i < items.length; i++) {
      final x = startX + i * (_itemWidth + _gap) + _itemWidth / 2;
      centers.add(Offset(x, _connectorHeight / 2));
    }

    final children = <Widget>[];
    // Connector painter layer
    children.add(Positioned.fill(
      child: CustomPaint(
        painter: _ConnectorPainter(
          centers: centers,
          colors: items.map((e) => e.color).toList(),
        ),
      ),
    ));

    // Year labels and nodes
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final isGlobalFirst = globalStartIndex + i == 0;
      final isGlobalLast = globalStartIndex + i == totalCount - 1;
      final radius = isGlobalFirst || isGlobalLast ? 18.0 : 14.0;
      final center = centers[i];

      // Year label above the first item of a new year
      final showYearLabel = i == 0 || item.date.year != items[i - 1].date.year;
      if (showYearLabel) {
        children.add(Positioned(
          left: center.dx - 22,
          top: 0,
          child: _YearChip(text: '${item.date.year}'),
        ));
      }

      // Node with icon (emoji or Material icon)
      children.add(Positioned(
        left: center.dx - radius,
        top: (_connectorHeight / 2) - radius,
        child: Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            color: item.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: item.color.withOpacity(0.28), blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: item.iconString != null
              ? Center(
                  child: Text(
                    item.iconString!,
                    style: TextStyle(fontSize: radius + 2),
                  ),
                )
              : Icon(item.icon, size: radius + 2, color: Colors.white),
        ),
      ));
    }

    return Column(
      children: [
        // Curves + nodes + year labels
        SizedBox(
          height: _connectorHeight,
          width: double.infinity,
          child: Stack(children: children),
        ),

        // Cards aligned under nodes
        Padding(
          padding: EdgeInsets.symmetric(horizontal: (maxWidth - (items.length * _itemWidth + (items.length - 1) * _gap)).clamp(0, double.infinity) / 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              for (int i = 0; i < items.length; i++) ...[
                SizedBox(
                  width: _itemWidth,
                  child: _ItemCard(item: items[i]),
                ),
                if (i != items.length - 1) const SizedBox(width: _gap),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final List<Offset> centers;
  final List<Color> colors;
  _ConnectorPainter({required this.centers, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.length < 2) return;
    for (int i = 0; i < centers.length - 1; i++) {
      final p0 = centers[i];
      final p1 = centers[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      final control = Offset(midX, p0.dy - 20);
      final path = Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(control.dx, control.dy, p1.dx, p1.dy);

      final paint = Paint()
        ..color = colors[i].withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorPainter oldDelegate) {
    return oldDelegate.centers != centers || oldDelegate.colors != colors;
  }
}

class _ItemCard extends StatelessWidget {
  final InfographicTimelineItem item;
  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.all(_RowBlock._cardPadding),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: item.color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              item.description,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (item.onTap != null) ...[
              const SizedBox(height: 4),
              Icon(
                Icons.touch_app,
                size: 12,
                color: item.color.withOpacity(0.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _YearChip extends StatelessWidget {
  final String text;
  const _YearChip({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}





