import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '/providers/event_provider.dart';
import '/models/event_model.dart';
import 'poster_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    // Generate both poster and suggestions when screen loads
    Future.microtask(() {
      context.read<EventProvider>().generateAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Results'),
        elevation: 0,
        backgroundColor: Colors.green[700],
      ),
      body: Consumer<EventProvider>(
        builder: (context, eventProvider, _) {
          if (eventProvider.currentEvent == null) {
            return const Center(
              child: Text('No event data'),
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event Details Header
                _buildEventHeader(eventProvider.currentEvent!),

                // Error/Success Messages
                if (eventProvider.error != null) _buildErrorWidget(eventProvider.error!),
                if (eventProvider.successMessage != null)
                  _buildSuccessWidget(eventProvider.successMessage!),

                // Poster Section
                _buildPosterSection(eventProvider),

                // Suggestions Section
                _buildSuggestionsSection(eventProvider),

                // Action Buttons
                _buildActionButtons(context, eventProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEventHeader(EventModel event) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.green[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event, color: Colors.green[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${event.eventTheme} Event',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'at ${event.eventLocation}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDetailChip(
                  icon: Icons.schedule,
                  label: '${event.eventDuration}h',
                  value: 'Duration',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDetailChip(
                  icon: Icons.money,
                  label: 'RM ${event.eventBudget.toStringAsFixed(0)}',
                  value: 'Budget',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDetailChip(
                  icon: Icons.people,
                  label: '${event.expectedParticipants}',
                  value: 'People',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: Colors.green[700]),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[300]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: TextStyle(color: Colors.red[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessWidget(String message) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[300]!),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.green[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPosterSection(EventProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AI Generated Poster',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: provider.isLoadingPoster
                ? Container(
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Generating poster...'),
                        ],
                      ),
                    ),
                  )
                : provider.currentEvent?.generatedPosterUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: provider.currentEvent!.generatedPosterUrl!
                                .startsWith('data:image')
                            ? Image.memory(
                                base64Decode(provider.currentEvent!
                                    .generatedPosterUrl!
                                    .split(',')[1]),
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                provider.currentEvent!.generatedPosterUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    height: 300,
                                    color: Colors.grey[100],
                                    child: const Center(
                                      child: Icon(
                                        Icons.image_not_supported,
                                        size: 48,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      )
                    : Container(
                        height: 300,
                        color: Colors.grey[100],
                        child: const Center(
                          child: Icon(
                            Icons.image,
                            size: 48,
                            color: Colors.grey,
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsSection(EventProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Event Planning Suggestions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: provider.isLoadingSuggestions
                ? Container(
                    padding: const EdgeInsets.all(24),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Generating suggestions...'),
                      ],
                    ),
                  )
                : provider.currentEvent?.planningsuggestions != null
                    ? _buildSuggestionsContent(
                        provider.currentEvent!.planningsuggestions!)
                    : Container(
                        padding: const EdgeInsets.all(24),
                        child: const Center(
                          child: Text('No suggestions available'),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsContent(String suggestionsJson) {
    try {
      final data = jsonDecode(suggestionsJson);
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Name
            if (data['eventName'] != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Event Name',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(data['eventName']),
                  ],
                ),
              ),

            const Divider(),

            // Timeline
            if (data['timeline'] != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Suggested Timeline',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(data['timeline'],
                        style: const TextStyle(fontFamily: 'monospace')),
                  ],
                ),
              ),

            const Divider(),

            // Budget Breakdown
            if (data['budgetBreakdown'] != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Budget Breakdown',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        )),
                    const SizedBox(height: 12),
                    ...?_buildBudgetBreakdown(data['budgetBreakdown']),
                  ],
                ),
              ),

            const Divider(),

            // Tips
            if (data['tips'] != null && (data['tips'] as List).isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Quick Tips',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        )),
                    const SizedBox(height: 12),
                    ...(data['tips'] as List)
                        .map((tip) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      )),
                                  Expanded(child: Text(tip.toString())),
                                ],
                              ),
                            ))
                        .toList(),
                  ],
                ),
              ),

            // Supplies
            if (data['supplies'] != null && (data['supplies'] as List).isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Supplies Needed',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        )),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (data['supplies'] as List)
                          .map((supply) => Chip(label: Text(supply.toString())))
                          .toList(),
                    ),
                  ],
                ),
              ),

            // Contingency
            if (data['contingency'] != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Contingency Plan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          )),
                      const SizedBox(height: 8),
                      Text(data['contingency']),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),
          ],
        ),
      );
    } catch (e) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(suggestionsJson),
      );
    }
  }

  List<Widget>? _buildBudgetBreakdown(Map<String, dynamic> breakdown) {
    final items = <Widget>[];

    breakdown.forEach((category, details) {
      items.add(
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.replaceAll(RegExp(r'([A-Z])'), ' \$1').trim(),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              if (details is Map && details['amount'] != null)
                Text(
                  'Allocated: ${details['amount']} RM',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (details is Map && details['suggestions'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    details['suggestions'].toString(),
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                ),
              if (details is String)
                Text(
                  details,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
            ],
          ),
        ),
      );
    });

    return items;
  }

  Widget _buildActionButtons(BuildContext context, EventProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PosterScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.image),
                  label: const Text('View Poster'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showRegenerateDialog(context, provider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Regenerate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                provider.clearEvent();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.add),
              label: const Text('Create New Event'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRegenerateDialog(BuildContext context, EventProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate'),
        content: const Text('Choose what to regenerate:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.generatePoster();
            },
            child: const Text('Poster Only'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.generatePlanningSuggestions();
            },
            child: const Text('Suggestions Only'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.generateAll();
            },
            child: const Text('Both'),
          ),
        ],
      ),
    );
  }
}