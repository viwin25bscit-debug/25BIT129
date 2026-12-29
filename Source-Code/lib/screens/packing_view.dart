import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import '../widgets/empty_state.dart';

/// Categorized packing checklist starter view (expanded in M4).
class PackingView extends StatelessWidget {
  const PackingView({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    if (trip.packingItems.isEmpty) {
      return const EmptyState(
        icon: Icons.checklist_outlined,
        title: 'Packing list is empty',
        message: 'Add essentials so nothing gets left behind.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trip.packingItems.length,
      itemBuilder: (context, index) {
        final item = trip.packingItems[index];
        return ListTile(
          leading: Icon(
            item.isPacked ? Icons.check_box : Icons.check_box_outline_blank,
          ),
          title: Text(item.name),
          subtitle: Text(item.category.label),
        );
      },
    );
  }
}
