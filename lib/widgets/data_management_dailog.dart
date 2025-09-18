import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show Uint8List;
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../provider/goal_provider.dart';
//import '../provider/timer_provider.dart';

class DataManagementDialog extends StatefulWidget {
  const DataManagementDialog({super.key});

  @override
  State<DataManagementDialog> createState() => _DataManagementDialogState();
}

class _DataManagementDialogState extends State<DataManagementDialog>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _iconController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _iconAnimation;

  bool _isLoading = false;
  String? _statusMessage;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _iconAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _iconController,
      curve: Curves.elasticOut,
    ));

    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  void _showStatus(String message, bool isSuccess) {
    setState(() {
      _statusMessage = message;
      _isSuccess = isSuccess;
    });
    _iconController.forward();

    // Auto hide after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _iconController.reverse();
        setState(() {
          _statusMessage = null;
        });
      }
    });
  }
Future<void> _exportData() async {
  setState(() => _isLoading = true);

  try {
    //final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    final data = goalProvider.exportData();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    final timestamp = DateTime.now().millisecondsSinceEpoch;

    final fileName = 'goal_tracker_export_$timestamp.json';

    if (Platform.isWindows || Platform.isLinux) {
      // Desktop → Save file manually
      final Uint8List bytes = Uint8List.fromList(utf8.encode(jsonString));
      await FileSaver.instance.saveFile(
        name: fileName,
        bytes: bytes as Uint8List?,
        mimeType: MimeType.json,
      );
      _showStatus('Data exported successfully to file!', true);
    } else {
      // Mobile → Use share_plus
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);


      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Goal Tracker Data Export',
        subject: 'My Goal Tracker Data - ${DateTime.now().toLocal().toString().split(' ')[0]}',
      );

      _showStatus('Data exported successfully!', true);
    }
  } catch (e) {
    _showStatus('Export failed: ${e.toString()}', false);
  }

  setState(() => _isLoading = false);
}
Future<void> _importData({bool mergeData = true}) async {
  setState(() => _isLoading = true);

  try {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      //final timerProvider = Provider.of<TimerProvider>(context, listen: false);

      final goalProvider = Provider.of<GoalProvider>(context, listen: false);
      final success = await goalProvider.importData(data, mergeData: mergeData);
      if (success) {
        _showStatus(
          mergeData ? 'Data merged successfully!' : 'Data imported successfully!',
          true,
        );
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.of(context).pop();
        });
      } else {
        _showStatus('Import failed: Invalid data format', false);
      }
    } else {
      _showStatus('Import cancelled', false);
    }
  } catch (e) {
    _showStatus('Import failed: ${e.toString()}', false);
  }

  setState(() => _isLoading = false);
}
Future<void> _createBackup() async {
  setState(() => _isLoading = true);

  try {
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    final backupPath = await goalProvider.createBackup();

    if (backupPath != null) {
      final file = File(backupPath);
      final fileName = 'goal_tracker_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      if (Platform.isWindows || Platform.isLinux) {
        final bytes = await file.readAsBytes();
        await FileSaver.instance.saveFile(
          name: fileName,
          bytes: bytes,
          mimeType: MimeType.json,
        );
        _showStatus('Backup saved successfully!', true);
      } else {
        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Goal Tracker Backup',
          subject: 'Goal Tracker Backup - ${DateTime.now().toLocal().toString().split(' ')[0]}',
        );
        _showStatus('Backup created successfully!', true);
      }
    } else {
      _showStatus('Backup creation failed', false);
    }
  } catch (e) {
    _showStatus('Backup failed: ${e.toString()}', false);
  }

  setState(() => _isLoading = false);
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goalProvider = Provider.of<GoalProvider>(context);
    final stats = goalProvider.getBackupStats();

    return SlideTransition(
      position: _slideAnimation,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 16,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.surface,
                theme.colorScheme.surface.withOpacity(0.95),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(scrollDirection: Axis.vertical,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.cloud_sync,
                          color: theme.colorScheme.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Data Management',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Import, export, and backup your goals',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Status Message
                  if (_statusMessage != null)
                    ScaleTransition(
                      scale: _iconAnimation,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_isSuccess
                              ? theme.colorScheme.primary
                              : theme.colorScheme.error).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isSuccess
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isSuccess ? Icons.check_circle : Icons.error,
                              color: _isSuccess
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.error,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _statusMessage!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: _isSuccess
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.error,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Data Stats
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Current Data Overview',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatItem(
                              context,
                              Icons.topic,
                              stats['totalGoals'].toString(),
                              'Goals',
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: theme.colorScheme.outline.withOpacity(0.3),
                            ),
                            _buildStatItem(
                              context,
                              Icons.check_circle,
                              stats['completedGoals'].toString(),
                              'Completed',
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: theme.colorScheme.outline.withOpacity(0.3),
                            ),
                            _buildStatItem(
                              context,
                              Icons.storage,
                              '${(stats['dataSize'] / 1024).toStringAsFixed(1)}KB',
                              'Size',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  if (_isLoading)
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircularProgressIndicator(
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Processing...',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        // Export Section
                        _buildActionTile(
                          context,
                          icon: Icons.file_upload,
                          title: 'Export Data',
                          subtitle: 'Save your goals to a file',
                          onTap: _exportData,
                          color: theme.colorScheme.primary,
                        ),

                        const SizedBox(height: 12),

                        // Import Section
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionTile(
                                context,
                                icon: Icons.file_download,
                                title: 'Import & Merge',
                                subtitle: 'Add goals from file',
                                onTap: () => _importData(mergeData: true),
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionTile(
                                context,
                                icon: Icons.refresh,
                                title: 'Import & Replace',
                                subtitle: 'Replace all goals',
                                onTap: () => _importData(mergeData: false),
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Backup Section
                        _buildActionTile(
                          context,
                          icon: Icons.backup,
                          title: 'Create Backup',
                          subtitle: 'Save a backup copy',
                          onTap: _createBackup,
                          color: Colors.orange,
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Close Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Close',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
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

  Widget _buildStatItem(BuildContext context, IconData icon, String value, String label) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withOpacity(0.6),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}