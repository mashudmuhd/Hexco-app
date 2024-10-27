part of 'home_bloc_bloc.dart';

abstract class  HomeBlocState {}

class FeedsLoading extends HomeBlocState {}

class FeedsLoaded extends HomeBlocState{
  final List<MediaItem>feedItems;
  FeedsLoaded(this.feedItems);
}
