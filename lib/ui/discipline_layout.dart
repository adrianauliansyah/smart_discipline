
import 'package:flutter/material.dart';
import 'discipline_colors.dart';

// ====================================================
// RESPONSIVE STATISTIC GRID
// ====================================================

class DisciplineStatGrid extends StatelessWidget {
  final List<Widget> children;

  const DisciplineStatGrid({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        final scale =
            MediaQuery.textScalerOf(context).scale(1);

        final columns =
            bounds.maxWidth < 290 || scale > 1.5
                ? 1
                : bounds.maxWidth >= 740
                    ? 4
                    : 2;

        const gap = 12.0;

        final width =
            (bounds.maxWidth - gap * (columns - 1)) /
                columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(
                width: width,
                child: child,
              ),
          ],
        );
      },
    );
  }
}

// ====================================================
// RESPONSIVE DESKTOP SIDEBAR
// ====================================================

class DisciplineSidebar extends StatelessWidget {
  final List<NavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String role;
  final String username;

  const DisciplineSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.role,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 224,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            // =========================================
            // APPLICATION BRAND
            // =========================================

            const Padding(
              padding: EdgeInsets.fromLTRB(
                18, 24, 16, 22,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        AppColors.mintLight,
                    child: Icon(
                      Icons.school_rounded,
                      color: AppColors.mintDark,
                    ),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'Smart\nDiscipline',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =========================================
            // MENU TITLE
            // =========================================

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: Text(
                'MENU UTAMA',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w800,
                  color: AppColors.muted,
                ),
              ),
            ),

            // =========================================
            // NAVIGATION MENU
            // =========================================

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                children: [
                  for (
                    var i = 0;
                    i < destinations.length;
                    i++
                  )
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 5,
                      ),
                      child: Material(
                        color: Colors.transparent,

                        borderRadius:
                            BorderRadius.circular(14),

                        clipBehavior: Clip.antiAlias,

                        child: ListTile(
                          selected: i == selectedIndex,

                          selectedTileColor:
                              AppColors.mintLight,

                          selectedColor:
                              AppColors.mintDark,

                          iconColor: AppColors.muted,

                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(14),
                          ),

                          leading: i == selectedIndex
                              ? (
                                  destinations[i]
                                          .selectedIcon ??
                                      destinations[i].icon
                                )
                              : destinations[i].icon,

                          title: Text(
                            destinations[i].label,
                            style: TextStyle(
                              fontWeight:
                                  i == selectedIndex
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),

                          onTap: () => onSelected(i),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // =========================================
            // PROFILE CARD - FIXED MATERIAL
            // =========================================

            Padding(
              padding: const EdgeInsets.all(16),

              child: Material(
                color: AppColors.mintLight,

                borderRadius:
                    BorderRadius.circular(16),

                clipBehavior: Clip.antiAlias,

                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),

                  leading: const Icon(
                    Icons.account_circle_outlined,
                    color: AppColors.mintDark,
                  ),

                  title: Text(
                    username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  subtitle: Text(
                    role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  onTap: () =>
                      onSelected(destinations.length - 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
