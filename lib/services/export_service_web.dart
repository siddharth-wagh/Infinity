// Web-only implementation using dart:js
import 'dart:js' as js;

void invokeJsMethod(String method, String sectionName, String encodedHeaders, String encodedRows) {
  js.context.callMethod(method, [sectionName, encodedHeaders, encodedRows]);
}
