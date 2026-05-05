import 'package:flutter/material.dart';
import 'package:city_explorer/core/constants/app_constants.dart';
import 'package:city_explorer/core/constants/app_strings.dart';
import 'package:city_explorer/core/theme/app_colors.dart';
import 'package:city_explorer/features/converter/view/converter_screen.dart';
import 'package:city_explorer/features/permissions/view/permissions_screen.dart';

/// Home / Dashboard screen — the landing page with animated feature cards.
class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  
  const HomeScreen({super.key, this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // ── Logo & Welcome ──
                  Center(
                    child: Hero(
                      tag: 'app-logo',
                      child: Image.asset(
                        AppConstants.logoPath,
                        width: 100,
                        height: 100,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      AppStrings.homeWelcome,
                      style: theme.textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      AppStrings.homeSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppColors.darkSubtext
                            : AppColors.lightSubtext,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Quick Stats Row ──
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people_outline,
                          label: 'People',
                          value: '10',
                          gradient: isDark
                              ? AppColors.cardGradientDark
                              : AppColors.cardGradientLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.article_outlined,
                          label: 'Posts',
                          value: '100',
                          gradient: isDark
                              ? [const Color(0xFF1B5E20), const Color(0xFF004D40)]
                              : [const Color(0xFFE8F5E9), const Color(0xFFE0F2F1)],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.cloud_outlined,
                          label: 'Weather',
                          value: '🌤️',
                          gradient: isDark
                              ? [const Color(0xFF4A148C), const Color(0xFF311B92)]
                              : [const Color(0xFFF3E5F5), const Color(0xFFEDE7F6)],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Feature Cards ──
                  Text(
                    'Features',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),

                  _FeatureCard(
                    icon: Icons.people,
                    title: 'People Directory',
                    description: 'Browse and search users from around the world',
                    color: AppColors.lightPrimary,
                    delay: 0,
                    onTap: () => widget.onNavigate?.call(1),
                  ),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.article,
                    title: 'Posts Feed',
                    description: 'Read, create, and explore community posts',
                    color: AppColors.success,
                    delay: 100,
                    onTap: () => widget.onNavigate?.call(2),
                  ),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.cloud,
                    title: 'Weather Lookup',
                    description: 'Check weather for any city worldwide',
                    color: AppColors.info,
                    delay: 200,
                    onTap: () => widget.onNavigate?.call(3),
                  ),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.swap_horiz,
                    title: 'Unit Converter',
                    description: 'Convert temperature, length, and weight',
                    color: AppColors.warning,
                    delay: 300,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ConverterScreen()));
                    },
                  ),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.security,
                    title: 'Device Features',
                    description: 'Camera, location, photos, and file access',
                    color: const Color(0xFF7B1FA2),
                    delay: 400,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PermissionsScreen()));
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<Color> gradient;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: Theme.of(context).colorScheme.onSurface),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final int delay;
  final VoidCallback? onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.delay = 0,
    this.onTap,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(widget.description, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
