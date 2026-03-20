// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:async';

class ImagePickerUtil {
  ImagePickerUtil._();

  /// 웹에서 이미지 파일을 선택하고 base64 문자열로 반환
  static Future<String?> pickImageAsBase64() async {
    final completer = Completer<String?>();

    final input = html.FileUploadInputElement()
      ..accept = 'image/*'
      ..click();

    input.onChange.listen((event) async {
      final files = input.files;
      if (files == null || files.isEmpty) {
        completer.complete(null);
        return;
      }

      final file = files.first;
      final reader = html.FileReader();
      reader.readAsDataUrl(file);

      reader.onLoad.listen((_) {
        final result = reader.result as String?;
        if (result == null) {
          completer.complete(null);
          return;
        }
        // data:image/png;base64,XXX → XXX 부분만 추출
        final base64 = result.contains(',') ? result.split(',').last : result;
        completer.complete(base64);
      });

      reader.onError.listen((_) => completer.complete(null));
    });

    return completer.future;
  }

  /// base64 문자열을 data URL로 변환 (이미지 표시용)
  static String toDataUrl(String base64, {String mimeType = 'image/jpeg'}) {
    return 'data:$mimeType;base64,$base64';
  }
}
