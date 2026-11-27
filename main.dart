import 'package:flutter/material.dart';
import 'package:adivery/adivery.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adivery Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AdHomePage(),
    );
  }
}

class AdHomePage extends StatefulWidget {
  const AdHomePage({super.key});

  @override
  State<AdHomePage> createState() => _AdHomePageState();
}

class _AdHomePageState extends State<AdHomePage> {
  static const String appId = '6b734857-7645-40fa-a202-6c01e852d5e5';
  static const String placementId = '8e7519a5-1e39-4f2c-b9c8-8dba719c82d6';

  String _statusMessage = 'در حال آماده‌سازی تبلیغ...';
  bool _isAdReady = false;

  @override
  void initState() {
    super.initState();
    _initAdivery();
  }

  void _initAdivery() {
    AdiveryPlugin.initialize(appId);
    AdiveryPlugin.setLoggingEnabled(true);
    _prepareInterstitialAd();
  }

  void _prepareInterstitialAd() {
    setState(() {
      _statusMessage = 'در حال بارگذاری تبلیغ میان‌صفحه‌ای...';
      _isAdReady = false;
    });
    AdiveryPlugin.prepareInterstitialAd(placementId);
    _checkAdStatusLoop();
  }

  void _checkAdStatusLoop() async {
    for (int i = 0; i < 15; i++) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      bool isLoaded = await AdiveryPlugin.isLoaded(placementId) ?? false;
      if (isLoaded) {
        setState(() {
          _isAdReady = true;
          _statusMessage = 'تبلیغ آماده نمایش است';
        });
        return;
      }
    }
    if (mounted && !_isAdReady) {
      setState(() {
        _statusMessage = 'تبلیغ آماده نشد. دوباره تلاش کنید.';
      });
    }
  }

  Future<void> _showInterstitialAd() async {
    bool isLoaded = await AdiveryPlugin.isLoaded(placementId) ?? false;
    if (isLoaded) {
      AdiveryPlugin.show(placementId);
      setState(() {
        _isAdReady = false;
        _statusMessage = 'تبلیغ نمایش داده شد. در حال دریافت تبلیغ بعدی...';
      });
      await Future.delayed(const Duration(seconds: 2));
      _prepareInterstitialAd();
    } else {
      setState(() {
        _statusMessage = 'تبلیغ هنوز آماده نیست، در حال بارگذاری مجدد...';
      });
      _prepareInterstitialAd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نمایش تبلیغ ادیوری'),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _showInterstitialAd,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('نمایش'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
