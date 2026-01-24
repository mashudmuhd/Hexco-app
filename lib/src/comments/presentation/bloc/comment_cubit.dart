import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/use_case/comment_usecases.dart';

abstract class CommentState extends Equatable {
  const CommentState();
  @override
  List<Object?> get props => [];
}

class CommentInitial extends CommentState {}

class CommentLoading extends CommentState {}

class CommentLoaded extends CommentState {
  final List<CommentEntity> comments;
  const CommentLoaded(this.comments);
  @override
  List<Object?> get props => [comments];
}

class CommentError extends CommentState {
  final String message;
  const CommentError(this.message);
  @override
  List<Object?> get props => [message];
}

class CommentCubit extends Cubit<CommentState> {
  final GetCommentsUseCase getCommentsUseCase;
  final AddCommentUseCase addCommentUseCase;
  StreamSubscription? _commentsSubscription;

  CommentCubit({
    required this.getCommentsUseCase,
    required this.addCommentUseCase,
  }) : super(CommentInitial());

  void loadComments(String postId) {
    emit(CommentLoading());
    _commentsSubscription?.cancel();
    _commentsSubscription = getCommentsUseCase(postId).listen((result) {
      result.fold(
        (failure) => emit(CommentError(failure.message)),
        (comments) => emit(CommentLoaded(comments)),
      );
    });
  }

  Future<void> addComment(CommentEntity comment) async {
    try {
      debugPrint('CommentCubit: Adding comment for post ${comment.postId}');
      final result = await addCommentUseCase(params: comment);
      result.fold(
        (failure) {
          debugPrint(
              'CommentCubit: Failed to add comment - ${failure.message}');
          emit(CommentError(failure.message));
        },
        (_) {
          debugPrint('CommentCubit: Comment added successfully');
          // List will update automatically via stream
        },
      );
    } catch (e) {
      debugPrint('CommentCubit: Exception adding comment - $e');
      emit(CommentError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _commentsSubscription?.cancel();
    return super.close();
  }
}
