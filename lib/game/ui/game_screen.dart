import 'package:flame/game.dart';
import 'package:flame/widgets.dart';
import 'package:flutter/material.dart';
import '../pandabelly_game.dart';
import '../constants.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final PandabellyGame game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = PandabellyGame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      game.saveState();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D241F),
      body: SafeArea(
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                game.handleTap();
                game.handlePanStart(details.localPosition.dx);
              },
              onPanStart: (details) {
                game.handlePanStart(details.localPosition.dx);
              },
              onPanUpdate: (details) {
                game.handlePanUpdate(details.localPosition.dx);
              },
              onPanEnd: (_) {
                game.handlePanEnd();
              },
              onPanCancel: () {
                game.handlePanEnd();
              },
              child: GameWidget(game: game),
            ),
            _Hud(game: game),
            _buildLevelProgress(game),
            _buildToast(game),
            _buildSkillButton(game),
            _buildPauseButton(game),
            _buildMuteButton(game),
            _buildOverlay(game),
            _buildBottomBar(game),
            _buildShopIconOnGameOver(game),
            _buildShopModal(game),
            _buildPauseOverlay(game),
            _buildTutorialOverlay(game),
          ],
        ),
      ),
    );
  }
}

Widget _buildLevelProgress(PandabellyGame game) {
  return Positioned(
    top: 56,
    left: 12,
    right: 12,
    child: ValueListenableBuilder<double>(
      valueListenable: game.levelProgressNotifier,
      builder: (context, progress, _) {
        return ValueListenableBuilder<int>(
          valueListenable: game.levelNotifier,
          builder: (context, level, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0x33003028),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Stack(
                  children: [
                    FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFA7FF76),
                              const Color(0xFFFFE070),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

Widget _buildToast(PandabellyGame game) {
  return Positioned(
    top: 84,
    left: 0,
    right: 0,
    child: ValueListenableBuilder<String>(
      valueListenable: game.toastNotifier,
      builder: (context, message, _) {
        if (message.isEmpty) return const SizedBox.shrink();
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xBB224E31),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xA6FFE070)),
            ),
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFFFF3B3),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget _buildPauseButton(PandabellyGame game) {
  return ValueListenableBuilder<bool>(
    valueListenable: game.skillsEnabledNotifier,
    builder: (context, playing, _) {
      return Positioned(
        top: 50,
        left: 12,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => game.togglePause(),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xC7143F30),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xB3FFEA92), width: 1.5),
            ),
            child: Icon(
              playing ? Icons.pause : Icons.settings,
              size: 18,
              color: const Color(0xFFFFF2A9),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildMuteButton(PandabellyGame game) {
  return ValueListenableBuilder<bool>(
    valueListenable: game.mutedNotifier,
    builder: (context, muted, _) {
      return Positioned(
        top: 50,
        right: 12,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => game.toggleMute(),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xC7143F30),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xB3FFEA92), width: 1.5),
            ),
            child: Icon(
              muted ? Icons.volume_off : Icons.volume_up,
              size: 18,
              color: const Color(0xFFFFF2A9),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildPauseOverlay(PandabellyGame game) {
  return ValueListenableBuilder<bool>(
    valueListenable: game.pausedNotifier,
    builder: (context, isPaused, _) {
      if (!isPaused) return const SizedBox.shrink();
      return Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: Container(
            color: const Color(0xB3000000),
            child: Center(
              child: Container(
                width: 300,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1A382F), Color(0xFF0D241F)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x8CFFE492), width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Paused',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFF9DB),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildSettingsRow(game),
                    const SizedBox(height: 14),
                    _buildLevelPicker(game),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => game.showTutorial(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0x33FFF9DB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.help_outline, size: 16, color: Color(0xFFFFF9DB)),
                                SizedBox(width: 5),
                                Text('How to Play', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFFFF9DB))),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => game.togglePause(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF270),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.play_arrow, size: 18, color: Color(0xFF3B2B19)),
                                SizedBox(width: 4),
                                Text('Resume', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF3B2B19))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildSettingsRow(PandabellyGame game) {
  return Column(
    children: [
      ValueListenableBuilder<bool>(
        valueListenable: game.bgmEnabledNotifier,
        builder: (context, bgmOn, _) {
          return _buildToggleRow('Music', bgmOn, () => game.toggleBgm(), Icons.music_note);
        },
      ),
      const SizedBox(height: 10),
      ValueListenableBuilder<bool>(
        valueListenable: game.sfxEnabledNotifier,
        builder: (context, sfxOn, _) {
          return _buildToggleRow('Sound Effects', sfxOn, () => game.toggleSfx(), Icons.volume_up);
        },
      ),
    ],
  );
}

Widget _buildToggleRow(String label, bool isOn, VoidCallback onTap, IconData icon) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFFFFF9DB)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFFFFF9DB)),
            ),
          ],
        ),
        Container(
          width: 46,
          height: 26,
          decoration: BoxDecoration(
            color: isOn ? const Color(0xFFA7FF76) : const Color(0x55FFE492),
            borderRadius: BorderRadius.circular(13),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildTutorialOverlay(PandabellyGame game) {
  return ValueListenableBuilder<bool>(
    valueListenable: game.tutorialNotifier,
    builder: (context, show, _) {
      if (!show) return const SizedBox.shrink();
      return Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: Container(
            color: const Color(0xCC000000),
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.84,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1A382F), Color(0xFF0D241F)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x8CFFE492), width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'How to Play',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFF9DB),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildTutorialStep(Icons.touch_app, 'Tap left/right to move panda'),
                    _buildTutorialStep(Icons.arrow_upward, 'Panda auto-bounces on platforms'),
                    _buildTutorialStep(Icons.eco, 'Collect bamboo for score & coins'),
                    _buildTutorialStep(Icons.flash_on, 'Fill skill bar to use special skill'),
                    _buildTutorialStep(Icons.warning, 'Avoid enemies & don\'t fall in mist'),
                    _buildTutorialStep(Icons.storefront, 'Buy skins & upgrades in the shop'),
                    const SizedBox(height: 20),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => game.dismissTutorial(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF270),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Got it!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF3B2B19),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildTutorialStep(IconData icon, String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0x33A7FF76),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: const Color(0xFFA7FF76)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFFFF9DB)),
          ),
        ),
      ],
    ),
  );
}

class _Hud extends StatelessWidget {
  final PandabellyGame game;
  const _Hud({required this.game});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 12,
      right: 12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _HudBadge(
            top: ValueListenableBuilder<int>(valueListenable: game.scoreNotifier, builder: (_, v, c) => Text('$v', style: _hudStrong)),
            bottom: ValueListenableBuilder<int>(valueListenable: game.bestScoreNotifier, builder: (_, v, c) => Text('Best $v', style: _hudLabel)),
          ),
          _HudBadge(
            top: ValueListenableBuilder<int>(valueListenable: game.levelNotifier, builder: (_, v, c) => Text('$v', style: _hudStrong)),
            bottom: const Text('Level', style: _hudLabel),
          ),
          _HudBadge(
            top: ValueListenableBuilder<int>(valueListenable: game.heartsNotifier, builder: (_, v, c) => Text(v > 3 ? '♥$v' : '♥' * v, style: _hudStrong)),
            bottom: const Text('HP', style: _hudLabel),
          ),
          _HudBadge(
            top: ValueListenableBuilder<int>(valueListenable: game.comboNotifier, builder: (_, v, c) => Text('×$v', style: _hudStrong)),
            bottom: ValueListenableBuilder<int>(valueListenable: game.coinNotifier, builder: (_, v, c) => Text('$v bamboo', style: _hudLabel)),
          ),
        ],
      ),
    );
  }
}

class _HudBadge extends StatelessWidget {
  final Widget top;
  final Widget bottom;
  const _HudBadge({required this.top, required this.bottom});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 60),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xF5FFF7D3),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xBF25562D)),
        boxShadow: [
          BoxShadow(color: const Color(0x73331F13), offset: const Offset(0, 4), blurRadius: 0),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [top, const SizedBox(height: 1), bottom],
      ),
    );
  }
}

const _hudStrong = TextStyle(
  fontFamily: 'Nunito',
  fontSize: 24,
  fontWeight: FontWeight.w900,
  height: 0.95,
  color: Color(0xFF3B2B19),
);
const _hudLabel = TextStyle(
  fontSize: 10,
  fontWeight: FontWeight.w800,
  color: Color(0xB83D2B14),
  letterSpacing: 0.5,
);

Widget _buildSkillButton(PandabellyGame game) {
  return Positioned(
    bottom: 78,
    right: 12,
    child: ValueListenableBuilder<bool>(
      valueListenable: game.skillsEnabledNotifier,
      builder: (context, enabled, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: game.skillReadyNotifier,
          builder: (context, ready, _) {
            return ValueListenableBuilder<double>(
              valueListenable: game.skillChargeNotifier,
              builder: (context, charge, _) {
                return ValueListenableBuilder<String>(
                  valueListenable: game.skillNameNotifier,
                  builder: (context, skillName, _) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => game.useSkill(),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xC7143F30),
                          border: Border.all(
                            color: ready
                                ? const Color(0xFAFFF496)
                                : const Color(0xB3FFEA92),
                            width: 2,
                          ),
                          boxShadow: [
                            if (ready)
                              BoxShadow(color: const Color(0x8CFFDB52), blurRadius: 19),
                            BoxShadow(color: const Color(0x730F2417), offset: const Offset(0, 3.5), blurRadius: 0),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 72 * (charge / 100),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0x26FFDF4C), Color(0xD9FFB335)],
                                  ),
                                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
                                ),
                              ),
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    ready ? 'SKILL' : '${charge.floor()}%',
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFFFFF2A9),
                                    ),
                                  ),
                                  Text(
                                    skillName,
                                    style: const TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xE0FFF8CF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    ),
  );
}

Widget _buildOverlay(PandabellyGame game) {
  return ValueListenableBuilder<String>(
    valueListenable: game.overlayStateNotifier,
    builder: (context, state, _) {
      if (state == 'hidden') return const SizedBox.shrink();
      return Positioned.fill(
        child: GestureDetector(
          onTap: () {
            if (state == 'error') {
              game.reloadAssets();
            } else if (state == 'ready' || state == 'gameover') {
              game.beginRun();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0x1A031512),
                  const Color(0x5C041C18),
                ],
              ),
            ),
            child: Center(
              child: ValueListenableBuilder<String>(
                valueListenable: game.overlayTitleNotifier,
                builder: (context, title, _) {
                  return ValueListenableBuilder<String>(
                    valueListenable: game.overlayCopyNotifier,
                    builder: (context, copy, _) {
                      return ValueListenableBuilder<String>(
                        valueListenable: game.overlayScoreNotifier,
                        builder: (context, scoreText, _) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 52,
                                  fontWeight: FontWeight.w900,
                                  height: 0.9,
                                  letterSpacing: -2.5,
                                  color: Color(0xFFFFF9DB),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xBD10392B),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: const Color(0x8CFFEFA3)),
                                ),
                                child: Text(
                                  copy,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFFFF1AD),
                                  ),
                                ),
                              ),
                              if (scoreText.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  scoreText,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xDBFFF7D8),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildBottomBar(PandabellyGame game) {
  return Positioned(
    bottom: 0,
    left: 0,
    right: 0,
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        border: const Border(top: BorderSide(color: Color(0x4DFFEEA6))),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0x2E072C23),
            const Color(0xD105211C),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ValueListenableBuilder<int>(
            valueListenable: game.coinNotifier,
            builder: (context, coins, _) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xEBFFEE99),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0x80FFE492)),
                  boxShadow: [BoxShadow(color: const Color(0x6B0F2A1B), offset: const Offset(0, 2), blurRadius: 0)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.eco, size: 16, color: Color(0xFF3B2B19)),
                    const SizedBox(width: 4),
                    Text('$coins', style: const TextStyle(fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF3B2B19))),
                    const SizedBox(width: 3),
                    const Text('bamboo', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF3B2B19))),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<int>(
            valueListenable: game.heartsNotifier,
            builder: (context, hp, _) {
              return ValueListenableBuilder<bool>(
                valueListenable: game.skillsEnabledNotifier,
                builder: (context, skillsEnabled, _) {
                  final hpMax = (hp >= 5);
                  final canBuyHp = hp < 5 && game.bambooCoins >= hpPrice && !skillsEnabled;
                  return _ShopButton(
                    label: hpMax ? 'Max HP' : 'HP $hp/5 · $hpPrice',
                    enabled: canBuyHp,
                    onTap: () => game.buyHp(),
                  );
                },
              );
            },
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<bool>(
            valueListenable: game.skillsEnabledNotifier,
            builder: (context, skillsEnabled, _) {
              final canBuySkill = game.bambooCoins >= fullSkillPrice && !skillsEnabled;
              return _ShopButton(
                label: 'Full Skill · $fullSkillPrice',
                enabled: canBuySkill,
                onTap: () => game.buyFullSkill(),
              );
            },
          ),
        ],
      ),
    ),
  );
}

Widget _buildShopIconOnGameOver(PandabellyGame game) {
  return ValueListenableBuilder<String>(
    valueListenable: game.overlayStateNotifier,
    builder: (context, state, _) {
      if (state != 'gameover') return const SizedBox.shrink();
      return Positioned(
        bottom: 72,
        right: 16,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => game.openShop(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xE6FFF7D3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF8B6914), width: 2),
              boxShadow: [
                BoxShadow(color: const Color(0x6B0F2A1B), offset: const Offset(0, 2), blurRadius: 0),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.storefront, size: 18, color: Color(0xFF3B2B19)),
                SizedBox(width: 5),
                Text(
                  'Shop',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF3B2B19),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildShopModal(PandabellyGame game) {
  return ValueListenableBuilder<bool>(
    valueListenable: game.shopOpenNotifier,
    builder: (context, isOpen, _) {
      if (!isOpen) return const SizedBox.shrink();
      return Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => game.closeShop(),
          child: Container(
            color: const Color(0xB3000000),
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.7, end: 1.0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.elasticOut,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child!);
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.88,
                    height: MediaQuery.of(context).size.height * 0.68,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF1A382F),
                          Color(0xFF0D241F),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0x8CFFE492), width: 2),
                      boxShadow: [
                        BoxShadow(color: const Color(0x99000000), blurRadius: 30, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Panda Shop',
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFFF9DB),
                                  letterSpacing: -1,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => game.closeShop(),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: const Color(0x33FFF9DB),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close, size: 18, color: Color(0xFFFFF9DB)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ValueListenableBuilder<int>(
                            valueListenable: game.skinIndexNotifier,
                            builder: (context, selectedIndex, _) {
                              return ValueListenableBuilder<Set<String>>(
                                valueListenable: game.purchasedSkinIdsNotifier,
                                builder: (context, purchasedIds, _) {
                                  return ValueListenableBuilder<int>(
                                    valueListenable: game.coinNotifier,
                                    builder: (context, coins, _) {
                                      return ValueListenableBuilder<int>(
                                        valueListenable: game.heartsNotifier,
                                        builder: (context, hp, _) {
                                          return ValueListenableBuilder<bool>(
                                            valueListenable: game.skillsEnabledNotifier,
                                            builder: (context, skillsEnabled, _) {
                                              return ListView(
                                                padding: const EdgeInsets.fromLTRB(10, 4, 10, 14),
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: _buildShopItem(
                                                          icon: Icons.favorite,
                                                          iconColor: const Color(0xFFFF6B6B),
                                                          iconBg: const Color(0x33FF6B6B),
                                                          title: 'Extra HP',
                                                          subtitle: hp >= 5 ? 'Max HP $hp/5' : 'HP $hp/5',
                                                          price: hpPrice,
                                                          coins: coins,
                                                          enabled: hp < 5 && coins >= hpPrice && !skillsEnabled,
                                                          isMax: hp >= 5,
                                                          onTap: () => game.buyHp(),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      Expanded(
                                                        child: _buildShopItem(
                                                          icon: Icons.flash_on,
                                                          iconColor: const Color(0xFFFFE066),
                                                          iconBg: const Color(0x33FFE066),
                                                          title: 'Full Skill',
                                                          subtitle: 'Next run',
                                                          price: fullSkillPrice,
                                                          coins: coins,
                                                          enabled: coins >= fullSkillPrice && !skillsEnabled,
                                                          isMax: false,
                                                          onTap: () => game.buyFullSkill(),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 12),
                                                  const Padding(
                                                    padding: EdgeInsets.only(left: 4, bottom: 8),
                                                    child: Text(
                                                      'Skins',
                                                      style: TextStyle(
                                                        fontFamily: 'Nunito',
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w900,
                                                        color: Color(0xFFFFF9DB),
                                                      ),
                                                    ),
                                                  ),
                                                  GridView.builder(
                                                    shrinkWrap: true,
                                                    physics: const NeverScrollableScrollPhysics(),
                                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: 2,
                                                      childAspectRatio: 0.72,
                                                      crossAxisSpacing: 10,
                                                      mainAxisSpacing: 10,
                                                    ),
                                                    itemCount: skins.length,
                                                    itemBuilder: (context, index) {
                                                      final skinData = skins[index];
                                                      final isOwned = purchasedIds.contains(skinData.id);
                                                      final isSelected = index == selectedIndex;
                                                      final isAffordable = !isOwned && coins >= skinData.cost;
                                                      return _buildSkinCard(
                                                        game,
                                                        skinData,
                                                        index,
                                                        isOwned,
                                                        isSelected,
                                                        isAffordable,
                                                        coins,
                                                      );
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildShopItem({
  required IconData icon,
  required Color iconColor,
  required Color iconBg,
  required String title,
  required String subtitle,
  required int price,
  required int coins,
  required bool enabled,
  required bool isMax,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0x2200724E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled
              ? const Color(0xFFA7FF76)
              : isMax
                  ? const Color(0x55FFE492)
                  : const Color(0x55FF8D8D),
          width: 1.5,
        ),
        boxShadow: [
          if (enabled) BoxShadow(color: const Color(0x4488FF68), blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFFF9DB),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xA8FFF3BC),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isMax ? 'MAX' : '$price bamboo',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: isMax
                  ? const Color(0xFFFFE070)
                  : enabled
                      ? const Color(0xFFA7FF76)
                      : const Color(0x99FF8D8D),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildSkinCard(
  PandabellyGame game,
  SkinData skinData,
  int index,
  bool isOwned,
  bool isSelected,
  bool isAffordable,
  int coins,
) {
  return _SkinCard(
    game: game,
    skinData: skinData,
    index: index,
    isOwned: isOwned,
    isSelected: isSelected,
    isAffordable: isAffordable,
  );
}

class _SkinCard extends StatefulWidget {
  final PandabellyGame game;
  final SkinData skinData;
  final int index;
  final bool isOwned;
  final bool isSelected;
  final bool isAffordable;

  const _SkinCard({
    required this.game,
    required this.skinData,
    required this.index,
    required this.isOwned,
    required this.isSelected,
    required this.isAffordable,
  });

  @override
  State<_SkinCard> createState() => _SkinCardState();
}

class _SkinCardState extends State<_SkinCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final skinData = widget.skinData;
    final isOwned = widget.isOwned;
    final isSelected = widget.isSelected;
    final isAffordable = widget.isAffordable;
    final rarity = skinData.rarity;

    final sprites = game.gameData.getSkinSprites(skinData.id);
    final spriteList = sprites.values.toList();
    final sprite = spriteList.length > 1 ? spriteList[1] : (spriteList.isNotEmpty ? spriteList.first : null);

    final isRare = rarity != 'none';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => game.selectSkin(widget.index),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final pulseVal = isRare ? _pulse.value : 0.0;
          return _buildCard(
            sprite, skinData, isOwned, isSelected, isAffordable,
            rarity, pulseVal,
          );
        },
      ),
    );
  }

  Widget _buildCard(
    dynamic sprite,
    SkinData skinData,
    bool isOwned,
    bool isSelected,
    bool isAffordable,
    String rarity,
    double pulseVal,
  ) {
    final rarityCfg = _getRarityConfig(rarity);
    final isRare = rarity != 'none';

    final List<BoxShadow> shadows = [];
    if (isRare) {
      shadows.add(BoxShadow(
        color: rarityCfg.glowColor.withValues(alpha: 0.15 + pulseVal * 0.35),
        blurRadius: 12 + pulseVal * 14,
        spreadRadius: 1 + pulseVal * 2,
      ));
    }
    if (isSelected) {
      shadows.add(BoxShadow(color: const Color(0x6BFFE753), blurRadius: 16));
    }
    if (isAffordable && !isSelected) {
      shadows.add(BoxShadow(color: const Color(0x4488FF68), blurRadius: 10));
    }

    final borderWidth = isSelected ? 2.5 : (isRare ? 2.0 : 1.5);
    final borderColor = isSelected
        ? const Color(0xFFFFF270)
        : isRare
            ? rarityCfg.borderColor.withValues(alpha: 0.6 + pulseVal * 0.4)
            : const Color(0x55FFE492);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isRare
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: rarityCfg.cardGradient,
              )
            : null,
        color: isRare ? null : (isSelected ? const Color(0x38FFE492) : isOwned ? const Color(0x2200724E) : const Color(0x18003028)),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            if (isRare && rarityCfg.shineGradient != null)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.15 + pulseVal * 0.1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: rarityCfg.shineGradient!),
                  ),
                ),
              ),
            if (rarity == 'super')
              Positioned.fill(
                child: Opacity(
                  opacity: 0.08 + pulseVal * 0.06,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: SweepGradient(
                        colors: [
                          const Color(0xFFFF4444),
                          const Color(0xFFFF9900),
                          const Color(0xFF00DD44),
                          const Color(0xFF0099FF),
                          const Color(0xFFAA00FF),
                          const Color(0xFFFF4444),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.06 + pulseVal * 0.04),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: sprite != null
                          ? Center(
                              child: SizedBox(
                                width: 70,
                                height: 70,
                                child: SpriteWidget(
                                  sprite: sprite,
                                  anchor: Anchor.center,
                                ),
                              ),
                            )
                          : Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Color(0xFF214C37),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  skinData.shortName,
                                  style: const TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFFFF3BC),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    skinData.name,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: isRare ? Colors.white : const Color(0xFFFFF9DB),
                      shadows: isRare
                          ? [Shadow(color: rarityCfg.glowColor.withValues(alpha: 0.6), blurRadius: 4)]
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    skinData.buff,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xA8FFF3BC),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (rarityCfg.label != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [rarityCfg.labelColor, rarityCfg.labelColor.withValues(alpha: 0.6)],
                            ),
                            borderRadius: BorderRadius.circular(5),
                            boxShadow: [
                              BoxShadow(color: rarityCfg.glowColor.withValues(alpha: 0.4), blurRadius: 4),
                            ],
                          ),
                          child: Text(
                            rarityCfg.label!,
                            style: const TextStyle(
                              fontSize: 7,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF1A1A2E),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        isOwned ? 'Owned' : '${skinData.cost} bamboo',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: isOwned
                              ? const Color(0xFFA7FF76)
                              : isAffordable
                                  ? const Color(0xFFFFE070)
                                  : const Color(0x99FF8D8D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            if (isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF270),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(color: const Color(0xFFFFF270).withValues(alpha: 0.4), blurRadius: 6)],
                  ),
                  child: const Text(
                    'ACTIVE',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF3B2B19),
                    ),
                  ),
                ),
              ),
            if (!isOwned && isAffordable)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xCCA7FF76),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'BUY',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1A382F),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RarityConfig {
  final String? label;
  final Color labelColor;
  final Color borderColor;
  final Color glowColor;
  final List<Color> cardGradient;
  final Gradient? shineGradient;

  const _RarityConfig({
    this.label,
    required this.labelColor,
    required this.borderColor,
    required this.glowColor,
    required this.cardGradient,
    this.shineGradient,
  });
}

_RarityConfig _getRarityConfig(String rarity) {
  switch (rarity) {
    case 'rare':
      return const _RarityConfig(
        label: 'RARE',
        labelColor: Color(0xFF518BF7),
        borderColor: Color(0xFF518BF7),
        glowColor: Color(0xFF518BF7),
        cardGradient: [Color(0xFF0A1A3E), Color(0xFF0D241F)],
        shineGradient: LinearGradient(
          begin: Alignment(-1.5, -1.5),
          end: Alignment(1.0, 1.0),
          colors: [Color(0x33518BF7), Color(0x00518BF7), Color(0x22518BF7)],
        ),
      );
    case 'epic':
      return const _RarityConfig(
        label: 'EPIC',
        labelColor: Color(0xFFA855F7),
        borderColor: Color(0xFFA855F7),
        glowColor: Color(0xFFA855F7),
        cardGradient: [Color(0xFF1A0A2E), Color(0xFF0D241F)],
        shineGradient: LinearGradient(
          begin: Alignment(-1.5, -1.5),
          end: Alignment(1.0, 1.0),
          colors: [Color(0x44A855F7), Color(0x00A855F7), Color(0x33A855F7)],
        ),
      );
    case 'legend':
      return const _RarityConfig(
        label: 'LEGEND',
        labelColor: Color(0xFFFFD700),
        borderColor: Color(0xFFFFD700),
        glowColor: Color(0xFFFFD700),
        cardGradient: [Color(0xFF2E1A00), Color(0xFF0D241F)],
        shineGradient: LinearGradient(
          begin: Alignment(-1.5, -1.5),
          end: Alignment(1.0, 1.0),
          colors: [Color(0x55FFD700), Color(0x00FFD700), Color(0x44FFD700)],
        ),
      );
    case 'super':
      return const _RarityConfig(
        label: 'SUPER',
        labelColor: Color(0xFFFFFFFF),
        borderColor: Color(0xFFFFFFFF),
        glowColor: Color(0xFFFFFFFF),
        cardGradient: [Color(0xFF1A1A2E), Color(0xFF0D0D1A)],
        shineGradient: LinearGradient(
          begin: Alignment(-1.5, -1.5),
          end: Alignment(1.0, 1.0),
          colors: [Color(0x44FFFFFF), Color(0x00FFFFFF), Color(0x33FFFFFF)],
        ),
      );
    default:
      return const _RarityConfig(
        labelColor: Color(0x55FFE492),
        borderColor: Color(0x55FFE492),
        glowColor: Color(0x55FFE492),
        cardGradient: [Color(0x2200724E), Color(0xFF0D241F)],
      );
  }
}

class _ShopButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _ShopButton({required this.label, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xEBFFEE99),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0x80FFE492)),
          boxShadow: [BoxShadow(color: const Color(0x6B0F2A1B), offset: const Offset(0, 2), blurRadius: 0)],
        ),
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Text(
            label,
            style: const TextStyle(fontFamily: 'Nunito', fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF3B2B19)),
          ),
        ),
      ),
    );
  }
}

Widget _buildLevelPicker(PandabellyGame game) {
  return Wrap(
    spacing: 6,
    runSpacing: 6,
    children: List.generate(levelCount, (i) {
      final level = i + 1;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => game.skipToLevel(i),
        child: Container(
          width: 48,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0x2200724E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0x55FFE492), width: 1.2),
          ),
          child: Center(
            child: Text(
              '$level',
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFFF9DB),
              ),
            ),
          ),
        ),
      );
    }),
  );
}

