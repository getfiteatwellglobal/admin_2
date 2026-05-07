import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:gitfit_admin/comingsoon/recipes_screen.dart';
import 'package:gitfit_admin/daily_polls/create_daily_polls.dart';
import 'package:gitfit_admin/firebase_options.dart';
import 'package:gitfit_admin/groups/Group_Home_Screen.dart';
import 'package:gitfit_admin/presentation/super_admin/analytics/analytics_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/auth/auth_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/classses/Class.dart';
import 'package:gitfit_admin/presentation/super_admin/create_challenge/ChallengeProvider/create_challenge_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/meals_data/meal_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/tornaments/tornaments.dart';
import 'package:gitfit_admin/presentation/super_admin/users/user_dashboard_screen.dart';
import 'package:gitfit_admin/profile/healthscore/healthscore.dart';
import 'package:gitfit_admin/profile/profile_screen.dart';
import 'package:gitfit_admin/providers/authprovider.dart';
import 'package:gitfit_admin/providers/onboarding_provider.dart';
import 'package:gitfit_admin/providers/questioner_provider.dart';
import 'package:gitfit_admin/providers/to_do_list_provider.dart';
import 'package:gitfit_admin/questioner/questioner_screen.dart';
import 'package:gitfit_admin/task/superadmin_task_provider.dart';
import 'package:gitfit_admin/tournament/tournaments_list.dart';
import 'package:gitfit_admin/user_auth/signup.dart';
import 'package:gitfit_admin/widget/healthkitdata/log_workout_screen.dart';
import 'package:provider/provider.dart';
import 'package:gitfit_admin/presentation/super_admin/users/user_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/recipe/recipe_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'comingsoon/recepies_screen.dart';
import 'cubits/booked_appointments_cubit.dart';
import 'cubits/coach_booked_appointments_cubit.dart';
import 'cubits/coach_detail_cubit.dart';
import 'cubits/coachs_cubit.dart';
import 'cubits/doctor_details_cubit.dart';
import 'cubits/doctors_list_cubit.dart';
import 'onboarding/onboarding_screen.dart';
import 'presentation/super_admin/auth/auth_screen.dart';
import 'presentation/super_admin/dashboard/dashboard_provider.dart';
import 'presentation/super_admin/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final uri = Uri.base;
  final referralCode = uri.queryParameters['code'];

  if(referralCode != null && referralCode.isNotEmpty){
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('referral_code', referralCode);
  }

  final List<Widget> dashboardScreens = [
     UsersScreen(),
    const RecipeScreen(),
    const Class_screenn(),
    const Tornaments(),
    const AnalyticsScreen(),
  ];

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => DoctorsCubit()),
        BlocProvider(create: (context) => CoachCubit()),
        BlocProvider(create: (context) => DoctorDetailsCubit()),
        BlocProvider(create: (context) => CoachDetailsCubit()),
        // BlocProvider(create: (context) => BookedAppointmentsCubit()),
        BlocProvider(create: (context) => BookedAppointmentsCubit()),
        BlocProvider(create: (context) => CoachBookedAppointmentsCubit()),
      ],
      child: MultiProvider(
        providers: [
                  ChangeNotifierProvider(create: (_) => ChallengeProvider()),

          ChangeNotifierProvider(create: (_) => FireAuthProvider()),
          ChangeNotifierProvider(
            create: (_) => DashboardProvider(screens: dashboardScreens),
          ),
          ChangeNotifierProvider(create: (context) => QuestionerProvider()),
          ChangeNotifierProvider(create: (context) => OnboardingProvider()),
          ChangeNotifierProvider(create: (context) => SuperAdminTaskProvider()),
          ChangeNotifierProvider(create: (_) => LeadsProvider()),
          ChangeNotifierProvider(create: (_) => MealProvider()),
          ChangeNotifierProvider(create: (_) => ToDoListProvider()),
        ],
        child: MyApp(referralCode: referralCode,),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String? referralCode;
  const MyApp({super.key, this.referralCode});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GetFit Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      initialRoute: referralCode != null ? '/sign_up' : '/',
      routes: {
        '/': (context) => SuperAdminAuthScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/user_dashboard': (context) => UserDashboardScreen(),
        '/recipes': (context) => RecipeListScreen(),
        '/groups': (context) => GroupHomeScreen(),
        '/polls': (context) => CreatePollScreen(),
        '/sign_up': (context) => const SignUp(),
        '/health_score': (context) => QuestionerScreen(),
        '/onboarding_screen': (context) => OnboardingScreen(),
        '/tournaments': (context) => TournamentsListScreen(),
      },
    );
  }
}
