import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/arogya_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Paint first, configure second.
  //
  // iOS holds a Core Animation fence across the launch transition and waits
  // on the main thread for the app's first frame. Every platform call made
  // before `runApp` is time that fence stays up, which the system reports as
  // a launch hang and a person reads as the app being stuck on its launch
  // image. Nothing below needs to have happened before the first pixel.
  runApp(const ArogyaPathApp());

  // ArogyaPath is a one-handed, in-the-field app; landscape has nothing to
  // offer it. iOS takes this from Info.plist at launch, so this call is what
  // pins Android — and it is deliberately not awaited, because no frame
  // should ever wait on it.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
}
