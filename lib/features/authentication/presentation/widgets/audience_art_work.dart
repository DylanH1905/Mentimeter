import 'package:flutter/material.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class AudienceArtwork extends StatelessWidget {
  const AudienceArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 248,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Live responses',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppColors.coral,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'LIVE',
                style: TextStyle(color: AppColors.ink, fontSize: 11),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 116,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: const [
                _ResponseBar(height: 58, color: AppColors.green),
                SizedBox(width: 13),
                _ResponseBar(height: 91, color: AppColors.coral),
                SizedBox(width: 13),
                _ResponseBar(height: 72, color: AppColors.green),
                SizedBox(width: 13),
                _ResponseBar(height: 108, color: AppColors.ink),
                SizedBox(width: 13),
                _ResponseBar(height: 82, color: AppColors.coral),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponseBar extends StatelessWidget {
  const _ResponseBar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
          ),
        ),
      ),
    );
  }
}
