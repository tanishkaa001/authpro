import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils.dart';
import 'admin_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService.instance;
  late Future<String> _role = _auth.getRole(refresh: true);

  void _refreshRole() =>
      setState(() => _role = _auth.getRole(refresh: true));

  Future<void> _logout() async {
    if (await confirm(context, 'Logout', 'Do you want to log out?',
        yes: 'Logout')) {
      await _auth.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _logout();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home'),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back), onPressed: _logout),
        ),
        body: StreamBuilder<User?>(
          stream: _auth.authChanges,
          builder: (context, snap) {
            final u = snap.data ?? _auth.user;
            if (u == null) return const SizedBox();
            final providers = u.providerData.map((p) => p.providerId).join(', ');
            return ListView(padding: const EdgeInsets.all(20), children: [
              Text('Name: ${u.displayName ?? "-"}'),
              Text('Email: ${u.email ?? "-"}'),
              Text('Phone: ${u.phoneNumber ?? "-"}'),
              Text('Email verified: ${u.emailVerified}'),
              Text('Login methods: ${providers.isEmpty ? "-" : providers}'),
              Text('UID: ${u.uid}'),
              const SizedBox(height: 8),
              FutureBuilder<String>(
                future: _role,
                builder: (context, rs) {
                  if (!rs.hasData) return const Text('Role: loading...');
                  final role = rs.data!;
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Role: $role',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (role == 'admin')
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: FilledButton.icon(
                              icon: const Icon(Icons.admin_panel_settings),
                              label: const Text('Admin panel'),
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AdminScreen())),
                            ),
                          ),
                      ]);
                },
              ),
              const Divider(height: 32),
              OutlinedButton.icon(
                icon: const Icon(Icons.person),
                label: const Text('My profile'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen())),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh role'),
                onPressed: _refreshRole,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                onPressed: _logout,
              ),
            ]);
          },
        ),
      ),
    );
  }
}