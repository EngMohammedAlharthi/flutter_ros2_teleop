import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() => runApp(const RosTeleopApp());

class RosTeleopApp extends StatelessWidget {
  const RosTeleopApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ROS Teleop',
      home: const TeleopPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TeleopPage extends StatefulWidget {
  const TeleopPage({super.key});
  @override
  State<TeleopPage> createState() => _TeleopPageState();
}

class _TeleopPageState extends State<TeleopPage> {
  WebSocketChannel? _chan;
  bool _connected = false;

  final _urlCtrl = TextEditingController(text: 'ws://192.168.1.10:9090');
  final _topicCtrl = TextEditingController(text: '/turtle1/cmd_vel');

  double _v = 0.0;
  double _w = 0.0;

  void _connect() {
    try {
      _chan = WebSocketChannel.connect(Uri.parse(_urlCtrl.text.trim()));
      _chan!.sink.add(jsonEncode({
        "op": "advertise",
        "topic": _topicCtrl.text.trim(),
        "type": "geometry_msgs/Twist"
      }));
      setState(() => _connected = true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to connect: $e')),
      );
    }
  }

  void _publish() {
    if (_chan == null) return;
    final msg = {
      "op": "publish",
      "topic": _topicCtrl.text.trim(),
      "msg": {
        "linear": {"x": _v, "y": 0.0, "z": 0.0},
        "angular": {"x": 0.0, "y": 0.0, "z": _w}
      }
    };
    _chan!.sink.add(jsonEncode(msg));
  }

  void _stop() {
    setState(() {
      _v = 0.0;
      _w = 0.0;
    });
    _publish();
  }

  void _disconnect() {
    if (_chan != null) {
      _chan!.sink.add(jsonEncode({
        "op": "unadvertise",
        "topic": _topicCtrl.text.trim(),
      }));
      _chan!.sink.close();
      _chan = null;
    }
    setState(() => _connected = false);
  }

  @override
  void dispose() {
    _disconnect();
    _urlCtrl.dispose();
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ROS Teleop (Flutter)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'ROSBridge URL (ws://IP:9090)')),
            const SizedBox(height: 8),
            TextField(controller: _topicCtrl, decoration: const InputDecoration(labelText: 'Topic (e.g., /cmd_vel or /turtle1/cmd_vel)')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _connected ? null : _connect,
                    child: const Text('Connect'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _connected ? _disconnect : null,
                    child: const Text('Disconnect'),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text('Linear X: ${_v.toStringAsFixed(2)} m/s'),
            Slider(
              value: _v, min: -1.0, max: 1.0, divisions: 40,
              onChanged: _connected ? (val) => setState(() => _v = val) : null,
              onChangeEnd: (_) => _publish(),
            ),
            const SizedBox(height: 8),
            Text('Angular Z: ${_w.toStringAsFixed(2)} rad/s'),
            Slider(
              value: _w, min: -2.0, max: 2.0, divisions: 80,
              onChanged: _connected ? (val) => setState(() => _w = val) : null,
              onChangeEnd: (_) => _publish(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _connected ? _stop : null, child: const Text('STOP')),
          ],
        ),
      ),
    );
  }
}
