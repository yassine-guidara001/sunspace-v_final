import 'package:flutter/material.dart';
import 'package:flutter_getx_app/app/core/service/storage_service.dart';
import 'package:flutter_getx_app/app/modules/home/contollers/home_controller.dart';
import 'package:flutter_getx_app/app/routes/app_routes.dart';
import 'package:get/get.dart';

import 'custom_sidebar.dart';
import 'dashboard_topbar.dart';
import 'widgets/sunspace_ai_fab.dart';

class DashboardView extends GetView<HomeController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 920;
    final hasGlobalMobileNav = MediaQuery.of(context).size.width < 720;
    final horizontalPadding = hasGlobalMobileNav ? 14.0 : 22.0;

    return Scaffold(
      backgroundColor: const Color(0xFFE8EDF4),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: hasGlobalMobileNav ? 72 : 0),
        child: const SunspaceAiFab(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Row(
        children: [
          if (!isMobile) const CustomSidebar(),
          Expanded(
            child: Column(
              children: [
                const DashboardTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      18,
                      horizontalPadding,
                      hasGlobalMobileNav ? 18 : 24,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return _AdminDashboard(
                          controller: controller,
                          width: constraints.maxWidth,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminDashboard extends StatelessWidget {
  const _AdminDashboard({
    required this.controller,
    required this.width,
  });

  final HomeController controller;
  final double width;

  static const List<_ActionData> _quickActions = [
    _ActionData('Espaces', Icons.apartment_outlined, 3, Routes.SPACES),
    _ActionData('Utilisateurs', Icons.group_outlined, 5, Routes.USERS),
    _ActionData(
        'Réservations', Icons.calendar_today_outlined, 6, Routes.RESERVATIONS),
    _ActionData('Système', Icons.settings_outlined, 25, Routes.SETTINGS),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 20),
          _statsGrid(),
          const SizedBox(height: 16),
          _centerContent(),
          const SizedBox(height: 16),
          _quickActionsSection(),
          const SizedBox(height: 16),
          _bottomStats(),
        ],
      );
    });
  }

  List<_StatData> _stats() {
    final s = controller.dashboardSummary.value;
    return [
      _StatData('Espaces Totaux', '${s.totalSpaces}', s.spacesSubtitle,
          Icons.apartment_rounded, const Color(0xFF1F6FEB)),
      _StatData(
          'Réservations Actives',
          '${s.activeReservations}',
          s.reservationsSubtitle,
          Icons.calendar_month_outlined,
          const Color(0xFFF59E0B)),
      _StatData('Cours Publiés', '${s.publishedCourses}', s.coursesSubtitle,
          Icons.menu_book_rounded, const Color(0xFF16A34A)),
      _StatData('Utilisateurs Actifs', '${s.activeUsers}', s.usersSubtitle,
          Icons.groups_2_outlined, const Color(0xFFA855F7)),
    ];
  }

  List<_ActivityData> _activities() {
    final rows = controller.dashboardActivities;
    if (rows.isEmpty) {
      return const [
        _ActivityData('Aucune activité', '---', '--/--/----', 'En attente'),
      ];
    }

    return rows
        .map(
          (row) => _ActivityData(
            row['title'] ?? 'Reservation',
            row['client'] ?? 'Utilisateur',
            row['date'] ?? '--/--/----',
            row['status'] ?? 'En attente',
          ),
        )
        .toList();
  }

  List<_CourseData> _courses() {
    final rows = controller.dashboardPopularCourses;
    if (rows.isEmpty) {
      return const [
        _CourseData('Aucun cours disponible', 0, 0),
      ];
    }

    return rows.map((row) {
      final students = row['students'] is int
          ? row['students'] as int
          : int.tryParse('${row['students']}') ?? 0;
      final rating = row['rating'] is num
          ? (row['rating'] as num).toDouble()
          : double.tryParse('${row['rating']}') ?? 0.0;
      return _CourseData(
          (row['title'] ?? 'Cours').toString(), students, rating);
    }).toList();
  }

  Widget _header() {
    return Obx(() {
      final isNarrow = width < 760;
      var name = controller.currentUsername.value.trim();
      if (name.isEmpty || name.toLowerCase() == 'utilisateur') {
        name = controller.currentEmail.value.split('@').first;
      }
      if (name.isEmpty) name = 'intern';

      final heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tableau de bord',
            style: TextStyle(
              fontSize: isNarrow ? 28 : 38,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Bienvenue $name',
            maxLines: isNarrow ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isNarrow ? 17 : 22,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      );

      final controls = Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (controller.isDashboardLoading.value)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: controller.loadDashboardData,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Actualiser'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF334155),
                side: const BorderSide(color: Color(0xFFD4DCE6)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: () => controller.changeMenu(3, Routes.SPACES),
              icon: const Icon(Icons.library_add_outlined, size: 16),
              label: const Text('Ajouter un espace'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B6BFF),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      );

      if (isNarrow) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading,
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: controls),
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: heading),
          const SizedBox(width: 16),
          Flexible(child: controls),
        ],
      );
    });
  }

  Widget _statsGrid() {
    final cols = width >= 1200
        ? 4
        : width >= 900
            ? 2
            : 1;
    final cardHeight = width >= 1200
        ? 116.0
        : width >= 900
            ? 120.0
            : width >= 420
                ? 132.0
                : 146.0;
    final stats = _stats();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: cardHeight,
      ),
      itemCount: stats.length,
      itemBuilder: (_, i) => StatCard(
        title: stats[i].title,
        value: stats[i].value,
        subtitle: stats[i].subtitle,
        icon: stats[i].icon,
        iconColor: stats[i].iconColor,
      ),
    );
  }

  Widget _centerContent() {
    final desktop = width >= 1100;
    final activities = _buildActivities();
    final side = Column(
      children: [
        _buildOptCard(),
        const SizedBox(height: 12),
        _buildCoursesCard(),
      ],
    );

    if (!desktop) {
      return Column(
        children: [activities, const SizedBox(height: 12), side],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: activities),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: side),
      ],
    );
  }

  Widget _buildActivities() {
    final activities = _activities();

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD4DCE6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activités récentes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Dernières réservations effectuées',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      controller.changeMenu(6, Routes.RESERVATIONS),
                  icon: const Icon(Icons.arrow_forward, size: 14),
                  label: const Text('Voir tout'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              separatorBuilder: (_, __) => const Divider(height: 18),
              itemBuilder: (_, i) => ActivityItem(
                title: activities[i].title,
                client: activities[i].client,
                date: activities[i].date,
                status: activities[i].status,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1664FF), Color(0xFF2684FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Optimisez votre temps',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Consultez les rapports détaillés pour une gestion plus fine.',
            style: TextStyle(color: Color(0xFFE5EEFF), height: 1.4),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.openSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1458E0),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Paramètres'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoursesCard() {
    final courses = _courses();

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD4DCE6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cours populaires',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            Column(
              children: courses
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2ECFF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.school_outlined,
                              size: 16,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person_outline,
                                      size: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${c.students}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 12,
                                      color: Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${c.rating}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActionsSection() {
    final cols = width >= 1200
        ? 4
        : width >= 700
            ? 2
            : 1;
    final actionHeight = width >= 700 ? 84.0 : 72.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions rapides',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _quickActions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: actionHeight,
          ),
          itemBuilder: (_, i) => QuickActionButton(
            label: _quickActions[i].label,
            icon: _quickActions[i].icon,
            onTap: () {
              if (_quickActions[i].route == Routes.SETTINGS) {
                controller.openSettings();
                return;
              }
              controller.changeMenu(
                _quickActions[i].menuIndex,
                _quickActions[i].route,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _bottomStats() {
    final stacked = width < 980;
    final s = controller.dashboardSummary.value;
    final revenueCard = ProgressStatCard(
      title: 'Revenu du mois',
      value: s.monthlyRevenueLabel,
      deltaText: 'Backend',
      progressValue: s.occupancyProgress,
      progressColor: const Color(0xFF22C55E),
      helperText: 'Mis à jour en direct',
      icon: Icons.attach_money_rounded,
    );
    final occupancyCard = ProgressStatCard(
      title: "Taux d'occupation",
      value: s.occupancyLabel,
      deltaText: 'Backend',
      progressValue: s.occupancyProgress,
      progressColor: const Color(0xFF2563EB),
      helperText: s.occupancyHelperText,
      icon: Icons.bar_chart_rounded,
    );

    if (stacked) {
      return Column(
        children: [
          revenueCard,
          const SizedBox(height: 10),
          occupancyCard,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: revenueCard),
        const SizedBox(width: 12),
        Expanded(child: occupancyCard),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 420;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD4DCE6)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title.toUpperCase(),
                    maxLines: isNarrow ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 9,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: TextStyle(
                      color: const Color(0xFF0F172A),
                      fontSize: isNarrow ? 29 : 33,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        size: 12,
                        color: Color(0xFF22C55E),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF22C55E),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(icon, color: iconColor, size: 18),
          ],
        ),
      ),
    );
  }
}

class ActivityItem extends StatelessWidget {
  const ActivityItem({
    super.key,
    required this.title,
    required this.client,
    required this.date,
    required this.status,
  });

  final String title;
  final String client;
  final String date;
  final String status;

  @override
  Widget build(BuildContext context) {
    final isPending = status.toLowerCase() == 'en attente';
    final bg = isPending ? const Color(0xFFFACC15) : const Color(0xFF22C55E);
    final text = isPending ? const Color(0xFF854D0E) : const Color(0xFF166534);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                'Client: $client - $date',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg.withOpacity(0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: text,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

class QuickActionButton extends StatelessWidget {
  const QuickActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 420;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD4DCE6)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: isNarrow ? 8 : 10,
          ),
          child: isNarrow
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 15, color: const Color(0xFF475569)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 15, color: const Color(0xFF475569)),
                    const SizedBox(height: 5),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class ProgressStatCard extends StatelessWidget {
  const ProgressStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.deltaText,
    required this.progressValue,
    required this.progressColor,
    required this.helperText,
    required this.icon,
  });

  final String title;
  final String value;
  final String deltaText;
  final String helperText;
  final double progressValue;
  final Color progressColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD4DCE6)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(icon, color: progressColor, size: 16),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 37,
                height: 1,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  deltaText,
                  style: TextStyle(
                    color: progressColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  helperText,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 4,
                value: progressValue,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatData {
  const _StatData(
      this.title, this.value, this.subtitle, this.icon, this.iconColor);

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
}

class _ActivityData {
  const _ActivityData(this.title, this.client, this.date, this.status);

  final String title;
  final String client;
  final String date;
  final String status;
}

class _CourseData {
  const _CourseData(this.title, this.students, this.rating);

  final String title;
  final int students;
  final double rating;
}

class _ActionData {
  const _ActionData(this.label, this.icon, this.menuIndex, this.route);

  final String label;
  final IconData icon;
  final int menuIndex;
  final String route;
}
