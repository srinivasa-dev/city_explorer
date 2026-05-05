import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../bloc/post_bloc.dart';
import '../model/post_model.dart';

class PostDetailScreen extends StatelessWidget {
  final int postId;
  const PostDetailScreen({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PostBloc()..add(LoadPostDetail(postId)),
      child: const _PostDetailBody(),
    );
  }
}

class _PostDetailBody extends StatelessWidget {
  const _PostDetailBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.postDetailTitle)),
      body: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state is PostLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PostError) {
            return Center(child: Text(state.message));
          }
          if (state is PostDetailLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Post header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: isDark ? AppColors.cardGradientDark : AppColors.cardGradientLight, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 20, backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2), child: Text('${state.post.userId}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('User ${state.post.userId}', style: theme.textTheme.titleMedium),
                        Text('Post #${state.post.id}', style: theme.textTheme.bodySmall),
                      ]),
                    ]),
                    const SizedBox(height: 16),
                    Text(state.post.title, style: theme.textTheme.headlineMedium),
                  ]),
                ),
                const SizedBox(height: 20),
                Text(state.post.body, style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
                const SizedBox(height: 32),
                // Comments
                Row(children: [
                  Text('Comments', style: theme.textTheme.headlineSmall),
                  const SizedBox(width: 8),
                  Chip(label: Text('${state.comments.length}'), padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                ]),
                const SizedBox(height: 16),
                ...state.comments.map((c) => _CommentCard(comment: c)),
              ]),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final Comment comment;
  const _CommentCard({required this.comment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.person_outline, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(comment.email, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary))),
            ]),
            const SizedBox(height: 8),
            Text(comment.name, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(comment.body, style: theme.textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}
