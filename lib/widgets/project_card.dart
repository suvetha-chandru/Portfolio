import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/project_data.dart';

class ProjectCard extends StatefulWidget {
  final ProjectData project;
  final VoidCallback onTap;
  final bool isVisible;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.isVisible = false,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _entryController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _overlayAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOut,
    ));

    _elevationAnimation = Tween<double>(
      begin: 4.0,
      end: 20.0,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOut,
    ));

    _overlayAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void didUpdateWidget(ProjectCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _entryController.forward();
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  Color _getCategoryColor() {
    switch (widget.project.category) {
      case ProjectCategory.mobileApps:
        return AppTheme.primaryPurple;
      case ProjectCategory.webApps:
        return AppTheme.primaryOrange;
      case ProjectCategory.uiUx:
        return AppTheme.primaryGreen;
      default:
        return AppTheme.primaryPurple;
    }
  }

  IconData _getCategoryIcon() {
    switch (widget.project.category) {
      case ProjectCategory.mobileApps:
        return Icons.smartphone;
      case ProjectCategory.webApps:
        return Icons.web;
      case ProjectCategory.uiUx:
        return Icons.design_services;
      default:
        return Icons.work;
    }
  }

  // ... existing code ...

@override
Widget build(BuildContext context) {
  return SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: MouseRegion(
        onEnter: (_) {
          setState(() {
            _isHovered = true;
          });
          _hoverController.forward();
        },
        onExit: (_) {
          setState(() {
            _isHovered = false;
          });
          _hoverController.reverse();
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _scaleAnimation,
              _elevationAnimation,
              _overlayAnimation,
            ]),
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 400, // Add max width constraint
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: _getCategoryColor().withOpacity(0.2),
                        blurRadius: _elevationAnimation.value,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min, // Add this
                        children: [
                          // Project Thumbnail with Overlay
                          AspectRatio(
                            aspectRatio: 16/9, // Fixed aspect ratio
                            child: Stack(
                              children: [
                                // Thumbnail Image
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        _getCategoryColor(),
                                        _getCategoryColor().withOpacity(0.7),
                                      ],
                                    ),
                                  ),
                                  child: widget.project.thumbnailUrl.isEmpty
                                      ? Center(
                                          child: Icon(
                                            _getCategoryIcon(),
                                            size: 60, // Reduced size
                                            color: Colors.white.withOpacity(0.8),
                                          ),
                                        )
                                      : Image.network(
                                          widget.project.thumbnailUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Center(
                                              child: Icon(
                                                _getCategoryIcon(),
                                                size: 60, // Reduced size
                                                color: Colors.white.withOpacity(0.8),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                                
                                // Hover Overlay
                                AnimatedOpacity(
                                  opacity: _overlayAnimation.value,
                                  duration: const Duration(milliseconds: 300),
                                  child: Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black.withOpacity(0.4),
                                          Colors.black.withOpacity(0.8),
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.visibility,
                                            color: Colors.white,
                                            size: 32, // Reduced size
                                          ),
                                          const SizedBox(height: 6),
                                          const Text(
                                            'View Details',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14, // Reduced font size
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                
                                // Category Badge
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getCategoryColor(),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 3,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _getCategoryIcon(),
                                          color: Colors.white,
                                          size: 12, // Reduced size
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          widget.project.category.filterName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11, // Reduced font size
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                // Status Badge
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: widget.project.status == 'Completed'
                                          ? AppTheme.primaryGreen
                                          : AppTheme.primaryOrange,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      widget.project.status,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9, // Reduced font size
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Project Info
                          Padding(
                            padding: const EdgeInsets.all(16), // Reduced padding
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Project Title
                                Text(
                                  widget.project.title,
                                  style: const TextStyle(
                                    fontSize: 16, // Reduced font size
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkText,
                                  ),
                                  maxLines: 2, // Increased max lines
                                  overflow: TextOverflow.ellipsis,
                                ),
                                
                                const SizedBox(height: 6),
                                
                                // Project Description
                                Text(
                                  widget.project.description,
                                  style: const TextStyle(
                                    fontSize: 13, // Reduced font size
                                    color: AppTheme.lightText,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                
                                const SizedBox(height: 12),
                                
                                // Tech Stack Preview
                                Wrap(
                                  spacing: 4, // Reduced spacing
                                  runSpacing: 4, // Reduced run spacing
                                  children: widget.project.techStack.take(3).map((tech) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6, // Reduced padding
                                        vertical: 2, // Reduced padding
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getCategoryColor().withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: _getCategoryColor().withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        tech,
                                        style: TextStyle(
                                          fontSize: 10, // Reduced font size
                                          fontWeight: FontWeight.w500,
                                          color: _getCategoryColor(),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                
                                if (widget.project.techStack.length > 3)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '+${widget.project.techStack.length - 3} more',
                                      style: TextStyle(
                                        fontSize: 10, // Reduced font size
                                        color: _getCategoryColor(),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
}
