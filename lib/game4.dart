import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'gameover.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: CatchGamePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CatchGamePage extends StatefulWidget {
  const CatchGamePage({super.key});

  @override
  State<CatchGamePage> createState() => _CatchGamePageState();
}

class _CatchGamePageState extends State<CatchGamePage> {
  static const int cols = 4; // レーン数
  static const int maxMiss = 5;
  static const List<double> colX = [-0.75, -0.25, 0.25, 0.75];

  final rand = Random();

  late int basketCol;      // 顔のレーン
  late bool movingRight;   // 右に動いているか
  late int itemCol;        // ハートのレーン
  late double itemY;       // 落下の位置（0.0〜1.0）
  late double itemVy;      // 落下の速度
  late double gravity;     // 重力
  late int score;
  late int miss;
  late bool isGameOver;
  late bool isLoveFace;    // 😍 かどうか

  late Timer timer;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    basketCol = 1; // ちょい左スタート
    movingRight = true;
    itemCol = rand.nextInt(cols);
    itemY = 0.0;
    itemVy = 0.0;
    gravity = 0.8;
    score = 0;
    miss = 0;
    isGameOver = false;
    isLoveFace = false;

    timer = Timer.periodic(const Duration(milliseconds: 16), _update);
  }

  void _restartGame() {
    timer.cancel();
    _startNewGame();
  }

  void _gameOver() {
    setState(() {
      isGameOver = true;
    });
    timer.cancel();
  }

  void _update(Timer _) {
    if (!mounted || isGameOver) return;

    setState(() {
      const double dt = 0.016;
      itemVy += gravity * dt;
      itemY += itemVy * dt;

      if (itemY >= 1.0) {
        final bool caught = (itemCol == basketCol);
        _resetItem(caught);
      }
    });
  }

  void _resetItem(bool caught) {
    if (caught) {
      // キャッチしたとき
      score++;
      gravity = min(gravity + 0.1, 2.0); // だんだん速く
      isLoveFace = true;                 // 😍 にする

      // ちょっとしたら🙂に戻す
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted || isGameOver) return;
        setState(() {
          isLoveFace = false;
        });
      });
    } else {
      // 取り逃したとき
      miss++;
      if (miss >= maxMiss) {
        _gameOver();
        return;
      }
    }

    // 次のハートを上からスタート
    itemY = 0.0;
    itemVy = 0.0;
    itemCol = rand.nextInt(cols);
  }

  // タップされたら、顔を左右に「往復」移動
  void _onTap() {
    if (isGameOver) return;

    setState(() {
      if (movingRight) {
        if (basketCol < cols - 1) {
          basketCol++;
        } else {
          movingRight = false;
          basketCol--;
        }
      } else {
        if (basketCol > 0) {
          basketCol--;
        } else {
          movingRight = true;
          basketCol++;
        }
      }
    });
  }

  // 5点ごとにレベルアップ表示
  int get level => 1 + (score ~/ 5);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap, // ← 画面タップで顔が動く
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // タイトル（UIは元のまま雰囲気だけ変更）
                  Text(
                    '💖 収穫ゲーム 💖',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text('スコア：$score  ミス：$miss / $maxMiss'),
                  Text('レベル：$level  重力：${gravity.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),
                  // 白いカード部分（UIそのまま）
                  Container(
                    width: 220,
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        // 💖 落ちてくるハート
                        Align(
                          alignment: Alignment(
                            colX[itemCol],
                            -0.8 + itemY * 1.4,
                          ),
                          child: const Text(
                            '💖',
                            style: TextStyle(fontSize: 32),
                          ),
                        ),
                        // 🙂 / 😍 顔（カゴの代わり）
                        Align(
                          alignment: Alignment(
                            colX[basketCol],
                            0.7,
                          ),
                          child: Text(
                            isLoveFace ? '😍' : '🙂',
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('タップすると顔が左右に動くよ'),
                ],
              ),
            ),
            if (isGameOver)
              Positioned.fill(
                child: GameOverOverlay(
                  score: score,
                  onRestart: _restartGame,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
