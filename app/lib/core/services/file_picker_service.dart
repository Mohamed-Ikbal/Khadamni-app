import 'package:file_picker/file_picker.dart';

/// The only place that calls the `file_picker` plugin. Both methods return
/// `null` when the user cancels, and read the file bytes into memory.
class FilePickerService {
  const FilePickerService();

  Future<PlatformFile?> pickFile(List<String> extensions) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );
    return result?.files.single;
  }

  Future<PlatformFile?> pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    return result?.files.single;
  }
}
