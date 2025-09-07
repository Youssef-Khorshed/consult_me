import 'dart:typed_data';

import 'package:consult_me/core/constants/app_colors.dart';
import 'package:consult_me/core/widget/defualt_botton.dart';
import 'package:consult_me/patient/auth/presentation/views/screens/login/presentation/screens/login_screen.dart';
import 'package:consult_me/patient/auth/presentation/views/screens/otp/presentation/screens/otp_screen.dart';
import 'package:consult_me/patient/auth/presentation/views/screens/register/presentation/logic/register_cubit.dart';
import 'package:consult_me/patient/auth/presentation/views/screens/register/presentation/logic/register_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../../../core/helpers/date_formatter.dart';

/// Formats user input into dd-MM-yyyy while typing

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  bool obscurePassword = true;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController birthdateController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.reset();
    _controller.forward();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    birthdateController.dispose();
    _controller.dispose();
    _formKey.currentState?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance<RegisterCubit>(),
      child: Scaffold(
        body: SafeArea(
          child: BlocConsumer<RegisterCubit, RegisterState>(
            listener: (context, state) {
              if (state is RegisterLoading) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (_) => const Center(child: CircularProgressIndicator()),
                );
              } else {
                Navigator.of(context, rootNavigator: true).pop();
              }

              if (state is RegisterSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم إنشاء الحساب، تحقق من بريدك الإلكتروني برمز OTP',
                    ),
                  ),
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VerifyOtpScreen(email: emailController.text.trim(),)),
                );
              } else if (state is RegisterFailure) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("فشل في إنشاء الحساب")));
              }
            },
            builder: (context, state) {
              return SingleChildScrollView(
                child: Container(
                  width: double.infinity,

                  color: Colors.white,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.only(
                            top: 30,
                            bottom: 10,
                            left: 20,
                            right: 20,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: AppColors.blueGradient,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(25),
                              bottomRight: Radius.circular(25),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Text(
                                    ' حساب جديد',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              CustomBackButton(),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Text(
                                    'الاسم كامل ',
                                    style: GoogleFonts.leagueSpartan(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyColor,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              TextFormField(
                                keyboardType: TextInputType.text,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'الاسم الكامل مطلوب';
                                  }
                                  return null;
                                },
                                controller: fullNameController,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  hintText: '  احمد محمد علي  ',

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Text(
                                    'كلمه السر',
                                    style: GoogleFonts.leagueSpartan(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyColor,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              TextFormField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'يرجى إدخال كلمة المرور';
                                  }
                                  if (value.length < 8) {
                                    return 'يجب أن تكون كلمة المرور مكونة من 8 أحرف على الأقل';
                                  } else if (!RegExp(
                                    r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]{8,}$',
                                  ).hasMatch(value)) {
                                    return 'يجب أن تحتوي كلمة المرور على حرف واحد على الأقل، رقم، ورمز خاص';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  hintText: ' ........',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        obscurePassword = !obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Text(
                                    ' الايميل',
                                    style: GoogleFonts.leagueSpartan(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyColor,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              TextFormField(
                                controller: emailController,
                                keyboardType: TextInputType.text,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'يرجى إدخال البريد الإلكتروني';
                                  } else if (!RegExp(
                                    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                                  ).hasMatch(value)) {
                                    return 'يرجى إدخال بريد الكتروني صحيح';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  hintText: 'ahmed12@gamil.com',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Text(
                                    ' رقم الجوال',
                                    style: GoogleFonts.leagueSpartan(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyColor,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              TextFormField(
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'يرجى إدخال رقم هاتفك';
                                  } else if (value.length < 11) {
                                    return 'يرجى إدخال رقم هاتف صالح';
                                  }
                                  if (!value.startsWith('010') &&
                                      !value.startsWith('011') &&
                                      !value.startsWith('012') &&
                                      !value.startsWith('015')) {
                                    return 'يجب أن يبدأ رقم الهاتف بـ 010 أو 011 أو 012 أو 015';
                                  } else if (!RegExp(
                                    r'^[a-zA-Z0-9]+$',
                                  ).hasMatch(value)) {
                                    return 'يرجى إدخال رقم هاتف صالح (أرقام وحروف فقط)';
                                  }
                                  return null;
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(11),
                                ],
                                controller: phoneController,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  hintText: '01202837983 ',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Text(
                                    ' تاريخ الميلاد',
                                    style: GoogleFonts.leagueSpartan(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyColor,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              TextFormField(
                                keyboardType: TextInputType.text,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                  DateInputFormatter(),
                                ],
                                validator: (value){
                                  if (value == null || value.isEmpty) {
                                    return 'يرجى إدخال تاريخ الميلاد';
                                  }
                                  final parts = value.split('-');
                                  if (parts.length != 3) {
                                    return 'يرجى إدخال تاريخ الميلاد بالشكل dd-mm-yyyy';
                                  }
                                  final day = int.tryParse(parts[0]);
                                  final month = int.tryParse(parts[1]);
                                  final year = int.tryParse(parts[2]);
                                  if (day == null || month == null || year == null) {
                                    return 'يرجى إدخال تاريخ الميلاد بالشكل dd-mm-yyyy';
                                  }
                                  final now = DateTime.now();
                                  final birthdate = DateTime(year, month, day);
                                  if (birthdate.isAfter(now)) {
                                    return 'يرجى إدخال تاريخ الميلاد الصالح';
                                  }
                                  return null;
                                },
                                controller: birthdateController,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey[200],
                                  hintText: 'DD - MM -YYY',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              DefaultButton(
                                text: " انشاء حساب",
                                function: () {
                                  final name = fullNameController.text.trim();
                                  final email = emailController.text.trim();
                                  final password =
                                      passwordController.text.trim();
                                  final phone = phoneController.text.trim();
                                  final parts = birthdateController.text.trim().split('-');
                                  final birthdate = '${parts[2]}-${parts[1]}-${parts[0]}';

                            if(_formKey.currentState!.validate()){

                                  context.read<RegisterCubit>().registerPatient(
                                    fullName: name,
                                    email: email,
                                    password: password,
                                    phoneNumber: phone,
                                    birthday: birthdate,
                                    imageBytes: Uint8List(0),
                                  );
                            }
                                },
                              ),

                              SizedBox(height: 50.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SlideTransition(
                                    position: _slideAnimation,
                                    child: Text(
                                      "هل لديك حساب بالفعل؟",
                                      style: GoogleFonts.leagueSpartan(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w300,
                                        color: AppColors.greyColor,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LoginScreen(),
                                        ),
                                      );
                                    },
                                    child: SlideTransition(
                                      position: _slideAnimation,
                                      child: Text(
                                        "تسجيل الدخول",
                                        style: GoogleFonts.leagueSpartan(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w300,
                                          color: AppColors.mainColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
