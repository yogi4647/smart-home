import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore

// Initialize Firebase Auth, Google Sign-In, and Firestore instances globally
final FirebaseAuth _auth = FirebaseAuth.instance;
final GoogleSignIn _googleSignIn = GoogleSignIn();
final FirebaseFirestore _firestore = FirebaseFirestore.instance; // Initialize Firestore

/// Function to handle Google Sign-In.
/// Shows SnackBars for errors.
Future<UserCredential?> signInWithGoogle(BuildContext context) async {
  try {
    // Attempt to sign in with Google
    final GoogleSignInAccount? googleSignInAccount = await _googleSignIn.signIn();
    if (googleSignInAccount != null) {
      // Get authentication details from the signed-in Google account
      final GoogleSignInAuthentication googleSignInAuthentication =
      await googleSignInAccount.authentication;
      // Create a new Firebase credential using Google's ID token and access token
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleSignInAuthentication.accessToken,
        idToken: googleSignInAuthentication.idToken,
      );
      // Sign in to Firebase with the Google credential
      return await _auth.signInWithCredential(credential);
    }
    return null; // Return null if Google sign-in was cancelled
  } on FirebaseAuthException catch (e) {
    // Catch and display Firebase authentication errors
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Firebase Auth error: ${e.message}')),
    );
    print("Firebase Auth error signing in with Google: $e");
    return null;
  } catch (e) {
    // Catch and display any other errors during Google sign-in
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Error signing in with Google.')),
    );
    print("Error signing in with Google: $e");
    return null;
  }
}

/// Function to launch the Google password reset URL.
/// Uses `url_launcher` package.
Future<void> _resetPassword(BuildContext context) async {
  final Uri resetPasswordUrl =
  Uri.parse('https://accounts.google.com/signin/v2/recoveryidentifier');
  // Attempt to launch the URL externally
  if (!await launchUrl(resetPasswordUrl, mode: LaunchMode.externalApplication)) {
    // If launching fails, display a SnackBar message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not launch reset password URL.')),
    );
  }
}

/// Main function to initialize Firebase and run the app.
void main() async {
  // Ensure Flutter widgets are initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase app
  await Firebase.initializeApp();
  // Run the main Flutter application
  runApp(const SmartHomeX3App());
}

/// The root widget of the SmartHomeX3 application.
/// Sets up the app's theme and navigates to the IntroScreen.
class SmartHomeX3App extends StatelessWidget {
  const SmartHomeX3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartHomeX3',
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: ThemeData(
        brightness: Brightness.dark, // Dark theme
        primarySwatch: Colors.teal, // Primary color swatch
        fontFamily: 'Poppins', // Custom font
        scaffoldBackgroundColor: const Color(0xFF181A20), // Background color
        cardColor: const Color(0xFF262A34), // Card background color
        iconTheme: const IconThemeData(color: Colors.white70), // Default icon color
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          bodySmall: TextStyle(color: Colors.white70),
          titleMedium:
          TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          titleSmall:
          TextStyle(color: Colors.white70, fontWeight: FontWeight.w500),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF262A34), // Text field fill color
          hintStyle: const TextStyle(color: Colors.white38), // Hint text style
          labelStyle: const TextStyle(color: Colors.white70), // Label text style
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15), // Rounded corners for input fields
            borderSide: BorderSide.none, // No border line
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal, // Button background color
            foregroundColor: Colors.white, // Button text color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25), // Rounded button shape
            ),
            padding: const EdgeInsets.symmetric(vertical: 16), // Button padding
            textStyle: const TextStyle(fontSize: 18), // Button text style
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white70, // Outlined button text color
            side: const BorderSide(width: 1, color: Colors.white38), // Border
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25), // Rounded button shape
            ),
            padding: const EdgeInsets.symmetric(vertical: 14), // Button padding
            textStyle: const TextStyle(fontSize: 16), // Button text style
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          checkColor: MaterialStateProperty.all(Colors.white), // Checkbox checkmark color
          fillColor: MaterialStateProperty.all(Colors.teal), // Checkbox fill color
        ),
      ),
      home: const IntroScreen(), // Starting screen of the app
    );
  }
}

// -------------------------------------------------
// Intro Screen
// This screen displays a welcome animation and then navigates to the LoginScreen.
// -------------------------------------------------
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  // Animation controller for the fade effect
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..forward(); // Start animation immediately
  // Curved animation for a smooth fade-in effect
  late final Animation<double> _fade =
  CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

  bool _showSecond = false; // Controls visibility of the animated text

  @override
  void initState() {
    super.initState();
    // Delay to show the second part of the animation
    Future.delayed(const Duration(milliseconds: 1200), () {
      setState(() => _showSecond = true);
    });
    // Delay before navigating to the LoginScreen
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
          context, _createRoute(const LoginScreen()));
    });
  }

  @override
  void dispose() {
    _ctrl.dispose(); // Dispose the animation controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fade, // Apply fade animation
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ensure this asset path is correct and the file exists
              Image.asset('assets/icons/app_icon.png', width: 150), // App icon
              const SizedBox(height: 25),
              const Text(
                'Welcome to',
                style: TextStyle(
                  fontSize: 26,
                  color: Colors.white,
                ),
              ),
              if (_showSecond) // Conditionally show animated text
                AnimatedTextKit(
                  animatedTexts: [
                    TypewriterAnimatedText(
                      'SmartHomeX',
                      textStyle: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Bolt', // Custom font for animated text
                        color: Colors.white,
                      ),
                      speed: const Duration(milliseconds: 100), // Typing speed
                    ),
                  ],
                  totalRepeatCount: 1, // Play animation once
                  isRepeatingAnimation: false,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Creates a custom page route with a slide transition.
  PageRouteBuilder _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Define slide animation from right to left
        const offsetBegin = Offset(1.0, 0.0);
        const offsetEnd = Offset.zero;
        var tween = Tween(begin: offsetBegin, end: offsetEnd)
            .chain(CurveTween(curve: Curves.easeInOut));
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
    );
  }
}

// -------------------------------------------------
// Custom Clipper for Wave Bottom
// Creates a wave-like shape for the bottom of the top section on the login screen.
// -------------------------------------------------
class WaveBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 30); // Start from bottom-left, up by 30 units

    // First quadratic bezier curve for the left wave
    final firstControlPoint = Offset(size.width / 4, size.height);
    final firstEndPoint = Offset(size.width / 2.25, size.height - 30);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstEndPoint.dx, firstEndPoint.dy);

    // Second quadratic bezier curve for the right wave
    final secondControlPoint =
    Offset(size.width - (size.width / 3.25), size.height - 60);
    final secondEndPoint = Offset(size.width, size.height - 30);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy,
        secondEndPoint.dx, secondEndPoint.dy);

    path.lineTo(size.width, 0); // Line to top-right
    path.close(); // Close the path to form a shape
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false; // No need to reclip if size doesn't change
  }
}

// -------------------------------------------------
// Login Screen (with Email/Password and Google Sign-In, and Forgot Password)
// Allows users to log in or navigate to sign up/reset password.
// -------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController(); // Controller for email text field
  final _passCtrl = TextEditingController(); // Controller for password text field
  bool _remember = false; // State for "Remember me" checkbox
  String _errorMessage = ''; // Stores error messages for login
  bool _obscurePassword = true; // Toggles password visibility

  /// Handles email/password login.
  Future<void> _loginWithEmailPassword() async {
    setState(() {
      _errorMessage = ''; // Clear previous errors
    });
    try {
      await _auth.signInWithEmailAndPassword(
          email: _nameCtrl.text.trim(), password: _passCtrl.text.trim());
      // Navigate only if login is successful and widget is still mounted
      if (mounted) {
        Navigator.pushReplacement(context, _createRoute(const HomePage()));
      }
    } on FirebaseAuthException catch (e) {
      // Display specific Firebase authentication errors
      setState(() {
        _errorMessage = e.message ?? 'Login failed.';
      });
    } catch (e) {
      // Display general unexpected errors
      setState(() {
        _errorMessage = 'An unexpected error occurred.';
      });
      print('Error during email/password login: $e');
    }
  }

  /// Toggles the visibility of the password in the text field.
  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height; // Get screen height for responsive design

    return Scaffold(
      body: SingleChildScrollView( // Allows content to scroll if it exceeds screen height
        child: Column(
          children: [
            ClipPath(
              clipper: WaveBottomClipper(), // Apply the custom clipper
              child: SizedBox(
                height: screenHeight * 0.4, // Top section height
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Ensure this asset path is correct and the file exists
                    Image.asset(
                      'assets/images/background.jpg', // Background image
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: screenHeight * 0.1, // Position elements
                      left: 40,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Ensure this asset path is correct and the file exists
                          Image.asset(
                            'assets/icons/app_icon.png', // App icon
                            height: 80,
                          ),
                          const SizedBox(height: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 2.0,
                                      color: Colors.black26,
                                      offset: Offset(1.0, 1.0),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(duration: 1000.ms), // Fade-in animation
                              const SizedBox(height: 8),
                              Text(
                                'Login to your account',
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.white70,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 2.0,
                                      color: Colors.black,
                                      offset: Offset(1.0, 1.0),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(delay: 300.ms, duration: 1000.ms), // Delayed fade-in
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 50),
                  TextField(
                    controller: _nameCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscurePassword, // Toggle visibility
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: _togglePasswordVisibility, // Toggle button
                      ),
                    ),
                  ),
                  if (_errorMessage.isNotEmpty) // Display error message if present
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _remember,
                            onChanged: (v) => setState(() => _remember = v!), // Update checkbox state
                          ),
                          const Text(
                            'Remember me',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _resetPassword(context), // Call password reset function
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(color: Colors.lightBlue),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loginWithEmailPassword, // Call email/password login
                      child: const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        UserCredential? userCredential =
                        await signInWithGoogle(context); // Call Google Sign-In
                        if (userCredential?.user != null) {
                          // If successful, navigate to Home Page
                          if (mounted) {
                            Navigator.pushReplacement(
                                context, _createRoute(const HomePage()));
                          }
                        }
                      },
                      // Ensure this asset path is correct and the file exists
                      icon: Image.asset('assets/icons/google_logo.png',
                          height: 24), // Google logo icon
                      label: const Text('Sign In With Google'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have account?",
                          style: TextStyle(color: Colors.white70),
                        ),
                        TextButton(
                          onPressed: () {
                            _launchSignup(); // Launch Google signup page
                          },
                          child: const Text(
                            'Sign up',
                            style: TextStyle(
                                color: Colors.teal, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a custom page route with a slide transition.
  PageRouteBuilder _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const offsetBegin = Offset(1.0, 0.0);
        const offsetEnd = Offset.zero;
        var tween = Tween(begin: offsetBegin, end: offsetEnd)
            .chain(CurveTween(curve: Curves.easeInOut));
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
    );
  }

  /// Launches the Google signup URL.
  Future<void> _launchSignup() async {
    final url = Uri.parse('https://accounts.google.com/signup');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url'; // Handle launch failure
    }
  }
}

// -------------------------------------------------
// Device Control Screens (Placeholders)
// These screens will display device-specific controls.
// -------------------------------------------------

/// Base structure for a device control screen.
class DeviceControlScreen extends StatelessWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const DeviceControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(deviceData['name'] ?? 'Device Controls'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Controlling: ${deviceData['name']}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              'Location: ${deviceData['location'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: 20),
            // Placeholder for device-specific controls
            Center(
              child: Column(
                children: [
                  Icon(
                    IconData(deviceData['iconCodePoint'] ?? Icons.device_unknown.codePoint, fontFamily: 'MaterialIcons'),
                    size: 100,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'This is the control screen for a ${deviceData['type'] ?? 'generic'} device.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.white54),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Specific controls (e.g., sliders, buttons) would go here based on device type.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.white38),
                  ),
                ],
              ),
            ),
            // More specific controls based on device type can be added below this point
          ],
        ),
      ),
    );
  }
}

/// Specific control screen for Light devices.
class LightControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const LightControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<LightControlScreen> createState() => _LightControlScreenState();
}

class _LightControlScreenState extends State<LightControlScreen> {
  // Local state for brightness for immediate UI feedback before Firestore update
  double _brightness = 0.0;

  @override
  void initState() {
    super.initState();
    _brightness = (widget.deviceData['brightness'] as num?)?.toDouble() ?? 0.0;
  }

  /// Updates the brightness of the light device in Firestore.
  Future<void> _updateBrightness(double newBrightness) async {
    setState(() {
      _brightness = newBrightness;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'brightness': newBrightness,
      });
    } catch (e) {
      print('Error updating brightness: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update brightness: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Light Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          // Use live data for current values, fallback to initial local state
          final currentBrightness = (liveDeviceData?['brightness'] as num?)?.toDouble() ?? _brightness;
          final isSwitchedOn = liveDeviceData?['isSwitchedOn'] ?? false;


          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Power:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        try {
                          await _firestore.collection('devices').doc(widget.deviceId).update({
                            'isSwitchedOn': value,
                          });
                        } catch (e) {
                          print('Error toggling power: $e');
                        }
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Brightness: ${currentBrightness.toInt()}%',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Slider(
                  value: currentBrightness,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: currentBrightness.round().toString(),
                  onChanged: (double value) {
                    _updateBrightness(value);
                  },
                  activeColor: Colors.teal,
                  inactiveColor: Colors.teal.withOpacity(0.3),
                ),
                // Additional light controls like color picker could go here
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Specific control screen for Speaker devices.
class SpeakerControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const SpeakerControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<SpeakerControlScreen> createState() => _SpeakerControlScreenState();
}

class _SpeakerControlScreenState extends State<SpeakerControlScreen> {
  double _volume = 0.0;
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    _volume = (widget.deviceData['volume'] as num?)?.toDouble() ?? 50.0;
    _isMuted = widget.deviceData['isMuted'] ?? false;
  }

  /// Updates the volume of the speaker device in Firestore.
  Future<void> _updateVolume(double newVolume) async {
    setState(() {
      _volume = newVolume;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'volume': newVolume,
      });
    } catch (e) {
      print('Error updating volume: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update volume: $e')),
        );
      }
    }
  }

  /// Toggles the mute status of the speaker device in Firestore.
  Future<void> _toggleMuteStatus(bool newMuteStatus) async {
    setState(() {
      _isMuted = newMuteStatus;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'isMuted': newMuteStatus,
      });
    } catch (e) {
      print('Error toggling mute: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle mute: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Speaker Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          final currentVolume = (liveDeviceData?['volume'] as num?)?.toDouble() ?? _volume;
          final currentMuteStatus = liveDeviceData?['isMuted'] ?? _isMuted;
          final isSwitchedOn = liveDeviceData?['isSwitchedOn'] ?? false;


          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Power:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        try {
                          await _firestore.collection('devices').doc(widget.deviceId).update({
                            'isSwitchedOn': value,
                          });
                        } catch (e) {
                          print('Error toggling power: $e');
                        }
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Volume: ${currentVolume.toInt()}%',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Slider(
                  value: currentVolume,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: currentVolume.round().toString(),
                  onChanged: (double value) {
                    _updateVolume(value);
                  },
                  activeColor: Colors.teal,
                  inactiveColor: Colors.teal.withOpacity(0.3),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Mute:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: currentMuteStatus,
                      onChanged: (value) {
                        _toggleMuteStatus(value);
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Specific control screen for TV devices.
class TvControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const TvControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<TvControlScreen> createState() => _TvControlScreenState();
}

class _TvControlScreenState extends State<TvControlScreen> {
  double _volume = 0.0;
  int _channel = 1;

  @override
  void initState() {
    super.initState();
    _volume = (widget.deviceData['volume'] as num?)?.toDouble() ?? 50.0;
    _channel = (widget.deviceData['channel'] as num?)?.toInt() ?? 1;
  }

  /// Updates the volume of the TV device in Firestore.
  Future<void> _updateVolume(double newVolume) async {
    setState(() {
      _volume = newVolume;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'volume': newVolume,
      });
    } catch (e) {
      print('Error updating TV volume: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update TV volume: $e')),
        );
      }
    }
  }

  /// Changes the channel of the TV device in Firestore.
  Future<void> _changeChannel(int delta) async {
    int newChannel = _channel + delta;
    if (newChannel < 1) newChannel = 1; // Prevent negative channels
    setState(() {
      _channel = newChannel;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'channel': newChannel,
      });
    } catch (e) {
      print('Error changing TV channel: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to change TV channel: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'TV Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          final currentVolume = (liveDeviceData?['volume'] as num?)?.toDouble() ?? _volume;
          final currentChannel = (liveDeviceData?['channel'] as num?)?.toInt() ?? _channel;
          final isSwitchedOn = liveDeviceData?['isSwitchedOn'] ?? false;


          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Power:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        try {
                          await _firestore.collection('devices').doc(widget.deviceId).update({
                            'isSwitchedOn': value,
                          });
                        } catch (e) {
                          print('Error toggling power: $e');
                        }
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Channel: $currentChannel',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: isSwitchedOn ? () => _changeChannel(-1) : null,
                      child: const Icon(Icons.arrow_downward),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: isSwitchedOn ? () => _changeChannel(1) : null,
                      child: const Icon(Icons.arrow_upward),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Volume: ${currentVolume.toInt()}%',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Slider(
                  value: currentVolume,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: currentVolume.round().toString(),
                  onChanged: isSwitchedOn ? (double value) {
                    _updateVolume(value);
                  } : null, // Disable slider if TV is off
                  activeColor: Colors.teal,
                  inactiveColor: Colors.teal.withOpacity(0.3),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Specific control screen for Door Lock devices.
class DoorLockControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const DoorLockControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<DoorLockControlScreen> createState() => _DoorLockControlScreenState();
}

class _DoorLockControlScreenState extends State<DoorLockControlScreen> {
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _isLocked = widget.deviceData['isLocked'] ?? false;
  }

  /// Toggles the lock status of the door lock device in Firestore.
  Future<void> _toggleLockStatus(bool newLockStatus) async {
    setState(() {
      _isLocked = newLockStatus;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'isLocked': newLockStatus,
      });
    } catch (e) {
      print('Error toggling lock status: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle lock status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Door Lock Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          final currentLockStatus = liveDeviceData?['isLocked'] ?? _isLocked;

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      Icon(
                        currentLockStatus ? Icons.lock : Icons.lock_open,
                        size: 100,
                        color: currentLockStatus ? Colors.redAccent : Colors.teal,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        currentLockStatus ? 'Status: Locked' : 'Status: Unlocked',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: currentLockStatus ? Colors.redAccent : Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        onPressed: () {
                          _toggleLockStatus(!currentLockStatus); // Toggle lock status
                        },
                        icon: Icon(currentLockStatus ? Icons.lock_open : Icons.lock),
                        label: Text(currentLockStatus ? 'Unlock' : 'Lock'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          textStyle: const TextStyle(fontSize: 18),
                          backgroundColor: currentLockStatus ? Colors.teal : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Specific control screen for AC devices.
class AcControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const AcControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<AcControlScreen> createState() => _AcControlScreenState();
}

class _AcControlScreenState extends State<AcControlScreen> {
  double _temperature = 24.0; // Default temperature
  String _mode = 'cool'; // Default mode

  @override
  void initState() {
    super.initState();
    _temperature = (widget.deviceData['temperature'] as num?)?.toDouble() ?? 24.0;
    _mode = widget.deviceData['mode'] ?? 'cool';
  }

  /// Updates the temperature of the AC device in Firestore.
  Future<void> _updateTemperature(double newTemp) async {
    setState(() {
      _temperature = newTemp;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'temperature': newTemp,
      });
    } catch (e) {
      print('Error updating AC temperature: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update AC temperature: $e')),
        );
      }
    }
  }

  /// Updates the mode of the AC device in Firestore.
  Future<void> _updateMode(String newMode) async {
    setState(() {
      _mode = newMode;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'mode': newMode,
      });
    } catch (e) {
      print('Error updating AC mode: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update AC mode: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'AC Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          final currentTemperature = (liveDeviceData?['temperature'] as num?)?.toDouble() ?? _temperature;
          final currentMode = liveDeviceData?['mode'] ?? _mode;
          final isSwitchedOn = liveDeviceData?['isSwitchedOn'] ?? false;


          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Power:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        try {
                          await _firestore.collection('devices').doc(widget.deviceId).update({
                            'isSwitchedOn': value,
                          });
                        } catch (e) {
                          print('Error toggling power: $e');
                        }
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Temperature: ${currentTemperature.toInt()}°C',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Slider(
                  value: currentTemperature,
                  min: 16,
                  max: 30,
                  divisions: 14, // 16 to 30
                  label: currentTemperature.round().toString(),
                  onChanged: isSwitchedOn ? (double value) {
                    _updateTemperature(value);
                  } : null, // Disable slider if AC is off
                  activeColor: Colors.teal,
                  inactiveColor: Colors.teal.withOpacity(0.3),
                ),
                const SizedBox(height: 20),
                Text(
                  'Mode: ${currentMode.toUpperCase()}',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ChoiceChip(
                      label: const Text('Cool'),
                      selected: currentMode == 'cool',
                      selectedColor: Colors.teal,
                      onSelected: isSwitchedOn ? (selected) {
                        if (selected) _updateMode('cool');
                      } : null,
                    ),
                    ChoiceChip(
                      label: const Text('Heat'),
                      selected: currentMode == 'heat',
                      selectedColor: Colors.teal,
                      onSelected: isSwitchedOn ? (selected) {
                        if (selected) _updateMode('heat');
                      } : null,
                    ),
                    ChoiceChip(
                      label: const Text('Fan'),
                      selected: currentMode == 'fan',
                      selectedColor: Colors.teal,
                      onSelected: isSwitchedOn ? (selected) {
                        if (selected) _updateMode('fan');
                      } : null,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Specific control screen for Fan devices.
class FanControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const FanControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<FanControlScreen> createState() => _FanControlScreenState();
}

class _FanControlScreenState extends State<FanControlScreen> {
  int _speed = 0; // 0 for off, 1-3 for speeds

  @override
  void initState() {
    super.initState();
    _speed = (widget.deviceData['speed'] as num?)?.toInt() ?? 0;
  }

  /// Updates the speed of the fan device in Firestore.
  Future<void> _updateSpeed(int newSpeed) async {
    setState(() {
      _speed = newSpeed;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'speed': newSpeed,
      });
    } catch (e) {
      print('Error updating fan speed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update fan speed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Fan Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          final currentSpeed = (liveDeviceData?['speed'] as num?)?.toInt() ?? _speed;
          final isSwitchedOn = liveDeviceData?['isSwitchedOn'] ?? false;


          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Power:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        try {
                          await _firestore.collection('devices').doc(widget.deviceId).update({
                            'isSwitchedOn': value,
                            // If turning off, set speed to 0
                            'speed': value ? currentSpeed : 0,
                          });
                        } catch (e) {
                          print('Error toggling power: $e');
                        }
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Speed: ${isSwitchedOn ? currentSpeed : 'Off'}',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Slider(
                  value: currentSpeed.toDouble(),
                  min: 0,
                  max: 3, // Assuming 3 speeds + off
                  divisions: 3,
                  label: currentSpeed.round().toString(),
                  onChanged: isSwitchedOn ? (double value) {
                    _updateSpeed(value.toInt());
                  } : null, // Disable slider if fan is off
                  activeColor: Colors.teal,
                  inactiveColor: Colors.teal.withOpacity(0.3),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: isSwitchedOn ? () => _updateSpeed(1) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentSpeed == 1 ? Colors.teal : null,
                      ),
                      child: const Text('Speed 1'),
                    ),
                    ElevatedButton(
                      onPressed: isSwitchedOn ? () => _updateSpeed(2) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentSpeed == 2 ? Colors.teal : null,
                      ),
                      child: const Text('Speed 2'),
                    ),
                    ElevatedButton(
                      onPressed: isSwitchedOn ? () => _updateSpeed(3) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentSpeed == 3 ? Colors.teal : null,
                      ),
                      child: const Text('Speed 3'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Specific control screen for Gas Flame devices.
class GasFlameControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const GasFlameControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<GasFlameControlScreen> createState() => _GasFlameControlScreenState();
}

class _GasFlameControlScreenState extends State<GasFlameControlScreen> {
  double _intensity = 0.0; // 0 for off, 1-100 for intensity

  @override
  void initState() {
    super.initState();
    _intensity = (widget.deviceData['intensity'] as num?)?.toDouble() ?? 0.0;
  }

  /// Updates the intensity of the gas flame device in Firestore.
  Future<void> _updateIntensity(double newIntensity) async {
    setState(() {
      _intensity = newIntensity;
    });
    try {
      await _firestore.collection('devices').doc(widget.deviceId).update({
        'intensity': newIntensity,
        'isSwitchedOn': newIntensity > 0, // Automatically turn on if intensity > 0
      });
    } catch (e) {
      print('Error updating gas flame intensity: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update gas flame intensity: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Gas Flame Control'),
        backgroundColor: const Color(0xFF262A34),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data?.data() as Map<String, dynamic>?;
          final currentIntensity = (liveDeviceData?['intensity'] as num?)?.toDouble() ?? _intensity;
          final isSwitchedOn = liveDeviceData?['isSwitchedOn'] ?? false;


          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.deviceData['name']} Status:',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${widget.deviceData['location'] ?? 'N/A'}',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Power:',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        try {
                          await _firestore.collection('devices').doc(widget.deviceId).update({
                            'isSwitchedOn': value,
                            'intensity': value ? currentIntensity : 0.0, // Set intensity to 0 if turning off
                          });
                        } catch (e) {
                          print('Error toggling power: $e');
                        }
                      },
                      activeColor: Colors.teal,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Intensity: ${currentIntensity.toInt()}%',
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
                Slider(
                  value: currentIntensity,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: currentIntensity.round().toString(),
                  onChanged: (double value) {
                    _updateIntensity(value);
                  },
                  activeColor: Colors.teal,
                  inactiveColor: Colors.teal.withOpacity(0.3),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: currentIntensity == 0 ? () => _updateIntensity(50.0) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentIntensity > 0 ? Colors.teal : null,
                      ),
                      child: const Text('Turn On'),
                    ),
                    ElevatedButton(
                      onPressed: currentIntensity > 0 ? () => _updateIntensity(0.0) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentIntensity == 0 ? Colors.redAccent : null,
                      ),
                      child: const Text('Turn Off'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


// -------------------------------------------------
// Home Screen
// Displays a greeting, a grid of smart devices (fetched from Firestore),
// a "New Device Found" section, and a bottom navigation bar.
// -------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Dummy data for rooms (can be extended with Firestore in future updates)
  final List<String> _roomFilters = ['All', 'Living Room', 'Bedroom', 'Kitchen'];
  String _selectedRoom = 'All'; // Default selected room filter

  /// Function to update device status in Firebase Firestore.
  /// Takes the device document ID and the new boolean status.
  Future<void> _toggleDeviceStatus(String deviceId, bool newStatus) async {
    try {
      // Update the 'isSwitchedOn' field for the specified device document
      await _firestore.collection('devices').doc(deviceId).update({
        'isSwitchedOn': newStatus,
      });
      print('Device $deviceId status updated to $newStatus');
    } catch (e) {
      // Log and display any errors during the update
      print('Error updating device status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update device status: $e')),
      );
    }
  }

  /// Builds the greeting section at the top of the home screen.
  /// Displays a time-based greeting (Good Morning/Afternoon/Evening) and current time.
  Widget _buildGreetingSection(BuildContext context) {
    String greeting;
    final hour = DateTime.now().hour; // Get current hour

    // Determine greeting based on time of day
    if (hour < 12) {
      greeting = 'Good Morning!';
    } else if (hour < 18) {
      greeting = 'Good Afternoon!';
    } else {
      greeting = 'Good Evening!';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 60.0), // Increased top padding
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          StreamBuilder(
            // StreamBuilder to update the time display every second
            stream: Stream.periodic(const Duration(seconds: 1)),
            builder: (context, snapshot) {
              return Text(
                DateFormat('hh:mm a').format(DateTime.now()), // Format current time
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[400],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Builds a horizontal scrollable list of room filters.
  Widget _buildRoomFilterSection() {
    return SizedBox(
      height: 50, // Height for the horizontal list
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _roomFilters.length,
        itemBuilder: (context, index) {
          final room = _roomFilters[index];
          final isSelected = _selectedRoom == room;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: ChoiceChip(
              label: Text(room),
              selected: isSelected,
              selectedColor: Colors.teal,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: const Color(0xFF262A34),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedRoom = room; // Update selected room filter
                  });
                }
              },
            ),
          );
        },
      ),
    );
  }

  /// Builds a single device card widget for the GridView.
  /// Displays device name, icon, status, and a switch to toggle its state.
  /// Now also handles navigation to specific control screens and shows summary info.
  Widget _buildDeviceCard(BuildContext context, Map<String, dynamic> deviceData, String deviceId) {
    bool isSwitchedOn = deviceData['isSwitchedOn'] ?? false;
    IconData deviceIcon = IconData(deviceData['iconCodePoint'] ?? Icons.device_unknown.codePoint, fontFamily: 'MaterialIcons');

    // Determine the summary text based on device type and state
    String summaryText;
    if (!isSwitchedOn) {
      summaryText = 'Off';
    } else {
      switch (deviceData['type']) {
        case 'light':
          final brightness = (deviceData['brightness'] as num?)?.toInt() ?? 0;
          summaryText = 'Brightness: $brightness%';
          break;
        case 'speaker':
          final volume = (deviceData['volume'] as num?)?.toInt() ?? 0;
          final isMuted = deviceData['isMuted'] ?? false;
          summaryText = isMuted ? 'Muted' : 'Volume: $volume%';
          break;
        case 'tv':
          final channel = (deviceData['channel'] as num?)?.toInt() ?? 1;
          final volume = (deviceData['volume'] as num?)?.toInt() ?? 0;
          summaryText = 'Ch: $channel, Vol: $volume%';
          break;
        case 'ac':
          final temperature = (deviceData['temperature'] as num?)?.toInt() ?? 0;
          final mode = deviceData['mode'] ?? 'N/A';
          summaryText = 'Temp: $temperature°C, Mode: ${mode.toUpperCase()}';
          break;
        case 'fan':
          final speed = (deviceData['speed'] as num?)?.toInt() ?? 0;
          summaryText = 'Speed: $speed';
          break;
        case 'gas_flame':
          final intensity = (deviceData['intensity'] as num?)?.toInt() ?? 0;
          summaryText = 'Intensity: $intensity%';
          break;
        case 'lock':
          final isLocked = deviceData['isLocked'] ?? false;
          summaryText = isLocked ? 'Locked' : 'Unlocked';
          break;
        default:
          summaryText = 'Active'; // Generic status if type not matched
      }
    }


    return LayoutBuilder(builder: (context, constraints) {
      return InkWell( // Use InkWell for tap detection and visual feedback
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          // Navigate to device-specific control screen based on 'type' field
          Widget targetScreen;
          switch (deviceData['type']) {
            case 'light':
              targetScreen = LightControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            case 'speaker':
              targetScreen = SpeakerControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            case 'tv':
              targetScreen = TvControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            case 'lock':
              targetScreen = DoorLockControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            case 'ac': // AC control screen
              targetScreen = AcControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            case 'fan': // Fan control screen
              targetScreen = FanControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            case 'gas_flame': // Gas Flame control screen
              targetScreen = GasFlameControlScreen(deviceData: deviceData, deviceId: deviceId);
              break;
            default:
              targetScreen = DeviceControlScreen(deviceData: deviceData, deviceId: deviceId);
          }
          Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFF262A34), // Card background color
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 10,
                offset: const Offset(0, 5), // Drop shadow for depth
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    deviceIcon, // Dynamic icon
                    size: constraints.maxWidth * 0.1, // Responsive icon size
                    color: Colors.teal,
                  ),
                  const Icon(
                    Icons.more_horiz, // Placeholder for more options
                    color: Colors.grey,
                  ),
                ],
              ),
              Text(
                deviceData['name'] ?? 'Unknown Device', // Dynamic device name
                style: TextStyle(
                  fontSize: constraints.maxWidth * 0.04, // Responsive font size
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              // Display the dynamic summary text
              Text(
                summaryText,
                style: TextStyle(
                    fontSize: constraints.maxWidth * 0.03,
                    color: Colors.grey[400]), // Responsive font size
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isSwitchedOn ? 'On' : 'Off', // Display current power status
                    style: TextStyle(
                      fontSize: constraints.maxWidth * 0.04, // Responsive font size
                      fontWeight: FontWeight.bold,
                      color: isSwitchedOn ? Colors.teal : Colors.redAccent, // Color based on status
                    ),
                  ),
                  Switch(
                    value: isSwitchedOn,
                    onChanged: (value) {
                      _toggleDeviceStatus(deviceId, value); // Call function to update Firestore
                    },
                    activeColor: Colors.teal,
                    inactiveTrackColor: Colors.grey[600],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  /// Builds the "New Device Found" section.
  Widget _buildNewDeviceFound(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.blue[900], // Distinct background color
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'New Device Found',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
          Text(
            'Tap to connect it >',
            style: TextStyle(fontSize: 14, color: Colors.lightBlueAccent),
          ),
        ],
      ),
    );
  }

  /// Builds the Floating Action Button for adding new devices.
  Widget _buildFloatingActionButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        // Show a simple dialog as a placeholder for adding a new device UI
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Add New Device'),
              content: const Text('Device adding UI will be implemented here.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    // In a full implementation, this would navigate to a form
                    // to add a new device to Firestore.
                    Navigator.of(context).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
      backgroundColor: Colors.teal,
      shape: const CircleBorder(), // Circular shape
      child: const Icon(
        Icons.add,
        size: 30,
        color: Colors.white,
      ),
    );
  }

  /// Builds the custom Bottom Navigation Bar.
  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomAppBar(
      color: const Color(0xFF262A34), // Bottom bar background color
      shape: const CircularNotchedRectangle(), // Notch for the FAB
      notchMargin: 10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.dashboard, color: Colors.white70),
            onPressed: () {
              // Current page is Home, so no action needed for this button press.
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white70),
            onPressed: () {
              // This is a placeholder for navigating to a user profile screen.
              // Example: Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()));
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181A20),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildGreetingSection(context), // Display greeting and time
            const SizedBox(height: 20), // Reduced spacing slightly
            _buildRoomFilterSection(), // New: Room filter chips
            const SizedBox(height: 20),
            Expanded(
              // StreamBuilder listens for real-time updates from Firestore's 'devices' collection
              child: StreamBuilder<QuerySnapshot>(
                stream: _selectedRoom == 'All'
                    ? _firestore.collection('devices').snapshots() // No filter if 'All' selected
                    : _firestore.collection('devices').where('location', isEqualTo: _selectedRoom).snapshots(), // Filter by selected room
                builder: (context, snapshot) {
                  // Handle error state
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  // Show a loading indicator while data is being fetched
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // If no documents are found, display a message
                  if (snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        _selectedRoom == 'All'
                            ? 'No smart devices found. Add one!'
                            : 'No devices found in $_selectedRoom. Try another room or add a device.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    );
                  }

                  // Map Firestore documents to a list of device data (including document ID)
                  final devices = snapshot.data!.docs.map((doc) {
                    return {
                      'id': doc.id, // Get the unique document ID
                      ...doc.data() as Map<String, dynamic>, // Get all fields from the document
                    };
                  }).toList();

                  // Build a GridView of device cards based on fetched data
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 columns in the grid
                      crossAxisSpacing: 20, // Horizontal spacing
                      mainAxisSpacing: 20, // Vertical spacing
                      childAspectRatio: 0.9, // Aspect ratio of each card
                    ),
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      // Pass device data and ID to the device card builder
                      return _buildDeviceCard(context, devices[index], devices[index]['id']);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _buildNewDeviceFound(context), // Display "New Device Found" section
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(context), // Add FAB
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked, // Position FAB
      bottomNavigationBar: _buildBottomNavigationBar(context), // Add bottom navigation
    );
  }
}
