import 'package:flutter/material.dart';

class GrowthAnalysisScreen extends StatefulWidget {
  const GrowthAnalysisScreen({super.key});

  @override
  State<GrowthAnalysisScreen> createState() => _GrowthAnalysisScreenState();
}

class _GrowthAnalysisScreenState extends State<GrowthAnalysisScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Growth Analysis'),
      ),
      body: const Center(
        child: Text('Growth Analysis Screen'),
      ),
    );
  }
}
