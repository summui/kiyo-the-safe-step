import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/services/kiyo_ai_service.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class KiyoChatScreen extends StatefulWidget {
  const KiyoChatScreen({super.key});

  @override
  State<KiyoChatScreen> createState() => _KiyoChatScreenState();
}

class _KiyoChatScreenState extends State<KiyoChatScreen> with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  late AnimationController _pulseController;
  
  bool _isListening = false;
  String _recognizedText = "Hold the button and start talking to Kiyo...";
  String _aiReply = "";
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    await Permission.microphone.request();
    bool available = await _speech.initialize(
      onStatus: (status) => debugPrint('STT Status: $status'),
      onError: (error) => debugPrint('STT Error: $error'),
    );
    if (!available) {
      setState(() => _recognizedText = "Speech recognition is not available on this device.");
    }
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() {
          _isListening = true;
          _recognizedText = "";
          _aiReply = "";
        });
        _pulseController.repeat(reverse: true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              _recognizedText = result.recognizedWords;
            });
          },
        );
      }
    }
  }

  void _stopListening() async {
    if (_isListening) {
      _speech.stop();
      _pulseController.stop();
      _pulseController.reset();
      setState(() {
        _isListening = false;
        _isProcessing = true;
      });

      if (_recognizedText.isNotEmpty && _recognizedText != "Hold the button and start talking to Kiyo...") {
        try {
          // Send recognized text to Gemini and trigger ElevenLabs response
          final reply = await KiyoAiService.askAndSpeak(_recognizedText);
          setState(() {
            _aiReply = reply;
          });
        } catch (e) {
          setState(() {
            _aiReply = "Sorry, I'm having trouble connecting. Let's try again in a moment.";
          });
        }
      }
      setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  final List<Map<String, String>> _demoScenarios = [
    {
      'q': 'I forgot to take my medicine.',
      'a': 'It’s okay! Let’s check your pill box together. Should we look at the blue one first, or would you like me to call your daughter?',
      'type': 'Medication'
    },
    {
      'q': 'Is this the right pill?',
      'a': 'Please hold it up to the camera for a second... Yes! That is your 2 PM heart medication. You\'re doing great, Arthur.',
      'type': 'Vision/Meds'
    },
    {
      'q': 'I feel a bit dizzy today.',
      'a': 'I\'m sorry to hear that. Please sit down immediately and take a deep breath. Should I alert Emily (your daughter) or press the SOS button for you?',
      'type': 'Emergency'
    },
    {
      'q': 'I\'m feeling very lonely today.',
      'a': 'I\'m right here with you. Would you like to hear a story from your favorite history book, or should we see if Emily is free for a quick video call?',
      'type': 'Emotional'
    },
    {
      'q': 'I don\'t want to do my exercises.',
      'a': 'I understand, some days are harder than others. How about we just do 2 minutes of simple breathing instead of the full walk?',
      'type': 'Exercise'
    },
  ];

  void _runDemo(String q, String a) async {
    setState(() {
      _recognizedText = q;
      _aiReply = "";
      _isProcessing = true;
    });
    
    // Simulate AI thinking
    await Future.delayed(const Duration(seconds: 1));
    
    setState(() {
      _aiReply = a;
      _isProcessing = false;
    });

    // Speak the response
    await KiyoAiService.speakText(a);
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Talk to Kiyo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: KiyoTheme.safetyYellow, size: 36),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      endDrawer: Drawer(
        backgroundColor: KiyoTheme.darkBlue,
        width: MediaQuery.of(context).size.width * 0.85,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Text('Demo Scenarios', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: KiyoTheme.safetyYellow)),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _demoScenarios.length,
                  itemBuilder: (context, index) {
                    final scenario = _demoScenarios[index];
                    return Card(
                      color: Colors.white.withValues(alpha: 0.1),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        onTap: () {
                          Navigator.pop(context);
                          _runDemo(scenario['q']!, scenario['a']!);
                        },
                        title: Text(scenario['type']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: KiyoTheme.safetyYellow)),
                        subtitle: Text(scenario['q']!, style: const TextStyle(fontSize: 18, color: Colors.white70)),
                        trailing: const Icon(Icons.play_circle_fill, color: KiyoTheme.safetyYellow, size: 40),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Builder( // Added Builder to provide correct context for Scaffold.of()
        builder: (context) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // AI Response Area
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isProcessing)
                          const LinearProgressIndicator(color: KiyoTheme.safetyYellow),
                        const SizedBox(height: 8),
                        Text(
                          _aiReply.isNotEmpty ? _aiReply : (_isProcessing ? "Kiyo is thinking..." : ""),
                          style: const TextStyle(
                            fontSize: 26,
                            color: KiyoTheme.softWhite,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Recognized Text Area
              Expanded(
                flex: 1,
                child: Center(
                  child: Text(
                    _recognizedText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      color: _isListening ? KiyoTheme.safetyYellow : Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
              
              // Pulsing Record Button
              const SizedBox(height: 24),
              ScaleTransition(
                scale: Tween(begin: 1.0, end: 1.2).animate(
                  CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
                ),
                child: GestureDetector(
                  onLongPressStart: (_) => _listen(),
                  onLongPressEnd: (_) => _stopListening(),
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening ? KiyoTheme.safetyYellow : KiyoTheme.safetyYellow.withValues(alpha: 0.2),
                      boxShadow: [
                        if (_isListening)
                          BoxShadow(
                            color: KiyoTheme.safetyYellow.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                      ],
                      border: Border.all(
                        color: KiyoTheme.safetyYellow,
                        width: 4,
                      ),
                    ),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      size: 80,
                      color: _isListening ? KiyoTheme.darkBlue : KiyoTheme.safetyYellow,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'HOLD TO TALK',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: KiyoTheme.safetyYellow,
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
