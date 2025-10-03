import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class BorrowPage extends StatelessWidget {
  final String bookID;
  final String bookTitle;
  final String imagePath;
  final String status;
  final String description;
  final String borrowedBy;
  final String returnDate;

  const BorrowPage({
    super.key,
    required this.bookID,
    required this.bookTitle,
    required this.imagePath,
    required this.status,
    required this.description,
    required this.borrowedBy,
    required this.returnDate,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case '1': 
        return Colors.green;
      case '2': 
        return Colors.grey;
      case '4': 
        return Colors.orange;
      case '3':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case '1':
        return 'Available';
      case '2': 
        return 'Pending';
      case '4': 
        return 'Borrowed';
      case '3':
        return 'Disabled';
      default:
        return 'Unknown';
    }
  }

  Future<void> _sendBookingRequest(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');  

    if (token == null) {
      _showErrorDialog(context, "Token is missing. Please log in again.");
      return;
    }

    // Extract user ID from the token
    final userId = _extractUserIdFromToken(token);

    if (userId.isEmpty) {
      _showErrorDialog(context, "Unable to extract user ID from token.");
      return;
    }

    final url = Uri.parse("http://192.168.95.1:3000/borrow");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'bookID': bookID,
          'borrowed_by': userId, 
          'return_date': returnDate,
        }),
      );

      if (response.statusCode == 200) {
        _showConfirmationDialog(context);
      } else {
        throw Exception('Failed to book the book');
      }
    } catch (error) {
      _showErrorDialog(context, "Error occurred while booking the book.");
    }
  }

  String _extractUserIdFromToken(String token) {
  try {
    // Decode the token payload
    final payload = base64Url.decode(base64Url.normalize(token.split('.')[1]));
    final jsonPayload = utf8.decode(payload);
    final decodedMap = json.decode(jsonPayload);

    // Extract user ID and ensure it's a string
    final userId = decodedMap['Id'];

    // Check if the userId is an int, and convert it to a string if necessary
    if (userId is int) {
      return userId.toString();
    } else if (userId is String) {
      return userId;
    } else {
      print("User ID is neither a String nor an int.");
      return ''; // Return an empty string if the user ID is not found or invalid
    }
  } catch (e) {
    print("Error decoding token: $e");
    return '';  // Return an empty string if there's an error decoding the token
  }
}


  void _showErrorDialog(BuildContext context, String message) {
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
                  'assets/images/danger.png',
                  width: 150,
                ),
                Text(
                  "Error",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  message,
                  style: TextStyle(fontSize: 15, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); 
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    backgroundColor: Color.fromARGB(255, 255, 255, 255),
                  ),
                  child: Text(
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


void _showConfirmationDialog(BuildContext context) {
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
              Text(
                "Are you sure?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                "Do you want to submit your booking request?",
                style: TextStyle(
                  fontSize: 15,
                  color: Color.fromRGBO(158, 158, 158, 1),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); 
                      _showSuccessMessage(context); 
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      backgroundColor: Color.fromARGB(255, 0, 0, 0),
                    ),
                    child: Text(
                      "Yes",
                      style: TextStyle(
                        color: Color.fromARGB(255, 255, 255, 255),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); 
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      backgroundColor: Color.fromARGB(255, 255, 255, 255),
                    ),
                    child: Text(
                      "No",
                      style: TextStyle(
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontWeight: FontWeight.bold,
                      ),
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

void _showSuccessMessage(BuildContext context) {
  // Get the current date and calculate the deadline
  final currentDate = DateTime.now();
  final deadlineDate = currentDate.add(Duration(days: 7));

  // Format the dates to remove the time part
  final dateFormat = DateFormat('yyyy-MM-dd');
  final formattedBorrowedDate = dateFormat.format(currentDate);
  final formattedDeadlineDate = dateFormat.format(deadlineDate);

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
              Text(
                "Successful!",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                "Your booking request has been submitted.",
                style: TextStyle(
                  fontSize: 15,
                  color: Color.fromRGBO(158, 158, 158, 1),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                "Borrowed Date: $formattedBorrowedDate",
                style: TextStyle(
                  fontSize: 15,
                  color: Color.fromRGBO(158, 158, 158, 1),
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                "Deadline Date: $formattedDeadlineDate",
                style: TextStyle(
                  fontSize: 15,
                  color: Color.fromRGBO(158, 158, 158, 1),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); 
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  backgroundColor: Color.fromARGB(255, 255, 255, 255),
                ),
                child: Text(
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
  Widget build(BuildContext context) {
    // Set the button color and label based on status
    Color buttonColor = getStatusColor(status);
    String statusLabel = _getStatusLabel(status);
    VoidCallback? onPressed;

    if (status == '1') {
      onPressed = () => _sendBookingRequest(context); 
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  'Borrow Book',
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
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 225,
                  height: 337.5,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 0.5,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  bookTitle,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(10.0),
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '   Status: $statusLabel',
              style: const TextStyle(fontSize: 20),
            ),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 50),
              ),
              child: const Text('Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
