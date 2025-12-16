import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:typed_data';
import '../utils/date_helper.dart';

class QuoteDisplayWidget extends StatefulWidget {
  final String quoteImagePath;
  final String? userName;
  final String? userImagePath;
  final bool showDate;

  const QuoteDisplayWidget({
    super.key,
    required this.quoteImagePath,
    this.userName,
    this.userImagePath,
    this.showDate = true,
  });

  @override
  State<QuoteDisplayWidget> createState() => _QuoteDisplayWidgetState();
}

class _QuoteDisplayWidgetState extends State<QuoteDisplayWidget>
    with SingleTickerProviderStateMixin {
  final GlobalKey _renderKey = GlobalKey();
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _renderKey,
      child: Stack(
        children: [
          // Base quote image
          Image.asset(
            widget.quoteImagePath,
            fit: BoxFit.cover,
            width: double.infinity,
          ),
          // Date badge (top-left)
          if (widget.showDate)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.purple.shade700,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  DateHelper.getHindiDate(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          // User name overlay (center-top area)
          if (widget.userName != null)
            Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.userName!,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          // User photo with glow effect (bottom-left)
          if (widget.userImagePath != null)
            Positioned(
              bottom: 16,
              left: 16,
              child: AnimatedBuilder(
                animation: _glowAnimation,
                builder: (context, child) {
                  return Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withValues(
                            alpha: _glowAnimation.value * 0.8,
                          ),
                          blurRadius: 25,
                          spreadRadius: 8,
                        ),
                        BoxShadow(
                          color: Colors.white.withValues(
                            alpha: _glowAnimation.value * 0.5,
                          ),
                          blurRadius: 15,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: widget.userImagePath!.startsWith('http')
                          ? Image.network(
                              widget.userImagePath!,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(widget.userImagePath!),
                              fit: BoxFit.cover,
                            ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<Uint8List?> captureImage() async {
    try {
      final RenderRepaintBoundary boundary =
          _renderKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }
}
