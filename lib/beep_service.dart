// import 'package:audioplayers/audioplayers.dart';
// import 'package:flutter_vibrate/flutter_vibrate.dart';
//
// class BeepService {
//   final _player = AudioPlayer();
//
//   Future<void> playBeep({bool doubleBeep = false}) async {
//     final source = doubleBeep
//         ? AssetSource('sounds/beep_double.wav')
//         : AssetSource('sounds/beep_single.wav');
//
//     await _player.play(source);
//
//     if (await Vibrate.canVibrate) {
//       Vibrate.feedback(FeedbackType.success);
//     }
//   }
// }
