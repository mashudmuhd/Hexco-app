import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.buttonText, required this.onPressed});
  
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: double.infinity, 
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16), 
          ),
          child: Text(
            buttonText,
            style: GoogleFonts.poppins(
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
