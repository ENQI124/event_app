import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/models/event_model.dart';
import '/providers/event_provider.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  late TextEditingController _durationController;
  late TextEditingController _budgetController;
  late TextEditingController _participantsController;

  String _selectedTheme = 'Tech Talk';
  String _selectedLocation = 'Hall';

  final List<String> _themeOptions = [
    'Tech Talk',
    'Gaming Night',
    'Charity Event',
    'Workshop',
    'Networking Session',
    'Competition',
    'Movie Night',
    'Food Festival',
  ];

  final List<String> _locationOptions = [
    'Hall',
    'Classroom',
    'Outdoor Area',
    'Auditorium',
    'Sports Field',
    'Cafeteria',
  ];

  @override
  void initState() {
    super.initState();
    _durationController = TextEditingController(text: '2');
    _budgetController = TextEditingController(text: '500');
    _participantsController = TextEditingController(text: '50');
  }

  @override
  void dispose() {
    _durationController.dispose();
    _budgetController.dispose();
    _participantsController.dispose();
    super.dispose();
  }

  void _createEvent() {
    // Validate inputs
    if (_durationController.text.isEmpty ||
        _budgetController.text.isEmpty ||
        _participantsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    try {
      final event = EventModel(
        eventTheme: _selectedTheme,
        eventLocation: _selectedLocation,
        eventDuration: int.parse(_durationController.text),
        eventBudget: double.parse(_budgetController.text),
        expectedParticipants: int.parse(_participantsController.text),
      );

      // Update provider
      context.read<EventProvider>().updateEvent(event);

      // Navigate to result screen and generate content
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const ResultScreen(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid input: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Planning Assistant'),
        elevation: 0,
        backgroundColor: Colors.green[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configure Your Event',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fill in the details and AI will generate a poster and planning suggestions',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Event Theme Dropdown
            const Text(
              'Event Theme *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                isExpanded: true,
                underline: const SizedBox(),
                value: _selectedTheme,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                items: _themeOptions
                    .map((theme) => DropdownMenuItem(
                          value: theme,
                          child: Text(theme),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTheme = value!;
                  });
                },
              ),
            ),
            const SizedBox(height: 20),

            // Event Location Dropdown
            const Text(
              'Event Location *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                isExpanded: true,
                underline: const SizedBox(),
                value: _selectedLocation,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                items: _locationOptions
                    .map((location) => DropdownMenuItem(
                          value: location,
                          child: Text(location),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedLocation = value!;
                  });
                },
              ),
            ),
            const SizedBox(height: 20),

            // Event Duration
            const Text(
              'Event Duration (hours) *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter duration in hours',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.schedule),
              ),
            ),
            const SizedBox(height: 20),

            // Event Budget
            const Text(
              'Event Budget (RM) *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter budget in RM',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 20),

            // Expected Participants
            const Text(
              'Expected Number of Participants *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _participantsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter expected number of participants',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.group),
              ),
            ),
            const SizedBox(height: 32),

            // Create Event Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _createEvent,
                icon: const Icon(Icons.rocket_launch),
                label: const Text('Generate Event Materials'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Both AI poster and event suggestions will be generated for you.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}