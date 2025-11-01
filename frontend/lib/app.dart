import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/core/di/injection.dart' show getIt;
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_cubit.dart';
import 'package:ai_image_editor/presentation/bloc/job_list/job_list_cubit.dart';
import 'package:ai_image_editor/presentation/bloc/locale/locale_cubit.dart';
import 'package:ai_image_editor/presentation/screens/home/home_screen.dart';
import 'package:ai_image_editor/presentation/screens/history/history_screen.dart';
import 'package:ai_image_editor/presentation/screens/job_detail/job_detail_screen.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/domain/repositories/job_repository.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => LocaleCubit(),
        ),
        BlocProvider(
          create: (context) => JobCreationCubit(
            jobRepository: getIt<JobRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => JobListCubit(
            jobRepository: getIt<JobRepository>(),
          ),
        ),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, localeState) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.locale != localeState.locale && context.mounted) {
            context.setLocale(localeState.locale);
          }
        });

        return MaterialApp(
          title: 'AI Image Editor',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: localeState.locale,
          localizationsDelegates: [
            ...context.localizationDelegates,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: context.supportedLocales,
          initialRoute: '/',
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/':
                return MaterialPageRoute(
                  builder: (_) => const HomeScreen(),
                );
              case '/history':
                return MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                );
              case '/job-detail':
                final job = settings.arguments as JobModel;
                return MaterialPageRoute(
                  builder: (_) => JobDetailScreen(job: job),
                );
              default:
                return MaterialPageRoute(
                  builder: (_) => const HomeScreen(),
                );
            }
          },
        );
      },),
    );
  }
}
