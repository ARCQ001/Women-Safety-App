import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({super.key});

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  List<FileSystemEntity> _files = [];
  String _currentPath = '';

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  void _loadFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final cacheDirectory = await getTemporaryDirectory();
      
      setState(() {
        _currentPath = directory.path;
      });

      final List<FileSystemEntity> files = [];
      
      // Check app documents directory
      if (directory.existsSync()) {
        files.addAll(directory.listSync());
      }
      
      // Check cache directory
      if (cacheDirectory.existsSync()) {
        files.addAll(cacheDirectory.listSync());
      }

      setState(() {
        _files = files.where((file) => 
          file.path.contains('.aac') || 
          file.path.contains('.mp4') ||
          file.path.contains('.m4a') ||
          file.path.contains('emergency') ||
          file.path.contains('REC')
        ).toList();
      });
    } catch (e) {
      print('Error loading files: $e');
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recorded Files',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFiles,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search Path:',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                Text(
                  _currentPath,
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  'Found ${_files.length} files',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.green[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _files.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No recorded files found',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Record some audio/video first',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _files.length,
                    itemBuilder: (context, index) {
                      final file = _files[index];
                      final isAudio = file.path.contains('.aac') || file.path.contains('.m4a');
                      final isVideo = file.path.contains('.mp4');
                      
                      int fileSize = 0;
                      try {
                        if (file is File) {
                          fileSize = file.lengthSync();
                        }
                      } catch (e) {
                        print('Error getting file size: $e');
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isAudio ? Colors.blue : Colors.green,
                            child: Icon(
                              isAudio ? Icons.audiotrack : Icons.videocam,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            file.path.split('/').last,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Size: ${_formatFileSize(fileSize)}',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              Text(
                                'Path: ${file.path}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isAudio ? 'AUDIO' : 'VIDEO',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isAudio ? Colors.blue : Colors.green,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.grey[400],
                              ),
                            ],
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  'File Details',
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Name: ${file.path.split('/').last}'),
                                    Text('Size: ${_formatFileSize(fileSize)}'),
                                    Text('Type: ${isAudio ? 'Audio' : 'Video'}'),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Full Path:',
                                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      file.path,
                                      style: GoogleFonts.poppins(fontSize: 12),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}