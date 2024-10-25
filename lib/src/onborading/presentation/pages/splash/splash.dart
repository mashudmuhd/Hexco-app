import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/onborading/presentation/pages/get_started/get_started.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
  redirect();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    body:   Container(
        decoration:const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.greadientBgTop,  
              AppColors.greadientBgBottom,
            ],
            begin: Alignment.topLeft, 
            end: Alignment.bottomRight,
          ),
        ),
      child: Center(
        child: Text("HEXCO",style: GoogleFonts.stoke(fontSize: 24, fontWeight: FontWeight.bold),
      ),),));
  }

  Future<void>redirect()async{
    await Future.delayed(const Duration(seconds: 2));
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (BuildContext context)=>const GetStartedPage()));
  }
}