import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/main_container.dart';
 
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = AuthProvider();
        // Initialize in background with timeout protection
        provider
            .init()
            .timeout(
              const Duration(seconds: 5),
              onTimeout: () {
                print('⚠️ Auth init timeout - forcing completion');
                // Force completion by calling a method that resets loading
                provider.logout(); // This will reset state
              },
            )
            .catchError((e) {
              print('❌ Auth init failed: $e');
            });
        return provider;
      },
      child: MaterialApp(
        title: 'NIRA System',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: _AuthWrapper(),
        routes: {
          '/login': (context) => LoginScreen(),
          '/home': (context) => HomeScreen(),
        },
      ),
    );
  }
}

// Wrapper to handle auth state with timeout protection
class _AuthWrapper extends StatefulWidget {
  @override
  State<_AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<_AuthWrapper> {
  bool _forceShowLogin = false;

  @override
  void initState() {
    super.initState();
    // Force show login after 5 seconds if still loading
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.isLoading) {
          print('⚠️ Force showing login after 5s timeout');
          setState(() {
            _forceShowLogin = true;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Force show login if timeout reached
        if (_forceShowLogin ||
            (!authProvider.isLoading && !authProvider.isAuthenticated)) {
          return LoginScreen();
        }

        // Show loading only during initial auth check
        if (authProvider.isLoading) {
          return Scaffold(
            body: Container(
              color: Colors.blue,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (authProvider.isAuthenticated) {
          print('✅ User authenticated, showing MainContainerSB');
          return const MainContainerSB();
        }

        print('ℹ️ User not authenticated, showing LoginScreen');
        return LoginScreen();
      },
    );
  }
}
