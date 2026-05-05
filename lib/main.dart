import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/booking_cubit.dart';
import 'screens/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => BookingCubit()..loadBookings()),
      ],
      child: MaterialApp(
        title: 'EV Charger App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF121212),
          colorScheme: const ColorScheme.dark(
            primary: Colors.cyanAccent,
            secondary: Colors.cyanAccent,
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: const Color(0xFF1E1E1E),
            headerBackgroundColor: Colors.cyanAccent,
            headerForegroundColor: Colors.black,
            dayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.black;
              }
              return Colors.white;
            }),
            todayBorder: const BorderSide(color: Colors.cyanAccent),
          ),
          timePickerTheme: const TimePickerThemeData(
            backgroundColor: Color(0xFF1E1E1E),
            dialHandColor: Colors.cyanAccent,
            hourMinuteColor: Color(0xFF2A2A2A),
          ),
        ),
        home: const LoginPage(),
      ),
    );
  }
}
