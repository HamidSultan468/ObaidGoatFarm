import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/voice/app_voice_commands.dart';

void main() {
  group('opens screens by voice', () {
    final cases = {
      'goat farm kholo': '/goat-farm',
      'open settings': '/settings',
      'notifications dikhao': '/notifications',
      'zaraat kholo': '/crops',
      'scan karo': '/scanner',
      'scanner': '/scanner',
      'سکینر کھولو': '/scanner',
      'بکری فارم کھولو': '/goat-farm',
      'doodh ka record kholo': '/milk-records',
      'bank': '/accounts',
    };
    cases.forEach((said, route) {
      test('"$said" → $route', () => expect(parseAppVoiceCommand(said), OpenRouteCommand(route)));
    });
  });

  group('everything else goes to the server', () {
    for (final said in [
      'goat farm me aj kitna chara istemal hua',
      'aj bank account se kitni transection hui',
      'bank me kitne paise hain?',
      '2 bakriyan 90 hazar me bechi',
      'G-12 ka record delete karo',
      'Ali ko 5000 bhejo',
      '',
    ]) {
      test('"$said"', () => expect(parseAppVoiceCommand(said), isA<ServerCommand>()));
    }
  });
}
