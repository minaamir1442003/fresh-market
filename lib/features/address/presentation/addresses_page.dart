import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import 'address_controller.dart';
import 'location_page.dart';

class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key, this.selectMode = false});
  final bool selectMode;

  IconData _icon(String t) => switch (t) {
        'work' => Icons.work_rounded,
        'other' => Icons.apartment_rounded,
        _ => Icons.home_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final ac = context.watch<AddressController>();
    final isAr = context.isAr;
    return Scaffold(
      body: Column(children: [
        AppHeader(
            title: context.t('my_addresses'),
            subtitle: context.t('addresses_sub')),
        Expanded(
          child: ac.items.isEmpty
              ? EmptyState(
                  icon: Icons.location_off_outlined,
                  title: context.t('no_addresses'),
                  actionLabel: context.t('add_address'),
                  onAction: () =>
                      Navigator.of(context).pushNamed(Routes.location),
                )
              : ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                      16, 16, 16, 110 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    for (final (i, a) in ac.items.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Dismissible(
                          key: ValueKey(a.id),
                          direction: ac.items.length > 1
                              ? DismissDirection.horizontal
                              : DismissDirection.none,
                          background: _bg(Alignment.centerLeft),
                          secondaryBackground: _bg(Alignment.centerRight),
                          onDismissed: (_) {
                            ac.remove(a.id);
                            AppToast.info(context.t('address_deleted'));
                          },
                          child: AppCard(
                            radius: 26,
                            border: Border.all(
                              color: ac.selected?.id == a.id
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                            onTap: () {
                              ac.select(a.id);
                              if (selectMode) Navigator.of(context).pop();
                            },
                            child: Row(children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                    color: AppColors.pinkSoft,
                                    borderRadius: BorderRadius.circular(18)),
                                child: Icon(_icon(a.type),
                                    color: AppColors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Text(context.t(a.type),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15)),
                                        if (ac.selected?.id == a.id) ...[
                                          const SizedBox(width: 8),
                                          Pill(context.t('selected'),
                                              bg: AppColors.tealSoft,
                                              fg: AppColors.teal,
                                              size: 10),
                                        ],
                                      ]),
                                      const SizedBox(height: 2),
                                      Text(a.line(isAr),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: AppColors.gray,
                                              fontSize: 12.5,
                                              height: 1.4)),
                                      if (a.floor.isNotEmpty ||
                                          a.landmark.isNotEmpty)
                                        Text(
                                            [
                                              if (a.floor.isNotEmpty) a.floor,
                                              if (a.landmark.isNotEmpty)
                                                a.landmark
                                            ].join(' · '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: AppColors.gray,
                                                fontSize: 11.5)),
                                    ]),
                              ),
                              Pressable(
                                onTap: () => Navigator.of(context).pushNamed(
                                    Routes.location,
                                    arguments: LocationArgs(editId: a.id)),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(Icons.edit_outlined,
                                      color: AppColors.gray, size: 20),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      )
                          .animate(delay: (60 * i).ms)
                          .fadeIn()
                          .slideY(begin: .08, end: 0),
                  ],
                ),
        ),
      ]),
      floatingActionButton: Pressable(
        onTap: () => Navigator.of(context).pushNamed(Routes.location),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.primaryDark]),
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppColors.softShadow(AppColors.primary, .45),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.add_location_alt_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Text(context.t('add_address'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    );
  }

  Widget _bg(Alignment a) => Container(
        alignment: a,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
            color: AppColors.danger, borderRadius: BorderRadius.circular(26)),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      );
}
