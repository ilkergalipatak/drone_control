import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class GyroBluetoothService {
  BluetoothDevice? _device;
  final StreamController<Map<String, double>> _dataController = StreamController.broadcast();
  String _buffer = '';

  Stream<Map<String, double>> get dataStream => _dataController.stream;

  Future<void> connect(BluetoothDevice device) async {
    _device = device;
    await device.connect();
    
    List<BluetoothService> services = await device.discoverServices();
    
    for (var service in services) {
      for (var char in service.characteristics) {
        if (char.properties.notify) {
          await char.setNotifyValue(true);
          char.onValueReceived.listen((value) {
            _buffer += String.fromCharCodes(value);
            if (_buffer.contains('\n') || _buffer.contains('\r')) {
              List<String> lines = _buffer.split(RegExp(r'[\r\n]+'));
              for (var line in lines) {
                if (line.isNotEmpty) {
                  _parseGyroData(line.trim());
                }
              }
              _buffer = lines.last.contains(',') ? '' : lines.last;
            }
          });
        }
      }
    }
  }

  void _parseGyroData(String data) {
    try {
      final parts = data.split(',');
      if (parts.length == 2) {
        _dataController.add({
          'x': double.parse(parts[0]),
          'y': double.parse(parts[1]),
        });
      }
    } catch (e) {}
  }

  void disconnect() {
    _device?.disconnect();
  }

  void dispose() {
    disconnect();
    _dataController.close();
  }
}
