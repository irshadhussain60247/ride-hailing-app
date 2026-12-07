import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/location_entity.dart';
import '../../providers/ride_provider.dart';
import '../../widgets/app_widgets/app_background.dart';
import '../../widgets/app_widgets/app_button.dart';
import '../../widgets/app_widgets/app_card.dart';
import '../../widgets/app_widgets/app_text_field.dart';

/// Pickup and Destination selection screen with swap, search filter, and presets.
class LocationSearchView extends ConsumerStatefulWidget {
  const LocationSearchView({super.key});

  @override
  ConsumerState<LocationSearchView> createState() => _LocationSearchViewState();
}

class _LocationSearchViewState extends ConsumerState<LocationSearchView> {
  final _pickupController = TextEditingController();
  final _destController = TextEditingController();
  bool _editingPickup = false;
  String _query = '';

  static const _catalog = [
    LocationEntity(
      id: 'loc_current',
      name: 'Downtown Financial District',
      address: '100 Market St, San Francisco, CA',
      latitude: 37.7749,
      longitude: -122.4194,
    ),
    LocationEntity(
      id: 'loc_sfo',
      name: 'SFO International Airport',
      address: 'San Francisco, CA 94128',
      latitude: 37.6213,
      longitude: -122.3790,
    ),
    LocationEntity(
      id: 'loc_ferry',
      name: 'Ferry Building Marketplace',
      address: '1 Ferry Building, San Francisco, CA',
      latitude: 37.7955,
      longitude: -122.3937,
    ),
    LocationEntity(
      id: 'loc_ggp',
      name: 'Golden Gate Park',
      address: '501 Stanyan St, San Francisco, CA',
      latitude: 37.7694,
      longitude: -122.4862,
    ),
    LocationEntity(
      id: 'loc_mission',
      name: 'Mission Dolores Park',
      address: 'Dolores St & 19th St, San Francisco, CA',
      latitude: 37.7596,
      longitude: -122.4269,
    ),
    LocationEntity(
      id: 'loc_pier39',
      name: 'Pier 39 Waterfront',
      address: 'Beach St & The Embarcadero, San Francisco',
      latitude: 37.8087,
      longitude: -122.4098,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final state = ref.read(rideViewModelProvider);
    _pickupController.text = state.pickup.name;
    _destController.text = state.destination?.name ?? '';
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destController.dispose();
    super.dispose();
  }

  void _selectPlace(LocationEntity place) {
    final notifier = ref.read(rideViewModelProvider.notifier);
    if (_editingPickup) {
      notifier.setPickup(place);
      _pickupController.text = place.name;
      setState(() {
        _editingPickup = false;
        _query = '';
      });
    } else {
      notifier.setDestination(place);
      _destController.text = place.name;
      Navigator.of(context).pushNamed(AppRoutes.rideSelection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rideViewModelProvider);
    final filtered = _catalog.where((loc) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return loc.name.toLowerCase().contains(q) ||
          loc.address.toLowerCase().contains(q);
    }).toList();

    return AppBackground(
      appBar: AppBar(
        title: const Text('Set Route'),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            AppTextField(
                              controller: _pickupController,
                              hintText: 'Pickup location',
                              prefixIcon: Icons.my_location_rounded,
                              onTap: () => setState(() {
                                _editingPickup = true;
                                _query = '';
                              }),
                              onChanged: (val) => setState(() {
                                _editingPickup = true;
                                _query = val;
                              }),
                            ),
                            AppSizes.gapSm,
                            AppTextField(
                              controller: _destController,
                              hintText: 'Where to?',
                              prefixIcon: Icons.flag_rounded,
                              autofocus: true,
                              onTap: () => setState(() {
                                _editingPickup = false;
                                _query = '';
                              }),
                              onChanged: (val) => setState(() {
                                _editingPickup = false;
                                _query = val;
                              }),
                            ),
                          ],
                        ),
                      ),
                      AppSizes.gapSm,
                      IconButton(
                        onPressed: () {
                          ref
                              .read(rideViewModelProvider.notifier)
                              .swapLocations();
                          final updated = ref.read(rideViewModelProvider);
                          _pickupController.text = updated.pickup.name;
                          _destController.text =
                              updated.destination?.name ?? '';
                        },
                        icon: const Icon(Icons.swap_vert_rounded),
                        tooltip: 'Swap pickup and destination',
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No matching locations found.',
                          style: AppTypography.desc(context),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.lg,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final place = filtered[index];
                          final isSameAsOther = _editingPickup
                              ? place.id == state.destination?.id
                              : place.id == state.pickup.id;
                          return ListTile(
                            enabled: !isSameAsOther,
                            leading: Icon(
                              Icons.place_rounded,
                              color: isSameAsOther
                                  ? AppColors.textMutedLight
                                  : AppColors.primaryAccent,
                            ),
                            title: Text(place.name),
                            subtitle: Text(
                              isSameAsOther
                                  ? 'Already selected'
                                  : place.address,
                            ),
                            onTap: () => _selectPlace(place),
                          );
                        },
                      ),
              ),
              if (state.destination != null)
                Padding(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  child: AppButton(
                    label: 'See Available Rides',
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.rideSelection),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
