import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart'; // Import the dart_jsonwebtoken package
import 'package:shared_preferences/shared_preferences.dart';

class Book {
  final String bookId;
  final String title;
  final String image; // Store only the image filename
  final String status; // Make sure to treat status as String
  final String description;

  Book({
    required this.bookId,
    required this.title,
    required this.status,
    required this.image,
    required this.description,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    print('Parsing book: $json');  // Debugging: print raw JSON response for each book
    return Book(
      bookId: json['id']?.toString() ?? 'Unknown ID',
      title: json['title']?.toString() ?? 'Unknown Title',
      image: json['image']?.toString() ?? 'book.png',
      // Explicitly convert status to string to avoid type issues
      status: json['status']?.toString() ?? '1', // Ensure status is treated as String
      description: json['description'] ?? 'No description available',
    );
  }

  String get statusText {
    print('Status Code: $status'); // Debugging: print the status string before converting
    switch (status) {
      case '1':
        return 'Available';
      case '2':
        return 'Pending';
      case '3':
        return 'Disabled';
      case '4':
        return 'Return';
      default:
        return 'Unknown';
    }
  }
}

class ReturnStaff extends StatefulWidget {
  const ReturnStaff({super.key});

  @override
  State<ReturnStaff> createState() => _ReturnStaffState();
}

class _ReturnStaffState extends State<ReturnStaff> {
  late Future<List<Book>> _borrowedBooks;

  @override
  void initState() {
    super.initState();
    _borrowedBooks = fetchBorrowedBooks();
  }

  Future<List<Book>> fetchBorrowedBooks() async {
    const String apiUrl = 'http://192.168.95.1:3000/Editliststaff';
    try {
      final response = await http.get(Uri.parse(apiUrl));
      print('API Response: ${response.body}'); // Debugging: print the entire response body

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((json) {
              print('Fetched book data: $json');  // Debugging: print each book's data
              return Book.fromJson(json);
            })
            .where((book) => book.status == '4') // Ensure status is treated as String
            .toList();
      } else {
        print('Failed to fetch books. Status Code: ${response.statusCode}');
        throw Exception('Failed to fetch books');
      }
    } catch (e) {
      print('Error fetching books: $e');
      throw Exception('Error fetching books: $e');
    }
  }

  Color getStatusColor(String statusText) {
    print('Getting color for status: $statusText'); // Debugging: print the status text
    switch (statusText) {
      case 'Available':
        return Colors.green;
      case 'Return':
        return Colors.blue;
      case 'Pending':
        return Colors.orange;
      case 'Disabled':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

Future<void> returnBook(String bookId) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    print('Token: $token'); // Debugging: print the token

    if (token == null) {
      print('No token found');
      return;
    }

    // Decode the JWT token
    final jwt = JWT.decode(token);
    print('Decoded JWT payload: ${jwt.payload}'); // Debugging: print the decoded JWT payload

    Map payload = jwt.payload;
    int role = payload['role'];
    int Id = payload['Id']; 
    print('Role: $role, Id: $Id'); 

    // Send PUT request to update book status and information status
    final apiUrl = 'http://192.168.95.1:3000/staff/returnbook/$bookId';
    final response = await http.put(
      Uri.parse(apiUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'received_by': Id, 
      }),
    );

    if (response.statusCode == 200) {
      print('Book returned successfully');
    } else {
      print('Failed to return book. Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}'); 
    }
  } catch (e) {
    print('Error returning book: $e'); // Debugging: print error when returning book
  }
}



void _showConfirmationDialog(String bookId) {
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
              const Text(
                "Are you sure?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const Text(
                "Do you want to Return this book?",
                style: TextStyle(
                  fontSize: 15,
                  color: Color.fromRGBO(158, 158, 158, 1),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.of(context).pop(); // ปิด dialog
                      await returnBook(bookId); // ดำเนินการ return book
                      _showSuccessMessage(context); // แสดงข้อความสำเร็จ
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                    ),
                    child: const Text(
                      "Yes",
                      style: TextStyle(
                        color: Color.fromARGB(255, 255, 255, 255),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // ปิด dialog
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                    ),
                    child: const Text(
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
              const Text(
                "Returned successfully.",
                style: TextStyle(
                  fontSize: 15,
                  color: Color.fromRGBO(158, 158, 158, 1),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // ปิด dialog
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  'Return',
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
      body: FutureBuilder<List<Book>>(
        future: _borrowedBooks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            print('Error: ${snapshot.error}'); // Debugging: print the error message
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No borrowed books available.'));
          }

          final books = snapshot.data!;
          print('Books to display: $books'); // Debugging: print books to display

          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 4.0,
              mainAxisSpacing: 8.0,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              print('Displaying book: ${book.title}'); // Debugging: print book title

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          spreadRadius: 0.1,
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.asset(
                        'assets/images/${book.image}',
                        width: 100,
                        height: 150,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(child: Text("Image not found")),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: getStatusColor(book.statusText),
                      elevation: 6,
                    ),
                    child: Text(book.statusText),
                    onPressed: () {
  _showConfirmationDialog(book.bookId);
},

                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
