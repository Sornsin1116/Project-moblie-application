import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class HistoryStudent extends StatefulWidget {
  const HistoryStudent({super.key});

  @override
  State<HistoryStudent> createState() => _HistoryStudentState();
}

class _HistoryStudentState extends State<HistoryStudent> {
  final List<StatusItem> statuses = [];

  String _getStatusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'returned':
        return 'Returned';
      case 'pending':
        return 'Pending';
      default:
        return 'Unknown';
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchHistoryData();
  }

  Future<void> _fetchHistoryData() async {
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
        print('User ID: $userId');
        Uri uri = Uri.parse('http://192.168.95.1:3000/student/history/?Id=$userId');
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
              return StatusItem(
                imagePath: 'assets/images/${status['bookImage'] ?? 'default_book.png'}',
                name: decodedToken['name'] ?? 'Unknown',
                bookName: status['bookName'] ?? 'Unknown Book',
                bookingDate: status['borrowedDate'] ?? 'N/A',
                status: status['status'] ?? 'Unknown',
                returnDate: status['returnDate'] ?? 'Invalid',
                approvedBy: status['approvedByName'] ?? 'Unknown',
                receivedBy: status['receivedByName'] ?? 'Invalid',
                isReturn:
                  (status['isreturn'] == 1) ? true : false, // Fixed here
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
                  'History Student',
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
                          // Show image only if status is not 2
                          if (statusItem.status != '2')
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
                          // Conditional rendering based on status
                          if (statusItem.status == 'rejected') ...[
                            Text('Name: ${statusItem.name}'),
                            Text('Book Name: ${statusItem.bookName}'),
                            Text('Booking Date: ${statusItem.bookingDate}'),
                            Text('Rejected By: ${statusItem.approvedBy}'),
                            Text('Status: ${_getStatusLabel(statusItem.status)}'),
                          ] else ...[
                            Text('Name: ${statusItem.name}'),
                            Text('Book Name: ${statusItem.bookName}'),
                            Text('Booking Date: ${statusItem.bookingDate}'),
                            Text('Returned Date: ${statusItem.returnDate}'),
                            Text('Approved By: ${statusItem.approvedBy}'),
                            Text('Received By: ${statusItem.receivedBy}'),
                            Text('Status: ${_getStatusLabel(statusItem.status)}'),
                            Text('Status Return: ${statusItem.isReturn ? 'Return Late' : 'Return in time'}'),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(thickness: 1, color: Colors.grey),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class StatusItem {
  final String imagePath;
  final String name;
  final String bookName;
  final String bookingDate;
  final String status;
  final String returnDate;
  final String approvedBy;
  final String receivedBy;
  final bool isReturn;

  StatusItem({
    required this.imagePath,
    required this.name,
    required this.bookName,
    required this.bookingDate,
    required this.status,
    required this.returnDate,
    required this.approvedBy,
    required this.receivedBy,
    required this.isReturn,
  });
}
