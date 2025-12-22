import 'package:flutter/material.dart';

class SmartWhatsAppScreen extends StatefulWidget {
  const SmartWhatsAppScreen({super.key});

  @override
  State<SmartWhatsAppScreen> createState() => _SmartWhatsAppScreenState();
}

class _SmartWhatsAppScreenState extends State<SmartWhatsAppScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart WhatsApp'),
      ),
      body: const Center(
        child: Text('Smart WhatsApp Screen'),
      ),
    );
  }
}
