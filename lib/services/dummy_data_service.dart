import '../models/pet.dart';
import '../models/appointment.dart';
import '../models/feeding.dart';
import '../models/activity.dart';
import '../providers/pet_provider.dart';

class DummyDataService {
  final PetProvider _petProvider;

  DummyDataService(this._petProvider);

  Future<void> loadDummyData() async {
    // Add dummy pets
    final Pet dog = Pet(
      name: 'Max',
      species: 'Dog',
      breed: 'Golden Retriever',
      birthDate: DateTime(2020, 5, 15),
      weight: 30.5,
      notes: 'Friendly and energetic',
    );

    final Pet cat = Pet(
      name: 'Luna',
      species: 'Cat',
      breed: 'Siamese',
      birthDate: DateTime(2021, 3, 10),
      weight: 4.2,
      notes: 'Quiet and independent',
    );

    await _petProvider.addPet(dog);
    await _petProvider.addPet(cat);

    // Get the IDs of the added pets
    final int dogId = _petProvider.pets.first.id!;
    final int catId = _petProvider.pets.last.id!;

    // Add appointments for dog
    await _petProvider.addAppointment(
      Appointment(
        petId: dogId,
        title: 'Annual Checkup',
        dateTime: DateTime.now().add(const Duration(days: 7)),
        location: 'Happy Paws Vet Clinic',
        notes: 'Vaccination due',
      ),
    );

    await _petProvider.addAppointment(
      Appointment(
        petId: dogId,
        title: 'Grooming',
        dateTime: DateTime.now().add(const Duration(days: 14)),
        location: 'Pet Spa',
      ),
    );

    // Add appointments for cat
    await _petProvider.addAppointment(
      Appointment(
        petId: catId,
        title: 'Dental Cleaning',
        dateTime: DateTime.now().add(const Duration(days: 10)),
        location: 'Feline Care Center',
      ),
    );

    // Add feedings for dog
    final now = DateTime.now();
    await _petProvider.addFeeding(
      Feeding(
        petId: dogId,
        dateTime: now.subtract(const Duration(hours: 6)),
        amount: 2.0,
        foodType: 'Dry Food',
      ),
    );

    await _petProvider.addFeeding(
      Feeding(
        petId: dogId,
        dateTime: now.subtract(const Duration(hours: 18)),
        amount: 2.0,
        foodType: 'Dry Food',
      ),
    );

    // Add feedings for cat
    await _petProvider.addFeeding(
      Feeding(
        petId: catId,
        dateTime: now.subtract(const Duration(hours: 4)),
        amount: 0.5,
        foodType: 'Wet Food',
      ),
    );

    await _petProvider.addFeeding(
      Feeding(
        petId: catId,
        dateTime: now.subtract(const Duration(hours: 16)),
        amount: 0.5,
        foodType: 'Wet Food',
      ),
    );

    // Add activities for dog
    await _petProvider.addActivity(
      Activity(
        petId: dogId,
        type: ActivityType.walk,
        dateTime: now.subtract(const Duration(hours: 3)),
        durationMinutes: 30,
      ),
    );

    await _petProvider.addActivity(
      Activity(
        petId: dogId,
        type: ActivityType.play,
        dateTime: now.subtract(const Duration(hours: 8)),
        durationMinutes: 15,
        notes: 'Played fetch in the backyard',
      ),
    );

    // Add activities for cat
    await _petProvider.addActivity(
      Activity(
        petId: catId,
        type: ActivityType.play,
        dateTime: now.subtract(const Duration(hours: 5)),
        durationMinutes: 10,
        notes: 'Played with toy mouse',
      ),
    );

    await _petProvider.addActivity(
      Activity(
        petId: catId,
        type: ActivityType.grooming,
        dateTime: now.subtract(const Duration(days: 2)),
        durationMinutes: 20,
        notes: 'Brushed fur',
      ),
    );
  }
}