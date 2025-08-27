import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'pages/pantalla.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const pantallaInicio());
}
