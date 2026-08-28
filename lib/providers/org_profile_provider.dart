import 'package:flutter/material.dart';
import '../models/org_profile.dart';
import '../models/signature_info.dart';
import '../core/database/db_helper.dart';

class OrgProfileProvider extends ChangeNotifier {
  OrgProfile _profile = OrgProfile();
  SignatureInfo? _signature;
  bool _isLoading = true;

  OrgProfile get profile => _profile;
  SignatureInfo? get signature => _signature;
  bool get isLoading => _isLoading;

  OrgProfileProvider() {
    loadProfile();
  }

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();

    final db = DBHelper();
    _profile = await db.getOrgProfile();
    _signature = await db.getDefaultSignature();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile(OrgProfile newProfile) async {
    _profile = newProfile;
    await DBHelper().saveOrgProfile(newProfile);
    notifyListeners();
  }

  Future<void> updateSignature(SignatureInfo newSig) async {
    _signature = newSig;
    await DBHelper().saveSignature(newSig);
    notifyListeners();
  }
}
