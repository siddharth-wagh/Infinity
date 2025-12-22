import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../data/models.dart';
import '../../shared/indian_currency_utils.dart';
import '../aum_sip_card.dart';

/// Main dashboard canvas container matching the sketch layout
class DashboardCanvas extends ConsumerWidget {
  final List<Client> clients;
  final int totalClients;
  final double totalAum;
  final double totalSip;
  final double? aumGrowth;
  final VoidCallback? onRefresh;

  const DashboardCanvas({
    super.key,
    required this.clients,
    required this.totalClients,
    required this.totalAum,
    required this.totalSip,
    this.aumGrowth,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1100;

    return SizedBox.expand(
      child: isDesktop
          ? _buildDesktopLayout(context, ref)
          : _buildMobileLayout(context, ref),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, WidgetRef ref) {
    final screenSize = MediaQuery.of(context).size;
    // Calculate banner height (approximate: padding + content)
    const bannerHeight = 60.0; // Approximate banner height
    final availableHeight = screenSize.height - bannerHeight;
    // Center Y position accounting for banner - truly centered
    final centerY = bannerHeight + (availableHeight / 2);
    
    // Rectangle button size (configurable)
    const squareButtonSize = 100.0; // Height of rectangle buttons
    const diaryWidth = 120.0; // Width of diary (rectangles will match this)
    const semicircleSize = 140.0; // Diameter of semicircles (larger than square buttons)
    
    return SizedBox(
      width: screenSize.width,
      height: screenSize.height,
      child: Stack(
        children: [
          // Top banner
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopMetricsRow(context),
          ),
          // Trapezium left of left semicircle
          Builder(
            builder: (context) {
              const leftSemicircleTrapeziumOffsetX = 0.0;
              const leftSemicircleTrapeziumOffsetY = 17.0;
              const leftSemicircleTrapeziumScale = 1.0;
              const leftSemicircleTrapeziumRotation = 4.7;
              const leftSemicircleTrapeziumIsTop = true;
              const leftSemicircleTrapeziumWidth = 190.0;
              const leftSemicircleTrapeziumHeight = 120.0;
              // Right side shorter than left side with convex curve
              const leftSemicircleTrapeziumLeftSideLength = null; // Use full height
              const leftSemicircleTrapeziumRightSideLength = 80.0; // Shorter right side
              const leftSemicircleTrapeziumRightSideConvexDepth = 15.0; // Convex curve on right side
              return Positioned(
                left: screenSize.width / 2 - diaryWidth / 2 - 14 - semicircleSize / 2 - 14 - leftSemicircleTrapeziumWidth + leftSemicircleTrapeziumOffsetX,
                top: centerY - diaryWidth / 2 + leftSemicircleTrapeziumOffsetY,
                child: _buildRectangleButton(
                  context,
                  isLeft: true,
                  isTop: leftSemicircleTrapeziumIsTop,
                  rotationAngle: leftSemicircleTrapeziumRotation,
                  scale: leftSemicircleTrapeziumScale,
                  width: leftSemicircleTrapeziumWidth,
                  height: leftSemicircleTrapeziumHeight,
                  label: 'Goal\nReminders',
                  icon: Icons.flag,
                  iconColor: const Color(0xFF10B981),
                  topConvexDepth: 30.0, // Convex curve on top edge (outward bulge)
                  leftSideLength: leftSemicircleTrapeziumLeftSideLength,
                  rightSideLength: leftSemicircleTrapeziumRightSideLength,
                  rightSideConvexDepth: leftSemicircleTrapeziumRightSideConvexDepth,
                  onTap: () {},
                ),
              );
            },
          ),
          // Left semicircle button
          // Semicircle: flat side (diameter) faces diary, radius = semicircleSize/2
          // Position flat side 14px from diary's left edge
          Positioned(
            left: screenSize.width / 2 - diaryWidth / 2 - 14 - semicircleSize / 2, // Diary left - 14px - semicircle radius
            top: centerY - diaryWidth / 2, // Vertically centered with diary
            child: _buildSemicircleButton(
              context,
              isLeft: true,
              icon: Icons.analytics,
              iconColor: const Color(0xFF8B5CF6),
              size: semicircleSize, // Diameter of semicircle
              onTap: () {},
            ),
          ),
          // Top left trapezium
          Builder(
            builder: (context) {
              const topLeftOffsetX = 15.0;
              const topLeftOffsetY = 4.0;
              const topLeftScale = 0.95;
              const topLeftWidth = 190.0;
              const topLeftHeight = 120.0;
              const topLeftOuterCornerRadius = 0.0; // Corner rounding for outer corners (optional)
              const topLeftInnerCornerRadius = 0.0; // Corner rounding for inner corners (optional)
              return Positioned(
                left: screenSize.width / 2 - diaryWidth / 2 - 14 - topLeftWidth + topLeftOffsetX,
                top: centerY - diaryWidth / 2 - 20 - squareButtonSize + topLeftOffsetY,
                child: _buildRectangleButton(
                  context,
                  isLeft: true,
                  isTop: true,
                  rotationAngle: -0.42,
                  scale: topLeftScale,
                  width: topLeftWidth,
                  height: topLeftHeight,
                  label: 'Presentation',
                  icon: Icons.slideshow,
                  iconColor: const Color(0xFF8B5CF6),
                  topConvexDepth: 30.0, // Convex curve on top edge (outward bulge)
                  outerCornerRadius: topLeftOuterCornerRadius,
                  innerCornerRadius: topLeftInnerCornerRadius,
                  onTap: () {},
                ),
              );
            },
          ),
          // Top rectangle spanning between top trapeziums
          Builder(
            builder: (context) {
              // Calculate midpoint positions of top trapeziums
              const topLeftOffsetX = 18.0;
              const topLeftOffsetY = 22.0;
              const topLeftWidth = 180.0;
              const topLeftHeight = 120.0;
              const topLeftScale = 0.95;
              
              const topRightOffsetX = -18.0;
              const topRightOffsetY = 25.0;
              const topRightWidth = 180.0;
              const topRightHeight = 120.0;
              const topRightScale = 0.95;
              
              // Top-left trapezium center (accounting for rotation and scale)
              final topLeftTrapeziumLeft = screenSize.width / 2 - diaryWidth / 2 - 14 - topLeftWidth + topLeftOffsetX;
              final topLeftTrapeziumTop = centerY - diaryWidth / 2 - 20 - squareButtonSize + topLeftOffsetY;
              final topLeftCenterX = topLeftTrapeziumLeft + (topLeftWidth * topLeftScale) / 2;
              final topLeftCenterY = topLeftTrapeziumTop + (topLeftHeight * topLeftScale) / 2;
              
              // Top-right trapezium center (accounting for rotation and scale)
              final topRightTrapeziumLeft = screenSize.width / 2 + diaryWidth / 2 + 14 + topRightOffsetX;
              final topRightTrapeziumTop = centerY - diaryWidth / 2 - 20 - squareButtonSize + topRightOffsetY;
              final topRightCenterX = topRightTrapeziumLeft + (topRightWidth * topRightScale) / 2;
              final topRightCenterY = topRightTrapeziumTop + (topRightHeight * topRightScale) / 2;
              
              // Rectangle spans from midpoint to midpoint
              // Position it 14px above the top square (same spacing as cards to diary)
              final topSquareTop = centerY - diaryWidth / 2 - 20 - squareButtonSize; // Top square top position
              final rectWidth = topRightCenterX - topLeftCenterX;
              final rectHeight = 120.0; // Height of rectangle (3x original: 40.0 * 3)
              final rectTop = topSquareTop - rectHeight - 14; // 14px above the top square
              
              return Positioned(
                left: topLeftCenterX,
                top: rectTop,
                child: ClipPath(
                  clipper: _RectangleCurveClipper(curveBottom: true),
                  child: Container(
                    width: rectWidth,
                    height: rectHeight,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Top rectangle button - Clients
          Positioned(
            left: screenSize.width / 2 - diaryWidth / 2, // Horizontally centered with diary
            top: centerY - diaryWidth / 2 - 20 - squareButtonSize, // Diary top - 20px - rectangle height
            child: _buildSquareButton(
              context,
              icon: Icons.people,
              title: 'Clients',
              color: const Color(0xFF1E3A8A),
              width: diaryWidth,
              height: squareButtonSize,
              onTap: () => context.go('/clients'),
            ),
          ),
          // Top right trapezium
          Builder(
            builder: (context) {
              const topRightOffsetX = -14.0;
              const topRightOffsetY = 5.0;
              const topRightScale = 0.95;
              const topRightWidth = 190.0;
              const topRightHeight = 120.0;
              return Positioned(
                left: screenSize.width / 2 + diaryWidth / 2 + 14 + topRightOffsetX,
                top: centerY - diaryWidth / 2 - 20 - squareButtonSize + topRightOffsetY,
                child: _buildRectangleButton(
                  context,
                  isLeft: false,
                  isTop: true,
                  rotationAngle: 0.4,
                  scale: topRightScale,
                  width: topRightWidth,
                  height: topRightHeight,
                  label: '80-20\nRatio',
                  icon: Icons.pie_chart,
                  iconColor: const Color(0xFFF59E0B),
                  topConvexDepth: 30.0, // Convex curve on top edge (outward bulge)
                  onTap: () {},
                ),
              );
            },
          ),
          // Right semicircle button
          // Semicircle: flat side (diameter) faces diary, radius = semicircleSize/2
          // Position flat side 14px from diary's right edge
          Positioned(
            left: screenSize.width / 2 + diaryWidth / 2 + 14, // Diary right + 14px
            top: centerY - diaryWidth / 2, // Vertically centered with diary
            child: _buildSemicircleButton(
              context,
              isLeft: false,
              icon: Icons.lightbulb,
              iconColor: const Color(0xFF10B981),
              size: semicircleSize, // Diameter of semicircle
              onTap: () {},
            ),
          ),
          // Trapezium right of right semicircle
          Builder(
            builder: (context) {
              const rightSemicircleTrapeziumOffsetX = -20.0;
              const rightSemicircleTrapeziumOffsetY = 25.0;
              const rightSemicircleTrapeziumScale = 1.0;
              const rightSemicircleTrapeziumRotation = 4.75;
              const rightSemicircleTrapeziumIsTop = false;
              const rightSemicircleTrapeziumWidth = 190.0;
              const rightSemicircleTrapeziumHeight = 110.0;
              return Positioned(
                left: screenSize.width / 2 + diaryWidth / 2 + 14 + semicircleSize / 2 + 14 + rightSemicircleTrapeziumOffsetX,
                top: centerY - diaryWidth / 2 + rightSemicircleTrapeziumOffsetY,
                child: _buildRectangleButton(
                  context,
                  isLeft: false,
                  isTop: rightSemicircleTrapeziumIsTop,
                  rotationAngle: rightSemicircleTrapeziumRotation,
                  scale: rightSemicircleTrapeziumScale,
                  width: rightSemicircleTrapeziumWidth,
                  height: rightSemicircleTrapeziumHeight,
                  label: 'FAQ',
                  icon: Icons.help_outline,
                  iconColor: const Color(0xFF1E3A8A),
                  bottomConvexDepth: 30.0, // Convex curve on bottom edge (outward bulge)
                  onTap: () {},
                ),
              );
            },
          ),
          // Bottom left trapezium
          Builder(
            builder: (context) {
              const bottomLeftOffsetX = 20.0;
              const bottomLeftOffsetY = 0.0;
              const bottomLeftScale = 0.95;
              const bottomLeftWidth = 190.0;
              const bottomLeftHeight = 120.0;
              return Positioned(
                left: screenSize.width / 2 - diaryWidth / 2 - 14 - bottomLeftWidth + bottomLeftOffsetX,
                top: centerY + diaryWidth / 2 + 20 + bottomLeftOffsetY,
                child: _buildRectangleButton(
                  context,
                  isLeft: true,
                  isTop: false,
                  rotationAngle: 0.4,
                  scale: bottomLeftScale,
                  width: bottomLeftWidth,
                  height: bottomLeftHeight,
                  label: 'Smart\nWhatsapp',
                  icon: Icons.chat,
                  iconColor: const Color(0xFF25D366),
                  bottomConvexDepth: 30.0, // Convex curve on bottom edge (outward bulge)
                  onTap: () {},
                ),
              );
            },
          ),
          // Bottom right trapezium
          Builder(
            builder: (context) {
              const bottomRightOffsetX = -15.0;
              const bottomRightOffsetY = -8.0;
              const bottomRightScale = 0.95;
              const bottomRightWidth = 160.0;
              const bottomRightHeight = 120.0;
              return Positioned(
                left: screenSize.width / 2 + diaryWidth / 2 + 14 + bottomRightOffsetX,
                top: centerY + diaryWidth / 2 + 20 + bottomRightOffsetY,
                child: _buildRectangleButton(
                  context,
                  isLeft: false,
                  isTop: false,
                  rotationAngle: -0.3,
                  scale: bottomRightScale,
                  width: bottomRightWidth,
                  height: bottomRightHeight,
                  label: 'MFD\ncommunity',
                  icon: Icons.groups,
                  iconColor: const Color(0xFF6366F1),
                  bottomConvexDepth: 30.0, // Convex curve on bottom edge (outward bulge)
                  onTap: () {},
                ),
              );
            },
          ),
          // Bottom rectangle spanning between bottom trapeziums
          Builder(
            builder: (context) {
              // Calculate midpoint positions of bottom trapeziums
              const bottomLeftOffsetX = 20.0;
              const bottomLeftOffsetY = -11.0;
              const bottomLeftWidth = 180.0;
              const bottomLeftHeight = 120.0;
              const bottomLeftScale = 0.95;
              
              const bottomRightOffsetX = -11.0;
              const bottomRightOffsetY = -12.0;
              const bottomRightWidth = 180.0;
              const bottomRightHeight = 120.0;
              const bottomRightScale = 0.95;
              
              // Bottom-left trapezium center (accounting for rotation and scale)
              final bottomLeftTrapeziumLeft = screenSize.width / 2 - diaryWidth / 2 - 14 - bottomLeftWidth + bottomLeftOffsetX;
              final bottomLeftTrapeziumTop = centerY + diaryWidth / 2 + 20 + bottomLeftOffsetY;
              final bottomLeftCenterX = bottomLeftTrapeziumLeft + (bottomLeftWidth * bottomLeftScale) / 2;
              final bottomLeftCenterY = bottomLeftTrapeziumTop + (bottomLeftHeight * bottomLeftScale) / 2;
              
              // Bottom-right trapezium center (accounting for rotation and scale)
              final bottomRightTrapeziumLeft = screenSize.width / 2 + diaryWidth / 2 + 14 + bottomRightOffsetX;
              final bottomRightTrapeziumTop = centerY + diaryWidth / 2 + 20 + bottomRightOffsetY;
              final bottomRightCenterX = bottomRightTrapeziumLeft + (bottomRightWidth * bottomRightScale) / 2;
              final bottomRightCenterY = bottomRightTrapeziumTop + (bottomRightHeight * bottomRightScale) / 2;
              
              // Rectangle spans from midpoint to midpoint
              // Position it 14px below the bottom square (same spacing as cards to diary)
              final bottomSquareTop = centerY + diaryWidth / 2 + 20; // Bottom square top position
              final bottomSquareHeight = squareButtonSize; // Bottom square height
              final rectWidth = bottomRightCenterX - bottomLeftCenterX;
              final rectHeight = 120.0; // Height of rectangle (3x original: 40.0 * 3)
              final rectTop = bottomSquareTop + bottomSquareHeight + 14; // 14px below the bottom square
              
              return Positioned(
                left: bottomLeftCenterX,
                top: rectTop,
                child: ClipPath(
                  clipper: _RectangleCurveClipper(curveTop: true),
                  child: Container(
                    width: rectWidth,
                    height: rectHeight,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Left trapezium rectangle spanning between left trapeziums
          Builder(
            builder: (context) {
              // CONFIGURABLE PARAMETERS - Change these to customize the left trapezium
              const leftTrapeziumTopWidth = 72.0; // Width at top (narrower - inner side facing center)
              const leftTrapeziumBottomWidth = 120.0; // Width at bottom (wider - outer side)
              const leftTrapeziumSpacing = 14.0; // Spacing from trapeziums (px)
              const leftTrapeziumWiderAtTop = false; // false = wider at bottom (faces right toward center)
              const leftTrapeziumLeftSideOffset = 0.0; // Offset for left side position (positive = move right, negative = move left)
              const leftTrapeziumRightSideOffset = 0.0; // Offset for right side position (positive = move right, negative = move left)
              const leftTrapeziumTopCurveDepth = 20.0; // Curve depth for top edge (shorter side gets curve like existing trapeziums)
              const leftTrapeziumBottomCurveDepth = 0.0; // Curve depth for bottom edge (0 = no curve, positive = outward bulge)
              const leftTrapeziumLeftSideLength = null; // Length of left side (null = use full height, otherwise specify height in px)
              const leftTrapeziumRightSideLength = 80.0; // Length of right side (shorter - inner side facing diary)
              const leftTrapeziumLeftSideCurveDepth = 0.0; // Curve depth for left side (0 = no curve, positive = outward bulge to the left)
              const leftTrapeziumRightSideCurveDepth = 0.0; // Curve depth for right side (0 = no curve, positive = outward bulge to the right)
              
              // Calculate midpoint positions of left trapeziums (using actual rendered values)
              const topLeftOffsetX = 15.0;
              const topLeftOffsetY = 4.0;
              const topLeftWidth = 190.0;
              const topLeftHeight = 120.0;
              const topLeftScale = 0.95;
              
              const bottomLeftOffsetX = 20.0;
              const bottomLeftOffsetY = 0.0;
              const bottomLeftWidth = 190.0;
              const bottomLeftHeight = 120.0;
              const bottomLeftScale = 0.95;
              
              // Top-left trapezium center (accounting for rotation and scale)
              final topLeftTrapeziumLeft = screenSize.width / 2 - diaryWidth / 2 - 14 - topLeftWidth + topLeftOffsetX;
              final topLeftTrapeziumTop = centerY - diaryWidth / 2 - 20 - squareButtonSize + topLeftOffsetY;
              final topLeftCenterX = topLeftTrapeziumLeft + (topLeftWidth * topLeftScale) / 2;
              final topLeftCenterY = topLeftTrapeziumTop + (topLeftHeight * topLeftScale) / 2;
              
              // Bottom-left trapezium center (accounting for rotation and scale)
              final bottomLeftTrapeziumLeft = screenSize.width / 2 - diaryWidth / 2 - 14 - bottomLeftWidth + bottomLeftOffsetX;
              final bottomLeftTrapeziumTop = centerY + diaryWidth / 2 + 20 + bottomLeftOffsetY;
              final bottomLeftCenterX = bottomLeftTrapeziumLeft + (bottomLeftWidth * bottomLeftScale) / 2;
              final bottomLeftCenterY = bottomLeftTrapeziumTop + (bottomLeftHeight * bottomLeftScale) / 2;
              
              // Trapezium spans from midpoint to midpoint vertically
              // Height is the distance between midpoints
              final trapeziumHeight = bottomLeftCenterY - topLeftCenterY;
              // Use the wider width for the trapezium container width
              // Container needs to be wide enough for the trapezium plus any offsets
              final baseWidth = math.max(leftTrapeziumTopWidth, leftTrapeziumBottomWidth);
              final maxOffset = math.max(leftTrapeziumLeftSideOffset.abs(), leftTrapeziumRightSideOffset.abs());
              final trapeziumWidth = baseWidth + maxOffset * 2; // Ensure container is wide enough
              // Position further away - find the leftmost edge of the trapeziums and position spacing px to the left
              final leftmostEdge = math.min(topLeftTrapeziumLeft, bottomLeftTrapeziumLeft);
              final trapeziumLeft = leftmostEdge - baseWidth - leftTrapeziumSpacing - maxOffset;
              
              return Positioned(
                left: trapeziumLeft,
                top: topLeftCenterY,
                child: SizedBox(
                  width: trapeziumWidth,
                  height: trapeziumHeight,
                  child: ClipPath(
                    clipper: _VerticalTrapeziumClipper(
                      isLeft: true,
                      widerAtTop: leftTrapeziumWiderAtTop,
                      topWidth: leftTrapeziumTopWidth,
                      bottomWidth: leftTrapeziumBottomWidth,
                      topCurveDepth: leftTrapeziumTopCurveDepth > 0 ? leftTrapeziumTopCurveDepth : null,
                      bottomCurveDepth: leftTrapeziumBottomCurveDepth > 0 ? leftTrapeziumBottomCurveDepth : null,
                      leftSideOffset: leftTrapeziumLeftSideOffset,
                      rightSideOffset: leftTrapeziumRightSideOffset,
                      leftSideLength: leftTrapeziumLeftSideLength,
                      rightSideLength: leftTrapeziumRightSideLength,
                      leftSideCurveDepth: leftTrapeziumLeftSideCurveDepth > 0 ? leftTrapeziumLeftSideCurveDepth : null,
                      rightSideCurveDepth: leftTrapeziumRightSideCurveDepth > 0 ? leftTrapeziumRightSideCurveDepth : null,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Right trapezium rectangle spanning between right trapeziums
          Builder(
            builder: (context) {
              // CONFIGURABLE PARAMETERS - Change these to customize the right trapezium
              const rightTrapeziumTopWidth = 72.0; // Width at top (narrower - inner side facing center)
              const rightTrapeziumBottomWidth = 120.0; // Width at bottom (wider - outer side)
              const rightTrapeziumSpacing = 14.0; // Spacing from trapeziums (px)
              const rightTrapeziumWiderAtTop = false; // false = wider at bottom (faces left toward center)
              const rightTrapeziumLeftSideOffset = 0.0; // Offset for left side position (positive = move right, negative = move left)
              const rightTrapeziumRightSideOffset = 0.0; // Offset for right side position (positive = move right, negative = move left)
              const rightTrapeziumTopCurveDepth = 20.0; // Curve depth for top edge (shorter side gets curve like existing trapeziums)
              const rightTrapeziumBottomCurveDepth = 0.0; // Curve depth for bottom edge (0 = no curve, positive = outward bulge)
              const rightTrapeziumLeftSideLength = 80.0; // Length of left side (shorter - inner side facing diary)
              const rightTrapeziumRightSideLength = null; // Length of right side (null = use full height, otherwise specify height in px)
              const rightTrapeziumLeftSideCurveDepth = 0.0; // Curve depth for left side (0 = no curve, positive = outward bulge to the left)
              const rightTrapeziumRightSideCurveDepth = 0.0; // Curve depth for right side (0 = no curve, positive = outward bulge to the right)
              
              // Calculate midpoint positions of right trapeziums (using actual rendered values)
              const topRightOffsetX = -14.0;
              const topRightOffsetY = 5.0;
              const topRightWidth = 190.0;
              const topRightHeight = 120.0;
              const topRightScale = 0.95;
              
              const bottomRightOffsetX = -15.0;
              const bottomRightOffsetY = -8.0;
              const bottomRightWidth = 160.0;
              const bottomRightHeight = 120.0;
              const bottomRightScale = 0.95;
              
              // Top-right trapezium center (accounting for rotation and scale)
              final topRightTrapeziumLeft = screenSize.width / 2 + diaryWidth / 2 + 14 + topRightOffsetX;
              final topRightTrapeziumTop = centerY - diaryWidth / 2 - 20 - squareButtonSize + topRightOffsetY;
              final topRightCenterX = topRightTrapeziumLeft + (topRightWidth * topRightScale) / 2;
              final topRightCenterY = topRightTrapeziumTop + (topRightHeight * topRightScale) / 2;
              
              // Bottom-right trapezium center (accounting for rotation and scale)
              final bottomRightTrapeziumLeft = screenSize.width / 2 + diaryWidth / 2 + 14 + bottomRightOffsetX;
              final bottomRightTrapeziumTop = centerY + diaryWidth / 2 + 20 + bottomRightOffsetY;
              final bottomRightCenterX = bottomRightTrapeziumLeft + (bottomRightWidth * bottomRightScale) / 2;
              final bottomRightCenterY = bottomRightTrapeziumTop + (bottomRightHeight * bottomRightScale) / 2;
              
              // Trapezium spans from midpoint to midpoint vertically
              // Height is the distance between midpoints
              final trapeziumHeight = bottomRightCenterY - topRightCenterY;
              // Use the wider width for the trapezium container width
              // Container needs to be wide enough for the trapezium plus any offsets
              final baseWidth = math.max(rightTrapeziumTopWidth, rightTrapeziumBottomWidth);
              final maxOffset = math.max(rightTrapeziumLeftSideOffset.abs(), rightTrapeziumRightSideOffset.abs());
              final trapeziumWidth = baseWidth + maxOffset * 2; // Ensure container is wide enough
              // Position further away - find the rightmost edge of the trapeziums and position spacing px to the right
              final topRightTrapeziumRight = topRightTrapeziumLeft + (topRightWidth * topRightScale);
              final bottomRightTrapeziumRight = bottomRightTrapeziumLeft + (bottomRightWidth * bottomRightScale);
              final rightmostEdge = math.max(topRightTrapeziumRight, bottomRightTrapeziumRight);
              final trapeziumLeft = rightmostEdge + rightTrapeziumSpacing - maxOffset;
              
              return Positioned(
                left: trapeziumLeft,
                top: topRightCenterY,
                child: SizedBox(
                  width: trapeziumWidth,
                  height: trapeziumHeight,
                  child: ClipPath(
                    clipper: _VerticalTrapeziumClipper(
                      isLeft: false,
                      widerAtTop: rightTrapeziumWiderAtTop,
                      topWidth: rightTrapeziumTopWidth,
                      bottomWidth: rightTrapeziumBottomWidth,
                      topCurveDepth: rightTrapeziumTopCurveDepth > 0 ? rightTrapeziumTopCurveDepth : null,
                      bottomCurveDepth: rightTrapeziumBottomCurveDepth > 0 ? rightTrapeziumBottomCurveDepth : null,
                      leftSideOffset: rightTrapeziumLeftSideOffset,
                      rightSideOffset: rightTrapeziumRightSideOffset,
                      leftSideLength: rightTrapeziumLeftSideLength,
                      rightSideLength: rightTrapeziumRightSideLength,
                      leftSideCurveDepth: rightTrapeziumLeftSideCurveDepth > 0 ? rightTrapeziumLeftSideCurveDepth : null,
                      rightSideCurveDepth: rightTrapeziumRightSideCurveDepth > 0 ? rightTrapeziumRightSideCurveDepth : null,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
              // Center: Diary - DEAD CENTER of the page
              Positioned(
                left: screenSize.width / 2 - diaryWidth / 2,
                top: centerY - diaryWidth / 2,
                child: _buildDiaryCenter(context),
              ),
              // Bottom rectangle button - Resources
              Positioned(
                left: screenSize.width / 2 - diaryWidth / 2, // Horizontally centered with diary
                top: centerY + diaryWidth / 2 + 20, // Diary bottom + 20px spacing
                child: _buildSquareButton(
                  context,
                  icon: Icons.folder,
                  title: 'Resources',
                  color: const Color(0xFF8B5CF6),
                  width: diaryWidth,
                  height: squareButtonSize,
                  onTap: () => context.go('/resources'),
                ),
              ),
              // AUM Glass - tall thin transparent rectangle on extreme right
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 80, // thin rectangle
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3), // transparent/semi-transparent
                  ),
                  child: Center(
                    child: RotatedBox(
                      quarterTurns: 1, // Rotate text 90 degrees (vertical)
                      child: Text(
                        'AUM Glass',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        // Top banner
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildTopMetricsRow(context),
        ),
        // Center: Diary - DEAD CENTER of the page
        Center(
          child: _buildDiaryCenter(context),
        ),
      ],
    );
  }

  Widget _buildTopMetricsRow(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA), // off-white
        border: Border(
          bottom: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Lives Impacted
          Expanded(
            child: _buildBannerButton(
              context,
              title: 'Lives Impacted',
              value: '$totalClients',
              icon: Icons.people,
              color: const Color(0xFFD4AF37),
              onTap: () => context.go('/clients'),
            ),
          ),
          // AUM
          Expanded(
            child: _buildBannerButton(
              context,
              title: 'AUM',
              value: IndianCurrencyUtils.formatCurrency(totalAum),
              icon: Icons.account_balance_wallet,
              color: const Color(0xFF1E3A8A),
              onTap: () {
                // Handle AUM click
              },
            ),
          ),
          // SIP
          Expanded(
            child: _buildBannerButton(
              context,
              title: 'SIP',
              value: IndianCurrencyUtils.formatCurrency(totalSip),
              icon: Icons.trending_up,
              color: const Color(0xFF8B5CF6),
              onTap: () {
                // Handle SIP click
              },
            ),
          ),
          // MFD Goals
          Expanded(
            child: _buildBannerButton(
              context,
              title: 'MFD Goals',
              value: 'Goals',
              icon: Icons.flag,
              color: const Color(0xFF10B981),
              onTap: () => context.go('/mfd-goals'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerButton(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E3A8A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 18,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E3A8A), // deepBlue
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftTiles(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Analysis tile
        _buildTile(
          context,
          title: 'Analysis',
          icon: Icons.analytics,
          color: const Color(0xFF8B5CF6),
          onTap: () {
            // Navigate to analysis or show modal
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('80-20 Ratio Analysis'),
                content: const Text('Analysis functionality coming soon'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        // Insight tile
        _buildTile(
          context,
          title: 'Insights',
          icon: Icons.lightbulb,
          color: const Color(0xFF10B981), // successGreen
          onTap: () {
            // Navigate to insights
            context.go('/client-segments');
          },
        ),
      ],
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E3A8A),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildMiniTopRow(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 400,
      child: Row(
        children: [
          Expanded(
            child: _buildMiniTile(
              context,
              title: 'Leads',
              icon: Icons.person_add,
              color: const Color(0xFF10B981),
              onTap: () => context.go('/clients'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildMiniTile(
              context,
              title: "Today's Mission",
              icon: Icons.flag,
              color: const Color(0xFF667eea),
              onTap: () => context.go('/achievements/missions'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildMiniTile(
              context,
              title: 'Business Opportunity',
              icon: Icons.business_center,
              color: const Color(0xFFF59E0B), // warningOrange
              onTap: () => context.go('/opportunities'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E3A8A),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSquareButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required double height,
    required double width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA), // off-white/light white
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E3A8A),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRectangleButton(
    BuildContext context, {
    required VoidCallback onTap,
    required bool isLeft, // true for left side, false for right side
    required bool isTop, // true for top trapeziums (flipped), false for bottom (normal)
    double rotationAngle = 0.0, // Rotation angle in radians (default: 0.0 = no rotation)
    double scale = 1.0, // Scale factor (1.0 = normal, <1.0 = smaller, >1.0 = larger)
    double width = 120.0, // Lateral size (width) - affects non-parallel sides
    double height = 120.0, // Length (height) of trapezium
    String? label, // Optional label text
    IconData? icon, // Optional icon
    Color? iconColor, // Optional icon color
    double? topConcaveDepth, // Concave curve depth for top edge (null = no concave curve)
    double? bottomConcaveDepth, // Concave curve depth for bottom edge (null = no concave curve)
    double? topConvexDepth, // Convex curve depth for top edge (null = no convex curve) - bulges outward
    double? bottomConvexDepth, // Convex curve depth for bottom edge (null = no convex curve) - bulges outward
    double outerCornerRadius = 0.0, // Corner rounding for outer corners
    double innerCornerRadius = 0.0, // Corner rounding for inner corners
    double? shortSideLength, // Length of the short parallel side (null = use default 60% of width)
    double? leftSideLength, // Length of left side (null = use full height)
    double? rightSideLength, // Length of right side (null = use full height)
    double? rightSideConvexDepth, // Convex curve depth for right side (null = no curve, positive = outward bulge)
  }) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Transform.scale(
          scale: scale, // Scale the trapezium
          child: Transform.rotate(
            angle: rotationAngle, // Change this value to rotate (0.0 = no rotation, π/2 = 90°, π = 180°, etc.)
            child: SizedBox(
              width: width, // Lateral size (width) - controls non-parallel sides
              height: height, // Length (height) of trapezium
              child: ClipPath(
                clipper: _TrapeziumClipper(
                  isLeft: isLeft,
                  isTop: isTop,
                  topConcaveDepth: topConcaveDepth,
                  bottomConcaveDepth: bottomConcaveDepth,
                  topConvexDepth: topConvexDepth,
                  bottomConvexDepth: bottomConvexDepth,
                  outerCornerRadius: outerCornerRadius,
                  innerCornerRadius: innerCornerRadius,
                  shortSideLength: shortSideLength,
                  leftSideLength: leftSideLength,
                  rightSideLength: rightSideLength,
                  rightSideConvexDepth: rightSideConvexDepth,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white, // white background
                    border: Border.all(
                      color: Colors.grey[300]!,
                      width: 1.5,
                    ),
                  ),
                  child: (label != null || icon != null)
                      ? Center(
                          child: Transform.rotate(
                            angle: -rotationAngle, // Counter-rotate content to keep it readable
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (icon != null) ...[
                                  Icon(
                                    icon,
                                    size: 24,
                                    color: iconColor ?? const Color(0xFF1E3A8A),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                if (label != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSemicircleButton(
    BuildContext context, {
    required bool isLeft,
    required double size,
    required VoidCallback onTap,
    IconData? icon,
    String? label,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: size / 2, // radius (half of diameter)
          height: size, // diameter (matches square button size)
          child: ClipPath(
            clipper: _SemicircleClipper(isLeft: isLeft),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey[300]!,
                  width: 1.5,
                ),
              ),
              child: (icon != null || label != null)
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(
                              icon,
                              size: 20,
                              color: iconColor ?? const Color(0xFF1E3A8A),
                            ),
                            const SizedBox(height: 4),
                          ],
                          if (label != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiaryCenter(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return _OriginalDiaryWidget();
      },
    );
  }


  Widget _buildBottomRow(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 400,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bottom-left: Investor Proposer Writer (under left wedge zone)
          Expanded(
            child: _buildBottomTile(
              context,
              title: 'Investor Proposer Writer',
              icon: Icons.description,
              color: const Color(0xFF8B5CF6),
              onTap: () {
                // Navigate to investor proposer writer
                // Stub for now
              },
            ),
          ),
          const SizedBox(width: 8),
          // Bottom-center: Employee Dashboard (under hub center)
          Expanded(
            child: _buildBottomTile(
              context,
              title: 'Employee Dashboard',
              icon: Icons.dashboard,
              color: const Color(0xFF1E3A8A),
              onTap: () {
                // Navigate to employee dashboard
                // Stub for now
              },
            ),
          ),
          const SizedBox(width: 8),
          // Bottom-right: Market Highlights (under right wedge zone)
          Expanded(
            child: _buildBottomTile(
              context,
              title: 'Market Highlights',
              icon: Icons.trending_up,
              color: const Color(0xFF10B981),
              onTap: () => context.go('/market-news'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E3A8A),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightTiles(BuildContext context, WidgetRef ref) {
    return _buildTile(
      context,
      title: 'Cross-sell\nUpsell',
      icon: Icons.shopping_cart,
      color: const Color(0xFFF59E0B),
      onTap: () => context.go('/opportunities'),
    );
  }

  Widget _buildOurClientsPanel(BuildContext context, WidgetRef ref) {
    final displayedClients = clients.take(5).toList();

    return Container(
      width: 250,
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.people,
                  color: Color(0xFF1E3A8A),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Our Clients',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Clients list
          SizedBox(
            height: 250,
            child: displayedClients.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No clients yet',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: displayedClients.length,
                    itemBuilder: (context, index) {
                      final client = displayedClients[index];
                      return _buildClientListItem(context, client);
                    },
                  ),
          ),
          // View All button
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.grey[200]!,
                  width: 1,
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/clients'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientListItem(BuildContext context, Client client) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFF1E3A8A).withOpacity(0.1),
            child: Text(
              client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Color(0xFF1E3A8A),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name and details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E3A8A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (client.email != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    client.email!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Original Diary widget with image, spiral binding, and video functionality
class _OriginalDiaryWidget extends ConsumerStatefulWidget {
  const _OriginalDiaryWidget();

  @override
  ConsumerState<_OriginalDiaryWidget> createState() => _OriginalDiaryWidgetState();
}

class _OriginalDiaryWidgetState extends ConsumerState<_OriginalDiaryWidget> {
  bool _isDiaryHovered = false;
  bool _isDiaryVideoPlaying = false;
  bool _isNavigating = false;
  VideoPlayerController? _diaryVideoController;

  @override
  void dispose() {
    _diaryVideoController?.dispose();
    super.dispose();
  }

  void _showVideoTransitionAndNavigate() async {
    if (_isNavigating || _isDiaryVideoPlaying) return;
    
    setState(() {
      _isNavigating = true;
    });

    try {
      _diaryVideoController = VideoPlayerController.asset('assets/video/Animation_Diary.mp4');
      await _diaryVideoController!.initialize();
      
      if (mounted) {
        setState(() {
          _isDiaryVideoPlaying = true;
        });
        
        _diaryVideoController!.setLooping(false);
        _diaryVideoController!.play();
        
        // Wait for video to complete
        await _diaryVideoController!.position;
        await Future.delayed(const Duration(seconds: 2));
        
        if (mounted) {
          // Navigate to broker diary
          context.go('/broker-diary');
        }
      }
    } catch (e) {
      print('Error initializing diary video: $e');
      if (mounted) {
        context.go('/broker-diary');
      }
    }
  }

  Widget _buildBindingRing() {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey[600],
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isDiaryHovered = true),
        onExit: (_) => setState(() => _isDiaryHovered = false),
        child: GestureDetector(
          onTap: _showVideoTransitionAndNavigate,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.identity()..scale(_isDiaryHovered ? 1.02 : 1.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.brown[300]!,
                width: 2,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                children: [
                  // Spiral binding effect
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 6,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.grey[400]!,
                            Colors.grey[600]!,
                            Colors.grey[400]!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  
                  // Spiral binding rings
                  Positioned(left: 3, top: 10, child: _buildBindingRing()),
                  Positioned(left: 3, top: 35, child: _buildBindingRing()),
                  Positioned(left: 3, top: 60, child: _buildBindingRing()),
                  Positioned(left: 3, top: 85, child: _buildBindingRing()),
                  
                  // Diary label
                  Positioned(
                    top: 10,
                    left: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.brown[300]!,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'DIARY',
                        style: TextStyle(
                          fontSize: 8,
                          color: Colors.brown[800],
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  
                  // Diary Content - Video or Image
                  Positioned.fill(
                    child: (_isDiaryVideoPlaying || _isNavigating) && _diaryVideoController != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: _diaryVideoController!.value.size.width,
                                height: _diaryVideoController!.value.size.height,
                                child: VideoPlayer(_diaryVideoController!),
                              ),
                            ),
                          )
                        : Image.asset(
                            'assets/images/Diary.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey[400],
                                  size: 40,
                                ),
                              );
                            },
                          ),
                  ),
                  
                  // Hover effect overlay
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: _isDiaryHovered ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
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
  }
}

// Custom clipper for semicircle shape
class _SemicircleClipper extends CustomClipper<Path> {
  final bool isLeft;

  _SemicircleClipper({required this.isLeft});

  @override
  Path getClip(Size size) {
    final path = Path();
    final radius = size.width; // width is the radius (60px)
    final centerY = size.height / 2; // center vertically
    
    if (isLeft) {
      // Left semicircle (after lateral inversion): flat side on LEFT, curved on RIGHT
      // The flat edge is the left side (diameter), curved edge is the right side
      // Start from top-left corner (flat edge)
      path.moveTo(0, 0);
      // Draw line down the left edge (flat side - diameter)
      path.lineTo(0, size.height);
      // Draw semicircle arc on the right side
      // Arc centered at (size.width, centerY) with radius = radius
      // Goes from bottom-right (90 degrees) to top-right (270 degrees)
      path.addArc(
        Rect.fromCircle(center: Offset(size.width, centerY), radius: radius),
        1.5708, // Start at 90 degrees (bottom)
        3.14159, // 180 degrees (clockwise to top)
      );
      path.close();
    } else {
      // Right semicircle (after lateral inversion): flat side on RIGHT, curved on LEFT
      // The flat edge is the right side (diameter), curved edge is the left side
      // Start from top-right corner (flat edge)
      path.moveTo(size.width, 0);
      // Draw line down the right edge (flat side - diameter)
      path.lineTo(size.width, size.height);
      // Draw semicircle arc on the left side
      // Arc centered at (0, centerY) with radius = radius
      // Goes from bottom-left (90 degrees) to top-left (270 degrees)
      path.addArc(
        Rect.fromCircle(center: Offset(0, centerY), radius: radius),
        1.5708, // Start at 90 degrees (bottom)
        -3.14159, // -180 degrees (counter-clockwise to top)
      );
      path.close();
    }
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Custom clipper for rectangles with subtle curves (like trapezium inner side)
class _RectangleCurveClipper extends CustomClipper<Path> {
  final bool curveTop;
  final bool curveBottom;
  final double arcDepth;

  _RectangleCurveClipper({
    this.curveTop = false,
    this.curveBottom = false,
    this.arcDepth = 20.0, // Subtle curve depth (increased for visibility)
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    
    // Start from top-left
    path.moveTo(0, 0);
    
    // Top edge
    if (curveTop) {
      // Subtle convex curve on top (bulges upward) - like trapezium inner side
      // Using cubic bezier - control points INSIDE to create outward bulge
      final topControlPoint1X = size.width * 0.25;
      final topControlPoint1Y = arcDepth; // Positive = below edge (creates outward bulge from top)
      final topControlPoint2X = size.width * 0.75;
      final topControlPoint2Y = arcDepth; // Positive = below edge (creates outward bulge from top)
      path.cubicTo(
        topControlPoint1X, topControlPoint1Y,
        topControlPoint2X, topControlPoint2Y,
        size.width, 0,
      );
    } else {
      path.lineTo(size.width, 0);
    }
    
    // Right edge
    path.lineTo(size.width, size.height);
    
    // Bottom edge
    if (curveBottom) {
      // Subtle convex curve on bottom (bulges downward) - like trapezium inner side
      // Using cubic bezier - control points INSIDE to create outward bulge
      final bottomControlPoint1X = size.width * 0.75;
      final bottomControlPoint1Y = size.height - arcDepth; // Negative from bottom (creates outward bulge)
      final bottomControlPoint2X = size.width * 0.25;
      final bottomControlPoint2Y = size.height - arcDepth; // Negative from bottom (creates outward bulge)
      path.cubicTo(
        bottomControlPoint1X, bottomControlPoint1Y,
        bottomControlPoint2X, bottomControlPoint2Y,
        0, size.height,
      );
    } else {
      path.lineTo(0, size.height);
    }
    
    // Left edge
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    if (oldClipper is _RectangleCurveClipper) {
      return oldClipper.curveTop != curveTop ||
          oldClipper.curveBottom != curveBottom ||
          oldClipper.arcDepth != arcDepth;
    }
    return true;
  }
}

class _TrapeziumClipper extends CustomClipper<Path> {
  final bool isLeft; // true for left side, false for right side
  final bool isTop; // true for top (flipped), false for bottom (normal)
  final double? topConcaveDepth; // Concave curve depth for top edge (null = no concave curve)
  final double? bottomConcaveDepth; // Concave curve depth for bottom edge (null = no concave curve)
  final double? topConvexDepth; // Convex curve depth for top edge (null = no convex curve) - bulges outward
  final double? bottomConvexDepth; // Convex curve depth for bottom edge (null = no convex curve) - bulges outward
  final double outerCornerRadius; // Corner rounding for outer corners
  final double innerCornerRadius; // Corner rounding for inner corners
  final double? shortSideLength; // Length of the short parallel side (null = use default 60% of width)
  final double? leftSideLength; // Length of left side (null = use full height)
  final double? rightSideLength; // Length of right side (null = use full height)
  final double? rightSideConvexDepth; // Convex curve depth for right side (null = no curve, positive = outward bulge)

  _TrapeziumClipper({
    required this.isLeft,
    required this.isTop,
    this.topConcaveDepth,
    this.bottomConcaveDepth,
    this.topConvexDepth,
    this.bottomConvexDepth,
    this.outerCornerRadius = 0.0,
    this.innerCornerRadius = 0.0,
    this.shortSideLength,
    this.leftSideLength,
    this.rightSideLength,
    this.rightSideConvexDepth,
  });

  @override
  Path getClip(Size size) {
    final path = Path();

    // Trapezium widths
    // Use provided shortSideLength if available, otherwise default to 60% of width
    final narrowWidth = shortSideLength ?? (size.width * 0.6);
    final wideWidth = size.width;
    final narrowOffset = (size.width - narrowWidth) / 2;

    // For top trapeziums: wide at top, narrow at bottom
    // For bottom trapeziums: narrow at top, wide at bottom
    final topIsWide = isTop;
    final bottomIsWide = !isTop;

    final topWidth = topIsWide ? wideWidth : narrowWidth;
    final bottomWidth = bottomIsWide ? wideWidth : narrowWidth;

    // Left trapezium anchors from left; Right trapezium anchors from right
    final topOffset = topIsWide ? 0.0 : narrowOffset;
    final bottomOffset = bottomIsWide ? 0.0 : narrowOffset;

    final double topLeftX = isLeft ? topOffset : (size.width - topOffset - topWidth);
    final double topRightX = topLeftX + topWidth;

    final double bottomLeftX = isLeft ? bottomOffset : (size.width - bottomOffset - bottomWidth);
    final double bottomRightX = bottomLeftX + bottomWidth;

    // Draw convex bulge INSIDE the widget
    final topBulge = ((topConvexDepth ?? 0).clamp(0.0, size.height / 2));
    final bottomBulge = ((bottomConvexDepth ?? 0).clamp(0.0, size.height / 2));

    final topY = topBulge;
    final bottomY = size.height - bottomBulge;

    final topMidX = (topLeftX + topRightX) / 2;
    final bottomMidX = (bottomLeftX + bottomRightX) / 2;

    // Calculate side lengths
    final double leftSideActualLength = leftSideLength ?? (bottomY - topY);
    final double rightSideActualLength = rightSideLength ?? (bottomY - topY);
    
    // Calculate starting Y positions for sides (centered if shorter than available height)
    final double availableHeight = bottomY - topY;
    final double leftStartY = leftSideLength != null ? topY + (availableHeight - leftSideLength!) / 2 : topY;
    final double leftEndY = leftStartY + leftSideActualLength;
    final double rightStartY = rightSideLength != null ? topY + (availableHeight - rightSideLength!) / 2 : topY;
    final double rightEndY = rightStartY + rightSideActualLength;

    // Arc depth for shorter sides (outward arc, convex curve)
    final arcDepth = 20.0; // Depth of the outward arc on shorter edges (more pronounced curve)
    
    // Check if edges are shorter (for default convex curve on inner edges)
    final isTopShorter = topWidth < bottomWidth;
    final isBottomShorter = bottomWidth < topWidth;

    // Start at top-left (using left side start Y)
    path.moveTo(topLeftX, leftStartY);

    // TOP EDGE - connects left top to right top
    if (topConvexDepth != null && topConvexDepth! > 0) {
      // convex outward (up) inside: control at y=0
      path.quadraticBezierTo(topMidX, 0, topRightX, rightStartY);
    } else if (topConcaveDepth != null && topConcaveDepth! > 0) {
      // concave inward (down): control below edge
      final minTopY = math.min(leftStartY, rightStartY);
      path.quadraticBezierTo(topMidX, minTopY + topConcaveDepth!, topRightX, rightStartY);
    } else if (isTopShorter) {
      // Default convex curve for shorter top edge (inner edge)
      final topControlPoint1X = topLeftX + (topWidth * 0.25);
      final minTopY = math.min(leftStartY, rightStartY);
      final topControlPoint1Y = minTopY + arcDepth; // Positive = below edge (outward)
      final topControlPoint2X = topLeftX + (topWidth * 0.75);
      final topControlPoint2Y = minTopY + arcDepth; // Positive = below edge (outward)
      path.cubicTo(
        topControlPoint1X, topControlPoint1Y,
        topControlPoint2X, topControlPoint2Y,
        topRightX, rightStartY,
      );
    } else {
      path.lineTo(topRightX, rightStartY);
    }

    // Right side down - with optional curve and shorter length
    if (rightSideConvexDepth != null && rightSideConvexDepth! > 0) {
      // Apply convex curve to right side (outward bulge to the right)
      final rightMidY = (rightStartY + rightEndY) / 2;
      final rightControlX = bottomRightX + rightSideConvexDepth!; // Positive = to the right (outward bulge)
      path.quadraticBezierTo(rightControlX, rightMidY, bottomRightX, rightEndY);
    } else {
      path.lineTo(bottomRightX, rightEndY);
    }

    // BOTTOM EDGE - connects right bottom to left bottom
    if (bottomConvexDepth != null && bottomConvexDepth! > 0) {
      // convex outward (down) inside: control at y=size.height
      path.quadraticBezierTo(bottomMidX, size.height, bottomLeftX, leftEndY);
    } else if (bottomConcaveDepth != null && bottomConcaveDepth! > 0) {
      // concave inward (up): control above edge
      final maxBottomY = math.max(leftEndY, rightEndY);
      path.quadraticBezierTo(bottomMidX, maxBottomY - bottomConcaveDepth!, bottomLeftX, leftEndY);
    } else if (isBottomShorter) {
      // Default convex curve for shorter bottom edge (inner edge)
      final bottomControlPoint1X = bottomRightX - (bottomWidth * 0.25);
      final maxBottomY = math.max(leftEndY, rightEndY);
      final bottomControlPoint1Y = maxBottomY - arcDepth; // Negative from bottom (outward)
      final bottomControlPoint2X = bottomRightX - (bottomWidth * 0.75);
      final bottomControlPoint2Y = maxBottomY - arcDepth; // Negative from bottom (outward)
      path.cubicTo(
        bottomControlPoint1X, bottomControlPoint1Y,
        bottomControlPoint2X, bottomControlPoint2Y,
        bottomLeftX, leftEndY,
      );
    } else {
      path.lineTo(bottomLeftX, leftEndY);
    }

    // Left side up - straight line back to start
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _TrapeziumClipper oldClipper) {
    return oldClipper.topConcaveDepth != topConcaveDepth ||
        oldClipper.bottomConcaveDepth != bottomConcaveDepth ||
        oldClipper.topConvexDepth != topConvexDepth ||
        oldClipper.bottomConvexDepth != bottomConvexDepth ||
        oldClipper.outerCornerRadius != outerCornerRadius ||
        oldClipper.innerCornerRadius != innerCornerRadius ||
        oldClipper.shortSideLength != shortSideLength ||
        oldClipper.leftSideLength != leftSideLength ||
        oldClipper.rightSideLength != rightSideLength ||
        oldClipper.rightSideConvexDepth != rightSideConvexDepth;
  }
}

// Custom clipper for vertical trapeziums (left/right sides parallel, top/bottom non-parallel)
class _VerticalTrapeziumClipper extends CustomClipper<Path> {
  final bool isLeft; // true for left side, false for right side
  final bool widerAtTop; // true if wider at top, false if wider at bottom
  final double? topWidth; // Width at top (null = use default ratio)
  final double? bottomWidth; // Width at bottom (null = use default ratio)
  final double? topCurveDepth; // Curve depth for top edge (null = no curve, positive = outward bulge)
  final double? bottomCurveDepth; // Curve depth for bottom edge (null = no curve, positive = outward bulge)
  final double leftSideOffset; // Offset for left side position
  final double rightSideOffset; // Offset for right side position
  final double? leftSideLength; // Length of left side (null = use full height)
  final double? rightSideLength; // Length of right side (null = use full height)
  final double? leftSideCurveDepth; // Curve depth for left side (null = no curve, positive = outward bulge)
  final double? rightSideCurveDepth; // Curve depth for right side (null = no curve, positive = outward bulge)

  _VerticalTrapeziumClipper({
    required this.isLeft,
    required this.widerAtTop,
    this.topWidth,
    this.bottomWidth,
    this.topCurveDepth,
    this.bottomCurveDepth,
    this.leftSideOffset = 0.0,
    this.rightSideOffset = 0.0,
    this.leftSideLength,
    this.rightSideLength,
    this.leftSideCurveDepth,
    this.rightSideCurveDepth,
  });

  @override
  Path getClip(Size size) {
    final path = Path();

    // Trapezium widths (horizontal dimensions at top and bottom)
    // Use provided widths if available, otherwise use default ratio
    final defaultNarrowWidth = size.width * 0.6;
    final defaultWideWidth = size.width;
    
    double topW, bottomW;
    if (topWidth != null && bottomWidth != null) {
      // Use provided widths
      topW = topWidth!;
      bottomW = bottomWidth!;
    } else if (widerAtTop) {
      // Default: wide at top, narrow at bottom
      topW = defaultWideWidth;
      bottomW = defaultNarrowWidth;
    } else {
      // Default: narrow at top, wide at bottom
      topW = defaultNarrowWidth;
      bottomW = defaultWideWidth;
    }

    // Calculate offsets to center the narrower side
    final topOffset = (size.width - topW) / 2;
    final bottomOffset = (size.width - bottomW) / 2;

    // For parallel left/right sides: use constant X for left edge and constant X for right edge
    // Calculate base positions for the trapezium
    // Apply offsets to adjust left/right side positions
    final double baseLeftX = (size.width - topW) / 2; // Center the wider top edge
    final double leftEdgeX = baseLeftX + leftSideOffset;
    final double rightEdgeX = leftEdgeX + topW + rightSideOffset;

    // Left and right edges must be parallel (vertical) - same X at top and bottom
    // Top and bottom edges are non-parallel (slanted)
    
    // Calculate endpoints ensuring left/right are vertical
    // Left edge: vertical at leftEdgeX
    // Right edge: vertical at rightEdgeX
    // Top edge: connects (leftEdgeX, 0) to (rightEdgeX, 0) but with width difference creates slant
    // Actually, for top/bottom to be non-parallel, they need different slopes
    
    // Simple approach: left and right edges are vertical, top and bottom connect them
    // Top edge: from (leftEdgeX + offset, 0) to (rightEdgeX - offset, 0) where offset creates slant
    // Bottom edge: from (leftEdgeX + differentOffset, height) to (rightEdgeX - differentOffset, height)
    
    // Calculate actual side lengths (heights)
    final double leftSideActualLength = leftSideLength ?? size.height;
    final double rightSideActualLength = rightSideLength ?? size.height;
    
    // Calculate starting Y positions if sides are shorter than full height (center them)
    final double leftStartY = leftSideLength != null ? (size.height - leftSideLength!) / 2 : 0.0;
    final double leftEndY = leftStartY + leftSideActualLength;
    final double rightStartY = rightSideLength != null ? (size.height - rightSideLength!) / 2 : 0.0;
    final double rightEndY = rightStartY + rightSideActualLength;

    // For parallel left/right sides (vertical), both sides must be vertical lines
    // Left side: vertical at leftEdgeX (constant X)
    // Right side: vertical at rightEdgeX (constant X) 
    // Top edge: connects leftEdgeX to rightEdgeX (width = topW)
    // Bottom edge: narrower, centered (width = bottomW)
    
    // Calculate the actual right side X position based on top width
    final double leftSideX = leftEdgeX;
    final double rightSideX = leftEdgeX + topW; // Right side X based on top width
    
    // Top edge endpoints
    final double topLeftX = leftSideX;
    final double topRightX = rightSideX;
    
    // Bottom edge endpoints (narrower, centered)
    final double bottomLeftX = leftSideX + (topW - bottomW) / 2;
    final double bottomRightX = bottomLeftX + bottomW;

    // Start at top-left corner
    path.moveTo(topLeftX, leftStartY);

    // Top edge (horizontal - connects left top to right top)
    if (topCurveDepth != null && topCurveDepth! > 0) {
      // Apply curve to top edge (outward bulge)
      final topMidX = (topLeftX + topRightX) / 2;
      final minTopY = math.min(leftStartY, rightStartY);
      final topControlY = minTopY - topCurveDepth!; // Above the edge (creates outward bulge)
      path.quadraticBezierTo(topMidX, topControlY, topRightX, rightStartY);
    } else {
      path.lineTo(topRightX, rightStartY);
    }

    // Right edge (parallel, slanted line) - connects top-right to bottom-right
    // Bottom is narrower, so right side slopes inward
    // bottomRightX is already calculated above
    
    if (rightSideCurveDepth != null && rightSideCurveDepth! > 0) {
      // Apply convex curve to right side (outward bulge to the right)
      final rightMidY = (rightStartY + rightEndY) / 2;
      final rightMidX = (topRightX + bottomRightX) / 2;
      final rightControlX = rightMidX + rightSideCurveDepth!; // Positive = to the right (outward bulge)
      path.quadraticBezierTo(rightControlX, rightMidY, bottomRightX, rightEndY);
    } else {
      // Right side: straight slanted line from top-right to bottom-right
      path.lineTo(bottomRightX, rightEndY);
    }

    // Bottom edge (horizontal but narrower - connects bottom-right to bottom-left)
    // bottomLeftX is already calculated above
    
    if (bottomCurveDepth != null && bottomCurveDepth! > 0) {
      // Apply curve to bottom edge (outward bulge)
      final bottomMidX = (bottomLeftX + bottomRightX) / 2;
      final maxBottomY = math.max(leftEndY, rightEndY);
      final bottomControlY = maxBottomY + bottomCurveDepth!; // Below the edge (creates outward bulge)
      path.quadraticBezierTo(bottomMidX, bottomControlY, bottomLeftX, leftEndY);
    } else {
      path.lineTo(bottomLeftX, leftEndY);
    }

    // Left edge (parallel, slanted line) - connects bottom-left to top-left
    // Left side has same slope as right side (parallel) - both slope inward by same amount
    if (leftSideCurveDepth != null && leftSideCurveDepth! > 0) {
      // Apply curve to left edge (outward bulge to the left)
      final leftMidY = (leftStartY + leftEndY) / 2;
      final leftMidX = (topLeftX + bottomLeftX) / 2;
      final leftControlX = leftMidX - leftSideCurveDepth!; // Negative = to the left (creates outward bulge)
      path.quadraticBezierTo(leftControlX, leftMidY, topLeftX, leftStartY);
    } else {
      // Left side: straight slanted line from bottom-left back to top-left
      path.lineTo(topLeftX, leftStartY);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _VerticalTrapeziumClipper oldClipper) {
    return oldClipper.isLeft != isLeft ||
        oldClipper.widerAtTop != widerAtTop ||
        oldClipper.topWidth != topWidth ||
        oldClipper.bottomWidth != bottomWidth ||
        oldClipper.topCurveDepth != topCurveDepth ||
        oldClipper.bottomCurveDepth != bottomCurveDepth ||
        oldClipper.leftSideOffset != leftSideOffset ||
        oldClipper.rightSideOffset != rightSideOffset ||
        oldClipper.leftSideLength != leftSideLength ||
        oldClipper.rightSideLength != rightSideLength ||
        oldClipper.leftSideCurveDepth != leftSideCurveDepth ||
        oldClipper.rightSideCurveDepth != rightSideCurveDepth;
  }
}

// Wedge widget for radial sections
Widget _buildWedge(
  BuildContext context, {
  required Size screenSize,
  required double centerX,
  required double centerY,
  required double startAngle, // Start angle in radians
  required double sweepAngle, // Sweep angle in radians
  required String label,
  required double radius, // Outer radius
}) {
  const innerRadius = 100.0; // Inner radius - wedges don't start from center
  final outerRadius = radius; // Use provided radius as outer radius
  
  return Positioned(
    left: centerX - outerRadius,
    top: centerY - outerRadius,
    child: SizedBox(
      width: outerRadius * 2,
      height: outerRadius * 2,
      child: ClipPath(
        clipper: _WedgeClipper(
          centerX: outerRadius,
          centerY: outerRadius,
          startAngle: startAngle,
          sweepAngle: sweepAngle,
          innerRadius: innerRadius,
          outerRadius: outerRadius,
        ),
        child: GestureDetector(
          onTap: () {
            // Handle wedge tap
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Transform.rotate(
                angle: startAngle + sweepAngle / 2, // Rotate text to center of wedge
                child: Transform.translate(
                  offset: Offset(
                    (innerRadius + outerRadius) / 2 * math.cos(startAngle + sweepAngle / 2),
                    (innerRadius + outerRadius) / 2 * math.sin(startAngle + sweepAngle / 2),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _WedgeClipper extends CustomClipper<Path> {
  final double centerX;
  final double centerY;
  final double startAngle;
  final double sweepAngle;
  final double innerRadius;
  final double outerRadius;

  _WedgeClipper({
    required this.centerX,
    required this.centerY,
    required this.startAngle,
    required this.sweepAngle,
    required this.innerRadius,
    required this.outerRadius,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final center = Offset(centerX, centerY);
    
    // Calculate inner arc start point
    final innerStartX = center.dx + innerRadius * math.cos(startAngle);
    final innerStartY = center.dy + innerRadius * math.sin(startAngle);
    
    // Calculate outer arc start point
    final outerStartX = center.dx + outerRadius * math.cos(startAngle);
    final outerStartY = center.dy + outerRadius * math.sin(startAngle);
    
    // Calculate inner arc end point
    final innerEndX = center.dx + innerRadius * math.cos(startAngle + sweepAngle);
    final innerEndY = center.dy + innerRadius * math.sin(startAngle + sweepAngle);
    
    // Calculate outer arc end point
    final outerEndX = center.dx + outerRadius * math.cos(startAngle + sweepAngle);
    final outerEndY = center.dy + outerRadius * math.sin(startAngle + sweepAngle);
    
    // Start at inner arc start point
    path.moveTo(innerStartX, innerStartY);
    
    // Draw line to outer arc start point
    path.lineTo(outerStartX, outerStartY);
    
    // Draw outer arc
    path.arcTo(
      Rect.fromCircle(center: center, radius: outerRadius),
      startAngle,
      sweepAngle,
      false,
    );
    
    // Draw line from outer arc end to inner arc end
    path.lineTo(innerEndX, innerEndY);
    
    // Draw inner arc (backwards)
    path.arcTo(
      Rect.fromCircle(center: center, radius: innerRadius),
      startAngle + sweepAngle,
      -sweepAngle,
      false,
    );
    
    // Close the path
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}