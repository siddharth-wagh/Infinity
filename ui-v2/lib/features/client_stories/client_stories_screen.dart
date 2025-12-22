import 'package:flutter/material.dart';

class ClientStoriesScreen extends StatefulWidget {
  final String? clientId;

  const ClientStoriesScreen({super.key, this.clientId});

  @override
  State<ClientStoriesScreen> createState() => _ClientStoriesScreenState();
}

class _ClientStoriesScreenState extends State<ClientStoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Stories'),
      ),
      body: Center(
        child: Text(
          widget.clientId != null 
            ? 'Client Stories Screen - Client ID: ${widget.clientId}'
            : 'Client Stories Screen',
        ),
      ),
    );
  }
}
