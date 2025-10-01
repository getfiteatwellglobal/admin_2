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

  bool _isCollapsed = false;
  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<FireAuthProvider>(context, listen: false);
    if (authProvider.currentUser != null) {
      authProvider.fetchUserInfo(authProvider.currentUser!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final authProvider = Provider.of<FireAuthProvider>(context);
    final bool isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      drawer: isSmallScreen ? Drawer(child: buildSidebar(context, authProvider)) : null,
      body: authProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
        children: [
          if (!isSmallScreen) buildSidebar(context, authProvider),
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

  Widget buildSidebar(BuildContext context, FireAuthProvider authProvider) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 600;
    final double expandedWidth = isSmallScreen ? 200 : 260;
    final double collapsedWidth = 75;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 270),
      width: _isCollapsed ? collapsedWidth : expandedWidth,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildBranding(context, authProvider),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(
                    context,
                    icon: Icons.restaurant_menu,
                    title: 'Recipes',
                    routeName: '/recipes',
                    onTap: () => Navigator.pushNamed(context, '/recipes',),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.tour_outlined,
                    title: 'Tournaments',
                    routeName: '/tournaments',
                    onTap: () => Navigator.pushNamed(context, '/tournaments'),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.how_to_vote,
                    title: 'Polls',
                    routeName: '/polls',
                    onTap: () => Navigator.pushNamed(context, '/polls'),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.task_alt,
                    title: 'Tasks',
                    routeName: '/tasks',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ToDoListScreen(userId: FirebaseAuth.instance.currentUser!.uid),
                        settings: const RouteSettings(name: '/tasks'),
                      ),
                    ),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.group,
                    title: 'Groups',
                    routeName: '/groups',
                    onTap: () => Navigator.pushNamed(context, '/groups'),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.person,
                    title: 'Profile',
                    routeName: '/profile',
                    onTap: () => Navigator.pushNamed(context, '/profile'),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.emoji_food_beverage,
                    title: 'Restaurant',
                    routeName: '/restaurant',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RestaurantsScreen(), settings: const RouteSettings(name: '/restaurant')),
                    ),
                  ),
                  Divider(color: Colors.white.withOpacity(0.1), height: 12),
                  _buildDrawerItem(
                    context,
                    icon: Icons.logout,
                    title: 'Logout',
                    onTap: () async {
                      await authProvider.logout();
                      Navigator.pushReplacementNamed(context, '/');
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              child: Row(
                children: [
                  if (!_isCollapsed)
                    Expanded(
                      child: Text(
                        "Get Fit Eat Well",
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ),
                  IconButton(
                    tooltip: _isCollapsed ? "Expand" : "Collapse",
                    onPressed: () {
                      setState(() {
                        _isCollapsed = !_isCollapsed;
                      });
                    },
                    icon: AnimatedRotation(
                      turns: _isCollapsed ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        _isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                        color: Colors.white70,
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        VoidCallback? onTap,
        String? routeName,
      }) {
    final String? currentRoute = ModalRoute.of(context)?.settings.name;
    final bool selected = routeName != null && currentRoute == routeName;

    bool isHovering = false;

    return StatefulBuilder(builder: (context, setInnerState) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setInnerState(() => isHovering = true),
        onExit: (_) => setInnerState(() => isHovering = false),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: _isCollapsed ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? Colors.white12
                  : (isHovering ? Colors.white10.withOpacity(0.2) : Colors.transparent),
              borderRadius: BorderRadius.circular(10),
              border: selected ? Border.all(color: Colors.white10) : null,
            ),
            child: Row(
              children: [
                // icon container
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white10 : Colors.white10.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: selected ? Colors.white : Colors.white70, size: 20),
                ),
                // label (hidden in collapsed mode)
                if (!_isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (selected)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(left: 6),
                      decoration: const BoxDecoration(
                        color: Colors.tealAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildBranding(BuildContext context, FireAuthProvider authProvider) {
    final user = authProvider.users.isNotEmpty ? authProvider.users.first : null;
    final String displayName = user != null ? "${user.firstName} ${user.lastName}" : "User Dashboard";
    final String role = user?.role.isNotEmpty == true ? user!.role : "Member";
    final bool hasPicture = user != null && user.picture.isNotEmpty;

    String _initials() {
      if (user == null) return "U";
      String a = user.firstName.isNotEmpty ? user.firstName[0] : '';
      String b = user.lastName.isNotEmpty ? user.lastName[0] : '';
      return (a + b).toUpperCase();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: _isCollapsed ? 14 : 18),
      child: Row(
        children: [
          Material(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: Colors.white,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: _isCollapsed ? 44 : 64,
                height: _isCollapsed ? 44 : 64,
                color: Colors.white,
                child: hasPicture
                    ? Image.network(
                  user!.picture,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) => Center(child: Text(_initials(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                )
                    : Center(
                  child: Text(
                    _initials(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
                  ),
                ),
              ),
            ),
          ),
          if (!_isCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ]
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
