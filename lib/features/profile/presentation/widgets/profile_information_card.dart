import 'package:flutter/material.dart';

import 'package:mentimeter/core/themes/app_colors.dart';

class ProfileInformationCard extends StatelessWidget {
  const ProfileInformationCard({
    required this.nameController,
    required this.email,
    required this.accountId,
    required this.role,
    super.key,
  });

  final TextEditingController nameController;
  final String email;
  final String accountId;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal information',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          _infoRow(Icons.alternate_email_rounded, 'Email', email),
          // _infoRow(Icons.badge_outlined, 'Account ID', accountId),
          _infoRow(Icons.workspace_premium_outlined, 'Role', role),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: AppColors.muted, size: 20),
            const SizedBox(width: 12),
            SizedBox(
              width: 88,
              child: Text(label, style: const TextStyle(color: AppColors.muted)),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ],
    );
