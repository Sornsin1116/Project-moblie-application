import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatusItem {
  final String imagePath;
  final String name;
  final String bookName;
  final String bookingDate;
  final String status;
  final String nameApprover;
  final int bookID;  

  StatusItem({
    required this.imagePath,
    required this.name,
    required this.bookName,
    required this.bookingDate,
    required this.status,
    required this.nameApprover,
    required this.bookID,  
  });
}

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});

  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  final List<StatusItem> statuses = [];

  String _getStatusLabel(String status) {
    switch (status) {
      case '1':
        return 'Approved';
      case '2':
        return 'Rejected';
      case '3':
        return 'Pending';
      case '4':
        return 'Returned';
      default:
        return 'Unknown';
    }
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
        print('User ID: $userId');

        Uri uri = Uri.parse('http://192.168.95.1:3000/requestpage');
        final response = await http.get(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 200) {
          List<dynamic> data = jsonDecode(response.body);

          setState(() {
            statuses.clear();
            statuses.addAll(data.where((status) {
              return status['status'] == 3;
            }).map((status) {
              String formattedDate = DateFormat('yyyy/MM/dd').format(DateTime.parse(status['borrowed_date']));
              return StatusItem(
                
                imagePath:
                    'assets/images/${(status['imagePath'] ?? 'default_book.png').toString()}',
                name: (status['borrower_name'] ?? 'Unknown').toString(),
                bookName: (status['bookName'] ?? 'Unknown Book').toString(),
                bookingDate: formattedDate,
                status: (status['status'] ?? 'N/A').toString(),
                nameApprover: (status['nameApprover'] ?? 'N/A').toString(),
                bookID: status['bookID'] ?? 0,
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

 void _showBookingDialog(int bookID) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/danger.png', width: 150),
              const Text(
                "Do you want to proceed?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      final prefs = await SharedPreferences.getInstance();
                      final token = prefs.getString('token');
                      if (token != null) {
                        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
                        String userId = decodedToken['Id'].toString();
                        int userID = int.parse(userId); 

                        final response = await http.put(
                          Uri.parse('http://192.168.95.1:3000/request'),
                          headers: {
                            'Authorization': 'Bearer $token',
                            'Content-Type': 'application/json',
                          },
                          body: jsonEncode({
                            'action': 'approve', 
                            'userID': userID,  
                            'bookID': bookID,  
                          }),
                        );
                        if (response.statusCode == 200) {
                          _showSuccessDialog();
                        } else {
                          print("Failed to update request");
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                    ),
                    child: const Text(
                      "Approve",
                      style: TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      final prefs = await SharedPreferences.getInstance();
                      final token = prefs.getString('token');
                      if (token != null) {
                        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
                        String userId = decodedToken['Id'].toString();
                        int userID = int.parse(userId); 

                        final response = await http.put(
                          Uri.parse('http://192.168.95.1:3000/request'),
                          headers: {
                            'Authorization': 'Bearer $token',
                            'Content-Type': 'application/json',
                          },
                          body: jsonEncode({
                            'action': 'disapprove', 
                            'userID': userID,  
                            'bookID': bookID,  
                          }),
                        );
                        if (response.statusCode == 200) {
                          _showSuccessDialog();
                        } else {
                          print("Failed to update request");
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                    ),
                    child: const Text(
                      "Disapprove",
                      style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}




  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/check-mark.png',
                  width: 150,
                ),
                const Text(
                  "Successful!",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      color: Color.fromARGB(255, 0, 0, 0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchStatusData();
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
                  'Request',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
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
                    const SizedBox(height: 5),
                    Text('Name: ${statusItem.name}'),
                    Text('Book Name: ${statusItem.bookName}'),
                    Text('Booking Date: ${statusItem.bookingDate}'),
                    Text('Status: ${_getStatusLabel(statusItem.status)}'),  
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () => _showBookingDialog(statusItem.bookID),  
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.orange,
                            elevation: 6,
                          ),
                          child: const Text("Decide"),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const Divider(
              color: Colors.black,
              height: 20,
              thickness: 0.3,
              indent: 30,
              endIndent: 30,
            ),
          ],
        ),
      );
    },
  ),
),
    );
  }
}
