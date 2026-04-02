import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

/// A unified AI service that fetches a text response from Google Gemini
/// and optionally speaks it aloud via ElevenLabs text-to-speech.
class KiyoAiService {
  // ---------------------------------------------------------------------------
  // Configuration (loaded once from .env.local)
  // ---------------------------------------------------------------------------
  static final String _geminiApiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
  static final String _elevenLabsApiKey = dotenv.env['ELEVENLABS_API_KEY'] ?? '';

  /// Default ElevenLabs voice ID – "Rachel" (warm, calm female voice).
  /// Change this to any voice ID from your ElevenLabs dashboard.
  static const String _defaultVoiceId = '21m00Tcm4TlvDq8ikWAM';

  /// The Gemini model to use for text generation.
  static const String _geminiModel = 'gemini-2.5-flash';

  // Reusable audio player instance
  static final AudioPlayer _audioPlayer = AudioPlayer();

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// The single entry-point the rest of the app should call.
  ///
  /// 1. Sends [userMessage] to Gemini and gets a text reply.
  /// 2. If [speakResponse] is `true` (default), plays the reply as audio via
  ///    ElevenLabs TTS.
  ///
  /// Returns the Gemini text response so the caller can also display it in the
  /// UI.
  ///
  /// Throws an [Exception] if either API call fails.
  static Future<String> askAndSpeak(
    String userMessage, {
    bool speakResponse = true,
    String? systemPrompt,
    String? voiceId,
  }) async {
    // 1️⃣  Get text from Gemini
    final reply = await getGeminiResponse(
      userMessage,
      systemPrompt: systemPrompt,
    );

    // 2️⃣  Speak it (fire-and-forget so the UI gets the text immediately)
    if (speakResponse && reply.isNotEmpty) {
      // We intentionally do NOT await here so the text can be shown first.
      // Errors are logged but not thrown so the caller still gets the text.
      speakText(reply, voiceId: voiceId).catchError((e) {
        debugPrint('[KiyoAiService] TTS error: $e');
      });
    }

    return reply;
  }

  // ---------------------------------------------------------------------------
  // Gemini – Text Generation
  // ---------------------------------------------------------------------------

  /// Calls the Gemini REST API and returns the model's text reply.
  static Future<String> getGeminiResponse(
    String userMessage, {
    String? systemPrompt,
  }) async {
    assert(_geminiApiKey.isNotEmpty, 'GEMINI_API_KEY is not set in .env.local');

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$_geminiModel:generateContent?key=$_geminiApiKey',
    );

    // Build the request body
    final body = <String, dynamic>{
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userMessage},
          ],
        },
      ],
    };

    // Optionally prepend a system instruction
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      body['system_instruction'] = {
        'parts': [
          {'text': systemPrompt},
        ],
      };
    }

    // Generation config tuned for a warm, concise assistant
    body['generationConfig'] = {
      'temperature': 0.7,
      'maxOutputTokens': 512,
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini API error ${response.statusCode}: ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    // Navigate the response: candidates[0].content.parts[0].text
    final candidates = json['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini returned no candidates.');
    }
    final parts =
        (candidates[0]['content']['parts'] as List<dynamic>?) ?? [];
    if (parts.isEmpty) {
      throw Exception('Gemini returned empty parts.');
    }
    return (parts[0]['text'] as String?) ?? '';
  }

  // ---------------------------------------------------------------------------
  // ElevenLabs – Text-to-Speech
  // ---------------------------------------------------------------------------

  /// Converts [text] to speech using ElevenLabs and plays it through the
  /// device speaker.
  static Future<void> speakText(
    String text, {
    String? voiceId,
  }) async {
    assert(
      _elevenLabsApiKey.isNotEmpty,
      'ELEVENLABS_API_KEY is not set in .env.local',
    );

    final effectiveVoiceId = voiceId ?? _defaultVoiceId;

    final url = Uri.parse(
      'https://api.elevenlabs.io/v1/text-to-speech/$effectiveVoiceId',
    );

    final response = await http.post(
      url,
      headers: {
        'xi-api-key': _elevenLabsApiKey,
        'Content-Type': 'application/json',
        'Accept': 'audio/mpeg',
      },
      body: jsonEncode({
        'text': text,
        'model_id': 'eleven_multilingual_v2',
        'voice_settings': {
          'stability': 0.5,
          'similarity_boost': 0.75,
          'style': 0.0,
          'use_speaker_boost': true,
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'ElevenLabs API error ${response.statusCode}: ${response.body}',
      );
    }

    // Play the returned MP3 bytes
    final audioBytes = response.bodyBytes;
    await _playAudioBytes(audioBytes);
  }

  /// Stops any currently-playing audio.
  static Future<void> stopSpeaking() async {
    await _audioPlayer.stop();
  }

  /// Returns `true` while audio is actively playing.
  static bool get isSpeaking =>
      _audioPlayer.playing && _audioPlayer.processingState != ProcessingState.completed;

  /// Dispose the audio player when the app is shutting down.
  static Future<void> dispose() async {
    await _audioPlayer.dispose();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Feeds raw MP3 bytes into [just_audio] via a custom [StreamAudioSource].
  static Future<void> _playAudioBytes(Uint8List bytes) async {
    await _audioPlayer.stop();
    await _audioPlayer.setAudioSource(_BytesAudioSource(bytes));
    await _audioPlayer.play();
  }
}

// -----------------------------------------------------------------------------
// Custom StreamAudioSource for playing in-memory bytes with just_audio
// -----------------------------------------------------------------------------

class _BytesAudioSource extends StreamAudioSource {
  final Uint8List _bytes;

  _BytesAudioSource(this._bytes);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final effectiveStart = start ?? 0;
    final effectiveEnd = end ?? _bytes.length;

    return StreamAudioResponse(
      sourceLength: _bytes.length,
      contentLength: effectiveEnd - effectiveStart,
      offset: effectiveStart,
      stream: Stream.value(_bytes.sublist(effectiveStart, effectiveEnd)),
      contentType: 'audio/mpeg',
    );
  }
}
