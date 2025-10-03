import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; 

class Status extends StatefulWidget {
  const Status({super.key});

  @override
  State<Status> createState() => _StatusState();
}

class _StatusState extends State<Status> {
  final List<StatusItem> statuses = [];

  String _getStatusLabel(String status) {
    switch (status) {
      case '1':
        return 'Approved';
      case '2':
        return 'Rejected';
      case '3':
        return 'Pending ';
      case '4':
        return 'Returned';
      default:
        return 'Unknown';
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchStatusData();
  }

  Future<void> _fetchStatusData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        print('Token is null');
        return;
      }

      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

      if (decodedToken.containsKey('Id')) {
        String userId = decodedToken['Id'].toString();
        String name = decodedToken['name'].toString();
        print('User ID: $userId');

        Uri uri = Uri.parse('http://192.168.95.1:3000/status?Id=$userId');
        print('Request URL: $uri'); 

        final response = await http.get(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 200) {
          List<dynamic> data = jsonDecode(response.body);

          setState(() {
            statuses.addAll(data.map((status) {
              String borrowedDate = (status['borrowed_date'] ?? 'N/A').toString();
              String deadlineDate = (status['deadline_date'] ?? 'N/A').toString();

              DateTime? borrowedDateTime = DateTime.tryParse(borrowedDate);
              DateTime? deadlineDateTime = DateTime.tryParse(deadlineDate);

              String formattedBorrowedDate = borrowedDateTime != null
                  ? DateFormat('dd-MM-yyyy').format(borrowedDateTime)
                  : 'N/A';
              String formattedDeadlineDate = deadlineDateTime != null
                  ? DateFormat('dd-MM-yyyy').format(deadlineDateTime)
                  : 'N/A';

              return StatusItem(
                imagePath: 'assets/images/${(status['imagePath'] ?? 'default_book.png').toString()}',
                name: name,
                bookName: (status['bookName'] ?? 'Unknown Book').toString(),
                status: (status['status'] ?? 'N/A').toString(),
                borrowedDate: formattedBorrowedDate,
                deadlineDate: formattedDeadlineDate,
              );
            }).toList());
          });
        } else {
          throw Exception('Failed to load data');
        }
      } else {
        print('ID not found in token');
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
         title: const Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  'Status',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    fontFamily: 'NerkoOne',
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 55,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView.builder(
          itemCount: statuses.length,
          itemBuilder: (context, index) {
            final statusItem = statuses[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 300,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.asset(
                                statusItem.imagePath,
                                height: 200,
                              ),
                            ),
                          ),
                          const Text(
                            'Detail',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              fontFamily: 'NerkoOne',
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text('Name: ${statusItem.name}'),
                          Text('Book Name: ${statusItem.bookName}'),
                          Text('Booking Date: ${statusItem.borrowedDate}'),
                          Text('Deadline Date: ${statusItem.deadlineDate}'),
                          Text('Status: ${_getStatusLabel(statusItem.status)}'),  
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: Colors.black, thickness: 1), 
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// Model class for Status
class StatusItem {
  final String imagePath;
  final String name;
  final String bookName;
  final String status;
  final String borrowedDate;
  final String deadlineDate;

  StatusItem({
    required this.imagePath,
    required this.name,
    required this.bookName,
    required this.status,
    required this.borrowedDate,
    required this.deadlineDate,
  });
}
