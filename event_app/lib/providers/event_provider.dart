import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/image_generation_services.dart';
import '../services/firebase_service.dart';

class EventProvider extends ChangeNotifier {
  EventModel? _currentEvent;
  bool _isLoadingPoster = false;
  bool _isLoadingSuggestions = false;
  String? _error;
  String? _successMessage;

  // Getters
  EventModel? get currentEvent => _currentEvent;
  bool get isLoadingPoster => _isLoadingPoster;
  bool get isLoadingSuggestions => _isLoadingSuggestions;
  bool get isLoading => _isLoadingPoster || _isLoadingSuggestions;
  String? get error => _error;
  String? get successMessage => _successMessage;

  final ImageGenerationService _imageService = ImageGenerationService();
  final FirebaseService _firebaseService = FirebaseService();

  // Create or update event
  void updateEvent(EventModel event) {
    _currentEvent = event;
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // Generate poster for current event
  Future<void> generatePoster() async {
    if (_currentEvent == null) {
      _error = 'No event data provided';
      notifyListeners();
      return;
    }

    _isLoadingPoster = true;
    _error = null;
    notifyListeners();

    try {
      final posterUrl = await _imageService.generateEventPoster(
        eventTheme: _currentEvent!.eventTheme,
        eventLocation: _currentEvent!.eventLocation,
        eventDuration: _currentEvent!.eventDuration,
        eventBudget: _currentEvent!.eventBudget,
        expectedParticipants: _currentEvent!.expectedParticipants,
      );

      _currentEvent = _currentEvent!.copyWith(
        generatedPosterUrl: posterUrl,
      );
      _successMessage = 'Event poster generated successfully!';
    } catch (e) {
      _error = 'Failed to generate poster: ${e.toString()}';
    } finally {
      _isLoadingPoster = false;
      notifyListeners();
    }
  }

  // Generate planning suggestions using Firebase AI
  Future<void> generatePlanningSuggestions() async {
    if (_currentEvent == null) {
      _error = 'No event data provided';
      notifyListeners();
      return;
    }

    _isLoadingSuggestions = true;
    _error = null;
    notifyListeners();

    try {
      final suggestions = await _firebaseService.generateEventSuggestions(
        eventTheme: _currentEvent!.eventTheme,
        eventLocation: _currentEvent!.eventLocation,
        eventDuration: _currentEvent!.eventDuration,
        eventBudget: _currentEvent!.eventBudget,
        expectedParticipants: _currentEvent!.expectedParticipants,
      );

      _currentEvent = _currentEvent!.copyWith(
        planningsuggestions: suggestions,
      );
      _successMessage = 'Event suggestions generated successfully!';
    } catch (e) {
      _error = 'Failed to generate suggestions: ${e.toString()}';
    } finally {
      _isLoadingSuggestions = false;
      notifyListeners();
    }
  }

  // Generate both poster and suggestions
  Future<void> generateAll() async {
    await generatePoster();
    if (_currentEvent?.generatedPosterUrl != null) {
      await generatePlanningSuggestions();
    }
  }

  // Clear current event
  void clearEvent() {
    _currentEvent = null;
    _error = null;
    _successMessage = null;
    _isLoadingPoster = false;
    _isLoadingSuggestions = false;
    notifyListeners();
  }

  // Clear messages
  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}