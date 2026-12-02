import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color primaryGreen = Color.fromARGB(255, 10, 101, 16);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final user = Supabase.instance.client.auth.currentUser;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Icon
                  const Icon(
                    Icons.miscellaneous_services,
                    size: 85,
                    color: primaryGreen,
                  ),

                  const SizedBox(height: 25),

                  // Welcome Message
                  const Text(
                    "Welcome!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Your Service Management Platform",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),

                  const SizedBox(height: 40),

                  // Logged-in User
                  if (user != null) ...[
                    const Text(
                      "You are successfully logged in.",
                      style: TextStyle(fontSize: 15),
                    ),

                    const SizedBox(height: 25),

                    _buildButton(
                      context,
                      "Go to Services",
                      Icons.miscellaneous_services,
                      '/service',
                    ),

                    const SizedBox(height: 15),

                    _logoutButton(),
                  ]
                  // Not Logged-in User
                  else ...[
                    _buildButton(
                      context,
                      "New User Account",
                      Icons.person_add_alt_1,
                      '/signup',
                    ),

                    const SizedBox(height: 15),

                    _buildButton(context, "Login", Icons.login, '/login'),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Reusable Button
  Widget _buildButton(
    BuildContext context,
    String text,
    IconData icon,
    String route,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(icon),
        label: Text(text, style: const TextStyle(fontSize: 16)),
        onPressed: () => Navigator.pushNamed(context, route),
      ),
    );
  }

  // Logout Button
  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: primaryGreen,
          elevation: 0,
          side: const BorderSide(color: primaryGreen),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: const Icon(Icons.logout),
        label: const Text("Logout", style: TextStyle(fontSize: 16)),
        onPressed: () async {
          await Supabase.instance.client.auth.signOut();
        },
      ),
    );
  }
}
