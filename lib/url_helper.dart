import 'dart:js_interop';
import 'package:web/web.dart' as web;

void openUrl(String url) {
  // Using an anchor element click() is the only reliable way to open a new tab
  // from Flutter Web. window.open() gets silently blocked by the browser popup
  // policy when called from Flutter's canvas event system.
  try {
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.target = '_blank';
    anchor.rel = 'noopener noreferrer';
    web.document.body!.appendChild(anchor);
    anchor.click();
    web.document.body!.removeChild(anchor);
  } catch (e) {
    // Fallback
    web.window.open(url, '_blank');
  }
}

Future<void> downloadUrl(String url, String filename) async {
  try {
    final response = await web.window.fetch(url.toJS).toDart;
    final blob = await response.blob().toDart;
    final objectUrl = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = objectUrl;
    anchor.download = filename;
    web.document.body!.appendChild(anchor);
    anchor.click();
    web.document.body!.removeChild(anchor);
    web.URL.revokeObjectURL(objectUrl);
  } catch (e) {
    try {
      final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
      anchor.href = url;
      anchor.download = filename;
      anchor.rel = 'noopener noreferrer';
      web.document.body!.appendChild(anchor);
      anchor.click();
      web.document.body!.removeChild(anchor);
    } catch (_) {
      web.window.open(url, '_blank');
    }
  }
}
