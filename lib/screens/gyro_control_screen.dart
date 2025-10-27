import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/bluetooth_service.dart';
import '../widgets/movable_object.dart';

class GyroControlScreen extends StatefulWidget {
  const GyroControlScreen({super.key});

  @override
  State<GyroControlScreen> createState() => _GyroControlScreenState();
}

class _GyroControlScreenState extends State<GyroControlScreen> {
  final GyroBluetoothService _bluetoothService = GyroBluetoothService();
  double _objectX = 150;
  double _objectY = 300;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _bluetoothService.dataStream.listen((data) {
      setState(() {
        _objectX += data['x']! * 50;
        _objectY += data['y']! * 50;
        _objectX = _objectX.clamp(0, MediaQuery.of(context).size.width - 50);
        _objectY = _objectY.clamp(0, MediaQuery.of(context).size.height - 50);
      });
    });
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
                    title: Text(
                      device.platformName.isEmpty
                          ? 'Bilinmeyen'
                          : device.platformName,
                    ),
                    subtitle: Text(device.remoteId.toString()),
                    onTap: () async {
                      await FlutterBluePlus.stopScan();
                      Navigator.pop(context);
                      await _bluetoothService.connect(device);
                      setState(() => _isConnected = true);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gyro Kontrol'),
        actions: [
          IconButton(
            icon: Icon(
              _isConnected ? Icons.bluetooth_connected : Icons.bluetooth,
            ),
            onPressed: _isConnected ? null : _showDeviceList,
          ),
        ],
      ),
      body: Stack(
        children: [MovableObject(x: _objectX, y: _objectY)],
      ),
    );
  }

  @override
  void dispose() {
    _bluetoothService.dispose();
    super.dispose();
  }
}
