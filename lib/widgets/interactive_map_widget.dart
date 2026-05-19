import 'dart:math';
import 'package:flutter/material.dart';

class InteractiveMapWidget extends StatefulWidget {
  final double initialLatitude;
  final double initialLongitude;
  final String initialAddress;
  final bool isReadOnly;
  final Function(double latitude, double longitude, String address)? onLocationChanged;

  const InteractiveMapWidget({
    super.key,
    required this.initialLatitude,
    required this.initialLongitude,
    required this.initialAddress,
    this.isReadOnly = false,
    this.onLocationChanged,
  });

  @override
  State<InteractiveMapWidget> createState() => _InteractiveMapWidgetState();
}

class _InteractiveMapWidgetState extends State<InteractiveMapWidget> with SingleTickerProviderStateMixin {
  late double _latitude;
  late double _longitude;
  late String _address;
  
  late TransformationController _transformationController;
  late AnimationController _pulseController;
  final TextEditingController _searchController = TextEditingController();

  // List of pre-defined gorgeous mock destinations for search auto-pinning
  final Map<String, Map<String, dynamic>> _mockDestinations = {
    'zermatt': {
      'name': 'Zermatt, Switzerland',
      'lat': 46.0107,
      'lng': 7.7498,
      'address': '37 Alpine Ridge Rd, Zermatt, Switzerland',
    },
    'switzerland': {
      'name': 'Zermatt, Switzerland',
      'lat': 46.0107,
      'lng': 7.7498,
      'address': '37 Alpine Ridge Rd, Zermatt, Switzerland',
    },
    'whistler': {
      'name': 'Whistler, BC, Canada',
      'lat': 50.1163,
      'lng': -122.9574,
      'address': '82 Pinecone Trail, Whistler, BC, Canada',
    },
    'canada': {
      'name': 'Whistler, BC, Canada',
      'lat': 50.1163,
      'lng': -122.9574,
      'address': '82 Pinecone Trail, Whistler, BC, Canada',
    },
    'miami': {
      'name': 'Miami Beach, FL, USA',
      'lat': 25.7617,
      'lng': -80.1918,
      'address': '704 Ocean Drive, Miami Beach, FL, USA',
    },
    'united states': {
      'name': 'Miami Beach, FL, USA',
      'lat': 25.7617,
      'lng': -80.1918,
      'address': '704 Ocean Drive, Miami Beach, FL, USA',
    },
    'kyoto': {
      'name': 'Kyoto, Japan',
      'lat': 35.0116,
      'lng': 135.7681,
      'address': '15 Higashiyama District, Kyoto, Japan',
    },
    'japan': {
      'name': 'Kyoto, Japan',
      'lat': 35.0116,
      'lng': 135.7681,
      'address': '15 Higashiyama District, Kyoto, Japan',
    },
    'mexico': {
      'name': 'Valle de Guadalupe, Mexico',
      'lat': 30.8406,
      'lng': -115.2838,
      'address': 'Kilometer 45, Valle de Guadalupe, Mexico',
    },
    'valle': {
      'name': 'Valle de Guadalupe, Mexico',
      'lat': 30.8406,
      'lng': -115.2838,
      'address': 'Kilometer 45, Valle de Guadalupe, Mexico',
    },
    'paris': {
      'name': 'Paris, France',
      'lat': 48.8566,
      'lng': 2.3522,
      'address': '12 Rue de la Paix, Paris, France',
    },
    'london': {
      'name': 'London, United Kingdom',
      'lat': 51.5074,
      'lng': -0.1278,
      'address': '45 Westminster Bridge Rd, London, UK',
    },
  };

  @override
  void initState() {
    super.initState();
    _latitude = widget.initialLatitude;
    _longitude = widget.initialLongitude;
    _address = widget.initialAddress;

    _transformationController = TransformationController();
    
    // Scale slightly to make the custom vector map look detailed
    _transformationController.value = Matrix4.identity()..scale(1.2);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    _pulseController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    if (query.trim().isEmpty) return;
    
    final normalizedQuery = query.toLowerCase().trim();
    String? matchedKey;

    for (var key in _mockDestinations.keys) {
      if (normalizedQuery.contains(key) || key.contains(normalizedQuery)) {
        matchedKey = key;
        break;
      }
    }

    if (matchedKey != null) {
      final dest = _mockDestinations[matchedKey]!;
      setState(() {
        _latitude = dest['lat'];
        _longitude = dest['lng'];
        _address = dest['address'];
        _searchController.text = dest['name'];
      });

      // Animate/Reset transform to center map
      setState(() {
        _transformationController.value = Matrix4.identity()..scale(1.3);
      });

      _notifyParent();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pin successfully moved to: ${dest['name']}'),
          backgroundColor: Theme.of(context).primaryColor,
          duration: const Duration(milliseconds: 1500),
        ),
      );
    } else {
      // Simulate random coordinates for query
      final random = Random();
      final latOffset = (random.nextDouble() - 0.5) * 2;
      final lngOffset = (random.nextDouble() - 0.5) * 2;
      final newLat = 40.0 + latOffset;
      final newLng = -75.0 + lngOffset;
      final generatedAddress = '$query, District ${random.nextInt(12) + 1}, Route ${random.nextInt(100) + 1}';

      setState(() {
        _latitude = double.parse(newLat.toStringAsFixed(4));
        _longitude = double.parse(newLng.toStringAsFixed(4));
        _address = generatedAddress;
      });

      _notifyParent();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Custom location pinned: "$query"'),
          backgroundColor: Colors.indigo,
          duration: const Duration(milliseconds: 1500),
        ),
      );
    }
  }

  void _handleMapTap(TapUpDetails details) {
    if (widget.isReadOnly) return;

    // Get tap coordinate relative to the widget width/height
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final localPosition = details.localPosition;

    // Scale tap point back using current viewport transform matrix
    final Matrix4 matrix = _transformationController.value;
    final double scale = matrix.storage[0]; // extract zoom scale
    final double translationX = matrix.storage[12];
    final double translationY = matrix.storage[13];

    final double mapX = (localPosition.dx - translationX) / scale;
    final double mapY = (localPosition.dy - translationY) / scale;

    // Convert map coordinates back to simulated Lat/Lng
    // Center of map is roughly 0,0, map coordinates are normalized
    final double relativeX = (mapX / size.width) - 0.5;
    final double relativeY = (mapY / size.height) - 0.5;

    // Base coordinate calculation
    final double calculatedLat = 45.0 - (relativeY * 60.0);
    final double calculatedLng = -70.0 + (relativeX * 120.0);

    // Create a mock rich address based on coordinates
    final Random random = Random(mapX.toInt() + mapY.toInt());
    final List<String> streets = ['Pine Crest', 'Hilltop Avenue', 'Lakeside Way', 'Sunset Blvd', 'Maple Avenue', 'Ocean View Drive'];
    final List<String> cities = ['Ridgeview', 'Valley Falls', 'Sunnyvale', 'Clearwater', 'Alpine Heights', 'Coastal Haven'];
    final int houseNum = random.nextInt(140) + 12;
    
    final newAddress = '$houseNum ${streets[random.nextInt(streets.length)]} Rd, ${cities[random.nextInt(cities.length)]}, USA';

    setState(() {
      _latitude = double.parse(calculatedLat.toStringAsFixed(4));
      _longitude = double.parse(calculatedLng.toStringAsFixed(4));
      _address = newAddress;
      _searchController.text = _address;
    });

    _notifyParent();
  }

  void _notifyParent() {
    if (widget.onLocationChanged != null) {
      widget.onLocationChanged!(_latitude, _longitude, _address);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: widget.isReadOnly ? 220 : 350,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Simulated Interactive Vector Map Background
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: GestureDetector(
              onTapUp: _handleMapTap,
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 0.5,
                maxScale: 3.5,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _VectorMapPainter(
                    latitude: _latitude,
                    longitude: _longitude,
                    isDark: isDark,
                    primaryColor: theme.primaryColor,
                  ),
                ),
              ),
            ),
          ),

          // Glowing Compass Grid HUD in corners
          Positioned(
            top: widget.isReadOnly ? 12 : 72,
            left: 12,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.gps_fixed_rounded, color: Colors.greenAccent, size: 13),
                    const SizedBox(width: 6),
                    Text(
                      'Live GPS Pinned',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withOpacity(0.9),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Pinned Coordinate HUD
          Positioned(
            bottom: 12,
            left: 12,
            right: widget.isReadOnly ? 12 : 65,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.15), width: 0.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _address,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'LAT: ${_latitude.toStringAsFixed(4)}° N  |  LNG: ${_longitude.toStringAsFixed(4)}° E  |  ACC: ± 3.4m',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search Box Overlay (Write Mode only)
          if (!widget.isReadOnly)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onSubmitted: _handleSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search city or type custom address...',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: Icon(Icons.search_rounded, color: theme.primaryColor),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

          // Zoom Controls floating on side (Write Mode only)
          if (!widget.isReadOnly)
            Positioned(
              right: 12,
              bottom: 12,
              child: Column(
                children: [
                  _buildZoomButton(
                    icon: Icons.add,
                    onPressed: () {
                      setState(() {
                        _transformationController.value = Matrix4.copy(_transformationController.value)
                          ..scale(1.2);
                      });
                    },
                    isDark: isDark,
                  ),
                  const SizedBox(height: 6),
                  _buildZoomButton(
                    icon: Icons.remove,
                    onPressed: () {
                      setState(() {
                        _transformationController.value = Matrix4.copy(_transformationController.value)
                          ..scale(0.83);
                      });
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ),

          // Static Pulsing Pin in the exact center of viewport/canvas
          Center(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Pulse Ring
                      Container(
                        width: 48 * _pulseController.value,
                        height: 48 * _pulseController.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.primaryColor.withOpacity(1.0 - _pulseController.value),
                        ),
                      ),
                      // Innermost solid pinpoint shadow
                      Positioned(
                        bottom: 0,
                        child: Container(
                          width: 8,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withOpacity(0.4),
                          ),
                        ),
                      ),
                      // Floating map pin
                      Transform.translate(
                        offset: Offset(0, -14 - (4 * sin(_pulseController.value * pi))),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 3,
                                    offset: Offset(0, 2),
                                  )
                                ],
                              ),
                              child: Text(
                                widget.isReadOnly ? 'Property' : 'Drop Pin',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 8,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.location_on_rounded,
                              color: theme.primaryColor,
                              size: 32,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton({required IconData icon, required VoidCallback onPressed, required bool isDark}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Icon(icon, size: 20, color: isDark ? Colors.white : Colors.black87),
        ),
      ),
    );
  }
}

class _VectorMapPainter extends CustomPainter {
  final double latitude;
  final double longitude;
  final bool isDark;
  final Color primaryColor;

  _VectorMapPainter({
    required this.latitude,
    required this.longitude,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double midX = size.width / 2;
    final double midY = size.height / 2;

    // Set coordinate offsets to shift background features based on lat/lng values
    final double offsetX = (longitude * 8.0) % 250.0;
    final double offsetY = (-latitude * 8.0) % 250.0;

    // 1. Draw Map Base Background Grid
    final gridPaint = Paint()
      ..color = isDark ? const Color(0xFF1E293B).withOpacity(0.3) : Colors.grey[300]!.withOpacity(0.5)
      ..strokeWidth = 1.0;

    final double step = 50.0;
    for (double i = -step * 5; i < size.width + step * 5; i += step) {
      final double x = i + offsetX;
      canvas.drawLine(Offset(x, -500), Offset(x, size.height + 500), gridPaint);
    }
    for (double j = -step * 5; j < size.height + step * 5; j += step) {
      final double y = j + offsetY;
      canvas.drawLine(Offset(-500, y), Offset(size.width + 500, y), gridPaint);
    }

    // 2. Draw Scenic Forests/Parks (Green Zones)
    final parkPaint = Paint()
      ..color = isDark ? const Color(0xFF0F5A3E).withOpacity(0.12) : const Color(0xFFE2F0D9).withOpacity(0.7)
      ..style = PaintingStyle.fill;

    // Forest zone 1
    canvas.drawCircle(Offset(midX - 120 + offsetX, midY - 60 + offsetY), 85, parkPaint);
    // Forest zone 2
    canvas.drawCircle(Offset(midX + 220 + offsetX, midY + 150 + offsetY), 110, parkPaint);

    // 3. Draw Water Bodies (Lake or Ocean coastline)
    final waterPaint = Paint()
      ..color = isDark ? const Color(0xFF1D4ED8).withOpacity(0.15) : const Color(0xFFD0E1FD).withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final waterPath = Path();
    waterPath.moveTo(-500, midY - 200 + offsetY);
    waterPath.quadraticBezierTo(
      midX - 50 + offsetX,
      midY - 120 + offsetY,
      midX + offsetX,
      midY - 50 + offsetY,
    );
    waterPath.quadraticBezierTo(
      midX + 100 + offsetX,
      midY + 20 + offsetY,
      size.width + 500,
      midY + 40 + offsetY,
    );
    waterPath.lineTo(size.width + 500, -500);
    waterPath.lineTo(-500, -500);
    waterPath.close();

    canvas.drawPath(waterPath, waterPaint);

    // 4. Draw City Streets (Highways & local roads)
    final highwayPaint = Paint()
      ..color = isDark ? const Color(0xFF334155).withOpacity(0.6) : Colors.white
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF475569).withOpacity(0.4) : Colors.grey[200]!
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Main Highway 1 (Vertical-ish)
    final highwayPath1 = Path()
      ..moveTo(midX - 80 + offsetX, -500)
      ..cubicTo(
        midX - 30 + offsetX,
        midY - 100 + offsetY,
        midX + 120 + offsetX,
        midY + 80 + offsetY,
        midX + 60 + offsetX,
        size.height + 500,
      );
    canvas.drawPath(highwayPath1, highwayPaint);

    // Main Highway 2 (Horizontal-ish)
    final highwayPath2 = Path()
      ..moveTo(-500, midY + 40 + offsetY)
      ..quadraticBezierTo(
        midX + offsetX,
        midY - 30 + offsetY,
        size.width + 500,
        midY - 80 + offsetY,
      );
    canvas.drawPath(highwayPath2, highwayPaint);

    // Minor local roads
    canvas.drawLine(
      Offset(midX - 300 + offsetX, midY - 180 + offsetY),
      Offset(midX + 200 + offsetX, midY - 180 + offsetY),
      roadPaint,
    );
    canvas.drawLine(
      Offset(midX - 100 + offsetX, midY - 250 + offsetY),
      Offset(midX - 100 + offsetX, midY + 150 + offsetY),
      roadPaint,
    );
    canvas.drawLine(
      Offset(midX + 150 + offsetX, midY - 50 + offsetY),
      Offset(midX + 150 + offsetX, midY + 300 + offsetY),
      roadPaint,
    );
    canvas.drawLine(
      Offset(midX - 400 + offsetX, midY + 180 + offsetY),
      Offset(midX + 400 + offsetX, midY + 180 + offsetY),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VectorMapPainter oldDelegate) {
    return oldDelegate.latitude != latitude ||
        oldDelegate.longitude != longitude ||
        oldDelegate.isDark != isDark;
  }
}
