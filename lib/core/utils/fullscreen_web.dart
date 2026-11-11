import 'dart:html' as html;

Future<void> setBrowserFullscreen(bool enabled) async {
  final element = html.document.documentElement;
  if (element == null) {
    throw StateError('The browser document is unavailable.');
  }

  if (enabled) {
    await element.requestFullscreen();
  } else if (html.document.fullscreenElement != null) {
    html.document.exitFullscreen();
  }
}
