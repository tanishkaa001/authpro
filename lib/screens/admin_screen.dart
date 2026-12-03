import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin panel: all users')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Access denied: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final d = docs[i].data();
              final title = d['name'] ?? d['email'] ?? d['phone'] ?? d['uid'];
              final providers = (d['providers'] as List?)?.join(', ') ?? '-';
              return ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text('$title'),
                subtitle: Text(
                    '${d['email'] ?? "-"}  •  ${d['phone'] ?? "-"}\nProviders: $providers'),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}