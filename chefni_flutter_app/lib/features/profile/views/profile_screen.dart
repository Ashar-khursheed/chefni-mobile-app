import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/models/recipe.dart';
import '../../../core/models/session_scope.dart';
import '../../../core/models/user_session.dart';
import '../../../core/repositories/recipe_card_repository.dart';
import '../../../core/repositories/studio_repository.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/chefni_ui.dart';
import '../../recipe_card/views/recipe_card_screen.dart';
import '../../recipe_detail/views/recipe_detail_screen.dart';
import '../../settings/views/settings_screen.dart';
import '../../studio/views/new_video_upload_screen.dart';
import '../../studio/views/video_preview_screen.dart';

class _ProfileData {
  const _ProfileData(this.recipeCards, this.videos, this.saved);

  final List<RecipeCard> recipeCards;
  final List<UserVideo> videos;
  final List<Recipe> saved;
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onOpenMenu});

  /// Opens the app drawer. Null when the screen is not hosted by the shell.
  final VoidCallback? onOpenMenu;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int activeTab = 0; // 0: Recipes, 1: Reels, 2: Saved

  Future<_ProfileData> _load(BuildContext context) async {
    final services = ServiceScope.of(context);
    final results = await Future.wait([
      services.recipeCards.fetchAll(),
      services.studio.fetchMyVideos(),
      services.recipes.fetchSaved(),
    ]);
    return _ProfileData(
      results[0] as List<RecipeCard>,
      results[1] as List<UserVideo>,
      results[2] as List<Recipe>,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.sessionOf(context);

    return Scaffold(
      backgroundColor: AppTheme.bgOffWhite,
      body: SafeArea(
        child: AsyncView<_ProfileData>(
          load: () => _load(context),
          builder: (context, data, reload) => RefreshIndicator(
            color: AppTheme.coralPrimary,
            onRefresh: () async => reload(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, session),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildStatItem('${data.recipeCards.length}', 'recipes'),
                            const SizedBox(width: 20),
                            _buildStatItem('${data.videos.length}', 'reels'),
                            const SizedBox(width: 20),
                            _buildStatItem('${data.saved.length}', 'saved'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            if (session.trialDaysRemaining != null)
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 13),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.unlockBannerGradient,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    '${session.tier.label} · '
                                    '${session.trialDaysRemaining} days left',
                                    textAlign: TextAlign.center,
                                    style: AppTheme.display(
                                        size: 12.5, color: Colors.white),
                                  ),
                                ),
                              )
                            else
                              Expanded(
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 13),
                                  decoration: BoxDecoration(
                                    color: AppTheme.chipNeutral,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    session.tier.label,
                                    style: AppTheme.display(
                                        size: 13, color: AppTheme.darkText),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 12),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.cardBorder),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.settings_outlined,
                                    color: AppTheme.darkText, size: 20),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (ctx) => const SettingsScreen()),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.chipNeutral,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              _buildTabItem(0, 'Recipes'),
                              _buildTabItem(1, 'Reels'),
                              _buildTabItem(2, 'Saved'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildGrid(data),
                        const SizedBox(height: 30),
                      ],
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

  Widget _buildHeader(BuildContext context, UserSession session) {
    // A fixed-height banner (gradient + avatar overflowing below it) so the
    // name/email below it never has to guess where the avatar ends.
    const bannerHeight = 100.0;
    const avatarSize = 80.0;
    const avatarOverflow = 35.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: bannerHeight + avatarOverflow,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: bannerHeight,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.tealPrimary, AppTheme.coralPrimary],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
              // Reached both as a shell tab (cannot pop — show the drawer
              // menu instead) and pushed from the drawer (can pop — show a
              // way back).
              if (Navigator.of(context).canPop())
                Positioned(
                  left: 12,
                  top: 12,
                  child: ChefniCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    iconSize: 16,
                    background: Colors.white,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                )
              else if (widget.onOpenMenu != null)
                Positioned(
                  left: 12,
                  top: 12,
                  child: ChefniCircleButton(
                    icon: Icons.menu,
                    background: Colors.white,
                    onTap: widget.onOpenMenu!,
                  ),
                ),
              Positioned(
                left: 20,
                bottom: 0,
                child: Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10),
                    ],
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.logoGradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      session.initials,
                      style: AppTheme.display(size: 26, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 14, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.name.isEmpty ? 'Chefni cook' : session.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.darkText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                session.email.isEmpty ? session.tier.label : session.email,
                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(_ProfileData data) {
    switch (activeTab) {
      case 1:
        return _buildVideoGrid(data.videos);
      case 2:
        return _buildSavedGrid(data.saved);
      case 0:
      default:
        return _buildRecipeCardGrid(data.recipeCards);
    }
  }

  Widget _tileGrid(
    int count,
    Widget Function(int) itemBuilder, {
    required IconData emptyIcon,
    required String emptyMessage,
    String? emptyActionLabel,
    VoidCallback? onEmptyAction,
  }) {
    if (count == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Column(
            children: [
              Icon(emptyIcon, size: 34, color: AppTheme.mutedText.withValues(alpha: 0.5)),
              const SizedBox(height: 10),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: AppTheme.body(size: 13, color: AppTheme.mutedText),
              ),
              if (emptyActionLabel != null) ...[
                const SizedBox(height: 14),
                TextButton(
                  onPressed: onEmptyAction,
                  child: Text(
                    emptyActionLabel,
                    style: AppTheme.display(size: 13, color: AppTheme.coralPrimary),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.78,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: count,
      itemBuilder: (context, index) => itemBuilder(index),
    );
  }

  Widget _buildRecipeCardGrid(List<RecipeCard> cards) {
    return _tileGrid(
      cards.length,
      (i) {
        final card = cards[i];
        return _buildMediaTile(
          title: card.title,
          subtitle: card.cuisine,
          seed: card.id,
          icon: Icons.receipt_long_outlined,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RecipeCardScreen(cardId: card.id)),
          ),
        );
      },
      emptyIcon: Icons.receipt_long_outlined,
      emptyMessage: 'No recipe cards yet — upload a video or write one by hand.',
      emptyActionLabel: 'Create a recipe',
      onEmptyAction: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NewVideoUploadScreen()),
      ),
    );
  }

  Widget _buildVideoGrid(List<UserVideo> videos) {
    return _tileGrid(
      videos.length,
      (i) {
        final video = videos[i];
        return _buildMediaTile(
          title: video.title,
          subtitle: video.durationLabel,
          seed: video.id,
          icon: Icons.play_circle_outline,
          imageUrl: video.thumbnailUrl,
          showPlayIcon: true,
          badgeIcon: video.hasRecipeCard ? Icons.receipt_long_outlined : null,
          onBadgeTap: video.hasRecipeCard
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeCardScreen(cardId: video.recipeCardId!),
                    ),
                  )
              : null,
          // Watch the reel regardless of whether a recipe card came out of
          // it - that used to be the only way in, which left every video
          // without one stuck unclickable.
          onTap: video.videoUrl != null
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          VideoPreviewScreen(videoUrl: video.videoUrl!, title: video.title),
                    ),
                  )
              : null,
        );
      },
      emptyIcon: Icons.play_circle_outline,
      emptyMessage: 'No reels yet — upload your first cooking video.',
      emptyActionLabel: 'Upload a reel',
      onEmptyAction: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NewVideoUploadScreen()),
      ),
    );
  }

  Widget _buildSavedGrid(List<Recipe> saved) {
    return _tileGrid(
      saved.length,
      (i) {
        final recipe = saved[i];
        return _buildMediaTile(
          title: recipe.title,
          subtitle: recipe.cuisine,
          seed: recipe.id.hashCode,
          icon: Icons.bookmark_outline,
          imageUrl: recipe.heroImageUrl,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: recipe.id)),
          ),
        );
      },
      emptyIcon: Icons.bookmark_outline,
      emptyMessage: 'Nothing saved yet — bookmark recipes you want to come back to.',
    );
  }

  Widget _buildMediaTile({
    required String title,
    required int seed,
    required IconData icon,
    String? subtitle,
    String? imageUrl,
    bool showPlayIcon = false,
    IconData? badgeIcon,
    VoidCallback? onBadgeTap,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null && imageUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => MediaSlot(radius: 0, icon: icon, seed: seed),
                errorWidget: (_, __, ___) => MediaSlot(radius: 0, icon: icon, seed: seed),
              )
            else
              MediaSlot(radius: 0, icon: icon, seed: seed),
            // Scrim so the title stays readable over any photo.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
            if (showPlayIcon)
              const Center(
                child: Icon(Icons.play_circle_fill, color: Colors.white, size: 30),
              ),
            if (badgeIcon != null)
              Positioned(
                top: 6,
                right: 6,
                child: InkWell(
                  onTap: onBadgeTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(badgeIcon, size: 13, color: AppTheme.coralPrimary),
                  ),
                ),
              ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.display(size: 11.5, weight: FontWeight.w700, color: Colors.white),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 10, color: Colors.white70),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Row(
      children: [
        Text(
          count,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppTheme.darkText),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: AppTheme.mutedText, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildTabItem(int index, String label) {
    final bool isSelected = activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => activeTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4)]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.darkText : AppTheme.mutedText,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
