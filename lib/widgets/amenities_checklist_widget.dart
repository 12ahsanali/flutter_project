import 'package:flutter/material.dart';

class AmenitiesChecklistWidget extends StatefulWidget {
  final List<String> initialAmenities;
  final Function(List<String> updatedAmenities) onAmenitiesChanged;

  const AmenitiesChecklistWidget({
    super.key,
    required this.initialAmenities,
    required this.onAmenitiesChanged,
  });

  // Helper static maps to retrieve icons dynamically by name or key
  static const Map<String, IconData> standardIcons = {
    'Wi-Fi': Icons.wifi_rounded,
    'Air Conditioning': Icons.ac_unit_rounded,
    'Kitchen': Icons.kitchen_rounded,
    'Free Parking': Icons.local_parking_rounded,
    'Private Pool': Icons.pool_rounded,
    'Gym': Icons.fitness_center_rounded,
    'TV': Icons.tv_rounded,
    'Hot Tub': Icons.hot_tub_rounded,
    'Fireplace': Icons.fireplace_rounded,
  };

  static const Map<String, IconData> customIconsPool = {
    'pets': Icons.pets_rounded,
    'wb_sunny': Icons.wb_sunny_rounded,
    'visibility': Icons.visibility_rounded,
    'waves': Icons.waves_rounded,
    'yard': Icons.yard_rounded,
    'chair': Icons.chair_rounded,
    'smoke_free': Icons.smoke_free_rounded,
    'child_care': Icons.child_care_rounded,
    'local_bar': Icons.local_bar_rounded,
    'spa': Icons.spa_rounded,
    'directions_bike': Icons.directions_bike_rounded,
    'flatware': Icons.flatware_rounded,
  };

  static IconData getIconForAmenity(String amenityString) {
    if (amenityString.startsWith('custom|')) {
      final parts = amenityString.split('|');
      if (parts.length >= 3) {
        final iconKey = parts[2];
        return customIconsPool[iconKey] ?? Icons.extension_rounded;
      }
    }
    return standardIcons[amenityString] ?? Icons.done_rounded;
  }

  static String getNameForAmenity(String amenityString) {
    if (amenityString.startsWith('custom|')) {
      final parts = amenityString.split('|');
      if (parts.length >= 2) {
        return parts[1];
      }
    }
    return amenityString;
  }

  @override
  State<AmenitiesChecklistWidget> createState() => _AmenitiesChecklistWidgetState();
}

class _AmenitiesChecklistWidgetState extends State<AmenitiesChecklistWidget> {
  late List<String> _selectedAmenities;
  final List<String> _standardKeys = [
    'Wi-Fi',
    'Air Conditioning',
    'Kitchen',
    'Free Parking',
    'Private Pool',
    'Gym',
    'TV',
    'Hot Tub',
    'Fireplace',
  ];

  @override
  void initState() {
    super.initState();
    _selectedAmenities = List.from(widget.initialAmenities);
  }

  void _toggleStandardAmenity(String key) {
    setState(() {
      if (_selectedAmenities.contains(key)) {
        _selectedAmenities.remove(key);
      } else {
        _selectedAmenities.add(key);
      }
    });
    widget.onAmenitiesChanged(_selectedAmenities);
  }

  void _addCustomAmenity(String name, String iconKey) {
    final serialized = 'custom|$name|$iconKey';
    setState(() {
      _selectedAmenities.add(serialized);
    });
    widget.onAmenitiesChanged(_selectedAmenities);
  }

  void _editCustomAmenity(int index, String newName, String newIconKey) {
    final serialized = 'custom|$newName|$newIconKey';
    setState(() {
      _selectedAmenities[index] = serialized;
    });
    widget.onAmenitiesChanged(_selectedAmenities);
  }

  void _deleteCustomAmenity(String serialized) {
    setState(() {
      _selectedAmenities.remove(serialized);
    });
    widget.onAmenitiesChanged(_selectedAmenities);
  }

  // Get index and details for a serialized custom amenity string
  Map<String, String>? _parseCustom(String serialized) {
    if (!serialized.startsWith('custom|')) return null;
    final parts = serialized.split('|');
    if (parts.length >= 3) {
      return {'name': parts[1], 'icon': parts[2]};
    }
    return null;
  }

  void _showCustomAmenityBottomSheet({int? editIndex, String? editSerialized}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    String selectedIconKey = 'pets';

    if (editSerialized != null) {
      final parsed = _parseCustom(editSerialized);
      if (parsed != null) {
        nameController.text = parsed['name']!;
        selectedIconKey = parsed['icon']!;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          editIndex != null ? 'Edit Custom Provision' : 'Add Custom Provision',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Provision / Amenity Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: nameController,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a name' : null,
                      decoration: InputDecoration(
                        hintText: 'e.g. Ski-in Access, Stargazing Telescope',
                        filled: true,
                        fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Select Matching Icon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 10),
                    
                    // Grid of gorgeous custom icons
                    SizedBox(
                      height: 130,
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                        ),
                        itemCount: AmenitiesChecklistWidget.customIconsPool.length,
                        itemBuilder: (context, index) {
                          final entry = AmenitiesChecklistWidget.customIconsPool.entries.elementAt(index);
                          final key = entry.key;
                          final icon = entry.value;
                          final isSelected = selectedIconKey == key;

                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedIconKey = key;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? Theme.of(context).primaryColor.withOpacity(0.15) 
                                    : (isDark ? const Color(0xFF1E293B) : Colors.grey[50]),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected 
                                      ? Theme.of(context).primaryColor 
                                      : (isDark ? Colors.grey[800]! : Colors.grey[300]!),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Icon(
                                icon,
                                color: isSelected ? Theme.of(context).primaryColor : (isDark ? Colors.grey[400] : Colors.grey[600]),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final name = nameController.text.trim();
                            if (editIndex != null) {
                              _editCustomAmenity(editIndex, name, selectedIconKey);
                            } else {
                              _addCustomAmenity(name, selectedIconKey);
                            }
                            Navigator.pop(context);
                          }
                        },
                        child: Text(editIndex != null ? 'Save Changes' : 'Add to Checklist'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Separate standard and custom selected values
    final selectedStandard = _selectedAmenities.where((a) => !_standardKeys.contains(a) == false).toList();
    final selectedCustom = _selectedAmenities.where((a) => a.startsWith('custom|')).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Standard Checklist Grid
        const Text(
          'Standard Amenities Offered',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.3,
          ),
          itemCount: _standardKeys.length,
          itemBuilder: (context, index) {
            final key = _standardKeys[index];
            final icon = AmenitiesChecklistWidget.standardIcons[key]!;
            final isSelected = _selectedAmenities.contains(key);

            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _toggleStandardAmenity(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? theme.primaryColor.withOpacity(0.1) 
                      : (isDark ? const Color(0xFF1E293B) : Colors.grey[50]),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected 
                        ? theme.primaryColor 
                        : (isDark ? Colors.grey[800]! : Colors.grey[200]!),
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: isSelected ? theme.primaryColor : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        key,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected 
                              ? (isDark ? Colors.white : Colors.black87) 
                              : (isDark ? Colors.grey[400] : Colors.black54),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // Custom Checklist List
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Custom Provisions Checklist',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            TextButton.icon(
              onPressed: () => _showCustomAmenityBottomSheet(),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
              label: const Text('Add Custom', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        if (selectedCustom.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B).withOpacity(0.5) : Colors.grey[50],
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? Colors.grey[900]! : Colors.grey[200]!,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.checklist_rounded, size: 28, color: Colors.grey[400]),
                const SizedBox(height: 6),
                Text(
                  'No custom provisions added yet.',
                  style: TextStyle(color: Colors.grey[500], fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: selectedCustom.length,
            itemBuilder: (context, index) {
              final serialized = selectedCustom[index];
              final parsed = _parseCustom(serialized)!;
              final name = parsed['name']!;
              final icon = AmenitiesChecklistWidget.customIconsPool[parsed['icon']!] ?? Icons.extension_rounded;
              final globalIndex = _selectedAmenities.indexOf(serialized);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: theme.primaryColor.withOpacity(0.1),
                      child: Icon(icon, size: 14, color: theme.primaryColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    // Action controls (edit & delete)
                    IconButton(
                      icon: const Icon(Icons.edit_rounded, size: 16, color: Colors.indigo),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => _showCustomAmenityBottomSheet(
                        editIndex: globalIndex,
                        editSerialized: serialized,
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => _deleteCustomAmenity(serialized),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
