import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../model/user_model.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;
  const UserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(user.name, style: const TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: isDark ? AppColors.cardGradientDark : AppColors.primaryGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: Center(
                  child: Hero(
                    tag: 'user-avatar-${user.id}',
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: CachedNetworkImage(
                        imageUrl: user.avatarUrl,
                        imageBuilder: (ctx, img) => CircleAvatar(radius: 48, backgroundImage: img),
                        placeholder: (ctx, url) => Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.white)),
                        errorWidget: (ctx, url, err) => Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.white)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Center(child: Chip(avatar: Icon(Icons.alternate_email, size: 16, color: theme.colorScheme.primary), label: Text('@${user.username}'))),
                const SizedBox(height: 24),
                Text('Contact Information', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user.email),
                _InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: user.phone),
                _InfoRow(icon: Icons.language, label: 'Website', value: user.website),
                const SizedBox(height: 24),
                Text('Address', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                _InfoRow(icon: Icons.location_on_outlined, label: 'Street', value: user.address.fullAddress),
                _InfoRow(icon: Icons.map_outlined, label: 'Coordinates', value: 'Lat: ${user.address.geo.lat}, Lng: ${user.address.geo.lng}'),
                const SizedBox(height: 24),
                Text('Company', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(width: 40, height: 40, decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.business, color: theme.colorScheme.primary)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(user.company.name, style: theme.textTheme.titleLarge)),
                      ]),
                      const SizedBox(height: 12),
                      Text('"${user.company.catchPhrase}"', style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: isDark ? AppColors.darkSubtext : AppColors.lightSubtext)),
                      const SizedBox(height: 8),
                      Text(user.company.bs, style: theme.textTheme.bodySmall),
                    ]),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.bodyMedium),
        ])),
      ]),
    );
  }
}
