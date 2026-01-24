import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/src/user_profile/presentation/bloc/profile_cubit.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';

class UserProfile extends StatelessWidget {
  final String userId;
  const UserProfile({required this.userId, super.key});

  @override
  Widget build(BuildContext context) {
    print("From profilr$userId");
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 100, left: 16, right: 16),
        child: BlocProvider(
          create: (context) => ProfileCubit()..getProfile(userId),
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state is ProfileLoading) {
                return const LottieLoading();
              } else if (state is ProfileError) {
                return Center(child: Text(state.message));
              } else if (state is ProfileLoaded) {
                return Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          child: Icon(Icons.person_2_outlined),
                        ),
                        const SizedBox(width: 20),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.profile.fullName,
                              style: getCustomTitleText(fontSize: 20),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            InkWell(
                                onTap: () {
                                  context.push(
                                    '/chat-screen',
                                    extra: {
                                      'receiverId': state.profile.uid,
                                      'receiverName': state.profile.fullName,
                                      'receiverProfile': '',
                                    },
                                  );
                                },
                                child: const Icon(
                                  Icons.chat_bubble_outline,
                                  color: Colors.white,
                                ))
                          ],
                        )
                      ],
                    ),
                  ],
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
