import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle getRegularTextStyle({
  double? fontSize,
  Color fontColor = Colors.white,
  FontWeight fontWeight = FontWeight.normal,
}) {
  return GoogleFonts.poppins(
    fontSize: fontSize??15,
    color: fontColor,
    fontWeight: fontWeight,
  );
}

TextStyle getCustomTitleText({
 double? fontSize,
  Color fontColor = Colors.white,
  FontWeight fontWeight = FontWeight.bold,
}){
  return GoogleFonts.stoke(fontSize: fontSize??41,color: fontColor,fontWeight: fontWeight);
}