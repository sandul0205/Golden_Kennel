import 'dart:ui';
import 'package:flutter/material.dart';

/// A streamlined two-page onboarding flow for Golden Kennel.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<_OnboardPageData> _pages = [
    _OnboardPageData(
      backgroundAsset: 'assets/background_dog.jpg',
      illustration: 'assets/happygirl.jpg',
      title: 'Welcome to Golden Kennel',
      subtitle: 'Your all-in-one pet care companion',
      description:
          'Manage your pet’s health, activities, diet, and shop for supplies—all in one place.',
      buttonText: 'Next',
    ),
    _OnboardPageData(
      backgroundAsset: 'assets/dog.jpg',
      illustration: 'assets/dogstress.jpg',
      title: 'Quick User Guide',
      subtitle: 'Get started in just a few taps',
      description:
          '• Book vet appointments\n• Track weight & vaccinations\n• Set reminders\n• Browse and shop products',
      buttonText: 'Get Started',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _animController.reset();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      _animController.forward();
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        itemCount: _pages.length,
        onPageChanged: (idx) {
          setState(() => _currentPage = idx);
          _animController
            ..reset()
            ..forward();
        },
        itemBuilder: (context, idx) {
          final page = _pages[idx];
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(page.backgroundAsset, fit: BoxFit.cover),
              Container(color: Colors.black54),
              FadeTransition(opacity: _fadeAnim, child: _buildPage(page, theme)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPage(_OnboardPageData page, TextTheme theme) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset('assets/logo2.png', height: 60),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                  child: Text('Skip', style: theme.titleMedium?.copyWith(color: Colors.white70)),
                ),
              ],
            ),

            const Spacer(),

            // Title & subtitle
            Text(
              page.title,
              style: theme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              page.subtitle,
              style: theme.titleMedium?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 16),

            // Unified card containing image + description
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Colors.white.withOpacity(0.9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top image banner
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.asset(
                      page.illustration,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: page.description.split('\n').map((line) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(fontSize: 16, color: Colors.black87)),
                              Expanded(
                                child: Text(
                                  line,
                                  style: theme.bodyMedium?.copyWith(
                                    color: Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Footer: pagination + button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_currentPage + 1}/${_pages.length}',
                  style: theme.titleMedium?.copyWith(color: Colors.white70),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    elevation: 6,
                  ),
                  onPressed: _onNext,
                  child: Icon(
                    _currentPage == _pages.length - 1 ? Icons.check : Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _OnboardPageData {
  final String backgroundAsset;
  final String illustration;
  final String title;
  final String subtitle;
  final String description;
  final String buttonText;

  const _OnboardPageData({
    required this.backgroundAsset,
    required this.illustration,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.buttonText,
  });
}