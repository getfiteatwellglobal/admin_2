import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:gitfit_admin/presentation/super_admin/Workers_working_hours/admin_dashboard.dart';
import 'package:gitfit_admin/presentation/super_admin/admin_create_meals/admin_create_meal_plan_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/auth/auth_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/classses/Class.dart';
import 'package:gitfit_admin/presentation/super_admin/coupons/create_coupon_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/create_challenge/challenge_admin_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/dashboard/dashboard_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/groups/admin_groups_home_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_page.dart';
import 'package:gitfit_admin/presentation/super_admin/tornaments/tornaments.dart';
import 'package:gitfit_admin/presentation/super_admin/workout%20plan/admin_create_workout_screen.dart';
import 'package:gitfit_admin/providers/authprovider.dart';
import 'package:gitfit_admin/task/superadmin_completed_task_screen.dart';
import 'package:gitfit_admin/upload_data/display_data.dart';
import 'package:gitfit_admin/upload_data/upload_group_data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../insurance/admin_insurance_screen.dart';
import '../journeys/journey_provider.dart';
import '../journeys/journeys_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final authProvider = Provider.of<FireAuthProvider>(context);

    if (dashboardProvider.isUserScreen && dashboardProvider.users.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dashboardProvider.listenToUsers();
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobileOrTablet = constraints.maxWidth < 1024;

        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          drawer: isMobileOrTablet
              ? Drawer(
                  child: _buildSidebar(context, dashboardProvider, authProvider,
                      isMobileOrTablet))
              : null,
          appBar: isMobileOrTablet
              ? AppBar(
                  title: Text(_getHeaderTitle(dashboardProvider)),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 1,
                )
              : null,
          body: isMobileOrTablet
              ? Column(
                  children: [
                    _buildHeader(context, dashboardProvider),
                    Expanded(
                      child: dashboardProvider
                          .screens[dashboardProvider.selectScreenIndex]
                          .animate()
                          .fadeIn(duration: const Duration(milliseconds: 300))
                          .slideX(begin: 0.2, end: 0),
                    ),
                  ],
                )
              : Row(
                  children: [
                    _buildSidebar(context, dashboardProvider, authProvider,
                        isMobileOrTablet),
                    Expanded(
                      flex: 5,
                      child: Container(
                        color: Colors.grey[100],
                        child: Column(
                          children: [
                            _buildHeader(context, dashboardProvider),
                            Expanded(
                              child: dashboardProvider
                                  .screens[dashboardProvider.selectScreenIndex]
                                  .animate()
                                  .fadeIn(
                                      duration:
                                          const Duration(milliseconds: 300))
                                  .slideX(begin: 0.2, end: 0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSidebar(
      BuildContext context,
      DashboardProvider dashboardProvider,
      FireAuthProvider authProvider,
      bool isMobile) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: ListView(
        children: [
          _buildBranding(),
          const SizedBox(height: 32),
          _buildNavigationMenu(context, dashboardProvider, isMobile),
          // const Spacer(),
          _buildProfileSection(context, authProvider, dashboardProvider),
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
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/logo.png',
              height: 90,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "GetFit Admin",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationMenu(BuildContext context,
      DashboardProvider dashboardProvider, bool isMobile) {
    return Column(
      children: [
        _buildNavItem(
          context: context,
          icon: Icons.group_rounded,
          label: 'Users',
          isSelected: dashboardProvider.isUserScreen,
          onTap: () {
            dashboardProvider.setUserScreen(true);
            if (isMobile) {
              Navigator.of(context).pop();
            }
          },
          badgeCount: dashboardProvider.users.length,
        ),
        _buildNavItem(
          context: context,
          icon: Icons.create_new_folder,
          label: 'Create Challenge',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ChallengeAdminScreen()));
            // dashboardProvider.setUserScreen(true);
            // if(isMobile) {
            //   Navigator.of(context).pop();
            // }
          },
          // badgeCount: dashboardProvider.users.length,
        ),
        _buildNavItem(
          context: context,
          icon: Icons.work_history_outlined,
          label: 'Working Hours',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => AdminUserAvailabilityScreen()));
            // dashboardProvider.setUserScreen(true);
            // if(isMobile) {
            //   Navigator.of(context).pop();
            // }
          },
          // badgeCount: dashboardProvider.users.length,
        ),
        _buildNavItem(
          context: context,
          icon: Icons.restaurant_menu_rounded,
          label: 'Recipes',
          isSelected: dashboardProvider.isRecipeScreen,
          onTap: () {
            dashboardProvider.setRecipeScreen(true);
            if (isMobile) {
              Navigator.of(context).pop();
            }
          },
        ),
        _buildNavItem(
            context: context,
            icon: Icons.event,
            label: 'Event',
            isSelected: dashboardProvider.isEventScreen,
            onTap: () => null
            // dashboardProvider.setRecipeScreen(true),
            ),
        _buildNavItem(
            context: context,
            icon: Icons.class_,
            label: 'Classes',
            isSelected: dashboardProvider.isClassScreen,
            onTap: () {
              dashboardProvider.setClassScreen(true);
              if (isMobile) {
                Navigator.of(context).pop();
              }
            }),
        _buildNavItem(
            context: context,
            icon: Icons.event,
            label: 'Tournaments',
            isSelected: dashboardProvider.isTournamentScreen,
            onTap: () {
              dashboardProvider.setTournamentScreen(true);
              if (isMobile) {
                Navigator.of(context).pop();
              }
            }),
        _buildNavItem(
          context: context,
          icon: Icons.insights_rounded,
          label: 'Analytics',
          isSelected: dashboardProvider.isAnalyticsScreen,
          onTap: () {
            dashboardProvider.setAnalyticsScreen(true);
            if (isMobile) Navigator.of(context).pop();
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.leaderboard_sharp,
          label: 'Leads List',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (context) => LeadsPage()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.share_location_rounded,
          label: 'Venue List',
          isSelected: false,
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => DisplayData()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.task,
          label: 'Tasks',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => SuperAdminCompletedTasksScreen()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.upload_file,
          label: 'Upload Data',
          isSelected: false,
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => UploadGroupData()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.groups,
          label: 'Groups',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => AdminGroupsHomeScreen()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.shield_moon,
          label: 'Insurance',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => AdminInsuranceScreen()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.confirmation_number,
          label: 'Coupons',
          isSelected: false,
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => CreateCouponScreen()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.local_fire_department_rounded,
          label: 'Create Meal Plan',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => AdminCreateMealPlanScreen()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.fitness_center,
          label: 'Workout Plans',
          isSelected: false,
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => AdminCreateWorkoutScreen()));
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.explore_rounded,
          label: 'Goals & Journeys',
          isSelected: false,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => JourneyProvider(),
                  child: const JourneysScreen(),
                ),
              ),
            );
          },
        ),
        _buildNavItem(
          context: context,
          icon: Icons.settings_rounded,
          label: 'Settings',
          isSelected: false,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isSelected ? Colors.grey.shade50 : Colors.transparent,
              border: isSelected ? Border.all(color: Colors.black) : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.black : Colors.grey.shade600,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.black : Colors.grey.shade600,
                  ),
                ),
                const Spacer(),
                if (badgeCount != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeCount.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (isSelected)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context,
      FireAuthProvider authProvider, DashboardProvider dashboardProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue.shade100,
            ),
            child: Center(
              child: Text(
                "A",
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Admin User",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  dashboardProvider.currentUser?.email ?? "",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              debugPrint("Logout Button Pressed");
              // Implement logout
              var result = await authProvider.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
            tooltip: 'Logout',
            color: Colors.grey.shade700,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, DashboardProvider dashboardProvider) {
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getHeaderTitle(dashboardProvider),
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                _getHeaderSubtitle(dashboardProvider),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildHeaderActions(context, dashboardProvider),
        ],
      ),
    );
  }

  String _getHeaderTitle(DashboardProvider dashboardProvider) {
    if (dashboardProvider.isUserScreen) return "User Management";
    if (dashboardProvider.isRecipeScreen) return "Recipe Management";
    if (dashboardProvider.isAnalyticsScreen) return "Analytics";
    return "Dashboard";
  }

  String _getHeaderSubtitle(DashboardProvider dashboardProvider) {
    if (dashboardProvider.isUserScreen) {
      return "${dashboardProvider.users.length} users registered";
    }
    if (dashboardProvider.isRecipeScreen) {
      return "Manage your recipes collection";
    }
    if (dashboardProvider.isAnalyticsScreen) {
      return "User behaviour, screen time & engagement insights";
    }
    return "Welcome to your dashboard";
  }

  Widget _buildHeaderActions(
      BuildContext context, DashboardProvider dashboardProvider) {
    return const Row(
      children: [
        // OutlinedButton.icon(
        //   onPressed: () {
        //     // Implement export functionality
        //   },
        //   icon: const Icon(Icons.download_rounded),
        //   label: const Text("Export"),
        //   style: OutlinedButton.styleFrom(
        //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        //     shape: RoundedRectangleBorder(
        //       borderRadius: BorderRadius.circular(12),
        //     ),
        //   ),
        // ),
        // const SizedBox(width: 12),
        // ElevatedButton.icon(
        //   onPressed: () {
        //     // Implement add functionality
        //   },
        //   icon: const Icon(Icons.add_rounded),
        //   label:
        //       Text(dashboardProvider.isUserScreen ? "Add User" : "Add Recipe"),
        //   style: ElevatedButton.styleFrom(
        //     backgroundColor: Colors.blue.shade700,
        //     foregroundColor: Colors.white,
        //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        //     shape: RoundedRectangleBorder(
        //       borderRadius: BorderRadius.circular(12),
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
