import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DashBoard extends StatefulWidget {
  const DashBoard({super.key});

  @override
  State<DashBoard> createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  List<Map<String, dynamic>> _dashboardData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
  setState(() {
    _isLoading = true;
  });

  try {
    // Retrieve JWT token from local storage
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Authentication token not found.');
    }

    // Fetch dashboard data
    Uri uri = Uri.http('192.168.95.1:3000', '/dashboard');
    final response = await http.get(
      uri,
      headers: {'authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      // Initialize default statuses with count = 0
      final Map<String, String> defaultStatuses = {
        'Available': '0',
        'Pending': '0',
        'Disabled': '0',
        'Borrowed': '0',
        'Total': '0'
      };

      // Map API response into the defaultStatuses structure
      data.forEach((e) {
        final parts = e.split(':');
        final status = parts[0].trim();
        final count = parts.length > 1 ? parts[1].trim() : '0';
        defaultStatuses[status] = count;
      });

      // Convert the map to a list for displaying in the UI
      setState(() {
        _dashboardData = defaultStatuses.entries.map((entry) {
          return {'status': entry.key, 'count': entry.value};
        }).toList();
      });
    } else {
      throw Exception('Failed to load data: ${response.body}');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    String dayString = now.day < 10 ? '0${now.day}' : '${now.day}';
    String monthString = now.month < 10 ? '0${now.month}' : '${now.month}';
    String currentDate = '$dayString/$monthString/${now.year}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  'Dash Board',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    fontFamily: 'NerkoOne',
                  ),
                ),
              ),
            ),
            SizedBox(width: 55),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          currentDate,
                          style: const TextStyle(fontSize: 18, color: Colors.black),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ..._dashboardData.map((item) {
                      return DashBoardCard(
                        title: item['status'],
                        count: item['count'], 
                        color: _getCardColor(item['status']),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
    );
  }

  Color _getCardColor(String status) {
    switch (status) {
      case 'Available':
        return const Color.fromARGB(255, 103, 206, 107); 
      case 'Borrowed':
        return Colors.grey; 
      case 'Pending':
        return const Color.fromARGB(255, 255, 211, 78); 
      case 'Disabled':
        return Colors.red; 
      case 'Total':
        return Colors.blue; 
      default:
        return Colors.black; 
    }
  }
}

class DashBoardCard extends StatelessWidget {
  final String title;
  final String count;
  final Color color;

  const DashBoardCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 5),
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
