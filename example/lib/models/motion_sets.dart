import 'sample_catalog.dart';

const _weather = {
  'partly-cloudy-day-rain': 'Sun showers',
  'rainbow-clear': 'Rainbow',
  'umbrella-wind': 'Umbrella',
  'thunderstorms-night-rain': 'Thunderstorm',
  'starry-night': 'Starry night',
  'pollen-flower': 'Blossom',
  'clear-day': 'Sunshine',
  'partly-cloudy-night-snow': 'Snowfall',
  'windsock': 'Windsock',
  'thermometer-warmer': 'Warming up',
  'solar-eclipse': 'Eclipse',
  'wind-spinner': 'Pinwheel',
  'compass': 'Compass',
  'wind-offshore': 'Sea breeze',
  'sunrise': 'Sunrise',
  'weather-alarm': 'Weather alert',
  'overcast-day': 'Overcast',
  'falling-stars': 'Shooting star',
  'barometer': 'Barometer',
  'water-tide-high': 'High tide',
  'lightning-bolt': 'Lightning',
  'pollen-tree': 'Pollen',
  'snowflake': 'Snowflake',
  'fog-day': 'Fog',
};

const _interface = {
  'heart': 'Heart',
  'camera': 'Camera',
  'crown': 'Crown',
  'headphones': 'Headphones',
  'gift': 'Gift',
  'eye': 'Eye',
  'airplane': 'Airplane',
  'puzzle-piece': 'Puzzle',
  'bell': 'Bell',
  'cube': 'Cube',
  'globe': 'Globe',
  'magic-wand': 'Magic wand',
  'star': 'Star',
  'cart': 'Cart',
  'home': 'Home',
  'search': 'Search',
  'wallet': 'Wallet',
  'ai-assistant': 'Assistant',
  'cloud-sync': 'Cloud sync',
  'tent': 'Tent',
  'key': 'Key',
  'settings': 'Settings',
  'shield': 'Shield',
  'volume': 'Volume',
};

enum MotionSet {
  interface('UI', 'ui', _interface, SampleSource.generative),
  weather('Fill', 'fill', _weather, SampleSource.meteocons),
  outline('Line', 'line', _weather, SampleSource.meteocons);

  const MotionSet(this.label, this.prefix, this.names, this.source);
  final String label, prefix;
  final Map<String, String> names;
  final SampleSource source;
}

final motionSets = {
  for (final set in MotionSet.values)
    set: [
      for (final entry in set.names.entries)
        SampleAnimation(
          id: '${set.prefix}-${entry.key}',
          title: entry.value,
          assetPath: 'assets/motion/${set.prefix}-${entry.key}.json.gz',
          subtitle: set.source.shortAuthor,
          category: SampleCategory.uiIcons,
          source: set.source,
        ),
    ],
};
