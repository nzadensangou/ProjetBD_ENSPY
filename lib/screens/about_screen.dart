import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'À propos de',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App icon and name
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.chat_bubble,
                          size: 40,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppConstants.appName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Description
              Text(
                'Description',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Zapps est une application de messagerie et de communication moderne qui vous permet de rester en contact avec vos amis et votre famille. Partagez des messages, des statuts et profitez d\'appels audio et vidéo en haute qualité.',
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),

              // Features
              Text(
                'Fonctionnalités',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildFeatureItem('💬', 'Messagerie instantanée'),
              const SizedBox(height: 10),
              _buildFeatureItem('📱', 'Statuts et partage de médias'),
              const SizedBox(height: 10),
              _buildFeatureItem('☎️', 'Appels audio haute qualité'),
              const SizedBox(height: 10),
              _buildFeatureItem('📹', 'Appels vidéo en temps réel'),
              const SizedBox(height: 10),
              _buildFeatureItem('👥', 'Gestion des contacts'),
              const SizedBox(height: 10),
              _buildFeatureItem('🌙', 'Thème clair et foncé'),
              const SizedBox(height: 24),

              // Developer info
              Text(
                'Développé par',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Zapps Team',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Terms and privacy
              Text(
                'Informations légales',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildLegalLink('Conditions d\'utilisation'),
              const SizedBox(height: 10),
              _buildLegalLink('Politique de confidentialité'),
              const SizedBox(height: 10),
              _buildLegalLink('Mentions légales'),
              const SizedBox(height: 32),

              // Thank you message
              Center(
                child: Text(
                  'Merci d\'utiliser Zapps !',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String icon, String text) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegalLink(String text) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        const Icon(
          Icons.arrow_forward,
          color: AppColors.primary,
          size: 16,
        ),
      ],
    );
  }
}
