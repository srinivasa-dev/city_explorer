import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../model/post_model.dart';

/// Repository for posts — fetches from API with pagination and create support.
class PostRepository {
  final ApiClient _apiClient;

  PostRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Fetches posts with pagination support.
  Future<List<Post>> getPosts({int start = 0, int limit = 10}) async {
    final result = await _apiClient.get(
      '${AppConstants.jsonPlaceholderBaseUrl}/posts?_start=$start&_limit=$limit',
    );

    if (result.isSuccess) {
      return (result.data as List)
          .map((json) => Post.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception(result.error ?? 'Failed to fetch posts');
  }

  /// Fetches all posts (used for filtering by userId).
  Future<List<Post>> getPostsByUserId(int userId) async {
    final result = await _apiClient.get(
      '${AppConstants.jsonPlaceholderBaseUrl}/posts?userId=$userId',
    );

    if (result.isSuccess) {
      return (result.data as List)
          .map((json) => Post.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception(result.error ?? 'Failed to fetch user posts');
  }

  /// Fetches a single post by ID.
  Future<Post> getPostById(int id) async {
    final result = await _apiClient.get(
      '${AppConstants.jsonPlaceholderBaseUrl}/posts/$id',
    );

    if (result.isSuccess) {
      return Post.fromJson(result.data as Map<String, dynamic>);
    }

    throw Exception(result.error ?? 'Failed to fetch post');
  }

  /// Fetches comments for a post.
  Future<List<Comment>> getComments(int postId) async {
    final result = await _apiClient.get(
      '${AppConstants.jsonPlaceholderBaseUrl}/posts/$postId/comments',
    );

    if (result.isSuccess) {
      return (result.data as List)
          .map((json) => Comment.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception(result.error ?? 'Failed to fetch comments');
  }

  /// Creates a new post (JSONPlaceholder simulates this).
  Future<Post> createPost({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    final result = await _apiClient.post(
      '${AppConstants.jsonPlaceholderBaseUrl}/posts',
      body: {
        'title': title,
        'body': body,
        'userId': userId,
      },
    );

    if (result.isSuccess) {
      return Post.fromJson(result.data as Map<String, dynamic>);
    }

    throw Exception(result.error ?? 'Failed to create post');
  }
}
