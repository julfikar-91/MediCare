import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Restrained clinical wellness & fitness card.
class FitnessPromoCard extends StatelessWidget {
  const FitnessPromoCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FluidTap(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'WELLNESS',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Your Fitness Journey Starts Here',
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.25,
                      letterSpacing: -0.2,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Daily step goals, guided recovery, and preventive habits.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.directions_run_rounded,
                size: 28,
                color: AppColors.primaryEmerald,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
