import 'package:flutter/material.dart';
import 'package:myapp/Project%20App/Proflie.dart';
import 'AddBookPage.dart';
import 'HistoryStaff.dart';
import 'ReturnStaff.dart';
import 'home.dart';
import 'dash_board.dart';
import 'EditPage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Book {
  final String bookId;
  final String title;
  final String image;  // Store only the image filename
  final int status;
  final String description;

  Book({
    required this.bookId,
    required this.title,
    required this.status,
    required this.image,
    required this.description,
  });

  // Factory constructor to create a Book from JSON
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      bookId: json['id']?.toString() ?? 'Unknown ID',
      title: json['title']?.toString() ?? 'Unknown Title',
      image: json['image']?.toString() ?? 'book.png',  // Only store the filename, not the full path
      status: json['status'] ?? 1,
      description: json['description'] ?? 'No description available',
    );
  }

  // Get the readable status text
  String get statusText {
    switch (status) {
      case 1: return 'Available';
      case 2: return 'Pending';
      case 3: return 'Disabled';
      case 4: return 'Borrowed';
      default: return 'Unknown';
    }
  }
}

class EditlistStaff extends StatefulWidget {
  const EditlistStaff({super.key});

  @override
  State<EditlistStaff> createState() => _EditlistStaffState();
}

int _selectedIndex = 0;

class _EditlistStaffState extends State<EditlistStaff> {
  List<Book> books = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  Future<void> fetchBooks() async {
  try {
    final response = await http.get(Uri.parse('http://192.168.95.1:3000/Editliststaff'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        books = data.map((json) => Book.fromJson(json)).toList();
        books.forEach((book) {
          print('Image path: ${book.image}'); 
        });
        isLoading = false;
      });
    } else {
      throw Exception('Failed to load books');
    }
  } catch (e) {
    print("Error fetching books: $e");
    setState(() {
      isLoading = false;
    });
  }
}


  Color getStatusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Borrowed':
        return Colors.grey;
      case 'Pending':
        return Colors.orange;
      case 'Disabled':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                        Navigator.of(context).pop();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                          (Route<dynamic> route) => false,
                        );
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
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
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

void onTabTapped(int index) {
  if (index == 4) {
    _showLogoutDialog(context);
  } else if (index == 0) {

    fetchBooks();
    setState(() {
      _selectedIndex = index;
    });
  } else {
    _navigateToPage(index);
  }
}


  void _navigateToPage(int index) {
    switch (index) {
      case 0:
        setState(() {
          _selectedIndex = index;
        });
        break;
      case 1:
        Navigator.of(context).push(_createFadeRoute(const DashBoard()));
        break;
      case 2:
        Navigator.of(context).push(_createFadeRoute(const Profile()));
        break;
      case 3:
        Navigator.of(context).push(_createFadeRoute(const HistoryStaff()));
        break;
    }
  }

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
  return WillPopScope(
    onWillPop: () async {
      // Trigger a reload when the back button is pressed
      fetchBooks();
      return false; // Return false to prevent default back navigation
    },
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Stack(
          alignment: Alignment.center,
          children: [
            const Center(
              child: Text(
                'Edit',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  fontFamily: 'NerkoOne',
                ),
              ),
            ),
            Positioned(
              right: 0,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(_createFadeRoute(const ReturnStaff()));
                },
                icon: const Icon(Icons.archive, color: Colors.black), 
                label: const Text(
                  'Return',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    fontFamily: 'NerkoOne',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 4.0,
                    mainAxisSpacing: 8.0,
                  ),
                  itemCount: books.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 100,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.add, color: Colors.white),
                              iconSize: 50,
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const AddBookPage(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Add Book',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              fontFamily: 'NerkoOne',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    }
                    final book = books[index - 1];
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
                              errorBuilder: (context, error, stackTrace) => const Center(child: Text("Image not found")),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          book.title,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            fontFamily: 'NerkoOne',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => EditPage(
                                  bookId: book.bookId,
                                  bookTitle: book.title,
                                  imagePath: book.image,
                                  status: book.statusText,
                                  description : book.description
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: getStatusColor(book.statusText),
                            elevation: 6,
                          ),
                          child: Text(book.statusText),
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white.withOpacity(0.6),
        currentIndex: _selectedIndex,
        onTap: onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Proflie'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Logout'),
        ],
      ),
    ),
  );
}
}