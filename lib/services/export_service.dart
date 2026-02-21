import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;

class ExportService {
  static Future<Map<String, dynamic>> exportRecordings() async {
    try {
      // Request storage permission
      if (!await _requestStoragePermission()) {
        return {'success': false, 'message': 'Storage permission denied'};
      }

      final downloadsDir = Directory('/storage/emulated/0/Download/Zyguard');
      
      // Create Zyguard folder in Downloads if it doesn't exist
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      // Find all recording files from multiple locations
      final allFiles = <File>[];
      
      // Check app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final appFiles = await _findRecordingFiles(appDir);
      allFiles.addAll(appFiles);
      
      // Check temporary directory (where current recordings are saved)
      final tempDir = await getTemporaryDirectory();
      final tempFiles = await _findRecordingFiles(tempDir);
      allFiles.addAll(tempFiles);
      
      // Remove duplicates based on file name
      final uniqueFiles = <String, File>{};
      for (final file in allFiles) {
        final fileName = path.basename(file.path);
        if (!uniqueFiles.containsKey(fileName) || 
            file.lastModifiedSync().isAfter(uniqueFiles[fileName]!.lastModifiedSync())) {
          uniqueFiles[fileName] = file;
        }
      }
      
      if (uniqueFiles.isEmpty) {
        return {'success': false, 'message': 'कोई recordings नहीं मिली export करने के लिए'};
      }

      int exportedCount = 0;
      
      // Copy each file to Downloads with timestamp to avoid overwriting
      for (final file in uniqueFiles.values) {
        try {
          final fileName = path.basename(file.path);
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final nameWithoutExt = path.basenameWithoutExtension(fileName);
          final extension = path.extension(fileName);
          final newFileName = '${nameWithoutExt}_$timestamp$extension';
          final destinationPath = path.join(downloadsDir.path, newFileName);
          
          await file.copy(destinationPath);
          exportedCount++;
          print('Exported: $fileName -> $newFileName');
        } catch (e) {
          print('Failed to copy ${file.path}: $e');
        }
      }

      return {
        'success': true,
        'message': '$exportedCount recordings को Downloads/Zyguard में export कर दिया गया',
        'count': exportedCount
      };
    } catch (e) {
      return {'success': false, 'message': 'Export failed: $e'};
    }
  }

  static Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      
      if (androidInfo >= 30) {
        // Android 11+ - Request MANAGE_EXTERNAL_STORAGE
        return await Permission.manageExternalStorage.request().isGranted;
      } else {
        // Android 10 and below
        return await Permission.storage.request().isGranted;
      }
    }
    return true;
  }

  static Future<int> _getAndroidVersion() async {
    try {
      final result = await Process.run('getprop', ['ro.build.version.sdk']);
      return int.parse(result.stdout.toString().trim());
    } catch (e) {
      return 30; // Default to Android 11+ behavior
    }
  }

  // Export only current session recordings (last 5 minutes)
  static Future<Map<String, dynamic>> exportCurrentSession() async {
    try {
      if (!await _requestStoragePermission()) {
        return {'success': false, 'message': 'Storage permission denied'};
      }

      final downloadsDir = Directory('/storage/emulated/0/Download/Zyguard');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      // Find recent files (last 5 minutes)
      final cutoffTime = DateTime.now().subtract(const Duration(minutes: 5));
      final recentFiles = <File>[];
      
      // Check temporary directory for recent files
      final tempDir = await getTemporaryDirectory();
      final tempFiles = await _findRecordingFiles(tempDir);
      
      for (final file in tempFiles) {
        final lastModified = file.lastModifiedSync();
        if (lastModified.isAfter(cutoffTime)) {
          recentFiles.add(file);
        }
      }
      
      if (recentFiles.isEmpty) {
        return {'success': false, 'message': 'कोई current session recordings नहीं मिली'};
      }

      int exportedCount = 0;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      for (final file in recentFiles) {
        try {
          final fileName = path.basename(file.path);
          final nameWithoutExt = path.basenameWithoutExtension(fileName);
          final extension = path.extension(fileName);
          final newFileName = '${nameWithoutExt}_current_$timestamp$extension';
          final destinationPath = path.join(downloadsDir.path, newFileName);
          
          await file.copy(destinationPath);
          exportedCount++;
          print('Current session exported: $fileName -> $newFileName');
        } catch (e) {
          print('Failed to copy ${file.path}: $e');
        }
      }

      return {
        'success': true,
        'message': '$exportedCount current recordings को Downloads/Zyguard में export कर दिया गया',
        'count': exportedCount
      };
    } catch (e) {
      return {'success': false, 'message': 'Export failed: $e'};
    }
  }

  static Future<List<File>> _findRecordingFiles(Directory appDir) async {
    final files = <File>[];
    
    try {
      await for (final entity in appDir.list(recursive: true)) {
        if (entity is File) {
          final extension = path.extension(entity.path).toLowerCase();
          if (extension == '.aac' || extension == '.mp4') {
            files.add(entity);
          }
        }
      }
    } catch (e) {
      print('Error scanning directory: $e');
    }
    
    return files;
  }
}