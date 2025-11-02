import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:local_flora_app/models/flora.dart';
import 'package:local_flora_app/services/flora_service.dart';
import 'package:local_flora_app/widgets/flora_info_popup.dart';

/// AR WebView Screen
/// 
/// Displays AR content in a WebView and shows flora information pop-up after loading.
/// Supports horizontal navigation to quiz section.
class ARWebViewScreen extends StatefulWidget {
  final String url;
  final VoidCallback? onNavigateToQuiz;

  const ARWebViewScreen({
    super.key,
    required this.url,
    this.onNavigateToQuiz,
  });

  @override
  State<ARWebViewScreen> createState() => _ARWebViewScreenState();
}

class _ARWebViewScreenState extends State<ARWebViewScreen> {
  late final WebViewController _controller;
  final FloraService _floraService = FloraService();
  Flora? _flora;
  bool _isLoading = true;
  bool _showFloraPopup = false;
  bool _arContentLoaded = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _loadFloraData();
  }

  void _initializeWebView() {
    // Configure WebView for proper touch event handling
    _controller = WebViewController();
    
    // Set JavaScript mode - only supported on mobile platforms
    // Web platform doesn't support setJavaScriptMode, JavaScript is always enabled
    if (!kIsWeb) {
      _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    }
    
    // Set background color - only supported on mobile platforms
    // Web platform uses CSS for background color
    if (!kIsWeb) {
      _controller.setBackgroundColor(Colors.transparent);
    }
    
    // Enable zoom - only supported on mobile platforms
    if (!kIsWeb) {
      _controller.enableZoom(true);
    }
    
    // Set navigation delegate - only supported on mobile platforms
    // Web platform handles navigation differently
    if (!kIsWeb) {
      _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
              _arContentLoaded = true;
            });
            // Show flora pop-up after AR content loads
            if (_flora != null && mounted) {
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  setState(() {
                    _showFloraPopup = true;
                  });
                }
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView error: ${error.description}');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to load AR content: ${error.description}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      );
    } else {
      // For web platform, simulate page load after a delay
      // since we can't use NavigationDelegate
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _arContentLoaded = true;
          });
          // Show flora pop-up after AR content loads
          if (_flora != null && mounted) {
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                setState(() {
                  _showFloraPopup = true;
                });
              }
            });
          }
        }
      });
    }
    
    _controller.loadRequest(Uri.parse(widget.url));

    // Inject JavaScript to enable AR features if needed
    // addJavaScriptChannel is only supported on mobile platforms
    if (!kIsWeb) {
      _controller.addJavaScriptChannel(
        'ARChannel',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('AR Message: ${message.message}');
        },
      );
    }
  }

  Future<void> _loadFloraData() async {
    final flora = await _floraService.getFloraByUrl(widget.url);
    if (mounted) {
      setState(() {
        _flora = flora;
      });
      // Show pop-up if AR content already loaded
      if (_arContentLoaded && flora != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _showFloraPopup = true;
            });
          }
        });
      }
    }
  }

  void _dismissFloraPopup() {
    setState(() {
      _showFloraPopup = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // WebView - Direct access, no gesture interceptors
          // WebViewWidget handles all touch events natively
          WebViewWidget(controller: _controller),
          // Loading indicator - Only block when loading
          if (_isLoading)
            Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.green,
                ),
              ),
            ),
          // AR Active indicator - Ignore pointer to allow clicks through (only show when not loading)
          if (!_isLoading && _arContentLoaded)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              right: 8,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.visibility,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'AR Active',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Back button - Always visible but doesn't block WebView
          SafeArea(
            child: Positioned(
              top: 8,
              left: 8,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          // Flora Info Pop-up - This should block when shown
          if (_showFloraPopup && _flora != null)
            FloraInfoPopup(
              flora: _flora!,
              onDismiss: _dismissFloraPopup,
              onNavigateToQuiz: () {
                _dismissFloraPopup();
                widget.onNavigateToQuiz?.call();
              },
            ),
        ],
      ),
    );
  }
}

