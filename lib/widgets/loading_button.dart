import 'package:flutter/material.dart';

class LoadingButton extends StatelessWidget {
  final bool isLoading;
  final String text;
  final VoidCallback onPressed;
  final Color? color;

  const LoadingButton({super.key, required this.isLoading, required this.text, required this.onPressed, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(backgroundColor: color ?? Colors.blue, shape: RoundedRectangleBorder(b borderRadius: BorderRadius.circular(8))),
      child: isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(text),
    ),
    );
  }
}