import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: BalanceGameScreen(),
  ));
}

class BalanceGameScreen extends StatefulWidget {
  const BalanceGameScreen({super.key});

  @override
  State<BalanceGameScreen> createState() => _BalanceGameScreenState();
}

class _BalanceGameScreenState extends State<BalanceGameScreen> {
  double ballX = 150;
  double ballY = 300;
  double targetX = 200;
  double targetY = 400;
  double ballSize = 50;
  double targetSize = 60;
  double speed = 1.5; // điều chỉnh tốc độ cho dễ điều khiển

  late StreamSubscription<AccelerometerEvent> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = accelerometerEvents.listen((AccelerometerEvent event) {
      setState(() {
        // Điều khiển bi theo độ nghiêng
        ballX -= event.x * speed;
        ballY += event.y * speed;

        // Giới hạn trong màn hình
        final w = MediaQuery.of(context).size.width;
        final h = MediaQuery.of(context).size.height;
        ballX = ballX.clamp(0, w - ballSize);
        ballY = ballY.clamp(0, h - ballSize);

        _checkWinCondition();
      });
    });
  }

  void _checkWinCondition() {
    double ballCenterX = ballX + ballSize / 2;
    double ballCenterY = ballY + ballSize / 2;
    double targetCenterX = targetX + targetSize / 2;
    double targetCenterY = targetY + targetSize / 2;

    double distance = sqrt(
      pow(ballCenterX - targetCenterX, 2) + pow(ballCenterY - targetCenterY, 2),
    );

    if (distance < (targetSize / 2)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Bạn đã đưa quả bi đến đích!'),
          duration: Duration(seconds: 2),
        ),
      );
      _moveTargetToRandomPosition();
    }
  }

  void _moveTargetToRandomPosition() {
    final random = Random();
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    setState(() {
      targetX = random.nextDouble() * (w - targetSize);
      targetY = random.nextDouble() * (h - targetSize - 150);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.lightBlue[50],
        body: Stack(
          children: [
          // Đích
          Positioned(
          left: targetX,
          top: targetY,
          child: Container(
            width: targetSize,
            height: targetSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey, width: 4),
            ),
          ),
        ),

        // Quả bi
        Positioned(
          left: ballX,
          top: ballY,
          child: Container(
            width: ballSize,
            height: ballSize,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
            ),
          ),
        ),

            // Tiêu đề
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '📱 Nghiêng máy (hoặc dùng cảm biến ảo) để di chuyển quả bi!',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
    );
  }
}