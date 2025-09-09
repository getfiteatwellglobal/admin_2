import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gitfit_admin/model/tornaments.dart';
import 'package:google_fonts/google_fonts.dart';

class Tornaments extends StatefulWidget {
  const Tornaments({super.key});

  @override
  State<Tornaments> createState() => _TornamentsState();
}

class _TornamentsState extends State<Tornaments> with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  late TabController _tabController; // Add TabController

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // Initialize TabController for 3 tabs
  }

  @override
  void dispose() {
    _tabController.dispose(); // Dispose controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Winners'),
              Tab(text: 'Losers'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTornamentGrid(), // Display All tournaments
                _buildWinnersList(),     // Display Winners
                _buildLosersList(),      // Display Losers
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: Text(
        "Tornaments Collection",
        style: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      automaticallyImplyLeading: false,
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search tornaments..',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildTornamentGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('events').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error.toString());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        final tornaments = _filterTornaments(snapshot);

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _calculateCrossAxisCount(context),
            childAspectRatio: 0.8,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemCount: tornaments.length,
          itemBuilder: (context, index) {
            return TornamentCard(
              tornament: tornaments[index]!,
              onDelete: () => _deleteTornament(tornaments[index]!.id),
              onTap: () => _showTornamentDetails(context, tornaments[index]!),
            ).animate()
              .fadeIn(delay: Duration(milliseconds: 50 * index))
              .slideY(begin: 0.2, end: 0);
          },
        );
      },
    );
  }

  List<TornamentsModel?> _filterTornaments(AsyncSnapshot<QuerySnapshot> snapshot) {
    return snapshot.data!.docs.map((doc) {
      try {
        final tornament = TornamentsModel.fromFirestore(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );

        // Filter based on search query
        if (_searchQuery.isEmpty ||
            tornament.battleName.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return tornament;
        }
      } catch (e) {
        log('Error parsing tornament: $e');
      }
      return null;
    }).where((tornament) => tornament != null).toList();
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 3;
    if (width > 600) return 2;
    return 1;
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $error', style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {});
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No tornaments found',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Add some tornaments to get started'
                : 'Try adjusting your search',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTornament(String id) async {
    try {
      await FirebaseFirestore.instance.collection('events').doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tornament deleted successfully')),
      );
    } catch (e) {
      log('Error deleting tornament: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete tornament')),
      );
    }
  }

  void _showTornamentDetails(BuildContext context, TornamentsModel tornament) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(tornament.battleName),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start Time: ${tornament.startTime}'),
                  Text('End Time: ${tornament.endTime}'),
                  Text('Creator ID: ${tornament.creatorId}'),
                  Text('Event ID: ${tornament.eventId}'),
                  Text('Judge Passcode: ${tornament.judgePasscode}'),
                  Text('Correct Answer: ${tornament.correctAnswer}'),
                  const SizedBox(height: 16),
                  const Text('Participants:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...tornament.participants.map((participant) {
                    return Text('- ${participant['firstName']} ${participant['lastName']} (${participant['email']})');
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWinnersList() {
    // Replace with actual winners data
    List<String> winners = ['Winner 1', 'Winner 2'];
    return ListView.builder(
      itemCount: winners.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(winners[index]),
        );
      },
    );
  }

  Widget _buildLosersList() {
    // Replace with actual losers data
    List<String> losers = ['Loser 1', 'Loser 2'];
    return ListView.builder(
      itemCount: losers.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(losers[index]),
        );
      },
    );
  }
}

class TornamentCard extends StatelessWidget {
  final TornamentsModel tornament;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const TornamentCard({super.key, required this.tornament, required this.onDelete, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap, // Add onTap to show details
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(),
            _buildContent(),
            _buildDeleteIcon(),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: CachedNetworkImage(
          imageUrl: tornament.firstImageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[200],
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (context, url, error) {
            log('Image loading error: $error for URL: $url');
            return Container(
              color: Colors.grey[200],
              child: const Center(
                child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tornament.battleName,
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            'Participants: ${tornament.participants.length}',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          Text(
            'Start Time: ${tornament.startTime}',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteIcon() {
    return IconButton(
      icon: const Icon(Icons.delete, color: Colors.red),
      onPressed: onDelete,
      tooltip: 'Delete this tornament',
    );
  }
}