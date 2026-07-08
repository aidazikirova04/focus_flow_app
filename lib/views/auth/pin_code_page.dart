import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart'; // Жаңы пакетти импорттодук
import 'package:provider/provider.dart';
import '../../view_models/todo_view_model.dart';
import '../home/home_page.dart';

class PinCodePage extends StatefulWidget {
  const PinCodePage({super.key});

  @override
  State<PinCodePage> createState() => _PinCodePageState();
}

class _PinCodePageState extends State<PinCodePage> {
  final List<int> _pin = [];
  String? _savedPin;
  bool _isSettingUp = false;
  final LocalAuthentication _auth = LocalAuthentication(); // Биометрика куралы

  @override
  void initState() {
    super.initState();
    _checkExistingPin();
  }

  void _checkExistingPin() async {
    final viewModel = Provider.of<TodoViewModel>(context, listen: false);
    final pin = await viewModel.getPinCode();
    setState(() {
      if (pin == null) {
        _isSettingUp = true;
      } else {
        _savedPin = pin;
        // Эгер пароль мурда сакталган болсо, дароо Face ID / Манжа изин сурайбыз!
        _authenticateWithBiometrics();
      }
    });
  }

  // БИОМЕТРИКА КҮЙГҮЗҮҮ ФУНКЦИЯСЫ:
  Future<void> _authenticateWithBiometrics() async {
    try {
      // Телефондо биометрикалык сканерлер барбы же жокпу текшеребиз
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();

      if (canAuthenticate) {
        // Телефондун өзүнүн Face ID / Манжа изи терезесин ачабыз
  final bool didAuthenticate = await _auth.authenticate(
  localizedReason: 'Please authenticate to unlock FocusFlow',
          
        );

        if (didAuthenticate) {
          _goToHomeScreen(); // Ийгиликтүү өтсө башкы бетке өтөбүз!
        }
      }
    } catch (e) {
      debugPrint('Biometrics error: $e');
    }
  }

  void _onNumberPressed(int number) async {
    if (_pin.length < 4) {
      setState(() {
        _pin.add(number);
      });
    }

    if (_pin.length == 4) {
      final enteredPin = _pin.join();
      final viewModel = Provider.of<TodoViewModel>(context, listen: false);

      if (_isSettingUp) {
        await viewModel.savePinCode(enteredPin);
        _goToHomeScreen();
      } else {
        if (enteredPin == _savedPin) {
          _goToHomeScreen();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Incorrect code! Please try again ❌'),
              backgroundColor: Colors.redAccent,
            ),
          );
          setState(() {
            _pin.clear();
          });
        }
      }
    }
  }

  void _onDeletePressed() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin.removeLast();
      });
    }
  }

  void _goToHomeScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.lock_outline_rounded, size: 50, color: Colors.cyanAccent),
            const SizedBox(height: 20),
            Text(
              _isSettingUp ? 'Set your security code' : 'Enter your security code',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final isFilled = index < _pin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? Colors.cyanAccent : Colors.transparent,
                    border: Border.all(color: Colors.white30, width: 2),
                    boxShadow: isFilled ? [
                      BoxShadow(color: Colors.cyanAccent.withOpacity(0.5), blurRadius: 10)
                    ] : [],
                  ),
                );
              }),
            ),
            const SizedBox(height: 50),
            
            // САНДЫК КЛАВИАТУРА БӨЛҮМҮ
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  childAspectRatio: 1.3,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  // 1. СОЛ ЖАК АСТЫ: Эгер пароль орнотулган болсо, Face ID / Манжа изинин баскычын чыгарабыз
                  if (index == 9) {
                    return !_isSettingUp 
                        ? InkWell(
                            onTap: _authenticateWithBiometrics, // Басканда кайра сурайт
                            borderRadius: BorderRadius.circular(50),
                            child: const Center(
                              child: Icon(Icons.fingerprint_rounded, color: Colors.cyanAccent, size: 36),
                            ),
                          )
                        : const SizedBox.shrink();
                  }
                  
                  // 2. ОҢ ЖАК АСТЫ: Өчүрүү баскычы
                  if (index == 11) {
                    return InkWell(
                      onTap: _onDeletePressed,
                      borderRadius: BorderRadius.circular(50),
                      child: const Center(child: Icon(Icons.backspace_outlined, color: Colors.white)),
                    );
                  }

                  // 3. Кадимки сандар
                  final number = index == 10 ? 0 : index + 1;
                  return InkWell(
                    onTap: () => _onNumberPressed(number),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                      child: Center(
                        child: Text(
                          '$number',
                          style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
