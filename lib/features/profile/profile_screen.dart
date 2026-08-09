import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/learning/learning_controller.dart';
import '../../services/progress/achievement_service.dart';
import '../../core/theme/theme_manager.dart';
import '../../domain/models/learning_models.dart';

class ProfileScreen extends StatelessWidget {
  final LearningController controller;

  const ProfileScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1024;
    final achievementService = AchievementService();

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final progress = controller.progress;
            if (progress == null) {
              return const Center(child: Text("No student progress found"));
            }

            final totalCompleted = progress.completedLessonIds.length;
            final masteredCount = progress.conceptMastery.values.where((v) => v >= 90).length;

            final statsGrid = GridView.count(
              crossAxisCount: isDesktop ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isDesktop ? 2.0 : 1.5,
              children: [
                _buildProfileStatCard(theme, "XP Points", "${progress.xp}", Icons.star_border),
                _buildProfileStatCard(theme, "Active Streak", "${progress.streakCount} days", Icons.local_fire_department_outlined),
                _buildProfileStatCard(theme, "Completed Lessons", "$totalCompleted", Icons.check_circle_outline),
                _buildProfileStatCard(theme, "Mastered Topics", "$masteredCount", Icons.psychology_outlined),
              ],
            );

            // Filter achievements
            final achievementsList = achievementService.achievements;
            final unlockedAchievements = achievementsList.where((ach) => ach.isUnlocked(progress, controller)).toList();

            final achievementsSection = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ACHIEVEMENTS",
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      "${unlockedAchievements.length} / ${achievementsList.length} Unlocked",
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 4 : 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isDesktop ? 1.4 : 4.5,
                  ),
                  itemCount: achievementsList.length,
                  itemBuilder: (context, index) {
                    final ach = achievementsList[index];
                    final isUnlocked = ach.isUnlocked(progress, controller);
                    return _buildAchievementCard(theme, ach, isUnlocked);
                  },
                ),
              ],
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    "Student Profile",
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Track your Linux credentials, milestones, and application preferences.",
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  // Avatar & Name Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: const Color(0xFF77216F), // Aubergine
                          child: Text(
                            progress.name.isNotEmpty ? progress.name[0].toUpperCase() : 'S',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                progress.name,
                                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Ubuntu Smart Tutor Student",
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats grid
                  statsGrid,
                  const SizedBox(height: 32),

                  // Achievements grid
                  achievementsSection,
                  const SizedBox(height: 32),

                  // Settings / Preferences Section
                  Text(
                    "PREFERENCES & BACKUP",
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          ValueListenableBuilder<ThemeMode>(
                            valueListenable: ThemeManager.themeModeNotifier,
                            builder: (context, currentMode, _) {
                              final isDark = currentMode == ThemeMode.dark;
                              return SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text("Dark Theme Mode"),
                                subtitle: const Text("Use the sleek dark-slate developer interface"),
                                value: isDark,
                                activeColor: const Color(0xFFE95420),
                                onChanged: (val) {
                                  ThemeManager.toggleTheme(val);
                                },
                              );
                            },
                          ),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text("Export Backup Data"),
                            subtitle: const Text("Copy all progress stats to sync between devices"),
                            trailing: const Icon(Icons.copy_outlined),
                            onTap: () => _exportBackup(context, progress),
                          ),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text("Import Backup Data"),
                            subtitle: const Text("Restore progress stats using a copied backup code"),
                            trailing: const Icon(Icons.upload_file_outlined),
                            onTap: () => _importBackup(context),
                          ),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text("Sign Out"),
                            subtitle: const Text("Log out of your student account"),
                            trailing: const Icon(Icons.logout_outlined, color: Colors.red),
                            onTap: () => _confirmSignOut(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Danger zone
                  Text(
                    "DANGER ZONE",
                    style: theme.textTheme.titleMedium?.copyWith(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Colors.red, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Reset Application Progress",
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "This action deletes all level progress, streak numbers, XP scores, and database mastery indexes. This is irreversible.",
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _confirmReset(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text("Reset All Progress"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileStatCard(ThemeData theme, String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: theme.hintColor, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(ThemeData theme, Achievement ach, bool isUnlocked) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnlocked ? theme.colorScheme.surface : theme.colorScheme.surface.withOpacity(0.4),
        border: Border.all(
          color: isUnlocked ? ach.color.withOpacity(0.5) : theme.colorScheme.outline,
          width: isUnlocked ? 1.5 : 1.0,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Badge Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isUnlocked ? ach.color.withOpacity(0.1) : theme.colorScheme.outline.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              ach.icon,
              color: isUnlocked ? ach.color : theme.hintColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        ach.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isUnlocked ? theme.textTheme.titleMedium?.color : theme.hintColor,
                        ),
                      ),
                    ),
                    if (isUnlocked)
                      const Icon(Icons.check_circle, color: Colors.green, size: 14),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  ach.description,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- DATA BACKUP HANDLERS ---
  void _exportBackup(BuildContext context, StudentProgress progress) {
    final theme = Theme.of(context);
    final jsonStr = json.encode(progress.toJson());
    final base64Code = base64.encode(utf8.encode(jsonStr));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Export Backup Progress"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Copy the sync key below. You can paste this code on any device to restore your learning history.",
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(maxHeight: 120),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF0F0B11)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    base64Code,
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
            ElevatedButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: base64Code));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Sync key copied to clipboard!"),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text("Copy Sync Key"),
            ),
          ],
        );
      },
    );
  }

  void _importBackup(BuildContext context) {
    final theme = Theme.of(context);
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Import Progress Data"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Paste your copied backup sync key below to overwrite and restore your progress.",
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Paste sync key code here...",
                  hintStyle: TextStyle(fontSize: 12, color: theme.hintColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                style: const TextStyle(fontFamily: 'Courier', fontSize: 11),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final input = textController.text.trim();
                if (input.isEmpty) return;

                try {
                  final decodedStr = utf8.decode(base64.decode(input));
                  final Map<String, dynamic> jsonMap = json.decode(decodedStr);

                  // Quick structural validation
                  if (jsonMap.containsKey('completedLessonIds') && jsonMap.containsKey('xp')) {
                    final importedProgress = StudentProgress.fromJson(jsonMap);
                    
                    await controller.importProgress(importedProgress);
                    
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Progress successfully restored!"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } else {
                    throw Exception("Missing core keys");
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Error: Invalid backup key format."),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text("Restore Data"),
            ),
          ],
        );
      },
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset All Progress?"),
        content: const Text(
          "Are you absolutely sure you want to reset all progress? "
          "This will delete your levels unlocked, streaks, XP scores, and lesson history. "
          "This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Pop dialog
              await controller.resetProgress();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Application progress has been reset."),
                  duration: Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Reset"),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Sign Out?"),
        content: const Text(
          "Are you sure you want to log out? Your local cached progress will remain safe, and you can log back in at any time to resume synchronization.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Pop dialog
              await Supabase.instance.client.auth.signOut();
              await controller.resetProgress();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Sign Out"),
          ),
        ],
      ),
    );
  }
}
