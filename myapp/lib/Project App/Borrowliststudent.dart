import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:myapp/Project%20App/BorrowPage.dart';
import 'package:myapp/Project%20App/HistoryStudent.dart';
import 'package:myapp/Project%20App/Proflie.dart';
import 'package:myapp/Project%20App/Status.dart';
import 'package:myapp/Project%20App/home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Book {
  final String id;
  final String title;
  final String imagePath;
  final String status;
  final String description;

  Book({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.status,
    required this.description,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    String imageName = json['image'] ?? 'default_book.png';
    String imagePath = 'assets/images/$imageName';

    return Book(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Unknown').toString(),
      imagePath: imagePath,
      status: (json['status'] ?? 'Unavailable').toString(),
      description: (json['description'] ?? 'No description').toString(),
    );
  }
}

class Borrowliststudent extends StatefulWidget {
  const Borrowliststudent({super.key});

  @override
  State<Borrowliststudent> createState() => _BorrowliststudentState();
}

class _BorrowliststudentState extends State<Borrowliststudent> {
  int _selectedIndex = 0;
  List<Book> books = [];

  Future<void> fetchBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token is missing');
    }

    try {
      final response = await http.get(
        Uri.parse('http://192.168.95.1:3000/Borrowliststudent'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        setState(() {
          books = jsonResponse.map((data) => Book.fromJson(data)).toList();
        });
      } else {
        print(
            'Failed to load books: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load books');
      }
    } catch (error) {
      print('Error loading books: $error');
      throw Exception('Failed to load books');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBooks().catchError((error) {
      print('Error loading books: $error');
    });
  }

  Future<String> getUsernameFromToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token is missing');
    }

    try {
      final decodedToken = json.decode(
          utf8.decode(base64.decode(base64.normalize(token.split('.')[1]))));
      return decodedToken['username'] ?? '';
    } catch (error) {
      print('Error decoding token: $error');
      throw Exception('Failed to decode token');
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case '1': // Available
        return Colors.green;
      case '4': // Borrowed
        return Colors.grey;
      case '2': // Pending
        return Colors.orange;
      case '3': // Disabled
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

  void logout() async {
    // remove stored token
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  // Logout dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/logoutbook.png', width: 200),
                const Text(
                  "Do you want to logout?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        logout();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.black),
                      ),
                      child: const Text("Sure"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.white),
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

  // Handle tab tapping and logout
  void onTabTapped(int index) {
    if (index == 4) {
      _showLogoutDialog(context);
    } else {
      _navigateToPage(index);
    }
  }

  // Navigate to the appropriate page
  void _navigateToPage(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 1:
        Navigator.of(context).push(_createFadeRoute(const Status()));
        break;
      case 2:
        Navigator.of(context).push(_createFadeRoute(const Profile()));
        break;
      case 3:
        Navigator.of(context).push(_createFadeRoute(const HistoryStudent()));
        break;
      default:
        break;
    }
  }

  // Fade transition for page navigation
  Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        var opacityAnimation = Tween(begin: 0.0, end: 1.0).animate(animation);
        return FadeTransition(
          opacity: opacityAnimation,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  'Apollo',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    fontFamily: 'NerkoOne',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: buildBookGrid(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: _selectedIndex,
        onTap: onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Status',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Student',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: 'Logout',
          ),
        ],
      ),
    );
  }

  // Build grid of books
  Widget buildBookGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: books.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 4.0,
                mainAxisSpacing: 8.0,
              ),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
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
                          book.imagePath,
                          width: 100,
                          height: 150,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      book.title,
                      style: const TextStyle(
                          fontSize: 14.0, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        String username = await getUsernameFromToken();
                        Navigator.of(context).push(_createFadeRoute(
                          BorrowPage(
                            bookID: book.id,
                            bookTitle: book.title,
                            imagePath: book.imagePath,
                            status: book.status,
                            description: book.description,
                            borrowedBy: username,
                            returnDate: '',
                          ),
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: getStatusColor(book.status),
                      ),
                      child: Text(
                        _getStatusLabel(book.status),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
