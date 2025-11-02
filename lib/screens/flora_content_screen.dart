import 'package:flutter/material.dart';
import 'package:local_flora_app/models/flora.dart';
import 'package:local_flora_app/screens/ar_webview_screen.dart';
import 'package:local_flora_app/screens/quiz_screen.dart';

/// Callback for navigating to quiz from AR view
typedef OnNavigateToQuiz = void Function();

/// Flora Content Screen with Horizontal Navigation
/// 
/// Combines AR WebView and Quiz sections with horizontal scrolling (PageView).
/// Users can swipe between AR view and Quiz sections.
class FloraContentScreen extends StatefulWidget {
  final Flora flora;

  const FloraContentScreen({
    super.key,
    required this.flora,
  });

  @override
  State<FloraContentScreen> createState() => _FloraContentScreenState();
}

class _FloraContentScreenState extends State<FloraContentScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  void navigateToQuiz() {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Tab indicators
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).appBarTheme.backgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTabIndicator(0, 'AR View', Icons.visibility),
                const SizedBox(width: 32),
                _buildTabIndicator(1, 'Quiz', Icons.quiz),
              ],
            ),
          ),
            // PageView with AR and Quiz sections
            // Important: PageView may interfere with WebView gestures
            // We'll use a custom gesture detector that only captures horizontal swipes
            Expanded(
              child: _buildPageViewWithGestureHandling(),
            ),
          // Page dots indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                2,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Container(
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageViewWithGestureHandling() {
    // Critical fix: PageView's gesture recognizer blocks WebView touches
    // Solution: Completely disable PageView gesture handling
    // Navigation between AR and Quiz is now done via tab indicators only
    return PageView(
      controller: _pageController,
      onPageChanged: _onPageChanged,
      // Disable all gesture physics - this allows WebView to receive all touch events
      physics: const NeverScrollableScrollPhysics(),
      children: [
        // AR View Section - Direct WebView, receives all touches without interference
        ARWebViewScreen(
          url: widget.flora.arContentUrl,
          onNavigateToQuiz: navigateToQuiz,
        ),
        // Quiz Section
        QuizScreen(flora: widget.flora),
      ],
    );
  }

  Widget _buildTabIndicator(int index, String label, IconData icon) {
    final isSelected = _currentPage == index;
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

