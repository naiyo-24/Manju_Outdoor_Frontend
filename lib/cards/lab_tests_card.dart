import 'package:flutter/material.dart';
import '../core/theme/colors.dart';
import '../models/clinic_service_model.dart';

/// Eye-catching right-side card showcasing diagnostic lab tests 1-by-1 in English and Bengali.
class LabTestsCard extends StatefulWidget {
  final LabTestModel labTest;
  final bool isBengali;
  final int totalLabTests;
  final int currentIndex;
  final ValueChanged<int> onSelectLabTest;
  final String website;
  final VoidCallback? onVisitTap;

  const LabTestsCard({
    super.key,
    required this.labTest,
    required this.isBengali,
    required this.totalLabTests,
    required this.currentIndex,
    required this.onSelectLabTest,
    required this.website,
    this.onVisitTap,
  });

  @override
  State<LabTestsCard> createState() => _LabTestsCardState();
}

class _LabTestsCardState extends State<LabTestsCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        image: const DecorationImage(
          image: AssetImage('assets/images/lab_bg.jpg'),
          fit: BoxFit.cover,
        ),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.18),
                  end: Offset.zero,
                ).animate(animation);
                return ClipRect(
                  child: FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey('${widget.labTest.id}_${widget.isBengali}'),
                child: _buildLabTestBody(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.accentMagenta,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.isBengali ? 'আমাদের ল্যাব টেস্ট' : 'OUR LAB TESTS',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.biotech_rounded, size: 14, color: AppColors.primaryGreenDark),
              SizedBox(width: 4),
              Text(
                'DIAGNOSTIC LAB',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryGreenDark,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLabTestBody() {
    final name = widget.isBengali ? widget.labTest.name : widget.labTest.nameEn;
    final description = widget.isBengali
        ? widget.labTest.description
        : widget.labTest.descriptionEn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: _buildLabTestImage(),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.clinicEmerald,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabTestImage() {
    final imageUrl = widget.labTest.imageUrl;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [AppColors.clinicEmerald, AppColors.clinicTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: (imageUrl != null && imageUrl.isNotEmpty)
          ? Image.network(
              imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _buildImageFallback(),
            )
          : _buildImageFallback(),
    );
  }

  Widget _buildImageFallback() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Icon(
          widget.labTest.icon,
          size: 48,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: AppColors.clinicEmerald,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: widget.onVisitTap,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Visit ${widget.website}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'HOME SAMPLE COLLECTION',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.accentMagentaDark,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}
