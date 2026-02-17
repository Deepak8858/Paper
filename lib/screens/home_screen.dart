import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_genius_scan/flutter_genius_scan.dart';
import 'package:open_file/open_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/scanned_document.dart';
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ScannedDocument> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? docsJson = prefs.getString('scanned_documents');
    if (docsJson != null) {
      final List<dynamic> decoded = json.decode(docsJson);
      setState(() {
        _documents = decoded.map((item) => ScannedDocument.fromMap(item)).toList();
        // Sort by date descending
        _documents.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      });
    }
  }

  Future<void> _saveDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(_documents.map((doc) => doc.toMap()).toList());
    await prefs.setString('scanned_documents', encoded);
  }

  void _startScan() async {
    try {
      final result = await FlutterGeniusScan.scanWithConfiguration({
        'source': 'camera',
        'multiPage': true,
      });

      final String pdfUrl = result['pdfUrl'];
      final String filePath = pdfUrl.replaceAll("file://", "");
      
      // For simplicity in this feature, we'll use the PDF itself or a placeholder as thumbnail
      // Real implementation would extract a thumbnail image.
      final newDoc = ScannedDocument(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: "Scan ${DateTime.now().toString().split('.')[0]}",
        filePath: filePath,
        thumbnailPath: filePath, // Placeholder
        dateTime: DateTime.now(),
      );

      setState(() {
        _documents.insert(0, newDoc);
      });
      _saveDocuments();

      OpenFile.open(filePath);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Scan failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Documents", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: _documents.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("No scans yet", style: TextStyle(color: Colors.grey, fontSize: 18)),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemCount: _documents.length,
                itemBuilder: (context, index) {
                  final doc = _documents[index];
                  return GestureDetector(
                    onTap: () => OpenFile.open(doc.filePath),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                              ),
                              child: Center(
                                child: Icon(Icons.picture_as_pdf, size: 48, color: Colors.red[400]),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.name,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  "${doc.dateTime.day}/${doc.dateTime.month}/${doc.dateTime.year}",
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startScan,
        label: Text("Scan"),
        icon: Icon(Icons.camera_alt),
        backgroundColor: Colors.black,
      ),
    );
  }
}
