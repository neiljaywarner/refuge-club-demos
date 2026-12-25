import 'dart:js_interop';

@JS('window.open')
external JSAny? _windowOpen(String url, String target, String features);

@JS('document.createElement')
external _AnchorElement _createElement(String tagName);

@JS('document.body')
external _BodyElement? get _documentBody;

@JS('URL.createObjectURL')
external String _createObjectUrl(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(String url);

@JS('Blob')
extension type _JsBlob._(JSObject _) implements JSObject {
  external factory _JsBlob(JSArray<JSString> parts, _BlobPropertyBag options);
}

extension type _BlobPropertyBag._(JSObject _) implements JSObject {
  external factory _BlobPropertyBag({String type});
}

extension type _AnchorElement._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
  external void remove();
}

extension type _BodyElement._(JSObject _) implements JSObject {
  external void appendChild(JSObject child);
}

/// Opens [url] in a new browser tab without referrer/opener leakage.
bool openExternalUrl(String url) {
  _windowOpen(url, '_blank', 'noopener,noreferrer');
  return true;
}

/// Triggers a client-side `.ics` file download in Chrome desktop and Android Chrome.
bool downloadIcsFile({required String filename, required String icsContent}) {
  final blob = _JsBlob(
    <JSString>[icsContent.toJS].toJS,
    _BlobPropertyBag(type: 'text/calendar;charset=utf-8'),
  );
  final objectUrl = _createObjectUrl(blob);
  final anchor = _createElement('a')
    ..href = objectUrl
    ..download = filename;
  try {
    _documentBody?.appendChild(anchor);
    anchor.click();
  } finally {
    anchor.remove();
    _revokeObjectUrl(objectUrl);
  }
  return true;
}
