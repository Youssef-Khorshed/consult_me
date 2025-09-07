import 'dart:convert';

import 'package:consult_me/core/notifications/notification_file.dart';
import 'package:consult_me/features/call/data/models/my_call_model.dart';
 import 'package:consult_me/patient/booking/presentation/cubit/booking_cubit.dart';
import 'package:consult_me/patient/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:consult_me/core/Network/local/secure_storage.dart';
import 'package:consult_me/doctor/auth/data/model/login_model.dart';
import 'package:consult_me/doctor/home/home_view.dart';
import 'package:consult_me/patient/intial/onboarding_view.dart';
import 'package:get_it/get_it.dart';
import '../../core/navigation/navigation_service.dart';
import '../../core/services/local_services.dart';
import '../../features/call/data/datasources/call_remote_datasource.dart';
import '../auth/presentation/views/screens/login/data/models/login_pationt_model.dart';

class SplashScreen extends StatefulWidget {

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Always show splash duration first on cold start
    await Future.delayed(const Duration(seconds: 3));

    // After splash duration, prefer pending call if exists
    final pending = await NotificationService.consumePendingCall();
    if (pending != null) {
      final result =await sl<CallRemoteDataSource>().joinCall(callId: pending.id!);
      result.fold((l) => null, (r) {
        final updated = MyCallModel(
          doctorId: pending.doctorId,
          durationInMinutes: pending.durationInMinutes,
          channelName: pending.channelName,
          agoraToken: r,
          id: pending.id,
          endedAt: pending.endedAt,
          patientId: pending.patientId,
          startedAt: pending.startedAt,
        );
        NavigationService.navigateToVideoOnce(updated);
      }
      );
      if (!mounted) return;
      await _checkAuthStatus();
      return;
    }

    // No pending call: continue with normal routing
    await _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final doctorToken = await SharedPreferencesService.read(
        SharedPreferencesService.token);
    final patientToken = await SharedPreferencesService.read(
        SharedPreferencesService.tokenpationt);

    if (doctorToken != null && doctorToken.isNotEmpty) {
      final doctorUserJson = await SharedPreferencesService.getUserData();
      if (doctorUserJson != null) {
        final doctorUser = LoginModel.fromJson(doctorUserJson);

          NavigationService.pushReplacement(
        HomeScreenDoctor(user: doctorUser),

        );

        return;
      }
    }

    if (patientToken != null && patientToken.isNotEmpty) {

      messaging();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
        );
      }
      return;
    }

    // لو مفيش تسجيل دخول
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingView(), //Chat2 OnboardingView
        ),
      );
    }
  }

 Future<void> messaging() async {
     // await  NotificationsService.init();
    //  final firebaseMessaging =     FirebaseMessagingService.instance();
    //   await firebaseMessaging.init(localNotificationsService: NotificationsService());
   String? token = await NotificationService.instance().getToken();
  final json =  await SharedPreferencesService.read(SharedPreferencesService.pateint);
  final patient=  LoginPationtModel.fromJson(jsonDecode(json!));
 final oldID =  await GetIt.instance<BookingCubit>(). getPatientDeviceToken    ( pateintId:  patient.id,);
 if(token != oldID) {
   GetIt.instance<BookingCubit>().updatePatientDeviceToken(
       patientId: patient.id, deviceToken: token);
 }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SlideInLeft(
              duration: const Duration(milliseconds: 1000),
              child: Image.asset("assets/images/logo.png"),
            ),
            SlideInLeft(
              duration: const Duration(milliseconds: 1200),
              child: Image.asset("assets/images/image_two.png"),
            ),
          ],
        ),
      ),
    );
  }
}
