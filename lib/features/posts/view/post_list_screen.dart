import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_strings.dart';
import '../bloc/post_bloc.dart';
import '../model/post_model.dart';
import 'post_detail_screen.dart';
import 'create_post_screen.dart';

class PostListScreen extends StatelessWidget {
  const PostListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PostBloc()..add(LoadPosts()),
      child: const _PostListBody(),
    );
  }
}

class _PostListBody extends StatelessWidget {
  const _PostListBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.postsTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<Post>(
            context,
            MaterialPageRoute(builder: (_) => const CreatePostScreen()),
          );
          if (result != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.postCreated)),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state is PostLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PostError) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text(state.message, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton.icon(onPressed: () => context.read<PostBloc>().add(LoadPosts()), icon: const Icon(Icons.refresh), label: const Text(AppStrings.retry)),
              ]),
            );
          }
          if (state is PostListLoaded) {
            return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollEndNotification && notification.metrics.extentAfter < 200) {
                  context.read<PostBloc>().add(LoadMorePosts());
                }
                return false;
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.posts.length + (state.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == state.posts.length) {
                    return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
                  }
                  return _PostCard(post: state.posts[index]);
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Post post;
  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)));
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 16, backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1), child: Text('${post.userId}', style: TextStyle(color: theme.colorScheme.primary, fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Text('User ${post.userId}', style: theme.textTheme.bodySmall),
                const Spacer(),
                Text('#${post.id}', style: theme.textTheme.labelSmall),
              ]),
              const SizedBox(height: 12),
              Text(post.title, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text(post.body, style: theme.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.comment_outlined, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                const SizedBox(width: 4),
                Text('View comments', style: theme.textTheme.labelSmall),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
