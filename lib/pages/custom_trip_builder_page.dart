import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../widgets/glow_button.dart';
import '../services/ai_recommendation_service.dart';

class CustomTripBuilderPage extends StatefulWidget {
  final Map<String, dynamic>? initialItinerary;

  const CustomTripBuilderPage({super.key, this.initialItinerary});

  @override
  State<CustomTripBuilderPage> createState() => _CustomTripBuilderPageState();
}

class _CustomTripBuilderPageState extends State<CustomTripBuilderPage> {
  late Map<String, dynamic> _itinerary;

  @override
  void initState() {
    super.initState();
    
    _itinerary = widget.initialItinerary ?? {
      "summary": "Your Custom Trip",
      "days": [
        {
          "dayNumber": 1,
          "theme": "Arrival & Exploration",
          "activities": [],
          "restaurants": []
        }
      ]
    };
  }

  void _addActivity(Map<String, dynamic> act, int dayIndex) {
    setState(() {
      (_itinerary["days"][dayIndex]["activities"] as List).add(act);
    });
  }

  void _showAddDialog(int dayIndex) {
    final nameCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final checkRestaurant = ValueNotifier<bool>(false);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          title: const Text('Add Activity', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Name', 
                  labelStyle: const TextStyle(color: AppTheme.textMuted),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                ),
              ),
              TextField(
                controller: timeCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Time (e.g. 09:00 AM)', 
                  labelStyle: const TextStyle(color: AppTheme.textMuted),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                ),
              ),
              TextField(
                controller: locCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Location', 
                  labelStyle: const TextStyle(color: AppTheme.textMuted),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: checkRestaurant.value,
                    onChanged: (v) => setStateBuilder(() => checkRestaurant.value = v ?? false),
                    activeColor: AppTheme.accentPurple,
                  ),
                  const Text('Is this a Restaurant?', style: TextStyle(color: Colors.white)),
                ],
              )
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple),
              onPressed: () {
                final act = {
                  "time": timeCtrl.text,
                  "name": nameCtrl.text,
                  "location": locCtrl.text,
                  "description": ""
                };
                
                setState(() {
                  if (checkRestaurant.value) {
                    final curr = List.from(_itinerary["days"][dayIndex]["restaurants"] ?? []);
                    curr.add({"meal": "Dining", "name": nameCtrl.text, "budget": "\$\$", "cuisine": locCtrl.text});
                    _itinerary["days"][dayIndex]["restaurants"] = curr;
                  } else {
                    final curr = List.from(_itinerary["days"][dayIndex]["activities"] ?? []);
                    curr.add(act);
                    _itinerary["days"][dayIndex]["activities"] = curr;
                  }
                });
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  bool _isOptimizing = false;
  void _optimizeWithAI() async {
    setState(() => _isOptimizing = true);
    
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            SizedBox(width: 16),
            Text('AI is optimizing for weather & distance...'),
          ],
        ),
        duration: Duration(seconds: 4),
      ),
    );

    try {
      final optimized = await AIRecommendationService().optimizeItinerary(_itinerary);
      if (optimized != null && mounted) {
        setState(() {
          _itinerary = optimized;
          _isOptimizing = false;
        });
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.bgSecondary,
            title: const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppTheme.accentLavender),
                SizedBox(width: 10),
                Text('AI Optimized!', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Text(
              optimized['optimizer_notes'] ?? 'We reordered your activities to save time and avoid crowds.',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Great!')),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _isOptimizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = _itinerary['days'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Custom Trip Builder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: AppTheme.accentLavender),
            tooltip: 'AI Smart Optimize',
            onPressed: _optimizeWithAI,
          ),
          IconButton(
            icon: const Icon(Icons.save, color: AppTheme.accentAmber),
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip Saved Successfully!')));
               context.go('/dashboard');
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _itinerary['summary'] ?? 'Your Custom Trip',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: days.length,
                itemBuilder: (context, i) {
                  final day = days[i];
                  final activities = day['activities'] as List<dynamic>? ?? [];
                  final restaurants = day['restaurants'] as List<dynamic>? ?? [];

                  
                  final combined = [];
                  for (var a in activities) {
                    combined.add({...a, 'isRestaurant': false});
                  }
                  for (var r in restaurants) {
                    combined.add({
                       'time': r['meal'] ?? 'Meal', 
                       'name': r['name'] ?? '', 
                       'location': r['cuisine'] ?? '',
                       'isRestaurant': true
                    });
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Day ${day['dayNumber']} - ${day['theme']}',
                              style: const TextStyle(color: AppTheme.accentLavender, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle, color: AppTheme.accentPurple),
                              onPressed: () => _showAddDialog(i),
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        
                        ReorderableListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          onReorder: (oldIndex, newIndex) {
                             setState(() {
                                if (newIndex > oldIndex) {
                                  newIndex -= 1;
                                }
                                final item = combined.removeAt(oldIndex);
                                combined.insert(newIndex, item);
                                
                                
                                final newActivities = [];
                                final newRestaurants = [];
                                for (var itm in combined) {
                                   if (itm['isRestaurant'] == true) {
                                      newRestaurants.add({
                                        'meal': itm['time'],
                                        'name': itm['name'],
                                        'cuisine': itm['location']
                                      });
                                   } else {
                                      newActivities.add({
                                        'time': itm['time'],
                                        'name': itm['name'],
                                        'location': itm['location']
                                      });
                                   }
                                }
                                
                                
                                _itinerary['days'][i]['activities'] = newActivities;
                                _itinerary['days'][i]['restaurants'] = newRestaurants;
                             });
                          },
                          children: combined.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final item = entry.value;
                            final isRes = item['isRestaurant'] == true;
                            
                            return ListTile(
                              key: ValueKey('${item['name']}_$idx'),
                              contentPadding: EdgeInsets.zero,
                              leading: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(isRes ? Icons.restaurant : Icons.place, color: isRes ? AppTheme.accentAmber : AppTheme.accentLavender, size: 20),
                                  const SizedBox(height: 4),
                                  Text(item['time'] ?? '', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                                ],
                              ),
                              title: Text(item['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              subtitle: item['location'] != null ? Text(item['location'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)) : null,
                              trailing: const Icon(Icons.drag_handle, color: Colors.white30),
                            );
                          }).toList(),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentPurple,
        onPressed: () {
           setState(() {
              final newDay = {
                "dayNumber": days.length + 1,
                "theme": "New Day",
                "activities": [],
                "restaurants": []
              };
              _itinerary["days"].add(newDay);
           });
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Day'),
      ),
    );
  }
}
