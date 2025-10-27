import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:async';

class DroneControlScreen extends StatefulWidget {
  const DroneControlScreen({super.key});

  @override
  State<DroneControlScreen> createState() => _DroneControlScreenState();
}

class _DroneControlScreenState extends State<DroneControlScreen> {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;
  bool _isConnected = false;
  double _pitch = 0;
  double _roll = 0;
  Timer? _sendTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
    _sendTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_isConnected) _sendData();
    });
  }

  Future<void> _sendData() async {
    if (_characteristic == null) return;
    String data = '${_pitch.toStringAsFixed(2)},${_roll.toStringAsFixed(2)}\n';
    await _characteristic!.write(data.codeUnits);
  }

  Future<void> _showDeviceList() async {
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cihaz Seç'),
        content: StreamBuilder<List<ScanResult>>(
          stream: FlutterBluePlus.scanResults,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            return SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final device = snapshot.data![index].device;
                  return ListTile(
                    title: Text(device.platformName.isEmpty ? 'Bilinmeyen' : device.platformName),
                    subtitle: Text(device.remoteId.toString()),
                    onTap: () async {
                      await FlutterBluePlus.stopScan();
                      Navigator.pop(context);
                      await _connect(device);
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _connect(BluetoothDevice device) async {
    _device = device;
    await device.connect();
    List<BluetoothService> services = await device.discoverServices();
    for (var service in services) {
      for (var char in service.characteristics) {
        if (char.properties.write) {
          _characteristic = char;
          if (mounted) setState(() => _isConnected = true);
          return;
        }
      }
    }
  }

  void _disconnect() async {
    await _device?.disconnect();
    if (mounted) {
      setState(() {
        _isConnected = false;
        _device = null;
        _characteristic = null;
      });
    }
  }

  void _updateControl(String direction, bool pressed) {
    if (!mounted) return;
    setState(() {
      switch (direction) {
        case 'up': _pitch = pressed ? -1 : 0; break;
        case 'down': _pitch = pressed ? 1 : 0; break;
        case 'left': _roll = pressed ? -1 : 0; break;
        case 'right': _roll = pressed ? 1 : 0; break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: const Text('Drone Kontrol'),
        actions: [
          IconButton(
            icon: Icon(_isConnected ? Icons.bluetooth_connected : Icons.bluetooth),
            onPressed: _isConnected ? _disconnect : _showDeviceList,
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTapDown: (_) => _updateControl('up', true),
                  onTapUp: (_) => _updateControl('up', false),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.arrow_upward, size: 40, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTapDown: (_) => _updateControl('left', true),
                      onTapUp: (_) => _updateControl('left', false),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.arrow_back, size: 40, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTapDown: (_) => _updateControl('right', true),
                      onTapUp: (_) => _updateControl('right', false),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.arrow_forward, size: 40, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTapDown: (_) => _updateControl('down', true),
                  onTapUp: (_) => _updateControl('down', false),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.arrow_downward, size: 40, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Pitch: ${_pitch.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 20)),
                const SizedBox(height: 10),
                Text('Roll: ${_roll.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 20)),
                const SizedBox(height: 20),
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Container(
                          width: 15,
                          height: 15,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        ),
                      ),
                      Positioned(
                        left: 67.5 + (_roll * 40),
                        top: 67.5 + (_pitch * 40),
                        child: Container(
                          width: 15,
                          height: 15,
                          decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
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
    );
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _disconnect();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }
}
