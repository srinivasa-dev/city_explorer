import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/post_model.dart';
import '../repository/post_repository.dart';

// ── Events ──
abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}

class LoadPosts extends PostEvent {}

class LoadMorePosts extends PostEvent {}

class LoadPostDetail extends PostEvent {
  final int postId;
  const LoadPostDetail(this.postId);

  @override
  List<Object?> get props => [postId];
}

class CreatePostEvent extends PostEvent {
  final String title;
  final String body;
  const CreatePostEvent({required this.title, required this.body});

  @override
  List<Object?> get props => [title, body];
}

class FilterPostsByUser extends PostEvent {
  final int? userId;
  const FilterPostsByUser(this.userId);

  @override
  List<Object?> get props => [userId];
}

// ── States ──
abstract class PostState extends Equatable {
  const PostState();

  @override
  List<Object?> get props => [];
}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostListLoaded extends PostState {
  final List<Post> posts;
  final bool hasMore;
  final bool isLoadingMore;
  final int? filterUserId;

  const PostListLoaded({
    required this.posts,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.filterUserId,
  });

  PostListLoaded copyWith({
    List<Post>? posts,
    bool? hasMore,
    bool? isLoadingMore,
    int? filterUserId,
  }) {
    return PostListLoaded(
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      filterUserId: filterUserId ?? this.filterUserId,
    );
  }

  @override
  List<Object?> get props => [posts, hasMore, isLoadingMore, filterUserId];
}

class PostDetailLoaded extends PostState {
  final Post post;
  final List<Comment> comments;

  const PostDetailLoaded({required this.post, required this.comments});

  @override
  List<Object?> get props => [post, comments];
}

class PostCreating extends PostState {}

class PostCreated extends PostState {
  final Post post;
  const PostCreated(this.post);

  @override
  List<Object?> get props => [post];
}

class PostError extends PostState {
  final String message;
  const PostError(this.message);

  @override
  List<Object?> get props => [message];
}

// ── BLoC ──
class PostBloc extends Bloc<PostEvent, PostState> {
  final PostRepository _repository;

  PostBloc({PostRepository? repository})
      : _repository = repository ?? PostRepository(),
        super(PostInitial()) {
    on<LoadPosts>(_onLoadPosts);
    on<LoadMorePosts>(_onLoadMorePosts);
    on<LoadPostDetail>(_onLoadPostDetail);
    on<CreatePostEvent>(_onCreatePost);
    on<FilterPostsByUser>(_onFilterByUser);
  }

  Future<void> _onLoadPosts(LoadPosts event, Emitter<PostState> emit) async {
    emit(PostLoading());
    try {
      final posts = await _repository.getPosts(start: 0, limit: 10);
      emit(PostListLoaded(posts: posts, hasMore: posts.length >= 10));
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  Future<void> _onLoadMorePosts(
      LoadMorePosts event, Emitter<PostState> emit) async {
    if (state is PostListLoaded) {
      final currentState = state as PostListLoaded;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final morePosts = await _repository.getPosts(
          start: currentState.posts.length,
          limit: 10,
        );

        final allPosts = [...currentState.posts, ...morePosts];
        emit(PostListLoaded(
          posts: allPosts,
          hasMore: morePosts.length >= 10,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> _onLoadPostDetail(
      LoadPostDetail event, Emitter<PostState> emit) async {
    emit(PostLoading());
    try {
      final results = await Future.wait([
        _repository.getPostById(event.postId),
        _repository.getComments(event.postId),
      ]);

      emit(PostDetailLoaded(
        post: results[0] as Post,
        comments: results[1] as List<Comment>,
      ));
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  Future<void> _onCreatePost(
      CreatePostEvent event, Emitter<PostState> emit) async {
    // Save current state for optimistic rollback
    final previousState = state;
    emit(PostCreating());

    try {
      final post = await _repository.createPost(
        title: event.title,
        body: event.body,
      );
      emit(PostCreated(post));

      // If we had a list loaded, add the new post optimistically
      if (previousState is PostListLoaded) {
        final updatedPosts = [post, ...previousState.posts];
        emit(PostListLoaded(
          posts: updatedPosts,
          hasMore: previousState.hasMore,
        ));
      }
    } catch (e) {
      emit(PostError(e.toString()));
      // Rollback to previous state
      if (previousState is PostListLoaded) {
        emit(previousState);
      }
    }
  }

  Future<void> _onFilterByUser(
      FilterPostsByUser event, Emitter<PostState> emit) async {
    emit(PostLoading());
    try {
      List<Post> posts;
      if (event.userId != null) {
        posts = await _repository.getPostsByUserId(event.userId!);
      } else {
        posts = await _repository.getPosts(start: 0, limit: 10);
      }
      emit(PostListLoaded(
        posts: posts,
        hasMore: event.userId == null && posts.length >= 10,
        filterUserId: event.userId,
      ));
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }
}
