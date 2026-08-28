import 'package:flutter/material.dart';
import '../models/letter_document.dart';
import '../core/database/db_helper.dart';

class DocumentProvider extends ChangeNotifier {
  List<LetterDocument> _documents = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _statusFilter = '';
  Map<String, dynamic> _stats = {'totalCount': 0, 'latestDocument': null};

  List<LetterDocument> get documents => _documents;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  Map<String, dynamic> get stats => _stats;

  DocumentProvider() {
    loadDocuments();
    loadStats();
  }

  Future<void> loadDocuments() async {
    _isLoading = true;
    notifyListeners();

    _documents = await DBHelper().getAllDocuments(
      statusQuery: _statusFilter,
      searchQuery: _searchQuery,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadStats() async {
    _stats = await DBHelper().getDashboardStats();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadDocuments();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    loadDocuments();
  }

  Future<int> saveDocument(LetterDocument doc) async {
    int id;
    if (doc.id != null) {
      await DBHelper().updateDocument(doc);
      id = doc.id!;
    } else {
      id = await DBHelper().insertDocument(doc);
    }
    await loadDocuments();
    await loadStats();
    return id;
  }

  Future<void> deleteDocument(int id) async {
    await DBHelper().deleteDocument(id);
    await loadDocuments();
    await loadStats();
  }
}
