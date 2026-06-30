import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/post_model.dart';
import '../../services/database_service.dart';
import 'post_state.dart';

class PostCubit extends Cubit<PostState> {
  PostCubit() : super(PostInitial());

  Future<void> loadPosts() async {
    emit(PostLoading());
    try {
      final posts = await DatabaseService.instance.getPosts();
      emit(PostLoaded(posts));
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  Future<void> addPost(Post post) async {
    try {
      await DatabaseService.instance.insertPost(post);
      await loadPosts();
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }

  Future<void> deletePost(int id) async {
    try {
      await DatabaseService.instance.deletePost(id);
      await loadPosts();
    } catch (e) {
      emit(PostError(e.toString()));
    }
  }
}
