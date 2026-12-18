import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/theme/app_colors.dart';

/// Four quick-action healthcare services under "Start Your Health Journey".
class HealthJourneyRow extends StatelessWidget {
  const HealthJourneyRow({super.key, required this.onServiceTap});

  final ValueChanged<String> onServiceTap;

  static const List<({String label, IconData icon})> _services =
      <({String label, IconData icon})>[
        (label: 'Consult\nDoctor', icon: Icons.medical_services_outlined),
        (label: 'Lab\nTest', icon: Icons.biotech_outlined),
        (label: 'Health\nWallet', icon: Icons.account_balance_wallet_outlined),
        (label: 'All\nServices', icon: Icons.grid_view_rounded),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Start Your Health Journey',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _services.map((service) {
            final String cleanLabel = service.label.replaceAll('\n', ' ');
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onServiceTap(cleanLabel),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.lightMint,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(
                          service.icon,
                          size: 25,
                          color: AppColors.primaryEmerald,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        service.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
