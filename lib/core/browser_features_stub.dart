import 'package:flutter/foundation.dart';

final installChanges = ValueNotifier(0);
String get installMode => '';
bool get installDismissed => false;
void dismissInstall() {}
Future<void> promptInstall() async {}
void markTiming(String name) {}
