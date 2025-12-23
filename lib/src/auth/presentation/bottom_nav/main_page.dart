import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/bloc/bottom_nav_bloc.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/add_post.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/home/home.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/message.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/profile.dart';
import 'package:hexco_app/src/skills/presentation/pages/search_page.dart';

class MainPage extends StatelessWidget {
  final List<Widget> _pages = const [
    HomePage(),
    MessagePage(),
    AddPostPage(),
    SearchPage(),
    ProfilePage()
  ];

  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BottomNavBarBloc(),
      child: Scaffold(
        body: _buildBody(),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<BottomNavBarBloc, BottomNavBarState>(
      builder: (context, state) => _pages[state.selectedIndex],
    );
  }

  Widget _buildBottomNavigationBar() {
    return BlocBuilder<BottomNavBarBloc, BottomNavBarState>(
      builder: (context, state) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20.0),
            topRight: Radius.circular(20.0),
          ),
          child: BottomNavigationBar(
            iconSize: 30,
            backgroundColor: AppColors.bottomBarColor,
            selectedItemColor: Colors.white,
            unselectedItemColor: AppColors.primaryColor,
            currentIndex: state.selectedIndex,
            type: BottomNavigationBarType.fixed,
            onTap: (index) =>
                context.read<BottomNavBarBloc>().add(SelectTab(index)),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
              BottomNavigationBarItem(icon: Icon(Icons.message), label: ''),
              BottomNavigationBarItem(icon: Icon(Icons.add), label: ''),
              BottomNavigationBarItem(icon: Icon(Icons.star), label: ''),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
            ],
          ),
        );
      },
    );
  }
}
