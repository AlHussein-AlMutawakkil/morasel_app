import 'package:flutter/material.dart';
import '../models/letter_template.dart';
import '../core/database/db_helper.dart';

class TemplateProvider extends ChangeNotifier {
  List<LetterTemplate> _templates = [];
  bool _isLoading = true;

  List<LetterTemplate> get templates => _templates;
  bool get isLoading => _isLoading;

  TemplateProvider() {
    loadTemplates();
  }

  Future<void> loadTemplates() async {
    _isLoading = true;
    notifyListeners();

    _templates = await DBHelper().getAllTemplates();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTemplate(LetterTemplate template) async {
    await DBHelper().insertTemplate(template);
    await loadTemplates();
  }

  Future<void> updateTemplate(LetterTemplate template) async {
    await DBHelper().updateTemplate(template);
    await loadTemplates();
  }

  Future<void> deleteTemplate(int id) async {
    await DBHelper().deleteTemplate(id);
    await loadTemplates();
  }
}
