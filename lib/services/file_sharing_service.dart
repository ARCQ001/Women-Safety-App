import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as path;

class FileSharingService {
  static Future<bool> shareRecordingFiles(String? audioPath, String? videoPath, List<Map<String, dynamic>> guardians) async {
    try {
      List<XFile> filesToShare = [];
      
      // Add audio file if exists
      if (audioPath != null && File(audioPath).existsSync()) {
        filesToShare.add(XFile(audioPath));
        print('Added audio file for sharing: $audioPath');
      }
      
      // Add video file if exists  
      if (videoPath != null && File(videoPath).existsSync()) {
        filesToShare.add(XFile(videoPath));
        print('Added video file for sharing: $videoPath');
      }
      
      if (filesToShare.isEmpty) {
        print('No files to share');
        return false;
      }
      
      // Create sharing message
      String shareMessage = '🚨 EMERGENCY RECORDINGS 🚨\n\n';
      shareMessage += 'Audio और Video recordings emergency के दौरान capture की गई हैं।\n\n';
      shareMessage += 'कृपया तुरंत contact करें!\n\n';
      shareMessage += '- Zyguard Safety App';
      
      // Share files
      await Share.shareXFiles(
        filesToShare,
        text: shareMessage,
        subject: 'Emergency Recordings - Zyguard',
      );
      
      print('Files shared successfully');
      return true;
    } catch (e) {
      print('Error sharing files: $e');
      return false;
    }
  }
  
  static Future<bool> shareRecordingToWhatsApp(String? audioPath, String? videoPath, String guardianPhone) async {
    try {
      List<XFile> filesToShare = [];
      
      if (audioPath != null && File(audioPath).existsSync()) {
        filesToShare.add(XFile(audioPath));
      }
      
      if (videoPath != null && File(videoPath).existsSync()) {
        filesToShare.add(XFile(videoPath));
      }
      
      if (filesToShare.isEmpty) {
        return false;
      }
      
      String message = '🚨 EMERGENCY RECORDINGS\n\nAudio/Video evidence attached.\nPlease help immediately!\n\n- Zyguard';
      
      await Share.shareXFiles(
        filesToShare,
        text: message,
      );
      
      return true;
    } catch (e) {
      print('Error sharing to WhatsApp: $e');
      return false;
    }
  }
}