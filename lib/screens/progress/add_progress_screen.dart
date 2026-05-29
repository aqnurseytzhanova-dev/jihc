import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/progress_provider.dart';
import '../../widgets/state_widgets.dart';

class AddProgressScreen extends StatefulWidget {
  const AddProgressScreen({super.key});

  @override
  State<AddProgressScreen> createState() => _AddProgressScreenState();
}

class _AddProgressScreenState extends State<AddProgressScreen> {
  final title = TextEditingController();
  final subject = TextEditingController();
  double minutes = 45;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProgressProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Add Session')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ErrorBanner(provider.error),
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Session title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: subject,
            decoration: const InputDecoration(labelText: 'Subject'),
          ),
          const SizedBox(height: 18),
          Text('Minutes: ${minutes.round()}'),
          Slider(
            value: minutes,
            min: 15,
            max: 180,
            divisions: 11,
            label: '${minutes.round()}m',
            onChanged: (value) => setState(() => minutes = value),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: provider.isLoading
                ? null
                : () async {
                    final uid = FirebaseAuth.instance.currentUser!.uid;
                    final ok = await provider.addSession(
                      uid: uid,
                      title: title.text,
                      subject: subject.text,
                      minutes: minutes.round(),
                    );
                    if (ok && context.mounted) Navigator.pop(context);
                  },
            child: const Text('Save Session'),
          ),
        ],
      ),
    );
  }
}
