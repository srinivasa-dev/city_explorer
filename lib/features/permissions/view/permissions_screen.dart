import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../bloc/permissions_cubit.dart';

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PermissionsCubit(),
      child: const _PermissionsBody(),
    );
  }
}

class _PermissionsBody extends StatelessWidget {
  const _PermissionsBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.permissionsTitle)),
      body: BlocConsumer<PermissionsCubit, PermissionItemState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!), action: SnackBarAction(label: 'Settings', onPressed: () => context.read<PermissionsCubit>().openSettings())),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Permissions', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),

              // Camera
              _PermissionCard(
                icon: Icons.camera_alt,
                title: AppStrings.permissionCamera,
                status: state.cameraStatus,
                color: AppColors.lightPrimary,
                onRequest: () => context.read<PermissionsCubit>().requestCamera(),
                actionLabel: 'Take Photo',
                onAction: () => context.read<PermissionsCubit>().takePhoto(),
                isActionEnabled: state.cameraStatus.isGranted,
              ),
              const SizedBox(height: 12),

              // Location
              _PermissionCard(
                icon: Icons.location_on,
                title: AppStrings.permissionLocation,
                status: state.locationStatus,
                color: AppColors.success,
                onRequest: () => context.read<PermissionsCubit>().requestLocation(),
                actionLabel: 'Get Location',
                onAction: () => context.read<PermissionsCubit>().getCurrentLocation(),
                isActionEnabled: state.locationStatus.isGranted,
              ),
              const SizedBox(height: 12),

              // Photos
              _PermissionCard(
                icon: Icons.photo_library,
                title: AppStrings.permissionPhotos,
                status: state.photosStatus,
                color: AppColors.warning,
                onRequest: () => context.read<PermissionsCubit>().requestPhotos(),
                actionLabel: 'Pick Image',
                onAction: () => context.read<PermissionsCubit>().pickFromGallery(),
                isActionEnabled: true, // Gallery picker handles its own permissions
              ),
              const SizedBox(height: 12),

              // File Storage
              _StorageCard(
                onWrite: () => context.read<PermissionsCubit>().writeTestFile(),
                onRead: () => context.read<PermissionsCubit>().readTestFile(),
              ),

              const SizedBox(height: 24),

              // Results section
              Text('Results', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),

              // Captured image
              if (state.capturedImagePath != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(Icons.image, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text('Captured Image', style: theme.textTheme.titleMedium),
                      ]),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(state.capturedImagePath!), height: 200, width: double.infinity, fit: BoxFit.cover),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Location result
              if (state.locationText != null) Card(
                child: ListTile(
                  leading: Icon(Icons.pin_drop, color: theme.colorScheme.primary),
                  title: const Text('Current Location'),
                  subtitle: Text(state.locationText!),
                ),
              ),
              if (state.locationText != null) const SizedBox(height: 12),

              // File result
              if (state.fileContent != null) Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(Icons.description, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text('File Content', style: theme.textTheme.titleMedium),
                    ]),
                    const SizedBox(height: 8),
                    if (state.savedFilePath != null)
                      Text(state.savedFilePath!, style: theme.textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(8)),
                      child: Text(state.fileContent!, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 32),
            ]),
          );
        },
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final PermissionStatus status;
  final Color color;
  final VoidCallback onRequest;
  final String actionLabel;
  final VoidCallback onAction;
  final bool isActionEnabled;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.status,
    required this.color,
    required this.onRequest,
    required this.actionLabel,
    required this.onAction,
    required this.isActionEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                _StatusBadge(status: status),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: onRequest, child: const Text(AppStrings.permissionRequest))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(onPressed: isActionEnabled ? onAction : null, child: Text(actionLabel))),
          ]),
        ]),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final PermissionStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label;

    if (status.isGranted) {
      bgColor = AppColors.success.withValues(alpha: 0.1);
      textColor = AppColors.success;
      label = AppStrings.permissionGranted;
    } else if (status.isPermanentlyDenied) {
      bgColor = Colors.red.withValues(alpha: 0.1);
      textColor = Colors.red;
      label = 'Permanently Denied';
    } else if (status.isDenied) {
      bgColor = AppColors.warning.withValues(alpha: 0.1);
      textColor = AppColors.warning;
      label = AppStrings.permissionDenied;
    } else {
      bgColor = Colors.grey.withValues(alpha: 0.1);
      textColor = Colors.grey;
      label = AppStrings.permissionNotRequested;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}

class _StorageCard extends StatelessWidget {
  final VoidCallback onWrite;
  final VoidCallback onRead;
  const _StorageCard({required this.onWrite, required this.onRead});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: const Color(0xFF7B1FA2).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.folder, color: Color(0xFF7B1FA2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppStrings.permissionStorage, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('App Documents', style: theme.textTheme.bodySmall),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: onWrite, icon: const Icon(Icons.edit_note, size: 18), label: const Text('Write File'))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton.icon(onPressed: onRead, icon: const Icon(Icons.file_open, size: 18), label: const Text('Read File'))),
          ]),
        ]),
      ),
    );
  }
}
