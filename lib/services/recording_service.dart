import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;

class RecordingService {
  static CameraController? _cameraController;
  static FlutterSoundRecorder? _audioRecorder;
  static bool _isRecording = false;
  static String? _currentAudioPath;
  static String? _currentVideoPath;

  static Future<void> initializeCamera() async {
    try {
      print('Initializing camera and audio...');
      
      // Request permissions first
      final cameraPermission = await Permission.camera.request();
      final micPermission = await Permission.microphone.request();
      
      print('Camera permission: $cameraPermission');
      print('Microphone permission: $micPermission');
      
      if (cameraPermission.isGranted) {
        final cameras = await availableCameras();
        if (cameras.isNotEmpty) {
          _cameraController = CameraController(
            cameras.first,
            ResolutionPreset.medium,
          );
          await _cameraController!.initialize();
          print('Camera initialized successfully');
        }
      }
      
      if (micPermission.isGranted) {
        _audioRecorder = FlutterSoundRecorder();
        await _audioRecorder!.openRecorder();
        print('Audio recorder initialized successfully');
      }
    } catch (e) {
      print('Camera/Audio initialization error: $e');
    }
  }

  static Future<Map<String, String?>> startEmergencyRecording() async {
    if (_isRecording) {
      print('⚠️ Recording already in progress');
      return {'audio': _currentAudioPath, 'video': _currentVideoPath};
    }
    
    print('🎬 === STARTING EMERGENCY RECORDING ===');
    _isRecording = true;
    _currentAudioPath = null;
    _currentVideoPath = null;

    try {
      // Force re-initialize if needed
      if (_audioRecorder == null || _cameraController == null) {
        print('🔄 Re-initializing recording services...');
        await initializeCamera();
      }
      
      // Use app's cache directory for temporary files
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      print('📁 Recording directory: ${directory.path}');

      // Create emergency folder
      final emergencyDir = Directory(path.join(directory.path, 'emergency'));
      if (!await emergencyDir.exists()) {
        await emergencyDir.create(recursive: true);
        print('📂 Created emergency directory');
      }

      bool audioStarted = false;
      bool videoStarted = false;

      // Start audio recording with retry
      if (_audioRecorder != null) {
        try {
          _currentAudioPath = path.join(emergencyDir.path, 'emergency_audio_$timestamp.aac');
          print('🎵 Starting audio recording to: $_currentAudioPath');
          
          await _audioRecorder!.startRecorder(
            toFile: _currentAudioPath,
            codec: Codec.aacADTS,
          );
          audioStarted = true;
          print('✅ Audio recording started successfully');
        } catch (e) {
          print('❌ Audio recording failed: $e');
          _currentAudioPath = null;
        }
      } else {
        print('❌ Audio recorder not initialized');
      }

      // Start video recording with retry
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        try {
          print('📹 Starting video recording...');
          await _cameraController!.startVideoRecording();
          videoStarted = true;
          print('✅ Video recording started successfully');
        } catch (e) {
          print('❌ Video recording failed: $e');
        }
      } else {
        print('❌ Camera not initialized or not available');
      }

      print('📊 Recording Status: Audio=${audioStarted ? '✅' : '❌'}, Video=${videoStarted ? '✅' : '❌'}');

      // Stop recording after 15 seconds
      Future.delayed(const Duration(seconds: 15), () async {
        print('⏰ Auto-stopping recording after 15 seconds');
        await stopEmergencyRecording();
      });

      return {'audio': _currentAudioPath, 'video': _currentVideoPath};
    } catch (e) {
      print('💥 Recording start error: $e');
      _isRecording = false;
      return {'audio': null, 'video': null};
    }
  }

  static Future<Map<String, String?>> stopEmergencyRecording() async {
    if (!_isRecording) {
      print('No recording in progress to stop');
      return {'audio': _currentAudioPath, 'video': _currentVideoPath};
    }
    
    print('Stopping emergency recording...');
    _isRecording = false;
    String? finalAudioPath;
    String? finalVideoPath;

    try {
      // Stop audio recording
      if (_audioRecorder != null && _audioRecorder!.isRecording) {
        print('Stopping audio recording...');
        finalAudioPath = await _audioRecorder!.stopRecorder();
        print('Audio stopped, saved to: $finalAudioPath');
        
        // Verify file exists
        if (finalAudioPath != null && File(finalAudioPath).existsSync()) {
          final fileSize = File(finalAudioPath).lengthSync();
          print('Audio file size: $fileSize bytes');
          _currentAudioPath = finalAudioPath;
        } else {
          print('Audio file not found or empty');
        }
      }

      // Stop video recording
      if (_cameraController != null && _cameraController!.value.isRecordingVideo) {
        print('Stopping video recording...');
        final XFile videoFile = await _cameraController!.stopVideoRecording();
        finalVideoPath = videoFile.path;
        print('Video stopped, saved to: $finalVideoPath');
        
        // Copy to emergency directory with proper name
        if (finalVideoPath != null && File(finalVideoPath).existsSync()) {
          final directory = await getTemporaryDirectory();
          final emergencyDir = Directory(path.join(directory.path, 'emergency'));
          if (!await emergencyDir.exists()) {
            await emergencyDir.create(recursive: true);
          }
          
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final newPath = path.join(emergencyDir.path, 'emergency_video_$timestamp.mp4');
          
          await File(finalVideoPath).copy(newPath);
          finalVideoPath = newPath;
          _currentVideoPath = newPath;
          
          final fileSize = File(finalVideoPath).lengthSync();
          print('Video copied to: $finalVideoPath');
          print('Video file size: $fileSize bytes');
        } else {
          print('Video file not found or empty');
        }
      }

      return {'audio': _currentAudioPath, 'video': _currentVideoPath};
    } catch (e) {
      print('Recording stop error: $e');
      return {'audio': _currentAudioPath, 'video': _currentVideoPath};
    }
  }

  static Future<Map<String, String?>> uploadRecordings(String? audioPath, String? videoPath) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('❌ No user logged in for upload');
      return {'audio': null, 'video': null};
    }

    print('🚀 Starting upload process...');
    print('👤 User ID: ${user.uid}');
    print('🎵 Audio path: $audioPath');
    print('📹 Video path: $videoPath');
    
    String? audioUrl;
    String? videoUrl;
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    try {
      // Test Firebase Storage connection first
      print('🔗 Testing Firebase Storage connection...');
      final testRef = FirebaseStorage.instance.ref('test/connection_test.txt');
      
      // Upload audio
      if (audioPath != null) {
        final audioFile = File(audioPath);
        print('📁 Checking audio file: ${audioFile.existsSync()}');
        
        if (audioFile.existsSync()) {
          final audioSize = audioFile.lengthSync();
          print('📊 Audio file size: $audioSize bytes');
          
          if (audioSize > 100) {
            try {
              print('⬆️ Starting audio upload...');
              final audioRef = FirebaseStorage.instance
                  .ref('emergency_recordings/${user.uid}/audio_$timestamp.aac');
              
              final uploadTask = audioRef.putFile(audioFile);
              
              // Monitor progress
              uploadTask.snapshotEvents.listen((snapshot) {
                final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
                print('📈 Audio upload: ${progress.toStringAsFixed(1)}%');
              });
              
              final snapshot = await uploadTask;
              audioUrl = await snapshot.ref.getDownloadURL();
              print('✅ Audio uploaded successfully!');
              print('🔗 Audio URL: $audioUrl');
              
            } catch (e) {
              print('❌ Audio upload failed: $e');
              print('📋 Error details: ${e.toString()}');
            }
          } else {
            print('⚠️ Audio file too small: $audioSize bytes');
          }
        } else {
          print('❌ Audio file not found: $audioPath');
        }
      }

      // Upload video
      if (videoPath != null) {
        final videoFile = File(videoPath);
        print('📁 Checking video file: ${videoFile.existsSync()}');
        
        if (videoFile.existsSync()) {
          final videoSize = videoFile.lengthSync();
          print('📊 Video file size: $videoSize bytes');
          
          if (videoSize > 1000) {
            try {
              print('⬆️ Starting video upload...');
              final videoRef = FirebaseStorage.instance
                  .ref('emergency_recordings/${user.uid}/video_$timestamp.mp4');
              
              final uploadTask = videoRef.putFile(videoFile);
              
              // Monitor progress
              uploadTask.snapshotEvents.listen((snapshot) {
                final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
                print('📈 Video upload: ${progress.toStringAsFixed(1)}%');
              });
              
              final snapshot = await uploadTask;
              videoUrl = await snapshot.ref.getDownloadURL();
              print('✅ Video uploaded successfully!');
              print('🔗 Video URL: $videoUrl');
              
            } catch (e) {
              print('❌ Video upload failed: $e');
              print('📋 Error details: ${e.toString()}');
            }
          } else {
            print('⚠️ Video file too small: $videoSize bytes');
          }
        } else {
          print('❌ Video file not found: $videoPath');
        }
      }

      print('🏁 Upload process completed');
      print('🎵 Final audio URL: $audioUrl');
      print('📹 Final video URL: $videoUrl');
      
      return {'audio': audioUrl, 'video': videoUrl};
    } catch (e) {
      print('💥 Critical upload error: $e');
      print('📋 Stack trace: ${e.toString()}');
      return {'audio': null, 'video': null};
    }
  }

  static Future<void> debugFileSystem() async {
    try {
      print('=== DEBUG FILE SYSTEM ===');
      
      final tempDir = await getTemporaryDirectory();
      final appDir = await getApplicationDocumentsDirectory();
      
      print('Temp directory: ${tempDir.path}');
      print('App documents directory: ${appDir.path}');
      
      final emergencyDir = Directory(path.join(tempDir.path, 'emergency'));
      print('Emergency directory exists: ${await emergencyDir.exists()}');
      
      if (await emergencyDir.exists()) {
        final files = await emergencyDir.list().toList();
        print('Files in emergency directory: ${files.length}');
        for (var file in files) {
          if (file is File) {
            final size = await file.length();
            print('  - ${path.basename(file.path)}: $size bytes');
          }
        }
      }
      
      print('=== END DEBUG ===');
    } catch (e) {
      print('Debug error: $e');
    }
  }

  static Future<void> testFirebaseConnection() async {
    try {
      print('=== TESTING FIREBASE CONNECTION ===');
      
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ No user logged in');
        return;
      }
      
      print('👤 User ID: ${user.uid}');
      print('🔑 User email: ${user.email}');
      
      // Test Firebase Storage connection with detailed logging
      final testRef = FirebaseStorage.instance
          .ref('test_uploads/${user.uid}/connection_test_${DateTime.now().millisecondsSinceEpoch}.txt');
      
      print('📁 Test reference path: ${testRef.fullPath}');
      
      // Create a small test file
      final tempDir = await getTemporaryDirectory();
      final testFile = File(path.join(tempDir.path, 'firebase_test.txt'));
      await testFile.writeAsString('Firebase Storage Test - ${DateTime.now()}\nUser: ${user.uid}\nTimestamp: ${DateTime.now().millisecondsSinceEpoch}');
      
      print('💾 Test file created: ${testFile.path}');
      print('📊 Test file size: ${testFile.lengthSync()} bytes');
      
      print('⬆️ Starting Firebase Storage upload test...');
      
      final uploadTask = testRef.putFile(testFile);
      
      // Monitor upload progress
      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        print('📈 Upload progress: ${progress.toStringAsFixed(1)}%');
      });
      
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      print('✅ Firebase Storage upload successful!');
      print('🔗 Download URL: $downloadUrl');
      
      // Verify the upload by getting metadata
      final metadata = await snapshot.ref.getMetadata();
      print('📊 Uploaded file size: ${metadata.size} bytes');
      print('📅 Upload time: ${metadata.timeCreated}');
      
      // Clean up
      await testRef.delete();
      await testFile.delete();
      
      print('✅ Firebase Storage test completed successfully!');
      print('=== FIREBASE TEST COMPLETED ===');
    } catch (e) {
      print('❌ Firebase connection test failed: $e');
      print('📋 Error type: ${e.runtimeType}');
      print('📋 Error details: ${e.toString()}');
      
      // Check if it's a permission error
      if (e.toString().contains('permission') || e.toString().contains('unauthorized')) {
        print('⚠️ This looks like a Firebase Storage rules issue!');
        print('🔧 Please check your Firebase Storage security rules.');
      }
    }
  }

  // Export current session recordings to Downloads folder
  static Future<bool> exportCurrentRecordings() async {
    try {
      if (_currentAudioPath == null && _currentVideoPath == null) {
        print('No current recordings to export');
        return false;
      }

      final downloadsDir = Directory('/storage/emulated/0/Download/Zyguard');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      int exportedCount = 0;
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // Export current audio
      if (_currentAudioPath != null && File(_currentAudioPath!).existsSync()) {
        final audioFile = File(_currentAudioPath!);
        final newAudioPath = path.join(downloadsDir.path, 'emergency_audio_$timestamp.aac');
        await audioFile.copy(newAudioPath);
        exportedCount++;
        print('Current audio exported to: $newAudioPath');
      }

      // Export current video
      if (_currentVideoPath != null && File(_currentVideoPath!).existsSync()) {
        final videoFile = File(_currentVideoPath!);
        final newVideoPath = path.join(downloadsDir.path, 'emergency_video_$timestamp.mp4');
        await videoFile.copy(newVideoPath);
        exportedCount++;
        print('Current video exported to: $newVideoPath');
      }

      print('Exported $exportedCount current recordings to Downloads/Zyguard');
      return exportedCount > 0;
    } catch (e) {
      print('Failed to export current recordings: $e');
      return false;
    }
  }

  static void dispose() {
    _cameraController?.dispose();
    _audioRecorder?.closeRecorder();
  }
}