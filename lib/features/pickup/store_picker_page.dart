import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/pickup/providers/pickup_providers.dart';
import 'package:flutter_coffee_shop/models/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StorePickerPage extends ConsumerWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const StorePickerPage());

  const StorePickerPage({super.key});

  Future<void> _schedule(BuildContext context, WidgetRef ref) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      ref.read(pickupTimeProvider.notifier).state = picked;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(storesProvider);
    final selected = ref.watch(selectedStoreProvider);
    final pickupTime = ref.watch(pickupTimeProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'Order ahead'),
              const SizedBox(height: 14),
              _OrderTypeToggle(
                onDeliveryTap: () => showAppNotice(
                  context,
                  'Delivery is coming soon',
                  icon: Icons.pedal_bike_rounded,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(bottom: 42),
                            child: _DecorativeMap(),
                          ),
                          Positioned(
                            left: 4,
                            right: 4,
                            bottom: 0,
                            child: _SelectedStoreCard(store: selected),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _TimeChip(
                            label: 'Pickup ASAP',
                            isSelected: pickupTime == null,
                            onTap: () => ref
                                .read(pickupTimeProvider.notifier)
                                .state = null,
                          ),
                          const SizedBox(width: 8),
                          _TimeChip(
                            label: pickupTime == null
                                ? 'Schedule'
                                : 'At ${pickupTime.format(context)}',
                            isSelected: pickupTime != null,
                            onTap: () => _schedule(context, ref),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final store in stores)
                        if (store != selected)
                          _StoreRow(
                            store: store,
                            onSelect: () => ref
                                .read(selectedStoreProvider.notifier)
                                .state = store,
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPallete.navBlack,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Confirm store',
                    style: textTheme.titleMedium!.copyWith(
                      color: AppPallete.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderTypeToggle extends StatelessWidget {
  final VoidCallback onDeliveryTap;

  const _OrderTypeToggle({required this.onDeliveryTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    Widget segment(String label, {required bool isSelected, VoidCallback? onTap}) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppPallete.white : null,
              borderRadius: BorderRadius.circular(999),
              boxShadow: isSelected
                  ? const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              style: textTheme.labelLarge!.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? AppPallete.ink : AppPallete.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPallete.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          segment('Pickup', isSelected: true),
          segment('Delivery', isSelected: false, onTap: onDeliveryTap),
        ],
      ),
    );
  }
}

/// Stylized, non-interactive neighborhood map with the selected store pinned.
class _DecorativeMap extends StatelessWidget {
  const _DecorativeMap();

  @override
  Widget build(BuildContext context) {
    Widget block(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppPallete.mapBlock,
        borderRadius: BorderRadius.circular(6),
      ),
    );

    return Container(
      height: 190,
      decoration: BoxDecoration(
        color: AppPallete.mapBg,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Roads.
          Positioned(
            top: 66,
            left: -20,
            right: -20,
            child: Transform.rotate(
              angle: -0.12,
              child: Container(height: 14, color: AppPallete.mapRoad),
            ),
          ),
          Positioned(
            top: -20,
            bottom: -20,
            left: 150,
            child: Transform.rotate(
              angle: 0.1,
              child: Container(width: 12, color: AppPallete.mapRoad),
            ),
          ),
          // City blocks.
          Positioned(top: 12, left: 16, child: block(50, 32)),
          Positioned(bottom: 16, right: 22, child: block(58, 38)),
          Positioned(bottom: 22, left: 26, child: block(38, 26)),
          // Pins.
          const Positioned(top: 52, left: 110, child: _MapPin(isSelected: true)),
          const Positioned(top: 36, right: 56, child: _MapPin()),
          const Positioned(bottom: 44, left: 58, child: _MapPin()),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final bool isSelected;

  const _MapPin({this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    final size = isSelected ? 26.0 : 16.0;

    return Transform.rotate(
      angle: -0.785,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppPallete.bgYellow
              : AppPallete.ink.withValues(alpha: 0.5),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(size),
            topRight: Radius.circular(size),
            bottomRight: Radius.circular(size),
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: isSelected
            ? Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppPallete.ink,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}

class _SelectedStoreCard extends StatelessWidget {
  final Store store;

  const _SelectedStoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
      decoration: BoxDecoration(
        color: AppPallete.white,
        border: Border.all(color: AppPallete.hairline),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.name,
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${store.distanceMiles} mi · ${store.isOpen ? 'Open' : 'Closed'} · Ready in ~${store.readyMinutes} min',
                  style: textTheme.bodySmall!.copyWith(
                    color: AppPallete.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
              color: AppPallete.bgYellow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Selected',
              style: textTheme.labelSmall!.copyWith(
                fontWeight: FontWeight.w600,
                color: AppPallete.onYellow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppPallete.ink : AppPallete.surface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium!.copyWith(
            color: isSelected ? AppPallete.white : AppPallete.darkGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _StoreRow extends StatelessWidget {
  final Store store;
  final VoidCallback onSelect;

  const _StoreRow({required this.store, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppPallete.hairline)),
      ),
      child: Row(
        children: [
          const _MapPin(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.name,
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${store.distanceMiles} mi · Ready ~${store.readyMinutes} min',
                  style: textTheme.bodySmall!.copyWith(
                    color: AppPallete.textMuted,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onSelect,
            child: Text(
              'Select',
              style: textTheme.labelLarge!.copyWith(
                fontWeight: FontWeight.w600,
                color: AppPallete.onYellow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
