import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../models/appointment.dart';
import '../models/feeding.dart';
import '../models/activity.dart';
import '../services/database_service.dart';

class PetProvider with ChangeNotifier {
  final DatabaseService _databaseService;
  List<Pet> _pets = [];
  List<Appointment> _appointments = [];
  List<Feeding> _feedings = [];
  List<Activity> _activities = [];
  Pet? _selectedPet;
  
  // Cache for computed lists
  List<Appointment>? _upcomingAppointmentsCache;
  List<Feeding>? _recentFeedingsCache;
  List<Activity>? _recentActivitiesCache;
  DateTime _lastCacheUpdate = DateTime.now();
  static const Duration _cacheValidity = Duration(minutes: 1);

  List<Pet> get pets => _pets;
  List<Appointment> get appointments => _appointments;
  List<Feeding> get feedings => _feedings;
  List<Activity> get activities => _activities;
  Pet? get selectedPet => _selectedPet;

  PetProvider(this._databaseService);

  Future<void> loadData() async {
    try {
      // Load data in parallel for better performance
      await Future.wait([
        _loadPets(),
        _loadAppointments(),
        _loadFeedings(),
        _loadActivities(),
      ]);
      
      // Single notifyListeners call after all data is loaded
      _invalidateCache();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading data: $e');
    }
  }

  Future<void> _loadPets() async {
    _pets = await _databaseService.getPets();
    if (_pets.isNotEmpty && _selectedPet == null) {
      _selectedPet = _pets.first;
    }
  }

  Future<void> _loadAppointments() async {
    _appointments = await _databaseService.getAppointments();
  }

  Future<void> _loadFeedings() async {
    _feedings = await _databaseService.getFeedings();
  }

  Future<void> _loadActivities() async {
    _activities = await _databaseService.getActivities();
  }

  void setSelectedPet(Pet pet) {
    _selectedPet = pet;
    notifyListeners();
  }

  Pet getPetById(int id) {
    try {
      return _pets.firstWhere((pet) => pet.id == id, orElse: () => _pets.first);
    } catch (e) {
      return _pets.isNotEmpty ? _pets.first : Pet(
        name: 'Unknown',
        species: 'Unknown',
        breed: 'Unknown',
        birthDate: DateTime.now(),
        weight: 0.0,
      );
    }
  }

  Future<void> clearAllData() async {
    await _databaseService.clearAllData();
    _pets = [];
    _appointments = [];
    _feedings = [];
    _activities = [];
    _selectedPet = null;
    _invalidateCache();
    notifyListeners();
  }

  // Pet CRUD operations
  Future<void> addPet(Pet pet) async {
    final id = await _databaseService.insertPet(pet);
    final newPet = pet.copyWith(id: id);
    _pets.add(newPet);
    _selectedPet ??= newPet;
    _invalidateCache();
    notifyListeners();
  }

  Future<void> updatePet(Pet pet) async {
    await _databaseService.updatePet(pet);
    final index = _pets.indexWhere((p) => p.id == pet.id);
    if (index != -1) {
      _pets[index] = pet;
      if (_selectedPet?.id == pet.id) {
        _selectedPet = pet;
      }
    }
    _invalidateCache();
    notifyListeners();
  }

  Future<void> deletePet(int id) async {
    await _databaseService.deletePet(id);
    _pets.removeWhere((pet) => pet.id == id);
    if (_selectedPet?.id == id) {
      _selectedPet = _pets.isNotEmpty ? _pets.first : null;
    }
    // Also remove related data
    _appointments.removeWhere((appointment) => appointment.petId == id);
    _feedings.removeWhere((feeding) => feeding.petId == id);
    _activities.removeWhere((activity) => activity.petId == id);
    _invalidateCache();
    notifyListeners();
  }

  // Appointment CRUD operations
  Future<void> addAppointment(Appointment appointment) async {
    final id = await _databaseService.insertAppointment(appointment);
    _appointments.add(appointment.copyWith(id: id));
    _invalidateCache();
    notifyListeners();
  }

  Future<void> updateAppointment(Appointment appointment) async {
    await _databaseService.updateAppointment(appointment);
    final index = _appointments.indexWhere((a) => a.id == appointment.id);
    if (index != -1) {
      _appointments[index] = appointment;
    }
    _invalidateCache();
    notifyListeners();
  }

  Future<void> deleteAppointment(int id) async {
    await _databaseService.deleteAppointment(id);
    _appointments.removeWhere((appointment) => appointment.id == id);
    _invalidateCache();
    notifyListeners();
  }

  List<Appointment> getAppointmentsForPet(int petId) {
    return _appointments.where((appointment) => appointment.petId == petId).toList();
  }

  // Feeding CRUD operations
  Future<void> addFeeding(Feeding feeding) async {
    final id = await _databaseService.insertFeeding(feeding);
    _feedings.add(feeding.copyWith(id: id));
    _invalidateCache();
    notifyListeners();
  }

  Future<void> updateFeeding(Feeding feeding) async {
    await _databaseService.updateFeeding(feeding);
    final index = _feedings.indexWhere((f) => f.id == feeding.id);
    if (index != -1) {
      _feedings[index] = feeding;
    }
    _invalidateCache();
    notifyListeners();
  }

  Future<void> deleteFeeding(int id) async {
    await _databaseService.deleteFeeding(id);
    _feedings.removeWhere((feeding) => feeding.id == id);
    _invalidateCache();
    notifyListeners();
  }

  List<Feeding> getFeedingsForPet(int petId) {
    return _feedings.where((feeding) => feeding.petId == petId).toList();
  }

  // Activity CRUD operations
  Future<void> addActivity(Activity activity) async {
    final id = await _databaseService.insertActivity(activity);
    _activities.add(activity.copyWith(id: id));
    _invalidateCache();
    notifyListeners();
  }

  Future<void> updateActivity(Activity activity) async {
    await _databaseService.updateActivity(activity);
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index != -1) {
      _activities[index] = activity;
    }
    _invalidateCache();
    notifyListeners();
  }

  Future<void> deleteActivity(int id) async {
    await _databaseService.deleteActivity(id);
    _activities.removeWhere((activity) => activity.id == id);
    _invalidateCache();
    notifyListeners();
  }

  List<Activity> getActivitiesForPet(int petId) {
    return _activities.where((activity) => activity.petId == petId).toList();
  }

  // Helper methods for home screen with caching
  List<Appointment> getUpcomingAppointments() {
    if (_upcomingAppointmentsCache != null && 
        DateTime.now().difference(_lastCacheUpdate) < _cacheValidity) {
      return _upcomingAppointmentsCache!;
    }
    
    final now = DateTime.now();
    _upcomingAppointmentsCache = _appointments
        .where((appointment) =>
            appointment.dateTime.isAfter(now) && !appointment.isCompleted)
        .toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    
    return _upcomingAppointmentsCache!;
  }

  List<Feeding> getRecentFeedings() {
    if (_recentFeedingsCache != null && 
        DateTime.now().difference(_lastCacheUpdate) < _cacheValidity) {
      return _recentFeedingsCache!;
    }
    
    _recentFeedingsCache = _feedings
        .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    
    return _recentFeedingsCache!;
  }

  List<Activity> getRecentActivities() {
    if (_recentActivitiesCache != null && 
        DateTime.now().difference(_lastCacheUpdate) < _cacheValidity) {
      return _recentActivitiesCache!;
    }
    
    _recentActivitiesCache = _activities
        .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    
    return _recentActivitiesCache!;
  }

  void _invalidateCache() {
    _upcomingAppointmentsCache = null;
    _recentFeedingsCache = null;
    _recentActivitiesCache = null;
    _lastCacheUpdate = DateTime.now();
  }
}