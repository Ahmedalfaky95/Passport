import 'package:flutter/material.dart';

import '../services/api_service.dart';

class TrackRequestScreen extends StatefulWidget {
  const TrackRequestScreen({super.key});

  @override
  State<TrackRequestScreen> createState() => _TrackRequestScreenState();
}

class _TrackRequestScreenState extends State<TrackRequestScreen> {
  late Future<List<PassportRequest>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.instance.getRequests();
  }

  Future<void> _refresh() async {
    final future = ApiService.instance.getRequests();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MY REQUESTS')),
      body: FutureBuilder<List<PassportRequest>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You have no requests yet.\nApply for a new passport or a renewal from the home screen.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: requests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final r = requests[i];
                final d = r.createdAt;
                return Card(
                  child: ListTile(
                    leading: Icon(r.kind == 'Renewal'
                        ? Icons.autorenew
                        : Icons.person_add),
                    title: Text('Ref: ${r.reference}'),
                    subtitle: Text(
                        '${r.kind} • ${r.center} • ${r.type}\n${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'),
                    isThreeLine: true,
                    trailing: Text(r.status,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary)),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
