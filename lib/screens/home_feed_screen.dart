import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/app_provider.dart';
import '../theme/app_theme.dart';
import 'profile_screen.dart';

class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.push_pin_rounded,
                    color: AppTheme.primary, size: 22),
                const SizedBox(width: 6),
                const Text('Pinboard',
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
            actions: [
              GestureDetector(
                onTap: () => provider.setTab(4),
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: provider.currentUser?.avatarUrl != null
                        ? NetworkImage(provider.currentUser!.avatarUrl!)
                        : null,
                    backgroundColor: AppTheme.primary,
                    child: provider.currentUser?.avatarUrl == null
                        ? Text(
                            provider.currentUser?.name[0].toUpperCase() ?? 'P',
                            style: const TextStyle(color: Colors.white),
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
          body: RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: () async =>
                await Future.delayed(const Duration(seconds: 1)),
            child: MasonryGridView.count(
              padding: const EdgeInsets.all(8),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              itemCount: provider.pins.length,
              itemBuilder: (context, i) {
                final pin = provider.pins[i];
                return _PinCard(pin: pin);
              },
            ),
          ),
        );
      },
    );
  }
}

class _PinCard extends StatelessWidget {
  final PinModel pin;
  const _PinCard({required this.pin});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();
    return GestureDetector(
      onTap: () => _showPinDetail(context, pin, provider),
      child: Container(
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
                      height: 160,
                      color: AppTheme.cardBg,
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 160,
                      color: AppTheme.cardBg,
                      child: const Icon(Icons.image_not_supported_outlined,
                          color: AppTheme.textLight),
                    ),
                  ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pin.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (pin.authorAvatar != null)
                        CircleAvatar(
                          radius: 10,
                          backgroundImage: NetworkImage(pin.authorAvatar!),
                        ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pin.authorName,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textLight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Consumer<AppProvider>(
                        builder: (_, prov, __) {
                          final current =
                              prov.pins.firstWhere((p) => p.id == pin.id);
                          return GestureDetector(
                            onTap: () => prov.toggleSave(pin.id),
                            child: Icon(
                              current.isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: current.isSaved
                                  ? AppTheme.primary
                                  : AppTheme.textLight,
                              size: 18,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPinDetail(
      BuildContext context, PinModel pin, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PinDetailSheet(pin: pin),
    );
  }
}

class _PinDetailSheet extends StatelessWidget {
  final PinModel pin;
  const _PinDetailSheet({required this.pin});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: CachedNetworkImage(
                imageUrl: pin.imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pin.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                    ),
                  ),
                  if (pin.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      pin.description!,
                      style: const TextStyle(
                          color: AppTheme.textMid, fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (pin.authorAvatar != null)
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(pin.authorAvatar!),
                        ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pin.authorName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textDark)),
                          Text('${pin.saves} saves',
                              style: const TextStyle(
                                  color: AppTheme.textLight, fontSize: 12)),
                        ],
                      ),
                      const Spacer(),
                      Consumer<AppProvider>(
                        builder: (_, prov, __) {
                          final current =
                              prov.pins.firstWhere((p) => p.id == pin.id);
                          return ElevatedButton.icon(
                            onPressed: () => prov.toggleSave(pin.id),
                            icon: Icon(
                              current.isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 18,
                            ),
                            label: Text(current.isSaved ? 'Saved' : 'Save'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: current.isSaved
                                  ? AppTheme.primaryDark
                                  : AppTheme.primary,
                            ),
                          );
                        },
                      ),
                    ],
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
