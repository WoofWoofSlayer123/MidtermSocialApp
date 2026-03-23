import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:image_picker/image_picker.dart';
import '../models/app_provider.dart';
import '../theme/app_theme.dart';
import 'home_feed_screen.dart';
import 'search_screen.dart';
import 'saves_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final screens = [
          const HomeFeedScreen(),
          const SearchScreen(),
          const SavesScreen(),
          const NotificationsScreen(),
          const ProfileScreen(),
        ];

        return Scaffold(
          body: IndexedStack(
            index: provider.selectedTabIndex,
            children: screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(icon: Icons.home_rounded, index: 0,
                        selectedIndex: provider.selectedTabIndex,
                        onTap: () => provider.setTab(0)),
                    _NavItem(icon: Icons.search_rounded, index: 1,
                        selectedIndex: provider.selectedTabIndex,
                        onTap: () => provider.setTab(1)),
                    GestureDetector(
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const DataEntryFormSheet(),
                      ),
                      child: Container(
                        width: 52, height: 52,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 28),
                      ),
                    ),
                    _NavItem(icon: Icons.bookmark_rounded, index: 2,
                        selectedIndex: provider.selectedTabIndex,
                        onTap: () => provider.setTab(2)),
                    _NotifNavItem(
                      selectedIndex: provider.selectedTabIndex,
                      unread: provider.unreadNotifications,
                      onTap: () => provider.setTab(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final int index;
  final int selectedIndex;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selectedIndex;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon,
            color: isSelected ? AppTheme.primary : AppTheme.textLight,
            size: 26),
      ),
    );
  }
}

class _NotifNavItem extends StatelessWidget {
  final int selectedIndex;
  final int unread;
  final VoidCallback onTap;

  const _NotifNavItem({
    required this.selectedIndex,
    required this.unread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedIndex == 3;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: badges.Badge(
          showBadge: unread > 0,
          badgeContent: Text('$unread',
              style: const TextStyle(color: Colors.white, fontSize: 9)),
          badgeStyle: const badges.BadgeStyle(
              badgeColor: AppTheme.primary, padding: EdgeInsets.all(4)),
          child: Icon(Icons.notifications_rounded,
              color: isSelected ? AppTheme.primary : AppTheme.textLight,
              size: 26),
        ),
      ),
    );
  }
}

// ─── Data Entry / Post Pin Form ───────────────────────────────────────────────
class DataEntryFormSheet extends StatefulWidget {
  const DataEntryFormSheet({super.key});

  @override
  State<DataEntryFormSheet> createState() => _DataEntryFormSheetState();
}

class _DataEntryFormSheetState extends State<DataEntryFormSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _selectedBoard = 'Travel';
  XFile? _pickedImage;
  bool _posting = false;
  bool _posted = false;
  String? _error;

  final List<String> _boards = [
    'Travel', 'Food & Recipes', 'Home Decor',
    'Fashion', 'Art & Design', 'DIY & Crafts',
  ];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (img != null) setState(() => _pickedImage = img);
  }

  Future<void> _pickFromCamera() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (img != null) setState(() => _pickedImage = img);
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please add a title for your pin.');
      return;
    }
    setState(() { _posting = true; _error = null; });

    await context.read<AppProvider>().postPin(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      localImagePath: _pickedImage?.path,
      board: _selectedBoard,
    );

    if (mounted) setState(() { _posting = false; _posted = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: _posted ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: AppTheme.border, borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Create a Pin',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          const SizedBox(height: 20),

          // Image picker area
          GestureDetector(
            onTap: _showImageSourceDialog,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _pickedImage != null ? AppTheme.primary : AppTheme.border,
                  width: _pickedImage != null ? 2 : 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _pickedImage != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(_pickedImage!.path), fit: BoxFit.cover),
                        Positioned(
                          top: 8, right: 8,
                          child: GestureDetector(
                            onTap: () => setState(() => _pickedImage = null),
                            child: Container(
                              width: 30, height: 30,
                              decoration: const BoxDecoration(
                                  color: Colors.black54, shape: BoxShape.circle),
                              child: const Icon(Icons.close, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined,
                            size: 48, color: AppTheme.textLight),
                        const SizedBox(height: 8),
                        const Text('Tap to add photo',
                            style: TextStyle(color: AppTheme.textLight, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        const Text('from gallery or camera',
                            style: TextStyle(color: AppTheme.textLight, fontSize: 12)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _titleCtrl,
            decoration: const InputDecoration(hintText: 'Add a title *'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descCtrl,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'Add a description (optional)'),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _selectedBoard,
            decoration: InputDecoration(
              hintText: 'Choose board',
              filled: true,
              fillColor: AppTheme.cardBg,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            items: _boards.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
            onChanged: (v) => setState(() => _selectedBoard = v!),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.w600)),
          ],

          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _posting ? null : _submit,
            child: _posting
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : const Text('Post Pin'),
          ),
        ],
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () { Navigator.pop(context); _pickImage(); },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a Photo'),
              onTap: () { Navigator.pop(context); _pickFromCamera(); },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24),
        Container(
          width: 72, height: 72,
          decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: Color(0xFF43A047), size: 40),
        ),
        const SizedBox(height: 16),
        const Text('Pin Posted!',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        const SizedBox(height: 8),
        const Text('Your pin is now live in your feed and profile.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textLight)),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Switch to home feed to see the new pin
              context.read<AppProvider>().setTab(0);
            },
            child: const Text('View in Feed'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              // Switch to profile to see the new pin
              context.read<AppProvider>().setTab(4);
            },
            child: const Text('View in Profile'),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
