import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widget/healthkitdata/dietinfo.dart';
import 'add_pantry_screen.dart';

final List<Map<String, dynamic>> Ingredients = ingredients;

class MyPantryScreen extends StatefulWidget {
  const MyPantryScreen({super.key});

  @override
  State<MyPantryScreen> createState() => _MyPantryScreenState();
}

class _MyPantryScreenState extends State<MyPantryScreen> {
  String _searchQuery = '';
  final userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Pantry', style: TextStyle(fontSize: 24),overflow: TextOverflow.ellipsis,),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AddPantryScreen()));
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.grey,
                ),
                child: const Text('Add Pantry'),
              ),
            )
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(120),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      contentPadding: const EdgeInsets.all(8),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value.toLowerCase());
                    },
                  ),
                ),
                const TabBar(
                  tabs: [
                    Tab(text: 'Suggested'),
                    Tab(text: 'Available'),
                    Tab(text: 'Trash'),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            buildSuggestedTab(),
            buildAvailableTab(false),
            buildAvailableTab(true),
          ],
        ),
      ),
    );
  }

  Widget buildSuggestedTab() {
    final filtered = ingredients.where((item) {
      final name = item['name']?.toLowerCase() ?? '';
      return _searchQuery.isEmpty || name.contains(_searchQuery);
    }).toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('No matching suggestions.'));
    }

    // Optional: Group by category
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (var item in filtered) {
      final category = item['category'] ?? 'Others';
      grouped.putIfAbsent(category, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 6),
            ...entry.value.map((item) => Card(
              child: ListTile(
                title: Text(item['name']),
                subtitle: Text('Serving: ${item['quantity']}'),
              ),
            )),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }

  Widget buildAvailableTab(bool isTrash) {
    if (userId == null) return const Center(child: Text('User not logged in'));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('my_pantry')
          .where('userId', isEqualTo: userId)
          .where('isDeleted', isEqualTo: isTrash)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
          return const Center(child: Text('No pantry items found.'));

        final filteredDocs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          return _searchQuery.isEmpty || name.contains(_searchQuery);
        }).toList();

        if (filteredDocs.isEmpty) return const Center(child: Text('No matching items.'));

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final doc = filteredDocs[index];
            final data = doc.data() as Map<String, dynamic>;

            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(data['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Serving: ${data['quantity'] ?? '-'}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (data['expiry'] != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Text(data['expiry'], style: TextStyle(color: Colors.grey[600])),
                      ),
                    IconButton(
                      icon: Icon(isTrash ? Icons.restore : Icons.delete, color: isTrash ? Colors.green : Colors.red),
                      onPressed: () {
                        FirebaseFirestore.instance
                            .collection('my_pantry')
                            .doc(doc.id)
                            .update({'isDeleted': !isTrash});
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
