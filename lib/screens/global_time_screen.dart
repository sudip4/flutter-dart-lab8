import 'dart:async';
import 'package:flutter/material.dart';

class GlobalTimeScreen extends StatefulWidget {
  const GlobalTimeScreen({super.key});

  @override
  State<GlobalTimeScreen> createState() => _GlobalTimeScreenState();
}

class _GlobalTimeScreenState extends State<GlobalTimeScreen> {
  late Timer _timer;
  DateTime _utcNow = DateTime.now().toUtc();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _cities = [
    {'name': 'Sydney', 'country': 'Australia', 'offset': 11.0, 'icon': Icons.location_city},
    {'name': 'Melbourne', 'country': 'Australia', 'offset': 11.0, 'icon': Icons.location_city},
    {'name': 'Brisbane', 'country': 'Australia', 'offset': 10.0, 'icon': Icons.location_city},
    {'name': 'Perth', 'country': 'Australia', 'offset': 8.0, 'icon': Icons.location_city},
    {'name': 'Dhaka', 'country': 'Bangladesh', 'offset': 6.0, 'icon': Icons.public},
    {'name': 'Delhi', 'country': 'India', 'offset': 5.5, 'icon': Icons.apartment},
    {'name': 'Karachi', 'country': 'Pakistan', 'offset': 5.0, 'icon': Icons.business},
    {'name': 'Dubai', 'country': 'UAE', 'offset': 4.0, 'icon': Icons.apartment},
    {'name': 'Riyadh', 'country': 'Saudi Arabia', 'offset': 3.0, 'icon': Icons.location_city},
    {'name': 'Istanbul', 'country': 'Turkey', 'offset': 3.0, 'icon': Icons.location_city},
    {'name': 'London', 'country': 'UK', 'offset': 1.0, 'icon': Icons.location_city},
    {'name': 'Paris', 'country': 'France', 'offset': 2.0, 'icon': Icons.location_city},
    {'name': 'Berlin', 'country': 'Germany', 'offset': 2.0, 'icon': Icons.location_city},
    {'name': 'Moscow', 'country': 'Russia', 'offset': 3.0, 'icon': Icons.location_city},
    {'name': 'New York', 'country': 'USA', 'offset': -4.0, 'icon': Icons.business},
    {'name': 'Chicago', 'country': 'USA', 'offset': -5.0, 'icon': Icons.business},
    {'name': 'Los Angeles', 'country': 'USA', 'offset': -7.0, 'icon': Icons.business},
    {'name': 'Toronto', 'country': 'Canada', 'offset': -4.0, 'icon': Icons.business},
    {'name': 'Tokyo', 'country': 'Japan', 'offset': 9.0, 'icon': Icons.location_city},
    {'name': 'Seoul', 'country': 'South Korea', 'offset': 9.0, 'icon': Icons.location_city},
    {'name': 'Beijing', 'country': 'China', 'offset': 8.0, 'icon': Icons.location_city},
    {'name': 'Singapore', 'country': 'Singapore', 'offset': 8.0, 'icon': Icons.location_city},
    {'name': 'Bangkok', 'country': 'Thailand', 'offset': 7.0, 'icon': Icons.location_city},
    {'name': 'Kuala Lumpur', 'country': 'Malaysia', 'offset': 8.0, 'icon': Icons.location_city},
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _utcNow = DateTime.now().toUtc();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  DateTime _cityTime(double offset) {
    return _utcNow.add(Duration(minutes: (offset * 60).round()));
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute:$second $period';
  }

  String _formatDate(DateTime dateTime) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  String _formatUtcOffset(double offset) {
    final sign = offset >= 0 ? '+' : '-';
    final absOffset = offset.abs();
    final hours = absOffset.floor();
    final minutes = ((absOffset - hours) * 60).round();

    if (minutes == 0) {
      return 'UTC $sign$hours';
    }
    return 'UTC $sign$hours:${minutes.toString().padLeft(2, '0')}';
  }

  bool _isDayTime(DateTime dateTime) {
    return dateTime.hour >= 6 && dateTime.hour < 18;
  }

  IconData _dayNightIcon(DateTime dateTime) {
    return _isDayTime(dateTime) ? Icons.wb_sunny_rounded : Icons.nightlight_round;
  }

  Color _dayNightColor(DateTime dateTime) {
    return _isDayTime(dateTime) ? Colors.orange : Colors.indigo;
  }

  List<Map<String, dynamic>> get _filteredCities {
    if (_searchQuery.trim().isEmpty) return _cities;

    final query = _searchQuery.toLowerCase();
    return _cities.where((city) {
      final name = city['name'].toString().toLowerCase();
      final country = city['country'].toString().toLowerCase();
      return name.contains(query) || country.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final localNow = DateTime.now();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('Global Time'),
        backgroundColor: const Color(0xFF3949AB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            decoration: const BoxDecoration(
              color: Color(0xFF3949AB),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white.withOpacity(0.18),
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Local Time',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(localNow),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatDate(localNow),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _dayNightIcon(localNow),
                        color: Colors.white,
                        size: 28,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search city or country',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredCities.isEmpty
                ? const Center(
                    child: Text(
                      'No cities found',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredCities.length,
                    itemBuilder: (context, index) {
                      final city = _filteredCities[index];
                      final cityTime = _cityTime(city['offset'] as double);
                      final isDay = _isDayTime(cityTime);
                      final statusColor = _dayNightColor(cityTime);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 14,
                              color: Colors.black.withOpacity(0.05),
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: statusColor.withOpacity(0.14),
                              child: Icon(
                                city['icon'] as IconData,
                                color: statusColor,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    city['name'].toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    city['country'].toString(),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildChip(
                                        _formatUtcOffset(city['offset'] as double),
                                        Colors.indigo,
                                        Colors.indigo.withOpacity(0.08),
                                      ),
                                      _buildChip(
                                        isDay ? 'Day' : 'Night',
                                        statusColor,
                                        statusColor.withOpacity(0.10),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Icon(
                                  _dayNightIcon(cityTime),
                                  color: statusColor,
                                  size: 22,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatTime(cityTime),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDate(cityTime),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}