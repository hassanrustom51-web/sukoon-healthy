import 'package:flutter/material.dart';

import '../../models/models.dart';
import 'widgets/app_card.dart';
import 'widgets/app_colors.dart';
import 'widgets/hero_banner.dart';
import 'chat_tab.dart';
import 'booking_tab.dart';

class HomeTab extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const HomeTab({super.key, this.onProfileTap});

  static const List<CategoryItem> _categories = [
    CategoryItem(label: 'تأمل', icon: Icons.self_improvement),
    CategoryItem(label: 'تنفس', icon: Icons.air),
    CategoryItem(label: 'نوم', icon: Icons.bedtime_outlined),
    CategoryItem(label: 'قلق', icon: Icons.favorite_border),
  ];

  static const List<String> _categoryImages = [
    'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=600',
    'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=600',
    'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?w=600',
    'https://images.unsplash.com/photo-1499209974431-9dddcece7f88?w=600',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGreeting(context),

          const SizedBox(height: 18),

          HeroBanner(
            title: 'Sukoon Healthy',
            subtitle: 'خطوة سكون كل يوم',
            actionLabel: 'ابدأ جلسة',
            imageUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=900',
            onActionTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BookingTab()),
              );
            },
          ),

          const SizedBox(height: 16),

          _buildChatCard(context),

          const SizedBox(height: 24),

          AppCard(
            title: 'استكشف',
            child: SizedBox(
              height: 175,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 4, right: 4),
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  return _buildExploreItem(
                    item: _categories[index],
                    imageUrl: _categoryImages[index],
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'أهلاً بيك',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'إزيك النهارده؟',
              style: TextStyle(
                fontSize: 16,
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),

        GestureDetector(
          onTap: onProfileTap,
          child: Hero(
            tag: 'profile_avatar',
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary.withValues(alpha: 0.2),
                border: Border.all(color: scheme.primary, width: 1.5),
              ),
              child: Icon(
                Icons.person_outline_rounded,
                color: scheme.primary,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExploreItem({
    required CategoryItem item,
    required String imageUrl,
  }) {
    return GestureDetector(
      onTap: () {
        // لاحقاً نربط كل تصنيف بالـ Firebase/backend.
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          width: 145,
          height: 175,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return Container(
                    color: AppColors.primaryLight,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      size: 40,
                      color: AppColors.primaryDark,
                    ),
                  );
                },
              ),

              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.75),
                    ],
                  ),
                ),
              ),

              Positioned(
                right: 14,
                left: 14,
                bottom: 14,
                child: Text(
                  item.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 5, color: Colors.black54)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 190,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/bot2.png', fit: BoxFit.cover),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.primaryDark.withValues(alpha: 0.88),
                    AppColors.primaryDark.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'تحتاج تتكلم؟',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'احكي براحتك مع مساعدك الذكي',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ChatTab()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryDark,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text(
                      'ابدأ دردشة',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
