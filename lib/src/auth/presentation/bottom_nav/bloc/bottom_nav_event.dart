part of 'bottom_nav_bloc.dart';

abstract class BottomNavBarEvent {}

class SelectTab extends BottomNavBarEvent {
  final int index;
  
  SelectTab(this.index);
}

