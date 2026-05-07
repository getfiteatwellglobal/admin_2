import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:gitfit_admin/model/journey_model.dart';

class JourneyProvider with ChangeNotifier {
  final _col = FirebaseFirestore.instance.collection('journeys');

  List<JourneyModel> _journeys = [];
  bool isLoading = false;
  String? error;

  List<JourneyModel> get journeys => _journeys;

  Future<void> fetchJourneys() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final snap = await _col.orderBy('createdAt', descending: true).get();
      _journeys = snap.docs
          .map((d) => JourneyModel.fromFirestore(d.id, d.data()))
          .toList();
    } catch (e) {
      error = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  Future<bool> saveJourney(JourneyModel journey) async {
    try {
      if (journey.id.isEmpty) {
        await _col.add(journey.toMap());
      } else {
        await _col.doc(journey.id).update(journey.toMap());
      }
      await fetchJourneys();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleActive(JourneyModel journey) async {
    try {
      await _col.doc(journey.id).update({'isActive': !journey.isActive});
      await fetchJourneys();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteJourney(String id) async {
    try {
      await _col.doc(id).delete();
      _journeys.removeWhere((j) => j.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
