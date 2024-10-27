part of 'bottom_nav_bloc.dart';

abstract class BottomNavBarState {
  final int selectedIndex;
  const BottomNavBarState(this.selectedIndex);
}

class BottomNavBarInitial extends BottomNavBarState {
  BottomNavBarInitial() : super(0); 
}

class BottomNavBarSelected extends BottomNavBarState {
  BottomNavBarSelected(super.selectedIndex);
}

