import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const SarafaHisaabApp());
}

class SarafaHisaabApp extends StatelessWidget {
  const SarafaHisaabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sarafa Hisaab',
      theme: ThemeData(colorSchemeSeed: Colors.amber, useMaterial3: true),
      home: const HisaabHomePage(),
    );
  }
}

class HisaabHomePage extends StatefulWidget {
  const HisaabHomePage({super.key});

  @override
  State<HisaabHomePage> createState() => _HisaabHomePageState();
}

class _HisaabHomePageState extends State<HisaabHomePage> {
  final TextEditingController _rateController = TextEditingController(text: '0');
  final TextEditingController _weightController = TextEditingController(text: '0');
  String _lastEntry = 'कोई हिसाब सेव नहीं है';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lastEntry = prefs.getString('last_entry') ?? 'कोई हिसाब सेव नहीं है';
    });
  }

  Future<void> _saveAndShare() async {
    final rate = double.tryParse(_rateController.text.trim()) ?? 0;
    final weight = double.tryParse(_weightController.text.trim()) ?? 0;
    final total = rate * weight;
    final summary =
        'वज़न: ${weight}g | भाव: ₹$rate | कुल: ₹${total.toStringAsFixed(2)}';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_entry', summary);
    setState(() => _lastEntry = summary);
    await Share.share(summary);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sarafa Hisaab App')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'वज़न (ग्राम)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'भाव (प्रति ग्राम ₹)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveAndShare,
              child: const Text('सेव और शेयर करें'),
            ),
            const SizedBox(height: 20),
            Text(_lastEntry),
          ],
        ),
      ),
    );
  }
}
