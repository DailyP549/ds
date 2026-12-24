import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/crop.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/add_crop_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';

/// Lists the farmer's crops with search, stage filters, edit, stage update and delete.
class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _stageFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddCropDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AddCropDialog(
        onSave: (name, area, planted, stage) {
          widget.controller.addCrop(
            name: name,
            area: area,
            planted: planted,
            stage: stage,
          );
        },
      ),
    );
  }

  Future<void> _openEditCropDialog(BuildContext context, Crop crop) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AddCropDialog(
        initialCrop: crop,
        onSave: (name, area, planted, stage) {
          widget.controller.updateCrop(
            id: crop.id,
            name: name,
            area: area,
            planted: planted,
            stage: stage,
          );
        },
      ),
    );
  }

  Future<void> _deleteCrop(BuildContext context, Crop crop) async {
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteCrop(crop.id);
    if (removed == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${crop.name}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.controller.restoreCrop(removed.$1, removed.$2);
            },
          ),
        ),
      );
  }

  List<Crop> _filterCrops(List<Crop> crops) {
    final needle = _query.trim().toLowerCase();
    return crops.where((crop) {
      final matchesStage = _stageFilter == 'All' || crop.stage == _stageFilter;
      final matchesQuery = needle.isEmpty ||
          crop.name.toLowerCase().contains(needle) ||
          crop.area.toLowerCase().contains(needle);
      return matchesStage && matchesQuery;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final crops = widget.controller.crops;
    final visible = _filterCrops(crops);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('My crops')),
            FilledButton.icon(
              key: const Key('add-crop-button'),
              onPressed: () => _openAddCropDialog(context),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                minimumSize: const Size(0, 42),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New crop'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          crops.isEmpty
              ? 'Track area, planting date and growth stage.'
              : '${crops.length} ${crops.length == 1 ? 'crop' : 'crops'} in your field',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12.5,
          ),
        ),
        if (crops.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          TextField(
            key: const Key('crop-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search crops...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final stage in <String>['All', ...Crop.stages])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(stage, style: const TextStyle(fontSize: 11.5)),
                      selected: _stageFilter == stage,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _stageFilter = stage),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (crops.isEmpty)
          const EmptyState(
            icon: Icons.spa_outlined,
            title: 'No crops added yet',
            description: 'Add your first crop to start tracking.',
          )
        else if (visible.isEmpty)
          const EmptyState(
            icon: Icons.search_off_outlined,
            title: 'No matching crops',
            description: 'Try another search term or stage filter.',
          )
        else
          for (final crop in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CropCard(
                crop: crop,
                cropProfit: widget.controller.hasTransactionsForCrop(crop.name)
                    ? widget.controller.netProfitForCrop(crop.name)
                    : null,
                onEdit: () => _openEditCropDialog(context, crop),
                onDelete: () => _deleteCrop(context, crop),
                onStageSelected: (stage) {
                  widget.controller.updateCropStage(crop.id, stage);
                },
              ),
            ),
      ],
    );
  }
}

class _CropCard extends StatelessWidget {
  const _CropCard({
    required this.crop,
    required this.cropProfit,
    required this.onEdit,
    required this.onDelete,
    required this.onStageSelected,
  });

  final Crop crop;
  final int? cropProfit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onStageSelected;

  int? _daysSincePlanted() {
    try {
      final plantedDate = DateFormat('dd MMM yyyy').parseStrict(crop.planted);
      final diff = DateTime.now().difference(plantedDate).inDays;
      return diff >= 0 ? diff : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final days = _daysSincePlanted();
    return Card(
      key: ValueKey<String>('crop-${crop.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.spa_outlined,
                    size: 19,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    crop.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                PopupMenuButton<String>(
                  tooltip: 'Change growth stage',
                  initialValue: crop.stage,
                  onSelected: onStageSelected,
                  itemBuilder: (_) => <PopupMenuEntry<String>>[
                    for (final stage in Crop.stages)
                      PopupMenuItem<String>(
                        value: stage,
                        child: Text(stage),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          crop.stage,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_drop_down,
                          size: 15,
                          color: colors.onPrimaryContainer,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            const SizedBox(height: 10),
            _StageProgressBar(stage: crop.stage),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Area: ${crop.area}',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        days == null
                            ? 'Planted: ${crop.planted}'
                            : 'Planted: ${crop.planted} · Day $days',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      if (cropProfit != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          'Net profit: ${formatRupees(cropProfit!)}',
                          style: TextStyle(
                            color: cropProfit! >= 0
                                ? palette.income
                                : palette.expense,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey<String>('edit-crop-${crop.id}'),
                  tooltip: 'Edit crop',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  key: ValueKey<String>('delete-crop-${crop.id}'),
                  tooltip: 'Delete crop',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 19,
                    color: colors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StageProgressBar extends StatelessWidget {
  const _StageProgressBar({required this.stage});

  final String stage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final idx = Crop.stages.indexOf(stage);
    final activeCount = idx == -1 ? 1 : idx + 1;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Row(
        children: <Widget>[
          for (var i = 0; i < Crop.stages.length; i++)
            Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(
                  right: i == Crop.stages.length - 1 ? 0 : 4,
                ),
                decoration: BoxDecoration(
                  color: i < activeCount
                      ? colors.secondary
                      : colors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
