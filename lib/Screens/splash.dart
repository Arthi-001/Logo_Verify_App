import 'dart:async';

import 'package:flutter/material.dart';
import 'package:logo_verify/Screens/home.dart';


class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    goToOnboarding();
  }

  void goToOnboarding() {
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body:Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.blueAccent, 
          Color.fromARGB(255, 3, 1, 104), 
        ], )),
        child: Column(mainAxisAlignment: .center,
          children: [Icon(Icons.verified_outlined,size: 100,color: Colors.white,),
            Text(
              "LogoVerify",
              style: TextStyle(
                color: Colors.white,
                fontSize: 45,
                fontWeight: FontWeight.bold,
              ),textAlign: TextAlign.center,
            ),
          ],
        ),
      )
    );
  }
}




