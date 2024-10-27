import 'package:bloc/bloc.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/home/home.dart';
import 'package:meta/meta.dart';

part 'home_bloc_event.dart';
part 'home_bloc_state.dart';

class HomeBloc extends Bloc<HomeBlocEvent, HomeBlocState> {
  HomeBloc() : super(FeedsLoading()) {
    on<LoadFeedsEvent>((event, emit) {
       MediaItem(type: 'image', url: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQIvDSyUlKYxnMfDsbjThy_08jzqhIYiw18qA&s', description: 'This is an image');
        MediaItem(type: 'video', url: 'https://www.youtube.com/watch?v=vDXkpJw16os', description: 'This is a video');
        MediaItem(type: 'image', url: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQIvDSyUlKYxnMfDsbjThy_08jzqhIYiw18qA&s', description: 'Another image');
    });
  }
}
