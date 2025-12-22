import 'package:flutter/material.dart';

class FolioReconciliationScreen extends StatefulWidget {
  const FolioReconciliationScreen({super.key});

  @override
  State<FolioReconciliationScreen> createState() => _FolioReconciliationScreenState();
}

class _FolioReconciliationScreenState extends State<FolioReconciliationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Folio Reconciliation'),
      ),
      body: const Center(
        child: Text('Folio Reconciliation Screen'),
      ),
    );
  }
}
