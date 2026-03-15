import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../config/site_content.dart';

class SearchItem {
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;

  SearchItem(this.title, this.subtitle, this.route, this.icon);
}

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({super.key});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  bool _isFocused = false;
  late final List<SearchItem> _searchCorpus;

  @override
  void initState() {
    super.initState();
    _buildCorpus();
  }

  void _buildCorpus() {
    _searchCorpus = [];

    for (int i = 0; i < SiteContent.destinations.length; i++) {
      final d = SiteContent.destinations[i];
      _searchCorpus.add(SearchItem(
        d['name']!,
        'Destination',
        '/destination/$i',
        Icons.location_on,
      ));
    }
    for (final e in SiteContent.experiences) {
      _searchCorpus.add(SearchItem(
        e['title']!,
        'Experience',
        '/hidden-gems',
        Icons.explore,
      ));
    }

    for (final p in SiteContent.packages) {
      _searchCorpus.add(SearchItem(
        p['title']!,
        'Tour Package',
        '/trip-planner',
        Icons.card_travel,
      ));
    }

    for (final f in SiteContent.smartFeatures) {
      _searchCorpus.add(SearchItem(
        f['title']!,
        'Smart Feature',
        f['route']!,
        Icons.auto_awesome,
      ));
    }
  }

  List<SearchItem> _getSuggestions(String query) {
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    final results = _searchCorpus.where((item) {
      return item.title.toLowerCase().contains(lowerQuery) ||
          item.subtitle.toLowerCase().contains(lowerQuery);
    }).toList();
    if (results.isEmpty) {
      results.add(SearchItem(
        'Explore "$query"',
        'Search for this destination globally',
        '/trip-planner?dest=${Uri.encodeComponent(query)}',
        Icons.public,
      ));
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Autocomplete<SearchItem>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            return _getSuggestions(textEditingValue.text);
          },
          displayStringForOption: (SearchItem option) => option.title,
          onSelected: (SearchItem selection) {
            context.push(selection.route);
          },
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            focusNode.addListener(() {
              if (mounted) {
                setState(() {
                  _isFocused = focusNode.hasFocus;
                });
              }
            });

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: _isFocused
                      ? AppTheme.accentPurple.withValues(alpha: 0.45)
                      : AppTheme.accentLavender.withValues(alpha: 0.15),
                  width: 1.5,
                ),
                boxShadow: _isFocused
                    ? [
                        BoxShadow(
                          color: AppTheme.accentPurple.withValues(alpha: 0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        AppTheme.accentGradient.createShader(bounds),
                    child: const Icon(Icons.search, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      onSubmitted: (String value) {
                        onFieldSubmitted();
                        if (value.isNotEmpty) {
                          final suggestions = _getSuggestions(value);
                          if (suggestions.isNotEmpty && suggestions.first.title != 'Explore "$value"') {
                            context.push(suggestions.first.route);
                          } else {
                            context.push('/discovery?q=${Uri.encodeComponent(value)}');
                          }
                        }
                      },
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search destinations, experiences, features...',
                        hintStyle: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 16,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      final val = textEditingController.text;
                      if (val.isNotEmpty) {
                        final suggestions = _getSuggestions(val);
                        if (suggestions.isNotEmpty && suggestions.first.title != 'Explore "$val"') {
                          context.push(suggestions.first.route);
                        } else {
                          context.push('/discovery?q=${Uri.encodeComponent(val)}');
                        }
                      }
                    },
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentPurple.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Text(
                          'Search',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: constraints.maxWidth,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSecondary.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final SearchItem option = options.elementAt(index);
                        return InkWell(
                          onTap: () => onSelected(option),
                          hoverColor: AppTheme.accentPurple.withValues(alpha: 0.1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(option.icon, color: AppTheme.accentLavender, size: 20),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        option.subtitle,
                                        style: const TextStyle(
                                          color: AppTheme.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
