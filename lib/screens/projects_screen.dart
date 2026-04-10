import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../models/pixel_project.dart';
import '../widgets/pixel_canvas.dart';
import '../theme/retro_theme.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetroColors.background,
      appBar: AppBar(
        backgroundColor: RetroColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: RetroColors.neonGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'PROJECTS',
          style: GoogleFonts.pressStart2p(
            fontSize: 12,
            color: RetroColors.neonGreen,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: RetroColors.cyan),
            onPressed: () => _showNewProjectDialog(context),
          ),
        ],
      ),
      body: Consumer<ProjectProvider>(
        builder: (context, provider, _) {
          if (provider.projects.isEmpty) {
            return _buildEmptyState(context);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.projects.length,
            itemBuilder: (context, index) {
              final project = provider.projects[index];
              final isCurrent =
                  provider.currentProject?.id == project.id;
              return _ProjectCard(
                project: project,
                isCurrent: isCurrent,
                onSelect: () {
                  provider.setCurrentProject(project.id);
                  Navigator.pop(context);
                },
                onEdit: () {
                  provider.setCurrentProject(project.id);
                  Navigator.pushReplacementNamed(context, '/editor');
                },
                onDelete: () =>
                    _confirmDelete(context, provider, project),
                onRename: () =>
                    _showRenameDialog(context, provider, project),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: RetroColors.background,
        foregroundColor: RetroColors.neonGreen,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        onPressed: () => _showNewProjectDialog(context),
        child: Container(
          decoration: pixelBorder(RetroColors.neonGreen),
          child: const Icon(Icons.add, size: 28),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'NO PROJECTS',
            style: GoogleFonts.pressStart2p(
              fontSize: 14,
              color: RetroColors.darkGray,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => _showNewProjectDialog(context),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: pixelBorder(RetroColors.neonGreen),
              child: Text(
                'NEW PROJECT',
                style: GoogleFonts.pressStart2p(
                  fontSize: 10,
                  color: RetroColors.neonGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNewProjectDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => _RetroDialog(
        title: 'NEW PROJECT',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RetroTextField(
              controller: controller,
              hint: 'PROJECT NAME',
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RetroDialogButton(
                  label: 'CANCEL',
                  color: RetroColors.red,
                  onTap: () => Navigator.pop(ctx),
                ),
                _RetroDialogButton(
                  label: 'CREATE',
                  color: RetroColors.neonGreen,
                  onTap: () {
                    final name = controller.text.trim();
                    if (name.isNotEmpty) {
                      context.read<ProjectProvider>().addProject(name);
                      Navigator.pop(ctx);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(
      BuildContext context, ProjectProvider provider, PixelProject project) {
    final controller = TextEditingController(text: project.name);
    showDialog(
      context: context,
      builder: (ctx) => _RetroDialog(
        title: 'RENAME',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RetroTextField(
              controller: controller,
              hint: 'PROJECT NAME',
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RetroDialogButton(
                  label: 'CANCEL',
                  color: RetroColors.red,
                  onTap: () => Navigator.pop(ctx),
                ),
                _RetroDialogButton(
                  label: 'SAVE',
                  color: RetroColors.neonGreen,
                  onTap: () {
                    final name = controller.text.trim();
                    if (name.isNotEmpty) {
                      provider.renameProject(project.id, name);
                      Navigator.pop(ctx);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, ProjectProvider provider, PixelProject project) {
    showDialog(
      context: context,
      builder: (ctx) => _RetroDialog(
        title: 'DELETE?',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              project.name.toUpperCase(),
              style: GoogleFonts.pressStart2p(
                fontSize: 10,
                color: RetroColors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'THIS CANNOT\nBE UNDONE',
              style: GoogleFonts.pressStart2p(
                fontSize: 8,
                color: RetroColors.lightGray,
                height: 1.8,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RetroDialogButton(
                  label: 'CANCEL',
                  color: RetroColors.neonGreen,
                  onTap: () => Navigator.pop(ctx),
                ),
                _RetroDialogButton(
                  label: 'DELETE',
                  color: RetroColors.red,
                  onTap: () {
                    provider.deleteProject(project.id);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final PixelProject project;
  final bool isCurrent;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRename;

  const _ProjectCard({
    required this.project,
    required this.isCurrent,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    required this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isCurrent ? RetroColors.neonGreen : RetroColors.darkGray;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: pixelBorder(borderColor, bgColor: RetroColors.surface),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Thumbnail strip
                SizedBox(
                  width: 120,
                  height: 48,
                  child: project.frames.isEmpty
                      ? Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: RetroColors.darkGray)),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount:
                              project.frames.length.clamp(0, 3),
                          itemBuilder: (_, i) => Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: PixelThumbnail(
                              frame: project.frames[i],
                              size: 46,
                              selected: isCurrent && i == 0,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name.toUpperCase(),
                        style: GoogleFonts.pressStart2p(
                          fontSize: 9,
                          color: isCurrent
                              ? RetroColors.neonGreen
                              : RetroColors.lightGray,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${project.frames.length} FRAMES',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 7,
                          color: RetroColors.darkGray,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${project.gridWidth}x${project.gridHeight}',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 7,
                          color: RetroColors.darkGray,
                        ),
                      ),
                    ],
                  ),
                ),

                // Actions
                Column(
                  children: [
                    _IconBtn(
                      icon: Icons.edit,
                      color: RetroColors.cyan,
                      onTap: onEdit,
                    ),
                    const SizedBox(height: 8),
                    _IconBtn(
                      icon: Icons.drive_file_rename_outline,
                      color: RetroColors.yellow,
                      onTap: onRename,
                    ),
                    const SizedBox(height: 8),
                    _IconBtn(
                      icon: Icons.delete_outline,
                      color: RetroColors.red,
                      onTap: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _IconBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        ),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }
}

class _RetroDialog extends StatelessWidget {
  final String title;
  final Widget child;

  const _RetroDialog({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: pixelBorderThick(RetroColors.neonGreen,
            bgColor: RetroColors.surface),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: GoogleFonts.pressStart2p(
                fontSize: 12,
                color: RetroColors.neonGreen,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            Container(
                height: 1,
                color: RetroColors.dimGreen,
                margin: const EdgeInsets.symmetric(vertical: 12)),
            child,
          ],
        ),
      ),
    );
  }
}

class _RetroTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _RetroTextField(
      {required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: pixelBorder(RetroColors.cyan),
      child: TextField(
        controller: controller,
        style: GoogleFonts.pressStart2p(
          fontSize: 10,
          color: RetroColors.neonGreen,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.pressStart2p(
            fontSize: 9,
            color: RetroColors.darkGray,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 10),
          filled: true,
          fillColor: RetroColors.background,
        ),
        cursorColor: RetroColors.neonGreen,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
      ),
    );
  }
}

class _RetroDialogButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RetroDialogButton(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: pixelBorder(color),
        child: Text(
          label,
          style: GoogleFonts.pressStart2p(
            fontSize: 9,
            color: color,
          ),
        ),
      ),
    );
  }
}
