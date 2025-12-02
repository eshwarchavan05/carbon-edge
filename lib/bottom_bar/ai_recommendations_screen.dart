import 'dart:async';
import 'dart:convert';

import 'package:carbonedge/data/machine_data.dart';
import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/neon_card.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

// ==================== MODEL CLASS ====================
class AIPrediction {
  final String plantId;
  final String timestamp;
  final String severity;
  final double anomalyScore;
  final double confidence;
  final double stability;
  final double rollingAvg;
  final double rollingStd;
  final List<TopCause> topCauses;
  final String rootCause;
  final String recommendation;
  final bool bufferFilled;
  final int bufferLen;

  AIPrediction({
    required this.plantId,
    required this.timestamp,
    required this.severity,
    required this.anomalyScore,
    required this.confidence,
    required this.stability,
    required this.rollingAvg,
    required this.rollingStd,
    required this.topCauses,
    required this.rootCause,
    required this.recommendation,
    required this.bufferFilled,
    required this.bufferLen,
  });

  factory AIPrediction.fromJson(Map<String, dynamic> json) {
    return AIPrediction(
      plantId: json['plant_id'] ?? '',
      timestamp: json['timestamp'] ?? '',
      severity: json['severity'] ?? 'normal',
      anomalyScore: (json['anomaly_score'] ?? 0).toDouble(),
      confidence: (json['confidence'] ?? 0).toDouble(),
      stability: (json['stability'] ?? 0).toDouble(),
      rollingAvg: (json['rolling_avg'] ?? 0).toDouble(),
      rollingStd: (json['rolling_std'] ?? 0).toDouble(),
      topCauses: (json['top_causes'] as List?)
          ?.map((c) => TopCause.fromJson(c))
          .toList() ??
          [],
      rootCause: json['root_cause'] ?? '',
      recommendation: json['recommendation'] ?? '',
      bufferFilled: json['buffer_filled'] ?? false,
      bufferLen: json['buffer_len'] ?? 0,
    );
  }
}

class TopCause {
  final String sensor;
  final double impact;

  TopCause({required this.sensor, required this.impact});

  factory TopCause.fromJson(Map<String, dynamic> json) {
    return TopCause(
      sensor: json['sensor'] ?? '',
      impact: (json['impact'] ?? 0).toDouble(),
    );
  }
}

// ==================== WEBSOCKET SERVICE ====================
class WebSocketService {
  final String url;
  WebSocketChannel? _channel;
  final _controller = StreamController<AIPrediction>.broadcast();

  WebSocketService(this.url);

  Stream<AIPrediction> get stream => _controller.stream;

  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _channel!.stream.listen(
            (data) {
          try {
            final json = jsonDecode(data);
            final prediction = AIPrediction.fromJson(json);
            _controller.add(prediction);
          } catch (e) {
            print('Error parsing WebSocket data: $e');
          }
        },
        onError: (error) {
          print('WebSocket error: $error');
          _reconnect();
        },
        onDone: () {
          print('WebSocket connection closed');
          _reconnect();
        },
      );
    } catch (e) {
      print('Connection error: $e');
      _reconnect();
    }
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 5), () {
      connect();
    });
  }

  void dispose() {
    _channel?.sink.close();
    _controller.close();
  }
}

// ==================== GEMINI AI SERVICE ====================
class GeminiService {
  late final GenerativeModel _model;

  // TODO: Replace with your actual Gemini API key
  static const String apiKey = 'SOHANKEY';

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );
  }

  Future<String> enhanceDescriptionWithGemini(
      String rootCause, String recommendation) async {
    try {
      final prompt = '''
You are an industrial AI assistant. Rewrite the following root cause and recommendation into a more detailed, human-readable explanation suitable for supervisors and plant managers. Keep it technically accurate but easy to understand.

Root Cause:
$rootCause

Recommendation:
$recommendation

Provide a single improved paragraph.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text ?? 'Unable to enhance description';
    } catch (e) {
      print('Gemini API error: $e');
      return '$rootCause\n$recommendation'; // Fallback to original
    }
  }
}

// ==================== MAIN APP ====================
void main() {
  runApp(const CarbonEdgeApp());
}

class CarbonEdgeApp extends StatelessWidget {
  const CarbonEdgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CarbonEdge AI Optimization',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        primaryColor: const Color(0xFFFF7A33),
        fontFamily: 'Roboto',
      ),
      home: const AIOptimizationPage(),
    );
  }
}

// ==================== MAIN PAGE ====================
class AIOptimizationPage extends StatefulWidget {
  const AIOptimizationPage({super.key});

  @override
  State<AIOptimizationPage> createState() => _AIOptimizationPageState();
}

class _AIOptimizationPageState extends State<AIOptimizationPage> {
  late WebSocketService _wsService;
  late GeminiService _geminiService;
  String? _enhancedDescription;
  bool _isEnhancing = false;

  @override
  void initState() {
    super.initState();
    // TODO: Replace with your actual WebSocket URL
    _wsService = WebSocketService('ws://10.236.96.173:8000/ws');
    _wsService.connect();
    _geminiService = GeminiService();
  }

  @override
  void dispose() {
    _wsService.dispose();
    super.dispose();
  }

  Future<void> _enhanceWithGemini(AIPrediction prediction) async {
    setState(() {
      _isEnhancing = true;
    });

    final enhanced = await _geminiService.enhanceDescriptionWithGemini(
      prediction.rootCause,
      prediction.recommendation,
    );

    setState(() {
      _enhancedDescription = enhanced;
      _isEnhancing = false;
    });
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return const Color(0xFFFF3333);
      case 'warning':
        return const Color(0xFFFFAA33);
      case 'normal':
        return const Color(0xFF33FF88);
      default:
        return const Color(0xFF33AAFF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<AIPrediction>(
        stream: _wsService.stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }

          if (!snapshot.hasData) {
            return _buildNoDataState();
          }

          final prediction = snapshot.data!;

          // Auto-enhance on new data
          if (_enhancedDescription == null && !_isEnhancing) {
            _enhanceWithGemini(prediction);
          }

          return _buildDashboard(prediction);
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFFFF7A33),
          ),
          const SizedBox(height: 20),
          Text(
            'Connecting to AI System...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: Color(0xFFFF3333),
            size: 64,
          ),
          const SizedBox(height: 20),
          Text(
            'Connection Error',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            error,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sensors_off,
            color: Colors.white.withOpacity(0.3),
            size: 64,
          ),
          const SizedBox(height: 20),
          Text(
            'Waiting for data...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(AIPrediction prediction) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(prediction),
                const SizedBox(height: 24),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildMainContent(prediction),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 1,
                        child: _buildSidePanel(prediction),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildMainContent(prediction),
                      const SizedBox(height: 24),
                      _buildSidePanel(prediction),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(AIPrediction prediction) {
    return NeonCard(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI OPTIMIZATION RECOMMENDATIONS',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF7A33),
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: Colors.white.withOpacity(0.6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      prediction.timestamp,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Icon(
                      Icons.factory,
                      size: 16,
                      color: Colors.white.withOpacity(0.6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      prediction.plantId.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _buildSeverityBadge(prediction.severity),
          ],
        ),
      ),
    );
  }

  Widget _buildSeverityBadge(String severity) {
    final color = _getSeverityColor(severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        severity.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 16,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMainContent(AIPrediction prediction) {
    return Column(
      children: [
        _buildRecommendationCard(prediction),
        const SizedBox(height: 24),
        _buildTopCausesCard(prediction),
        const SizedBox(height: 24),
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildRecommendationCard(AIPrediction prediction) {
    return NeonCard(
      glowColor: const Color(0xFFFF7A33),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.psychology,
                  color: Color(0xFFFF7A33),
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'AI ANALYSIS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF7A33),
                    letterSpacing: 1.2,
                  ),
                ),
                const Spacer(),
                if (_isEnhancing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFFF7A33),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (_enhancedDescription != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A33).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFF7A33).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  _enhancedDescription!,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.6,
                  ),
                ),
              ),
            ] else ...[
              _buildInfoRow('Root Cause', prediction.rootCause, Icons.warning),
              const SizedBox(height: 16),
              _buildInfoRow('Recommendation', prediction.recommendation,
                  Icons.lightbulb),
            ],
            const SizedBox(height: 20),
            _buildAnomalyMeter(prediction.anomalyScore),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFFFF7A33)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF7A33),
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            color: Colors.white.withOpacity(0.85),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildAnomalyMeter(double score) {
    final percentage = (score * 100).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'ANOMALY SCORE',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF7A33),
                letterSpacing: 0.8,
              ),
            ),
            Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF7A33),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: score,
            minHeight: 20,
            backgroundColor: Colors.white.withOpacity(0.1),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF7A33)),
          ),
        ),
      ],
    );
  }

  Widget _buildTopCausesCard(AIPrediction prediction) {
    return NeonCard(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.list_alt,
                  color: Color(0xFF33AAFF),
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'TOP CONTRIBUTING SENSORS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF33AAFF),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...prediction.topCauses.map((cause) => _buildCauseBar(cause)),
          ],
        ),
      ),
    );
  }

  Widget _buildCauseBar(TopCause cause) {
    final maxImpact = 2.0; // Adjust based on your data range
    final normalizedImpact = (cause.impact / maxImpact).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cause.sensor.toUpperCase().replaceAll('_', ' '),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                cause.impact.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF33AAFF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: normalizedImpact,
              minHeight: 12,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor:
              const AlwaysStoppedAnimation<Color>(Color(0xFF33AAFF)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidePanel(AIPrediction prediction) {
    return NeonCard(
      glowColor: const Color(0xFF33FF88),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.insights,
                  color: Color(0xFF33FF88),
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'AI REASONING',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF33FF88),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildMetricTile(
              'Rolling Average',
              prediction.rollingAvg.toStringAsFixed(4),
              Icons.trending_up,
            ),
            const SizedBox(height: 16),
            _buildMetricTile(
              'Rolling Std Dev',
              prediction.rollingStd.toStringAsFixed(4),
              Icons.show_chart,
            ),
            const SizedBox(height: 16),
            _buildMetricTile(
              'Confidence',
              '${prediction.confidence.toStringAsFixed(1)}%',
              Icons.verified,
            ),
            const SizedBox(height: 16),
            _buildMetricTile(
              'Stability',
              '${prediction.stability.toStringAsFixed(1)}%',
              Icons.balance,
            ),
            const SizedBox(height: 16),
            _buildMetricTile(
              'Buffer Status',
              prediction.bufferFilled ? 'FULL' : 'FILLING',
              Icons.storage,
            ),
            const SizedBox(height: 16),
            _buildMetricTile(
              'Buffer Length',
              '${prediction.bufferLen}',
              Icons.data_array,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF33FF88), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF33FF88),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: NeonButton(
            label: 'APPROVE ACTION',
            icon: Icons.check_circle,
            color: const Color(0xFF33FF88),
            onPressed: () {
              _showActionDialog(true);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: NeonButton(
            label: 'REJECT ACTION',
            icon: Icons.cancel,
            color: const Color(0xFFFF3333),
            onPressed: () {
              _showActionDialog(false);
            },
          ),
        ),
      ],
    );
  }

  void _showActionDialog(bool approved) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        title: Text(
          approved ? 'Action Approved' : 'Action Rejected',
          style: TextStyle(
            color: approved ? const Color(0xFF33FF88) : const Color(0xFFFF3333),
          ),
        ),
        content: Text(
          approved
              ? 'The recommended action has been approved and will be executed.'
              : 'The recommended action has been rejected.',
          style: TextStyle(color: Colors.white.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: Color(0xFFFF7A33)),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== CUSTOM WIDGETS ====================
class NeonCard extends StatelessWidget {
  final Widget child;
  final Color glowColor;

  const NeonCard({
    super.key,
    required this.child,
    this.glowColor = const Color(0xFFFF7A33),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: glowColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class NeonButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const NeonButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color, width: 2),
        ),
        elevation: 0,
      ).copyWith(
        overlayColor: WidgetStateProperty.all(color.withOpacity(0.3)),
        shadowColor: WidgetStateProperty.all(color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

//Sohan
