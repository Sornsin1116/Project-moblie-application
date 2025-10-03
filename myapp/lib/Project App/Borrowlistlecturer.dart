
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myapp/Project%20App/Proflie.dart';
import 'HistoryLecurer.dart';
import 'Requestpage.dart';
import 'dash_board.dart';
import 'home.dart';


class Book {
  final String title;
  final String image;
  final int status; // Store status as integer
  final String description;

  Book({
    required this.title,
    required this.status,
    required this.image,
    required this.description,
  });

  // Factory constructor to create a Book from JSON
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title']?.toString() ?? 'Unknown Title',
      image:
          'assets/images/${json['image']?.toString() ?? 'book.png'}', // Prefix the image path
      status: json['status'] ?? 1, // Assuming status is stored as integer
      description: json['description'] ??
          'No description available', // Default description if null
    );
  }

   // Get the readable status text
  String get statusText {
    switch (status) {
      case 1:
        return 'Available';
      case 2:
        return 'Pending';
      case 3:
        return 'Disabled';
      case 4:
        return 'Borrowed';
      default:
        return 'Unknown';
    }
  }
}

class BorrowlistLecturer extends StatefulWidget {
  const BorrowlistLecturer({super.key});

  @override
  State<BorrowlistLecturer> createState() => _BorrowlistLecturerState();
}

class _BorrowlistLecturerState extends State<BorrowlistLecturer> {
  List<Book> books = [];
  bool isLoading = true;
  int _selectedIndex = 0;

  // Fetch books from database API
  Future<void> fetchBooks() async {
    try {
      final response =
          await http.get(Uri.parse('http://192.168.95.1:3000/Borrowlistlecurer'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          books = data.map((item) => Book.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to fetch books');
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching books: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Disabled':
        return Colors.red;
      case 'Borrowed':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  void _showLogoutDialog() {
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
                        Navigator.of(context).pop();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                              builder: (context) => const HomeScreen()),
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

  void onTabTapped(int index) {
    if (index == 4) {
      _showLogoutDialog();
    } else {
      _navigateToPage(index);
    }
  }

  void _navigateToPage(int index) {
    setState(() {
      _selectedIndex = index;
    });
    switch (index) {
      case 1:
        Navigator.of(context).push(_createFadeRoute(const DashBoard()));
        break;
      case 2:
        Navigator.of(context).push(_createFadeRoute(const Profile()));
        break;
      case 3:
        Navigator.of(context).push(_createFadeRoute(const HistoryLecturer()));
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
    return Scaffold(
      appBar: AppBar(
  automaticallyImplyLeading: false,
  backgroundColor: Colors.white,
  titleSpacing: 0, 
  title: Stack(
    alignment: Alignment.center,
    children: [
      const Center(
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
      Positioned(
        right: 0,
        child: TextButton.icon(
          onPressed: () {
            Navigator.of(context).push(_createFadeRoute(const RequestPage()));
          },
          icon: const Icon(Icons.request_page, color: Colors.black),
          label: const Text(
            'Request',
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


      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : books.isEmpty
              ? const Center(child: Text('No books available'))
              : buildBookGrid(),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        currentIndex: _selectedIndex,
        onTap: onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Logout'),
        ],
      ),
    );
  }





  // Build the book grid
Widget buildBookGrid() {
  return Padding(
    padding: const EdgeInsets.all(16.0),
    child: GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 4.0,
        mainAxisSpacing: 8.0,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        return buildBookItem(books[index]); // Use the new buildBookItem method
      },
    ),
  );
}

// Build each book item in the grid
Widget buildBookItem(Book book) {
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
            book.image,
            width: 100,
            height: 150,
            errorBuilder: (context, error, stackTrace) {
              // ignore: avoid_print
              print('Error loading image: ${book.image}');
              return const Center(
                child: Text(
                  "Image not found",
                  style: TextStyle(color: Colors.red),
                ),
              );
            },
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
          // Navigate to BorrowPage and pass the selected book data
        //   Navigator.of(context).push(
        //     MaterialPageRoute(
        //       builder: (context) => BorrowPage(
        //         bookTitle: book.title,
        //         imagePath: book.image,
        //         status: book.statusText,
        //         description: book.description,
        //       ),
        //     ),
        //   );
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
}

  











}






