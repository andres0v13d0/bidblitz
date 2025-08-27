import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:splashscreen/splashscreen.dart';
import 'interfaz.dart';

class pantallaInicio extends StatefulWidget {
  const pantallaInicio({super.key});

  @override
  State<pantallaInicio> createState() => _pantallaInicioState();
}

class _pantallaInicioState extends State<pantallaInicio> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false, home: SplashScreenWidget());
  }
}

class SplashScreenWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      seconds: 4,
      navigateAfterSeconds: interfazPrincipal(),
      backgroundColor: Color(0xFF2096F3),
      image: Image.asset('assets/bidblitz.png', fit: BoxFit.fitHeight),
      photoSize: 250,
      useLoader: false,
    );
  }
}
