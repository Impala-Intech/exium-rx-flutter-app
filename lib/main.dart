import 'package:exium_rx_app/core/config/theme/theme.dart';
import 'package:exium_rx_app/core/config/theme/theme_bloc.dart';
import 'package:exium_rx_app/core/config/theme/utils.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_bloc.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:exium_rx_app/injection_container.dart' as di;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await di.init();
  di.sl<AuthBloc>().add(const AuthStarted());
  runApp(const App());
}

class App extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    // Use with Google Fonts package to use downloadable fonts
    TextTheme textTheme = createTextTheme(context, "Outfit", "Geist");
    MaterialTheme theme = MaterialTheme(textTheme);
    return MultiBlocProvider(
      // .value, because these live as long as the app
      providers: [
        BlocProvider.value(value: di.sl<ThemeBloc>()),
        BlocProvider.value(value: di.sl<AuthBloc>()),
        BlocProvider.value(value: di.sl<ProfileImageBloc>()),
        BlocProvider.value(value: di.sl<UpdateBloc>()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: "Exium Rx App",
            debugShowCheckedModeBanner: false,
            theme: theme.light(),
            darkTheme: theme.dark(),
            themeMode: themeMode,
            routerConfig: di.sl<AppRouter>().config,
          );
        },
      ),
    );
  }
}
