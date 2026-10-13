import 'package:flutter/material.dart';
import '../cores.dart';

class Bolinhas extends StatelessWidget {
  final int total;
  final int atual;
  const Bolinhas({super.key, required this.total, required this.atual});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == atual ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == atual ? Cores.acento : Cores.linhaForte,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}