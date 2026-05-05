import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/app_utils.dart';
import '../bloc/post_bloc.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => PostBloc(),
      child: BlocConsumer<PostBloc, PostState>(
        listener: (context, state) {
          if (state is PostCreated) {
            Navigator.pop(context, state.post);
          }
          if (state is PostError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: theme.colorScheme.error),
            );
          }
        },
        builder: (context, state) {
          final isCreating = state is PostCreating;
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.createPostTitle)),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // Title field
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title', hintText: AppStrings.postTitleHint, prefixIcon: Icon(Icons.title)),
                    validator: (v) => AppUtils.validateRequired(v) ?? AppUtils.validateMinLength(v, 3),
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 100,
                  ),
                  const SizedBox(height: 16),
                  // Body field
                  TextFormField(
                    controller: _bodyController,
                    decoration: const InputDecoration(labelText: 'Content', hintText: AppStrings.postBodyHint, prefixIcon: Icon(Icons.article_outlined), alignLabelWithHint: true),
                    validator: (v) => AppUtils.validateRequired(v) ?? AppUtils.validateMinLength(v, 10),
                    maxLines: 8,
                    minLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 8),
                  // Character count
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _bodyController,
                    builder: (ctx, value, _) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Text('${value.text.length} characters', style: theme.textTheme.labelSmall),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Submit
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isCreating ? null : () {
                        if (_formKey.currentState!.validate()) {
                          context.read<PostBloc>().add(CreatePostEvent(title: _titleController.text.trim(), body: _bodyController.text.trim()));
                        }
                      },
                      icon: isCreating ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                      label: Text(isCreating ? AppStrings.loading : AppStrings.postSubmit),
                    ),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}
