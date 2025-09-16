import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:stripe_example/SaveCardScreen.dart';

import 'CustomCardScreen.dart';

void main() {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    Stripe.publishableKey = "pk_test_51ReEPUP8293dcn9TbVT3awS4gKgMlK4jY9cQLWNuWXRuQu0zCMF4r3xC6CERuE0715PZlMorxUKIcgv6haXXj8Ar001lUaFYFV";
    Stripe.instance.applySettings();

    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SaveCardScreen(),
      //home: CustomCardFormScreen(),
    );
  }
}
