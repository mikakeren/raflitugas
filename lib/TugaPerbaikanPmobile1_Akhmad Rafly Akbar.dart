import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const StopwatchApp());
}

class StopwatchApp extends StatefulWidget {
  const StopwatchApp({super.key});

  @override
  State<StopwatchApp> createState() => _StopwatchAppState();
}

class _StopwatchAppState extends State<StopwatchApp> {
  bool _isDarkMode = true;

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode
          ? ThemeData.dark().copyWith(useMaterial3: true)
          : ThemeData.light().copyWith(useMaterial3: true),
      home: StopwatchPage(
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class StopwatchPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const StopwatchPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;

  final List<int> _lapTimes = [];
  int _lastLapTimestamp = 0;

  String _format(int ms) {
    final h = (ms ~/ 3600000).toString().padLeft(2, '0');
    final m = ((ms % 3600000) ~/ 60000).toString().padLeft(2, '0');
    final s = ((ms % 60000) ~/ 1000).toString().padLeft(2, '0');
    final milli = ((ms % 1000) ~/ 10).toString().padLeft(2, '0');
    return "$h:$m:$s.$milli";
  }

  bool get _isRunning => _stopwatch.isRunning;
  String get _currentTime => _format(_stopwatch.elapsedMilliseconds);

  void _start() {
    if (_stopwatch.isRunning) return;
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      setState(() {});
    });
  }

  void _pause() {
    _stopwatch.stop();
    _timer?.cancel();
    setState(() {});
  }

  void _reset() {
    _stopwatch.reset();
    _lapTimes.clear();
    _lastLapTimestamp = 0;
    _timer?.cancel();
    setState(() {});
  }

  void _lap() {
    if (!_stopwatch.isRunning) return;
    final now = _stopwatch.elapsedMilliseconds;
    _lapTimes.insert(0, now - _lastLapTimestamp);
    _lastLapTimestamp = now;
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.isDarkMode ? Colors.grey.shade900 : Colors.white;

    final fastest = _lapTimes.isEmpty ? null : _lapTimes.reduce((a, b) => a < b ? a : b);
    final slowest = _lapTimes.isEmpty ? null : _lapTimes.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black : Colors.grey.shade200,
      body: Column(
        children: [
          // ===== HEADER =====
          Container(
            height: 110,
            padding: const EdgeInsets.only(top: 40, left: 16, right: 16),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'STOPWATCH',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: widget.isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: Icon(
                      widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: widget.isDarkMode ? Colors.white : Colors.black,
                    ),
                    onPressed: widget.onToggleTheme,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ===== TIMER + GIF (Hanya muncul saat running) =====
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _gif(_isRunning),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  _currentTime,
                  style: TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: widget.isDarkMode ? Colors.white : Colors.black,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              _gif(_isRunning),
            ],
          ),

          const SizedBox(height: 20),

          // ===== MODERN BUTTONS =====
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _animatedBtn(Icons.play_arrow, Colors.green, _start),
              _animatedBtn(Icons.pause, Colors.orange, _pause),
              _animatedBtn(Icons.flag, Colors.blue, _lap),
              _animatedBtn(Icons.restart_alt, Colors.red, _reset),
            ],
          ),

          const SizedBox(height: 16),

          // ===== LAP LIST =====
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: _lapTimes.isEmpty
                  ? Center(child: Text('No laps recorded'))
                  : ListView.builder(
                      itemCount: _lapTimes.length,
                      itemBuilder: (context, index) {
                        final lap = _lapTimes[index];
                        Color bgColor = widget.isDarkMode
                            ? Colors.grey.shade800
                            : Colors.grey.shade300;
                        if (lap == fastest) bgColor = Colors.green.shade400;
                        if (lap == slowest) bgColor = Colors.red.shade400;

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Lap ${_lapTimes.length - index}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                _format(lap),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== GIF dengan AnimatedOpacity =====
  Widget _gif(bool visible) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: visible ? 1 : 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Image.asset(
          'asset/cat.gif', // pastikan sudah di pubspec.yaml
          width: 100,
          height: 100,
        ),
      ),
    );
  }

  // ===== Animated Button =====
  Widget _animatedBtn(IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 6,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
