import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/weather_metric_card.dart';

/// Sample weather conditions, clearly labelled as demonstration values.
class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gradientEnd = Color.lerp(colors.primary, colors.secondary, 0.55)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Weather'),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[colors.primary, gradientEnd],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.2),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: Column(
              children: <Widget>[
                Icon(
                  Icons.wb_cloudy_outlined,
                  size: 48,
                  color: colors.onPrimary,
                ),
                const SizedBox(height: 8),
                Text(
                  '29°C',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Partly cloudy · Sample conditions',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onPrimary.withValues(alpha: 0.88),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Chennai region',
                  style: TextStyle(
                    color: colors.onPrimary.withValues(alpha: 0.75),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          children: <Widget>[
            Expanded(
              child: WeatherMetricCard(
                label: 'Humidity',
                value: '68%',
                icon: Icons.water_drop_outlined,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: WeatherMetricCard(
                label: 'Wind',
                value: '12 km/h',
                icon: Icons.air,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const WeatherMetricCard(
          label: 'Rain probability',
          value: '20% today',
          icon: Icons.umbrella_outlined,
        ),
        const SizedBox(height: 20),
        const SectionTitle('Field advisory'),
        const SizedBox(height: 10),
        const _AdvisoryCard(
          icon: Icons.water_drop_outlined,
          title: 'Irrigation window',
          detail:
              'Morning watering (6–8 AM) reduces evaporation under 29°C sample conditions.',
        ),
        const SizedBox(height: 8),
        const _AdvisoryCard(
          icon: Icons.air,
          title: 'Spraying note',
          detail:
              'Sample wind of 12 km/h is moderate; check live wind speeds before spraying.',
        ),
        const SizedBox(height: 20),
        const SectionTitle('5-day sample outlook'),
        const SizedBox(height: 10),
        const Card(
          child: Column(
            children: <Widget>[
              _ForecastRow(
                day: 'Thu',
                condition: 'Partly cloudy',
                icon: Icons.wb_cloudy_outlined,
                range: '25° / 30°',
                rain: '20%',
              ),
              Divider(height: 1),
              _ForecastRow(
                day: 'Fri',
                condition: 'Light breeze',
                icon: Icons.wb_sunny_outlined,
                range: '24° / 31°',
                rain: '10%',
              ),
              Divider(height: 1),
              _ForecastRow(
                day: 'Sat',
                condition: 'Cloudy spells',
                icon: Icons.cloud_outlined,
                range: '25° / 29°',
                rain: '35%',
              ),
              Divider(height: 1),
              _ForecastRow(
                day: 'Sun',
                condition: 'Isolated showers',
                icon: Icons.grain,
                range: '24° / 28°',
                rain: '55%',
              ),
              Divider(height: 1),
              _ForecastRow(
                day: 'Mon',
                condition: 'Mostly sunny',
                icon: Icons.wb_sunny_outlined,
                range: '24° / 30°',
                rain: '15%',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Farming note: These are demonstration values, not a live forecast. '
          'Check a local weather service before irrigation or spraying.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _AdvisoryCard extends StatelessWidget {
  const _AdvisoryCard({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: colors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastRow extends StatelessWidget {
  const _ForecastRow({
    required this.day,
    required this.condition,
    required this.icon,
    required this.range,
    required this.rain,
  });

  final String day;
  final String condition;
  final IconData icon;
  final String range;
  final String rain;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 38,
            child: Text(
              day,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
                fontSize: 13,
              ),
            ),
          ),
          Icon(icon, color: colors.primary, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              condition,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12.5,
              ),
            ),
          ),
          Text(
            rain,
            style: TextStyle(
              color: colors.secondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 62,
            child: Text(
              range,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
