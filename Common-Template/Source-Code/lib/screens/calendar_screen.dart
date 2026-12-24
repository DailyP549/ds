import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';

class _SeasonalCrop {
  const _SeasonalCrop({
    required this.crop,
    required this.season,
    required this.sowing,
    required this.harvest,
    required this.water,
  });

  final String crop;
  final String season;
  final String sowing;
  final String harvest;
  final String water;
}

/// Offline seasonal sowing and harvest reference guide (Kharif, Rabi, Zaid).
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const List<String> _seasons = <String>['All', 'Kharif', 'Rabi', 'Zaid'];

  static const List<_SeasonalCrop> _guide = <_SeasonalCrop>[
    _SeasonalCrop(
      crop: 'Paddy (Rice)',
      season: 'Kharif',
      sowing: 'Jun – Jul',
      harvest: 'Oct – Nov',
      water: 'High',
    ),
    _SeasonalCrop(
      crop: 'Groundnut',
      season: 'Kharif',
      sowing: 'Jun – Jul',
      harvest: 'Oct – Nov',
      water: 'Moderate',
    ),
    _SeasonalCrop(
      crop: 'Cotton',
      season: 'Kharif',
      sowing: 'May – Jul',
      harvest: 'Nov – Jan',
      water: 'Moderate',
    ),
    _SeasonalCrop(
      crop: 'Maize',
      season: 'Kharif',
      sowing: 'Jun – Jul',
      harvest: 'Sep – Oct',
      water: 'Moderate',
    ),
    _SeasonalCrop(
      crop: 'Wheat',
      season: 'Rabi',
      sowing: 'Oct – Nov',
      harvest: 'Mar – Apr',
      water: 'Moderate',
    ),
    _SeasonalCrop(
      crop: 'Onion',
      season: 'Rabi',
      sowing: 'Nov – Dec',
      harvest: 'Mar – Apr',
      water: 'Moderate',
    ),
    _SeasonalCrop(
      crop: 'Tomato',
      season: 'Rabi',
      sowing: 'Oct – Dec',
      harvest: 'Jan – Mar',
      water: 'Moderate',
    ),
    _SeasonalCrop(
      crop: 'Watermelon',
      season: 'Zaid',
      sowing: 'Feb – Mar',
      harvest: 'May – Jun',
      water: 'High',
    ),
    _SeasonalCrop(
      crop: 'Cucumber',
      season: 'Zaid',
      sowing: 'Feb – Mar',
      harvest: 'Apr – Jun',
      water: 'Moderate',
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  String _season = 'All';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final needle = _query.trim().toLowerCase();
    final visible = _guide.where((item) {
      final matchesSeason = _season == 'All' || item.season == _season;
      final matchesQuery =
          needle.isEmpty || item.crop.toLowerCase().contains(needle);
      return matchesSeason && matchesQuery;
    }).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Crop calendar'),
        const SizedBox(height: 4),
        Text(
          'General seasonal reference for sowing and harvest windows.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('calendar-search-field'),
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
        Row(
          children: <Widget>[
            for (final season in _seasons)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(season, style: const TextStyle(fontSize: 11.5)),
                  selected: _season == season,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _season = season),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (visible.isEmpty)
          const EmptyState(
            icon: Icons.calendar_today_outlined,
            title: 'No matching crops',
            description: 'Try another crop name or season filter.',
          )
        else
          for (final item in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              item.crop,
                              style: TextStyle(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.season,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _CalendarMeta(
                              label: 'Sowing',
                              value: item.sowing,
                            ),
                          ),
                          Expanded(
                            child: _CalendarMeta(
                              label: 'Harvest',
                              value: item.harvest,
                            ),
                          ),
                          _CalendarMeta(
                            label: 'Water',
                            value: item.water,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 4),
        Text(
          'General reference only — exact windows vary by district, variety and rainfall. Confirm with your local agriculture office.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11.5,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _CalendarMeta extends StatelessWidget {
  const _CalendarMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}
