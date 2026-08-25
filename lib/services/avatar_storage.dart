import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'io_support.dart';

class AvatarStorage {
  static Future<String?> pickAndSave(String id) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return null;

    final docs = await getApplicationDocumentsDirectory();
    final dirPath = p.join(docs.path, 'avatars');
    await ensureDirectory(dirPath);
    final ext = p.extension(file.name).isEmpty ? '.jpg' : p.extension(file.name);
    final dest = p.join(dirPath, '$id$ext');
    final sourcePath = file.path;
    if (sourcePath != null && sourcePath.isNotEmpty) {
      await copyLocalFile(sourcePath, dest);
    } else {
      await writeLocalBytes(dest, await file.readAsBytes());
    }
    return dest;
  }

  static bool fileExists(String? path) {
    if (path == null || path.isEmpty) return false;
    return localFileExists(path);
  }
}
