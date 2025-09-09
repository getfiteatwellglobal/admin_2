import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gitfit_admin/healthkit/trackHealth.dart';
import 'package:gitfit_admin/judge/fitness/user/display_challenges_to_usres.dart';
import 'package:gitfit_admin/providers/authprovider.dart';
import 'package:gitfit_admin/restaurants/restaurants_screen.dart';
import 'package:gitfit_admin/user%20tasks/to_do_list_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../comingsoon/recipes_screen.dart';
import '../../../user tasks/notification.dart';
import '../auth/auth_provider.dart';
import '../classses/Class.dart';
import '../dashboard/dashboard_provider.dart';
import '../tornaments/tornaments.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final authProvider = Provider.of<FireAuthProvider>(context);
    final bool isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      drawer: isSmallScreen ? Drawer(child: buildSidebar(context)) : null,
      body: authProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
        children: [
          if (!isSmallScreen) buildSidebar(context),
          Expanded(
            flex: 5,
            child: Container(
              color: Colors.grey[100],
              child: Column(
                children: [
                  _buildHeader(isSmallScreen, context),
                  const Expanded(
                    child: ActivityTrackingScreen(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSidebar(BuildContext context) {
    return Container(
      width: 200,
      color: Colors.blue.shade50,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          _buildBranding(),
          ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: const Text('Recipes'),
            onTap: () {
              Navigator.pushNamed(context, '/recipes');
            },
          ),
          ListTile(
            leading: const Icon(Icons.tour_outlined),
            title: const Text('Tournaments'),
            onTap: () {
              Navigator.pushNamed(context, '/tournaments');
            },
          ),
          ListTile(
            leading: const Icon(Icons.how_to_vote),
            title: const Text('Polls'),
            onTap: () {
              Navigator.pushNamed(context, '/polls');
            },
          ),
          ListTile(
            leading: const Icon(Icons.task_alt),
            title: const Text('Tasks'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ToDoListScreen(userId: FirebaseAuth.instance.currentUser!.uid)));
            },
          ),
          ListTile(
            leading: const Icon(Icons.group),
            title: const Text('Groups'),
            onTap: () {
              Navigator.pushNamed(context, '/groups');
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.emoji_food_beverage),
            title: const Text('Restaurant'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantsScreen()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              final authProvider = Provider.of<FireAuthProvider>(context, listen: false);
              await authProvider.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBranding() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.admin_panel_settings,
                size: 32, color: Colors.blue.shade700),
          ),
          const SizedBox(height: 12),
          Text(
            "GetFit User",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isSmallScreen, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isSmallScreen)
            Builder(builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },),
          const SizedBox(width: 10,),
          Text(
            "Dashboard",
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(onPressed: (){
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => NotificationScreen(userId: FirebaseAuth.instance.currentUser!.uid)));
          }, icon: Icon(Icons.notifications,color: Colors.black,))
        ],
      ),
    );
  }
}
