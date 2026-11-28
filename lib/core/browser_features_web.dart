import 'dart:js_interop';
import 'package:flutter/foundation.dart';

@JS('dailyZikrInstall')
external _Install? get _install;

extension type _Install(JSObject _) implements JSObject {
  external String mode();
  external bool dismissed();
  external void dismiss();
  external JSPromise<JSAny?> prompt();
  external void subscribe(JSFunction callback);
}

ValueNotifier<int> _listen() {
  final changes = ValueNotifier(0);
  _install?.subscribe(
    (() {
      changes.value++;
    }).toJS,
  );
  return changes;
}

final installChanges = _listen();
String get installMode => _install?.mode() ?? '';
bool get installDismissed => _install?.dismissed() ?? false;
void dismissInstall() => _install?.dismiss();
Future<void> promptInstall() async {
  await _install?.prompt().toDart;
}

@JS('performance.mark')
external void markTiming(String name);
