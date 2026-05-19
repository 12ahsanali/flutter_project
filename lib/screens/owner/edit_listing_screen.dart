import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../../models/listing_model.dart';
import '../../providers/listings_provider.dart';
import '../../services/listing_service.dart';
import '../../widgets/interactive_map_widget.dart';
import '../../widgets/amenities_checklist_widget.dart';

class EditListingScreen extends StatefulWidget {
  const EditListingScreen({super.key});

  @override
  State<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends State<EditListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _countryController = TextEditingController();
  
  static const String _defaultImageUrl =
      'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=800&q=80';

  String _selectedCategory = 'Villas';
  String _currentImageUrl = _defaultImageUrl;
  Uint8List? _imageBytes;
  String? _pickedFileName;

  late ListingModel _listing;
  bool _isInit = true;
  bool _isSubmitting = false;

  // Location and amenities state fields
  double _latitude = 0.0;
  double _longitude = 0.0;
  String _address = '';
  List<String> _amenities = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args is ListingModel) {
        _listing = args;
        _titleController.text = _listing.title;
        _descController.text = _listing.description;
        _priceController.text = _listing.price.toStringAsFixed(0);
        _countryController.text = _listing.country;
        _selectedCategory = _listing.category;
        _currentImageUrl = _listing.imageUrl;
        
        _latitude = _listing.latitude;
        _longitude = _listing.longitude;
        _address = _listing.address;
        _amenities = List.from(_listing.amenities);
      }
      _isInit = false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _submitListing(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isSubmitting = true;
    });

    try {
      final provider = Provider.of<ListingsProvider>(context, listen: false);
      
      String imageUrl = _currentImageUrl;
      if (_imageBytes != null) {
        final service = ListingService();
        final fileName = 'listing_${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await service.uploadImage(_imageBytes!, fileName);
      }

      final updatedListing = _listing.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        imageUrl: imageUrl,
        category: _selectedCategory,
        country: _countryController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        address: _address,
        amenities: _amenities,
      );

      await provider.updateListing(updatedListing);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${updatedListing.title}" successfully updated!'),
          backgroundColor: Colors.indigo,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update listing: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _pickedFileName = image.name;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Picked image: ${image.name}'),
            backgroundColor: Colors.indigo,
            duration: const Duration(milliseconds: 1500),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open gallery: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final categories = ['Villas', 'Apartments', 'Houses', 'Cabins', 'Unique'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Property Details'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 // Image Picker Section
                const Text('Property Photo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.grey[200],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.primaryColor.withOpacity(0.4), width: 1.5),
                        image: DecorationImage(
                          image: _imageBytes != null
                              ? MemoryImage(_imageBytes!) as ImageProvider
                              : (_currentImageUrl.startsWith('http') 
                                  ? NetworkImage(_currentImageUrl) 
                                  : const AssetImage('assets/images/placeholder.png') as ImageProvider),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.black.withOpacity(0.35),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt_rounded, size: 40, color: Colors.white),
                              const SizedBox(height: 8),
                              Text(
                                _pickedFileName != null ? 'Change Photo: $_pickedFileName' : 'Tap to change property photo',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Title Input
                const Text('Listing Title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleController,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a title' : null,
                  decoration: InputDecoration(
                    hintText: 'e.g. Minimalist Lakeside Chalet',
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),

                const SizedBox(height: 16),

                // Description Input
                const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descController,
                  maxLines: 4,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a description' : null,
                  decoration: InputDecoration(
                    hintText: 'Describe amenities, spaces, accessibility, views...',
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),

                const SizedBox(height: 16),

                // Row of Category & Price
                Row(
                  children: [
                    // Category Selector
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategory,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down_rounded, size: 30),
                                items: categories.map((cat) {
                                  return DropdownMenuItem<String>(
                                    value: cat,
                                    child: Text(cat),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _selectedCategory = val;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Price Selector
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Price / Night (\$)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter price';
                              if (double.tryParse(value) == null) return 'Enter valid price';
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'e.g. 120',
                              filled: true,
                              fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Country
                const Text('Country', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _countryController,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Please enter country location' : null,
                  decoration: InputDecoration(
                    hintText: 'e.g. Switzerland',
                    prefixIcon: const Icon(Icons.flag_rounded),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),

                const SizedBox(height: 20),

                // Map Selection Widget
                const Text(
                  'Select Property Location (Map Selection)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                InteractiveMapWidget(
                  initialLatitude: _latitude,
                  initialLongitude: _longitude,
                  initialAddress: _address,
                  isReadOnly: false,
                  onLocationChanged: (lat, lng, addr) {
                    setState(() {
                      _latitude = lat;
                      _longitude = lng;
                      _address = addr;
                    });
                  },
                ),

                const SizedBox(height: 24),

                // Amenities Checklist Widget
                AmenitiesChecklistWidget(
                  initialAmenities: _amenities,
                  onAmenitiesChanged: (updated) {
                    setState(() {
                      _amenities = updated;
                    });
                  },
                ),

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : () => _submitListing(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      backgroundColor: Colors.indigo,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            'Save Property Changes',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
