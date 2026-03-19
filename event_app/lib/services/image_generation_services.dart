import 'dart:convert';
import 'package:http/http.dart' as http;

class ImageGenerationService {
  // Using Hugging Face Inference API for image generation
  // You can replace with your preferred API (DALL-E, Midjourney, etc.)
  static const String _huggingFaceApiUrl =
      'https://router.huggingface.co/hf-inference/models/stabilityai/stable-diffusion-xl-base-1.0';

  // Replace with your actual HuggingFace API token
  // Get it from https://huggingface.co/settings/tokens
  static const String _apiToken = '';

  /// Generate an event poster based on event parameters
  /// Returns the URL of the generated image
  Future<String> generateEventPoster({
    required String eventTheme,
    required String eventLocation,
    required int eventDuration,
    required double eventBudget,
    required int expectedParticipants,
  }) async {
    try {
      // Construct a detailed prompt for image generation
      final prompt = _constructPosterPrompt(
        eventTheme: eventTheme,
        eventLocation: eventLocation,
        eventDuration: eventDuration,
        eventBudget: eventBudget,
        expectedParticipants: expectedParticipants,
      );

      // Make API request
      final response = await http.post(
        Uri.parse(_huggingFaceApiUrl),
        headers: {
          'Authorization': 'Bearer $_apiToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'inputs': prompt,
          'parameters': {
            'height': 768,
            'width': 1024,
            'num_inference_steps': 30,
          },
        }),
      );

      if (response.statusCode == 200) {
        // Convert image bytes to base64 for display
        final imageBytes = response.bodyBytes;
        final base64Image = base64Encode(imageBytes);
        return 'data:image/png;base64,$base64Image';
      } else if (response.statusCode == 503) {
        // API is loading the model, try alternative approach
        return _generatePlaceholderPoster(eventTheme, eventLocation);
      } else {
        throw Exception('Failed to generate poster: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback: return a placeholder image URL
      return _generatePlaceholderPoster(eventTheme, eventLocation);
    }
  }

  /// Construct a detailed prompt for the AI image generator
  String _constructPosterPrompt({
    required String eventTheme,
    required String eventLocation,
    required int eventDuration,
    required double eventBudget,
    required int expectedParticipants,
  }) {
    return '''
Create a professional and eye-catching event poster for:
- Event Theme: $eventTheme
- Location: $eventLocation
- Duration: ${eventDuration} hours
- Budget: RM $eventBudget
- Expected Participants: $expectedParticipants

The poster should be vibrant, modern, and professionally designed.
It should include visual elements representing the theme and create excitement for the event.
Include typography, decorative elements, and color scheme appropriate for $eventTheme at $eventLocation.
The design should be suitable for college/campus events.
''';
  }

  /// Generate a placeholder poster using a service like PlaceHolder or Lorem Picsum
  /// This is used as a fallback when the primary API is unavailable
  String _generatePlaceholderPoster(String theme, String location) {
    // Using a placeholder image service with theme-based colors
    // This ensures we always have an image even if the API fails
    const _ =
        'https://router.huggingface.co/hf-inference/models/stabilityai/stable-diffusion-xl-base-1.0';

    // For better visual results, we could use:
    // https://picsum.photos/1024/768?random
    // OR
    // https://via.placeholder.com/1024x768?text=Event+Poster

    return 'https://via.placeholder.com/1024x768?text=$theme+Event+at+$location';
  }

  /// Alternative method using a free image generation service
  /// Some services like Unsplash or Pexels can be used
  Future<String> generatePosterWithUnsplash({
    required String eventTheme,
  }) async {
    try {
      // Unsplash API for searching relevant images
      const String unsplashApiUrl =
          'https://api.unsplash.com/search/photos?client_id=YOUR_UNSPLASH_CLIENT_ID&query=';

      final String query = eventTheme.replaceAll(' ', '+');
      final response = await http.get(
        Uri.parse('$unsplashApiUrl$query&per_page=1'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && (data['results'] as List).isNotEmpty) {
          return data['results'][0]['urls']['regular'];
        }
      }
      return _generatePlaceholderPoster(eventTheme, 'Campus');
    } catch (e) {
      return _generatePlaceholderPoster(eventTheme, 'Campus');
    }
  }
}