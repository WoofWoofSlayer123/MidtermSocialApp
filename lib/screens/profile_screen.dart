import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/app_provider.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (_, provider, __) {
      final user = provider.currentUser;
      if (user == null) return const SizedBox();
      final userPins = provider.userPins;

      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: Text(user.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_rounded),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            // ── Profile header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 52,
                          backgroundImage: user.avatarUrl != null
                              ? NetworkImage(user.avatarUrl!)
                              : null,
                          backgroundColor: AppTheme.primary,
                          child: user.avatarUrl == null
                              ? Text(user.name[0].toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 36))
                              : null,
                        ),
                        Container(
                          width: 32, height: 32,
                          decoration: const BoxDecoration(
                              color: AppTheme.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(user.name,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark)),
                    const SizedBox(height: 4),
                    Text(user.email,
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.textLight)),
                    if (user.bio != null && user.bio!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(user.bio!,
                          style: const TextStyle(
                              fontSize: 14, color: AppTheme.textMid),
                          textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 16),

                    // Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(label: 'Pins', value: '${userPins.length}'),
                        Container(width: 1, height: 32, color: AppTheme.border),
                        _Stat(label: 'Followers', value: '${user.followers}'),
                        Container(width: 1, height: 32, color: AppTheme.border),
                        _Stat(label: 'Following', value: '${user.following}'),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showEditProfile(context, provider),
                          child: const Text('Edit Profile'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => _confirmLogout(context, provider),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          side: const BorderSide(color: AppTheme.primary),
                        ),
                        child: const Icon(Icons.logout_rounded, size: 20),
                      ),
                    ]),
                  ],
                ),
              ),
            ),

            // ── "My Pins" section header ────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  children: [
                    const Text('My Pins',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${userPins.length}',
                          style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),

            // ── User pins grid or empty state ────────────────────────────────
            userPins.isEmpty
                ? SliverToBoxAdapter(child: _buildEmptyPins(context, provider))
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    sliver: SliverMasonryGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childCount: userPins.length,
                      itemBuilder: (context, i) =>
                          _UserPinCard(pin: userPins[i]),
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      );
    });
  }

  Widget _buildEmptyPins(BuildContext context, AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 32),
      child: Column(
        children: [
          Icon(Icons.push_pin_outlined, size: 64, color: AppTheme.textLight),
          const SizedBox(height: 16),
          const Text('No pins yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark)),
          const SizedBox(height: 8),
          const Text(
            'Tap the + button below to post your first pin!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textLight),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => provider.setTab(0),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create a Pin'),
          ),
        ],
      ),
    );
  }

  void _showEditProfile(BuildContext context, AppProvider provider) {
    final nameCtrl = TextEditingController(text: provider.currentUser?.name);
    final bioCtrl = TextEditingController(text: provider.currentUser?.bio);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Edit Profile',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark)),
            const SizedBox(height: 20),
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                hintText: 'Display name',
                prefixIcon: Icon(Icons.person_outline, color: AppTheme.textLight),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: bioCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Bio',
                prefixIcon: Icon(Icons.edit_outlined, color: AppTheme.textLight),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                provider.updateProfile(name: nameCtrl.text, bio: bioCtrl.text);
                Navigator.pop(context);
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log out?',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textMid)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

// ── Individual user pin card ─────────────────────────────────────────────────
class _UserPinCard extends StatelessWidget {
  final PinModel pin;
  const _UserPinCard({required this.pin});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image: local file takes priority, then network
          pin.localImagePath != null
              ? Image.file(
                  File(pin.localImagePath!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                )
              : CachedNetworkImage(
                  imageUrl: pin.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (_, __) => Container(
                    height: 140,
                    color: AppTheme.cardBg,
                    child: const Center(
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.primary),
                    ),
                  ),
                ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pin.title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (pin.board != null) ...[
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.dashboard_outlined,
                        size: 12, color: AppTheme.textLight),
                    const SizedBox(width: 4),
                    Text(pin.board!,
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textLight)),
                  ]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats widget ─────────────────────────────────────────────────────────────
class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
        ],
      );
}
