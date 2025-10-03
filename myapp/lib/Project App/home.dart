
import 'package:flutter/material.dart';
import 'login.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.17, 0.6, 1.0],
            colors: [
              Color(0xFFBFDBFE), // 0%
              Color(0xFFAAC3E2), // 17%
              Color(0xFFFBFCFE), // 60%
              Color(0xFFFFFFFF), // 100%
            ],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 50), // Space from the top
            const Text(
              'Apollo\nLibrary',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Righteous',
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 500,
              child: Image.asset(
                'assets/images/book.png',
                fit: BoxFit.contain,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Borrow a book, gain a world.',
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Righteous',
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Explore the power of books, gain knowledge, or dive into stories about worlds unknown.',
                    // 'When you borrow a book, you borrow a piece of someone else world',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black87,
                      fontFamily: 'Righteous',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double
                        .infinity, // Button expands to the width of its container
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                      ),
                      onPressed: () {Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );},
                      child: const Text(
                        'EXPLORE',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'AlbertSans',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40), // Additional space at the bottom
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
