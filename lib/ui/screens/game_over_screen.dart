import 'package:flutter/material.dart';

import '../widgets/premium_panel.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_background.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({
    required this.floorsReached,
    required this.coinsEarned,
    required this.bestFloor,
    required this.bestFloorBeaten,
    required this.didFail,
    required this.canContinue,
    required this.onPlayAgain,
    required this.onHome,
    this.onContinue,
    this.onDoubleCoins,
    super.key,
  });

  final int floorsReached;
  final int coinsEarned;
  final int bestFloor;
  final bool bestFloorBeaten;
  final bool didFail;
  final bool canContinue;
  final Future<void> Function() onPlayAgain;
  final Future<void> Function() onHome;
  final Future<void> Function()? onContinue;
  final Future<bool> Function()? onDoubleCoins;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  bool _busy = false;
  bool _doubleClaimed = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _claimDoubleCoins() async {
    if (_busy || _doubleClaimed || widget.onDoubleCoins == null) {
      return;
    }

    setState(() => _busy = true);
    final granted = await widget.onDoubleCoins!.call();
    if (mounted) {
      setState(() {
        _busy = false;
        _doubleClaimed = granted;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.didFail ? 'Game Over' : 'Banked';
    final subtitle = widget.didFail
        ? 'The marker slipped outside the safe zone.'
        : 'You stepped away with your coins intact.';

    return Scaffold(
      body: ScreenBackground(
        gradientColors: const <Color>[
          Color(0xFF101B2F),
          Color(0xFF1A2B49),
          Color(0xFF29476A),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        topGlow: const Color(0x224C7EC7),
        bottomGlow: const Color(0x22172946),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: PremiumPanel(
                fillColor: Colors.white.withValues(alpha: 0.11),
                borderColor: Colors.white.withValues(alpha: 0.12),
                shadowColor: const Color(0x28070D19),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: widget.didFail
                              ? const <Color>[
                                  Color(0xFFFFA3A3),
                                  Color(0xFFF16B7E),
                                ]
                              : const <Color>[
                                  Color(0xFFFFE9B8),
                                  Color(0xFFF3BA67),
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Icon(
                        widget.didFail
                            ? Icons.close_rounded
                            : Icons.savings_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.9,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFFD6DCEC),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _SummaryTile(
                      label: 'Floors reached',
                      value: '${widget.floorsReached}',
                    ),
                    const SizedBox(height: 12),
                    _SummaryTile(
                      label: 'Coins earned',
                      value: '${widget.coinsEarned}',
                    ),
                    if (widget.bestFloorBeaten) ...<Widget>[
                      const SizedBox(height: 12),
                      _SummaryTile(
                        label: 'New best floor',
                        value: '${widget.bestFloor}',
                        highlight: true,
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (widget.canContinue &&
                        widget.onContinue != null) ...<Widget>[
                      PrimaryButton(
                        label: 'Watch Ad to Continue',
                        expanded: true,
                        onPressed: _busy
                            ? null
                            : () => _run(widget.onContinue!),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (widget.coinsEarned > 0 &&
                        widget.onDoubleCoins != null) ...<Widget>[
                      PrimaryButton(
                        label: _doubleClaimed
                            ? 'Coins Doubled'
                            : 'Double Coins',
                        expanded: true,
                        isSecondary: true,
                        onPressed: (_busy || _doubleClaimed)
                            ? null
                            : _claimDoubleCoins,
                      ),
                      const SizedBox(height: 12),
                    ],
                    PrimaryButton(
                      label: 'Play Again',
                      expanded: true,
                      onPressed: _busy ? null : () => _run(widget.onPlayAgain),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Home',
                      expanded: true,
                      isSecondary: true,
                      onPressed: _busy ? null : () => _run(widget.onHome),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xFFFFF2B3).withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(24),
        border: highlight
            ? Border.all(color: const Color(0xFFFFF2B3).withValues(alpha: 0.3))
            : Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: highlight
                  ? const Color(0xFFFFF2B3)
                  : const Color(0xFFD6DCEC),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: highlight ? const Color(0xFFFFF2B3) : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
