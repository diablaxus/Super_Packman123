import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'music_service.dart';
import 'constants.dart';
import 'game_map.dart';
import 'game_painter.dart';
import 'win_dialog.dart';
import 'menu_screen.dart';

class GameScreen extends StatefulWidget {
  final Color pacmanColor;
  
  const GameScreen({super.key, required this.pacmanColor});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double pacmanX = 1.0;
  double pacmanY = 1.0;
  int score = 0;
  String direction = 'right';
  late Timer gameTimer;
  bool gameRunning = true;
  final MusicService _musicService = MusicService();

  @override
  void initState() {
    super.initState();
    _musicService.initialize();
    _musicService.playBackgroundMusic();
    GameMap.resetMap();
    startGame();
  }

  void startGame() {
    gameTimer = Timer.periodic(
      const Duration(milliseconds: 80),
      (timer) {
        if (gameRunning) {
          movePacman();
        }
      },
    );
  }

  @override
  void dispose() {
    gameTimer.cancel();
    _musicService.stopMusic();
    super.dispose();
  }

  void resetGame() {
    setState(() {
      pacmanX = 1.0;
      pacmanY = 1.0;
      score = 0;
      direction = 'right';
      gameRunning = true;
      GameMap.resetMap();
    });
  }

  void movePacman() {
    setState(() {
      double newX = pacmanX;
      double newY = pacmanY;

      switch (direction) {
        case 'right':
          newX += 0.25;
          break;
        case 'left':
          newX -= 0.25;
          break;
        case 'up':
          newY -= 0.25;
          break;
        case 'down':
          newY += 0.25;
          break;
      }

      // Verificar colisión en la nueva posición
      int targetGridX = newX.round();
      int targetGridY = newY.round();
      
      // Verificar también las esquinas para mejor detección de colisión
      bool canMove = !GameMap.isWall(targetGridX, targetGridY);
      
      // Verificación adicional para movimientos en diagonal o entre celdas
      if (canMove) {
        // Verificar en la dirección del movimiento
        switch (direction) {
          case 'right':
            canMove = !GameMap.isWall((newX + 0.4).round(), newY.round());
            break;
          case 'left':
            canMove = !GameMap.isWall((newX - 0.4).round(), newY.round());
            break;
          case 'up':
            canMove = !GameMap.isWall(newX.round(), (newY - 0.4).round());
            break;
          case 'down':
            canMove = !GameMap.isWall(newX.round(), (newY + 0.4).round());
            break;
        }
      }

      if (canMove) {
        pacmanX = newX;
        pacmanY = newY;

        int gridX = pacmanX.round();
        int gridY = pacmanY.round();
        
        final cell = GameMap.layout[gridY][gridX];
        if (cell == 2) {
          GameMap.layout[gridY][gridX] = 0;
          score += kNormalDotPoints;
        } else if (cell == 3) {
          GameMap.layout[gridY][gridX] = 0;
          score += kPowerDotPoints;
        }

        // Verificar si se comieron todos los puntos
        bool allDotsEaten = true;
        for (int y = 0; y < kMapHeight; y++) {
          for (int x = 0; x < kMapWidth; x++) {
            if (GameMap.layout[y][x] == 2 || GameMap.layout[y][x] == 3) {
              allDotsEaten = false;
              break;
            }
          }
          if (!allDotsEaten) break;
        }

        if (allDotsEaten) {
          gameRunning = false;
          showWinDialog(context, score, resetGame);
        }
      }
    });
  }

  void changeDirection(String newDirection) {
    if (gameRunning) {
      setState(() {
        direction = newDirection;
      });
    }
  }

  void _handleSwipe(DragUpdateDetails details) {
    if (!gameRunning) return;
    
    // Detectar la dirección del swipe basado en el delta
    final double dx = details.delta.dx;
    final double dy = details.delta.dy;
    
    // Determinar si el movimiento es más horizontal o vertical
    if (dx.abs() > dy.abs()) {
      // Movimiento horizontal
      if (dx > 0) {
        changeDirection('right');
      } else {
        changeDirection('left');
      }
    } else {
      // Movimiento vertical
      if (dy > 0) {
        changeDirection('down');
      } else {
        changeDirection('up');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      autofocus: true,
      focusNode: FocusNode()..requestFocus(),
      onKey: (RawKeyEvent event) {
        if (event is RawKeyDownEvent && gameRunning) {
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            changeDirection('right');
          } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            changeDirection('left');
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            changeDirection('up');
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            changeDirection('down');
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Column(
              children: [
                // Barra superior con score, reset y botón de menú
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.grey[900],
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        // Botón de menú
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () {
                            _musicService.stopMusic();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => const MenuScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Score: $score',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                gameRunning ? '🎮 Jugando...' : '⏸️ Pausa',
                                style: TextStyle(
                                  color: gameRunning ? Colors.green : Colors.orange,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: resetGame,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Reset'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Área del juego con detección de gestos
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Calcular tamaño adaptativo
                        double maxWidth = constraints.maxWidth * 0.95;
                        double maxHeight = constraints.maxHeight * 0.85;
                        double aspectRatio = 700 / 433;
                        
                        double width, height;
                        if (maxWidth / maxHeight > aspectRatio) {
                          height = maxHeight;
                          width = height * aspectRatio;
                        } else {
                          width = maxWidth;
                          height = width / aspectRatio;
                        }
                        
                        return GestureDetector(
                          onPanUpdate: _handleSwipe,
                          child: Container(
                            width: width,
                            height: height,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.blue, width: 3),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: CustomPaint(
                              painter: GamePainter(
                                pacmanX: pacmanX,
                                pacmanY: pacmanY,
                                direction: direction,
                                pacmanColor: widget.pacmanColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}