import 'dart:async';
import 'package:flutter/material.dart';

class OverdueBanner extends StatefulWidget {
  final int overdueCount;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final Duration displayDuration;

  const OverdueBanner({
    super.key,
    required this.overdueCount,
    this.onTap,
    this.onDismiss,
    this.displayDuration = const Duration(seconds: 5),
  });

  @override
  State<OverdueBanner> createState() => _OverdueBannerState();
}

class _OverdueBannerState extends State<OverdueBanner>
    with SingleTickerProviderStateMixin {
  bool _isVisible = true;
  Timer? _timer;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    // Start auto-dismiss timer
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(widget.displayDuration, () {
      _dismiss();
    });
  }

  void _dismiss() {
    _animationController.forward().then((_) {
      if (mounted) {
        setState(() => _isVisible = false);
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(OverdueBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Restart timer if overdue count changed
    if (oldWidget.overdueCount != widget.overdueCount &&
        widget.overdueCount > 0) {
      setState(() => _isVisible = true);
      _animationController.reset();
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.overdueCount == 0 || !_isVisible) {
      return const SizedBox.shrink();
    }

    return FadeTransition(
      opacity: ReverseAnimation(_fadeAnimation),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade600, Colors.red.shade400],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              _timer?.cancel();
              widget.onTap?.call();
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.overdueCount} Overdue Task${widget.overdueCount > 1 ? 's' : ''}!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Complete them as soon as possible',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white.withOpacity(0.8),
                      size: 20,
                    ),
                    onPressed: _dismiss,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DueTodayBanner extends StatelessWidget {
  final int dueTodayCount;
  final VoidCallback? onTap;

  const DueTodayBanner({super.key, required this.dueTodayCount, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (dueTodayCount == 0) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.orange.shade900.withOpacity(0.3)
            : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.shade300, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.today, color: Colors.orange.shade700, size: 20),
                const SizedBox(width: 10),
                Text(
                  '$dueTodayCount task${dueTodayCount > 1 ? 's' : ''} due today',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.chevron_right,
                  color: Colors.orange.shade600,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
