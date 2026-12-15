import 'package:flutter_test/flutter_test.dart';
import 'package:projekuas_skycast/ui/weather_effect.dart';

void main() {
  test('efek sesuai kode ikon cuaca', () {
    expect(effectForIcon('01d'), WeatherEffectType.clearDay);
    expect(effectForIcon('01n'), WeatherEffectType.clearNight);
    expect(effectForIcon('03d'), WeatherEffectType.clouds);
    expect(effectForIcon('09d'), WeatherEffectType.rain);
    expect(effectForIcon('10n'), WeatherEffectType.rain);
    expect(effectForIcon('11d'), WeatherEffectType.thunder);
    expect(effectForIcon('13d'), WeatherEffectType.snow);
    expect(effectForIcon('50d'), WeatherEffectType.mist);
    expect(effectForIcon('zz'), WeatherEffectType.none);
    expect(effectForIcon(''), WeatherEffectType.none);
  });
}
