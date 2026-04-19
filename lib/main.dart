import 'dart:async';
import 'dart:ui';
import 'UI/CategoryPage/category_page.dart';
import 'UI/LandingPage/notification_page.dart';
import 'UI/MyCartPage/mycart_page.dart';
import 'UI/WalletPage/wallet_details_page.dart';
import 'app_imports.dart';
import 'app_providers.dart';

const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  importance: Importance.high,
  playSound: true,
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp().then((_) async {
      FirebaseInitialize();
    });

  Widget handleMyCartNavigation(BuildContext context) {
    if (Commonmethod.CustomerId.isEmpty) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/Login'));
      return const SizedBox.shrink();
    } else {
      return const MyCartScreen();
    }
  }

  Widget handleProfileNavigation(BuildContext context) {
    if (Commonmethod.CustomerId.isEmpty) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/Login'));
      return const SizedBox.shrink();
    } else {
      return const ProfilepageScreen();
    }
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(
        AppProvidersSetup(
          child: MaterialApp(
              navigatorObservers: [routeObserver],
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
                child: child!,
              );
            },
            routes: {
              '/dashboard': (context) => const LandingPage(),
              '/mycart': (context) => handleMyCartNavigation(context),
              '/gift': (context) => const GiftCardsPage(),
              '/wallet': (context) => const WalletDetailsPage(),
              '/search': (context) =>  Search(categoryID: Baseurl.categoryid),
              '/Login': (context) => LoginPage(onCompleted: () {}),
              '/profile': (context) => handleProfileNavigation(context),
              '/order': (context) => BurgerPage(categoryID: Baseurl.categoryid),
              '/quotePage': (context) => const QuotePage(),
              '/quotenavigatePage': (context) => const QuotePageNavigate(),
               '/notifications': (context) => const Notificationpage(),
            },
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', 'GB'),
            ],
            navigatorKey: FirebaseInitialize.navigatorKey,
            theme: ThemeData(
              primaryColor: Colors.white,
              textSelectionTheme: const TextSelectionThemeData(
                cursorColor: Colors.black,
                selectionHandleColor: Color(0xffF2CE19),
              ),
            ),

            debugShowCheckedModeBanner: false,
            home: const Initialscreen(),

          ),
        )
    );
  });

}
