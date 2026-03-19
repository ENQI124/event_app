class EventModel {
  final String eventTheme;
  final String eventLocation;
  final int eventDuration; // in hours
  final double eventBudget; // in RM
  final int expectedParticipants;
  final String? generatedPosterUrl;
  final String? planningsuggestions;
  final DateTime? createdAt;

  EventModel({
    required this.eventTheme,
    required this.eventLocation,
    required this.eventDuration,
    required this.eventBudget,
    required this.expectedParticipants,
    this.generatedPosterUrl,
    this.planningsuggestions,
    this.createdAt,
  });

  // Copy with method for creating modified instances
  EventModel copyWith({
    String? eventTheme,
    String? eventLocation,
    int? eventDuration,
    double? eventBudget,
    int? expectedParticipants,
    String? generatedPosterUrl,
    String? planningsuggestions,
    DateTime? createdAt,
  }) {
    return EventModel(
      eventTheme: eventTheme ?? this.eventTheme,
      eventLocation: eventLocation ?? this.eventLocation,
      eventDuration: eventDuration ?? this.eventDuration,
      eventBudget: eventBudget ?? this.eventBudget,
      expectedParticipants: expectedParticipants ?? this.expectedParticipants,
      generatedPosterUrl: generatedPosterUrl ?? this.generatedPosterUrl,
      planningsuggestions: planningsuggestions ?? this.planningsuggestions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'eventTheme': eventTheme,
      'eventLocation': eventLocation,
      'eventDuration': eventDuration,
      'eventBudget': eventBudget,
      'expectedParticipants': expectedParticipants,
      'generatedPosterUrl': generatedPosterUrl,
      'planningsuggestions': planningsuggestions,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      eventTheme: json['eventTheme'] as String,
      eventLocation: json['eventLocation'] as String,
      eventDuration: json['eventDuration'] as int,
      eventBudget: (json['eventBudget'] as num).toDouble(),
      expectedParticipants: json['expectedParticipants'] as int,
      generatedPosterUrl: json['generatedPosterUrl'] as String?,
      planningsuggestions: json['planningsuggestions'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }
}