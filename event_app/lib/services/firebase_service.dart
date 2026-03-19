import 'dart:convert';
import 'package:http/http.dart' as http;

class FirebaseService {
  // Firebase Generative AI API endpoint
  // Using Google's Generative AI API (Gemini)
  static const String _apiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  // Replace with your actual Google AI API key
  // Get it from https://makersuite.google.com/app/apikey
  static const String _apiKey = '';

  /// Generate event planning suggestions using Firebase/Google AI
  /// Returns suggestions in JSON format as a string
  Future<String> generateEventSuggestions({
    required String eventTheme,
    required String eventLocation,
    required int eventDuration,
    required double eventBudget,
    required int expectedParticipants,
  }) async {
    try {
      final prompt = _constructSuggestionsPrompt(
        eventTheme: eventTheme,
        eventLocation: eventLocation,
        eventDuration: eventDuration,
        eventBudget: eventBudget,
        expectedParticipants: expectedParticipants,
      );

      final response = await http.post(
        Uri.parse('$_apiBaseUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 2048,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Extract text from response
        if (data['candidates'] != null &&
            (data['candidates'] as List).isNotEmpty) {
          final content =
              data['candidates'][0]['content']['parts'][0]['text'] as String;

          // Try to parse as JSON, if not valid JSON, return as formatted string
          try {
            final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
            if (jsonMatch != null) {
              final jsonStr = jsonMatch.group(0);
              final parsed = jsonDecode(jsonStr!);
              ;
              return jsonEncode(parsed);
            }
          } catch (e) {
            // If not valid JSON, format the response
            return _formatSuggestionsAsJson(content);
          }

          return _formatSuggestionsAsJson(content);
        }
      } else if (response.statusCode == 429) {
        // Rate limited, return default suggestions
        return _getDefaultSuggestions(
          eventTheme: eventTheme,
          eventBudget: eventBudget,
          expectedParticipants: expectedParticipants,
        );
      } else {
        throw Exception(
            'Failed to generate suggestions: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback to default suggestions
      return _getDefaultSuggestions(
        eventTheme: eventTheme,
        eventBudget: eventBudget,
        expectedParticipants: expectedParticipants,
      );
    }

    return _getDefaultSuggestions(
      eventTheme: eventTheme,
      eventBudget: eventBudget,
      expectedParticipants: expectedParticipants,
    );
  }

  /// Construct a detailed prompt for AI suggestions
  String _constructSuggestionsPrompt({
    required String eventTheme,
    required String eventLocation,
    required int eventDuration,
    required double eventBudget,
    required int expectedParticipants,
  }) {
    return '''
Generate comprehensive event planning suggestions in JSON format for a student event with the following details:
- Event Theme: $eventTheme
- Location: $eventLocation
- Duration: ${eventDuration} hours
- Budget: RM $eventBudget
- Expected Participants: $expectedParticipants

Return the response in this exact JSON format:
{
  "eventName": "descriptive event name",
  "timeline": "suggested schedule for the event",
  "budgetBreakdown": {
    "decoration": "suggested amount and ideas",
    "catering": "food and drink suggestions",
    "activities": "activity budget allocation",
    "miscellaneous": "contingency and other costs"
  },
  "activities": [
    {
      "time": "time slot",
      "activity": "activity description",
      "estimatedCost": "RM amount",
      "materials": ["required items"]
    }
  ],
  "supplies": ["list of items to buy"],
  "tips": [
    "practical tips for success"
  ],
  "contingency": "backup plans and tips"
}

Ensure the suggestions are practical, budget-conscious, and suitable for a campus event with $expectedParticipants participants.
''';
  }

  /// Format free-form response as JSON
  String _formatSuggestionsAsJson(String content) {
    try {
      final suggestions = {
        'eventSuggestions': content,
        'generatedAt': DateTime.now().toIso8601String(),
        'status': 'success',
      };
      return jsonEncode(suggestions);
    } catch (e) {
      return jsonEncode({
        'error': 'Could not format suggestions',
        'rawContent': content,
      });
    }
  }

  /// Return default suggestions as fallback
  String _getDefaultSuggestions({
    required String eventTheme,
    required double eventBudget,
    required int expectedParticipants,
  }) {
    final budgetPerPerson = eventBudget / expectedParticipants;

    final suggestions = {
      'eventName': '$eventTheme Event',
      'timeline': '''
09:00 - 09:15: Arrival & Registration
09:15 - 10:00: Opening Speech
10:00 - 12:30: Main Activities
12:30 - 13:30: Lunch Break
13:30 - 15:30: Continuing Activities
15:30 - 16:00: Closing & Networking
      ''',
      'budgetBreakdown': {
        'decoration': {
          'amount': (eventBudget * 0.20).toStringAsFixed(2),
          'suggestions': 'Banners, balloons, string lights, centerpieces'
        },
        'catering': {
          'amount': (eventBudget * 0.40).toStringAsFixed(2),
          'suggestions':
              'Light snacks, beverages, main lunch items (RM ${budgetPerPerson.toStringAsFixed(2)} per person)'
        },
        'activities': {
          'amount': (eventBudget * 0.25).toStringAsFixed(2),
          'suggestions': 'Props, prizes, materials for activities'
        },
        'miscellaneous': {
          'amount': (eventBudget * 0.15).toStringAsFixed(2),
          'suggestions': 'Contingency fund, speaker fees, transportation'
        }
      },
      'supplies': [
        'Name badges',
        'Registration forms',
        'Microphone and speakers',
        'Projector and screen',
        'Table and chairs',
        'First aid kit',
        'Trash bags',
        'Hand sanitizer',
        'Wet wipes',
        'Tissues'
      ],
      'tips': [
        'Arrive early for setup (at least 1 hour before)',
        'Do a sound check before the event starts',
        'Assign roles to volunteers',
        'Have a backup plan for activities',
        'Maintain a sign-in sheet for attendance',
        'Take photos for social media posting',
        'Prepare thank you notes for speakers and sponsors',
        'Plan for efficient cleanup'
      ],
      'contingency':
          'Keep 15% of budget aside for unexpected expenses. Have backup indoor plans if outdoor event.',
      'generatedAt': DateTime.now().toIso8601String(),
    };

    return jsonEncode(suggestions);
  }
}