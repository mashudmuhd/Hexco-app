import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/bloc/bottom_nav_bloc.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/add_post.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/home/home.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/message.dart';
import 'package:hexco_app/src/auth/presentation/bottom_nav/pages/profile.dart';
import 'package:hexco_app/src/skills/presentation/pages/search_page.dart';

import 'package:hexco_app/common/widgets/connectivity_indicator.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/notifications/notification_service.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final List<Widget> _pages = const [
    HomePage(),
    MessagePage(),
    AddPostPage(),
    SearchPage(),
    ProfilePage()
  ];

  late BottomNavBarBloc _navBarBloc;

  @override
  void initState() {
    super.initState();
    _navBarBloc = BottomNavBarBloc();
    // Request notification permissions after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      sl<NotificationService>().requestPermission();
    });
  }

  @override
  void dispose() {
    _navBarBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: BlocProvider.value(
        value: _navBarBloc,
        child: Scaffold(
          extendBody: true, // Allow body to extend behind the navbar
          body: _buildBody(),
          bottomNavigationBar: _buildBottomNavigationBar(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<BottomNavBarBloc, BottomNavBarState>(
      builder: (context, state) {
        return Column(
          children: [
            const ConnectivityIndicator(),
            Expanded(
              child: IndexedStack(
                index: state.selectedIndex,
                children: _pages,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavigationBar() {
    return BlocBuilder<BottomNavBarBloc, BottomNavBarState>(
      builder: (context, state) {
        final bottomPadding = MediaQuery.of(context).padding.bottom;
        return Padding(
          padding:
              EdgeInsets.only(bottom: bottomPadding > 0 ? bottomPadding : 15),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.bottomBarColor.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        offset: const Offset(0, 10),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(context, Icons.home_rounded,
                          Icons.home_outlined, 0, state.selectedIndex),
                      _buildNavItem(
                          context,
                          Icons.chat_bubble_rounded,
                          Icons.chat_bubble_outline_rounded,
                          1,
                          state.selectedIndex),

                      // Center Floating Button
                      _buildCenterIcon(context, 2, state.selectedIndex),

                      _buildNavItem(context, Icons.star_rounded,
                          Icons.star_outline_rounded, 3, state.selectedIndex),
                      _buildNavItem(context, Icons.person_rounded,
                          Icons.person_outline_rounded, 4, state.selectedIndex),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(BuildContext context, IconData activeIcon,
      IconData inactiveIcon, int index, int currentIndex) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => context.read<BottomNavBarBloc>().add(SelectTab(index)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              isSelected ? Colors.white.withOpacity(0.15) : Colors.transparent,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Colors.white.withOpacity(0.1)
                  : Colors.transparent,
              blurRadius: isSelected ? 10 : 0,
              spreadRadius: isSelected ? 2 : 0,
            )
          ],
        ),
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
          size: 26,
        ),
      ),
    );
  }

  Widget _buildCenterIcon(BuildContext context, int index, int currentIndex) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () {
        context.read<BottomNavBarBloc>().add(SelectTab(index));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [Colors.white, Colors.white.withOpacity(0.9)]
                : [
                    AppColors.primaryColor,
                    const Color(0xFF9C27B0),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Colors.white.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.4),
              blurRadius: isSelected ? 15 : 10,
              spreadRadius: 1,
              offset: isSelected ? const Offset(0, 6) : const Offset(0, 4),
            ),
          ],
        ),
        transform: Matrix4.identity()..translate(0.0, isSelected ? -8.0 : 0.0),
        child: Icon(
          Icons.add_rounded,
          color: isSelected ? AppColors.primaryColor : Colors.white,
          size: 32,
        ),
      ),
    );
  }
}
