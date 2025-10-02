import 'package:flutter/material.dart';
import '../models/packing_item.dart';

class PackingListCard extends StatelessWidget {
  final PackingList packingList;

  const PackingListCard({
    super.key,
    required this.packingList,
  });

  @override
  Widget build(BuildContext context) {
    final packedItems = packingList.items.where((item) => item.isPacked).length;
    final totalItems = packingList.items.length;
    final progress = totalItems > 0 ? packedItems / totalItems : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _navigateToPackingListDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          packingList.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              packingList.destination,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${packingList.duration} days',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.wb_sunny,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    packingList.season.capitalize(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.category,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    packingList.tripType.capitalize(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Progress bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Packing Progress',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$packedItems/$totalItems items',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _navigateToPackingListDetails(context),
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('View List'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _showPackingListOptions(context),
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToPackingListDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PackingListDetailsScreen(packingList: packingList),
      ),
    );
  }

  void _showPackingListOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit List'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to edit packing list screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share List'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Share packing list
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete List', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Packing List'),
        content: const Text('Are you sure you want to delete this packing list? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Delete packing list
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class PackingListDetailsScreen extends StatefulWidget {
  final PackingList packingList;

  const PackingListDetailsScreen({
    super.key,
    required this.packingList,
  });

  @override
  State<PackingListDetailsScreen> createState() => _PackingListDetailsScreenState();
}

class _PackingListDetailsScreenState extends State<PackingListDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final packedItems = widget.packingList.items.where((item) => item.isPacked).length;
    final totalItems = widget.packingList.items.length;
    final progress = totalItems > 0 ? packedItems / totalItems : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.packingList.title),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Share packing list
            },
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress overview
          Container(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Packing Progress',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$packedItems of $totalItems items packed',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Packing items by category
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _getCategories().length,
              itemBuilder: (context, index) {
                final category = _getCategories()[index];
                final categoryItems = widget.packingList.items
                    .where((item) => item.category == category)
                    .toList();
                
                return PackingCategorySection(
                  category: category,
                  items: categoryItems,
                  onItemToggled: (itemId, isPacked) {
                    setState(() {
                      final itemIndex = widget.packingList.items.indexWhere(
                        (item) => item.id == itemId,
                      );
                      if (itemIndex != -1) {
                        widget.packingList.items[itemIndex] = widget.packingList.items[itemIndex]
                            .copyWith(isPacked: isPacked);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getCategories() {
    return widget.packingList.items
        .map((item) => item.category)
        .toSet()
        .toList()
      ..sort();
  }
}

class PackingCategorySection extends StatelessWidget {
  final String category;
  final List<PackingItem> items;
  final Function(String, bool) onItemToggled;

  const PackingCategorySection({
    super.key,
    required this.category,
    required this.items,
    required this.onItemToggled,
  });

  @override
  Widget build(BuildContext context) {
    final packedCount = items.where((item) => item.isPacked).length;
    final totalCount = items.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getCategoryIcon(category),
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  category.capitalize(),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Spacer(),
                Text(
                  '$packedCount/$totalCount',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => PackingItemTile(
              item: item,
              onToggled: (isPacked) => onItemToggled(item.id, isPacked),
            )),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'clothing':
        return Icons.checkroom;
      case 'electronics':
        return Icons.devices;
      case 'toiletries':
        return Icons.bathroom;
      case 'documents':
        return Icons.description;
      case 'accessories':
        return Icons.watch;
      default:
        return Icons.category;
    }
  }
}

class PackingItemTile extends StatelessWidget {
  final PackingItem item;
  final Function(bool) onToggled;

  const PackingItemTile({
    super.key,
    required this.item,
    required this.onToggled,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Checkbox(
            value: item.isPacked,
            onChanged: (value) => onToggled(value ?? false),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                decoration: item.isPacked ? TextDecoration.lineThrough : null,
                color: item.isPacked
                    ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                    : null,
              ),
            ),
          ),
          if (item.quantity > 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'x${item.quantity}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (item.isEssential)
            Icon(
              Icons.star,
              size: 16,
              color: Colors.amber,
            ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
