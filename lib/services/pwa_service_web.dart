// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:js' as js;

bool get isPwaInstallable {
  return js.context.hasProperty('isPwaInstallable') &&
      js.context['isPwaInstallable'] == true;
}

void promptPwaInstall() {
  if (js.context.hasProperty('promptPwaInstall')) {
    js.context.callMethod('promptPwaInstall');
  }
}
