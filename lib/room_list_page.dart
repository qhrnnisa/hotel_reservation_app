import 'package:flutter/material.dart';

import 'animations.dart';
import 'app_theme.dart';
import 'room_data.dart';
import 'widgets.dart';

/// Page 4: Room list with Slider, Radio buttons, Checkboxes and Expansion Panels.
class RoomListPage extends StatefulWidget {
  const RoomListPage({super.key});

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  static const double _minPrice = 150;
  static const double _maxPriceLimit = 700;

  double _maxPrice = _maxPriceLimit; // Slider value
  String _roomType = 'All'; // Radio value
  final Map<String, bool> _selectedFacilities = {
    for (final f in kFacilities.keys) f: false, // Checkbox values
  };
  final Set<String> _expanded = {}; // Expansion panel state
  final Set<String> _favourites = {};

  List<Room> get _filteredRooms {
    final wanted = _selectedFacilities.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    return kRooms.where((room) {
      final priceOk = room.price <= _maxPrice;
      final typeOk = _roomType == 'All' || room.type == _roomType;
      final facilityOk = wanted.every(room.facilities.contains);
      return priceOk && typeOk && facilityOk;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _maxPrice = _maxPriceLimit;
      _roomType = 'All';
      _selectedFacilities.updateAll((key, value) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _filteredRooms;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Our Lovely Rooms',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppGradients.deep),
          child: const SparkleOverlay(count: 14, maxSize: 7, seed: 5),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset filters',
            onPressed: _resetFilters,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterCard(),
                const SizedBox(height: 20),
                Text(
                  '${rooms.length} room(s) match your wishes',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                if (rooms.isEmpty)
                  const FadeSlideIn(
                    key: ValueKey('empty'),
                    child: _EmptyState(),
                  ),
                // Room cards slide in one by one (key = re-animate on filter)
                for (var i = 0; i < rooms.length; i++)
                  FadeSlideIn(
                    key: ValueKey(rooms[i].id),
                    delayMs: 90 * i,
                    child: _buildRoomCard(rooms[i]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Filters ----------------

  Widget _buildFilterCard() {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Find Your Perfect Room',
            actionText: 'Reset',
            onAction: _resetFilters,
          ),
          const SizedBox(height: 10),

          // ----- Slider: price preference -----
          Row(
            children: [
              const Icon(Icons.payments_outlined, color: AppColors.pink),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Max price per night',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: AppGradients.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'RM ${_maxPrice.round()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: AppColors.pink,
              inactiveTrackColor: AppColors.lavender,
              thumbColor: AppColors.purple,
              overlayColor: const Color(0x299C27B0),
              valueIndicatorColor: AppColors.purple,
            ),
            child: Slider(
              key: const Key('priceSlider'),
              value: _maxPrice,
              min: _minPrice,
              max: _maxPriceLimit,
              divisions: 11, // steps of RM 50
              label: 'RM ${_maxPrice.round()}',
              onChanged: (v) => setState(() => _maxPrice = v),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('RM 150', style: TextStyle(color: AppColors.textSoft)),
              Text('RM 700', style: TextStyle(color: AppColors.textSoft)),
            ],
          ),
          const Divider(height: 28, color: AppColors.lavender),

          // ----- Radio buttons: room type -----
          const Row(
            children: [
              Icon(Icons.king_bed_outlined, color: AppColors.pink),
              SizedBox(width: 8),
              Text(
                'Room type',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: _roomType,
            onChanged: (v) => setState(() => _roomType = v!),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kRoomTypes.map((type) {
                final selected = _roomType == type;
                return InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => setState(() => _roomType = type),
                  child: Container(
                    padding: const EdgeInsets.only(right: 14),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.blush : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: selected ? AppColors.pink : AppColors.lavender,
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<String>(
                          key: Key('radio_$type'),
                          value: type,
                          activeColor: AppColors.hotPink,
                        ),
                        Text(
                          type,
                          style: TextStyle(
                            color: selected
                                ? AppColors.deepPurple
                                : AppColors.textDark,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 28, color: AppColors.lavender),

          // ----- Checkboxes: additional facilities -----
          const Row(
            children: [
              Icon(Icons.room_service_outlined, color: AppColors.pink),
              SizedBox(width: 8),
              Text(
                'Must-have facilities',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                children: kFacilities.entries.map((entry) {
                  final checked = _selectedFacilities[entry.key]!;
                  return SizedBox(
                    width: itemWidth,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(
                        () => _selectedFacilities[entry.key] = !checked,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            key: Key('check_${entry.key}'),
                            value: checked,
                            activeColor: AppColors.pink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            onChanged: (v) => setState(
                              () => _selectedFacilities[entry.key] = v ?? false,
                            ),
                          ),
                          Icon(entry.value, size: 18, color: AppColors.purple),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------- Room card ----------------

  Widget _buildRoomCard(Room room) {
    final isExpanded = _expanded.contains(room.id);
    final isFav = _favourites.contains(room.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with badges
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: HotelImage(room.image, fallbackIcon: Icons.bed),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        room.type,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        onPressed: () => setState(() {
                          if (isFav) {
                            _favourites.remove(room.id);
                          } else {
                            _favourites.add(room.id);
                          }
                        }),
                        // Heart pops when tapped
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) => ScaleTransition(
                            scale: CurvedAnimation(
                              parent: anim,
                              curve: Curves.elasticOut,
                            ),
                            child: child,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(isFav),
                            color: AppColors.hotPink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'RM ${room.price}',
                              style: const TextStyle(
                                color: AppColors.hotPink,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const TextSpan(
                              text: ' /night',
                              style: TextStyle(
                                color: AppColors.textSoft,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Name, description, facilities
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.gold,
                        size: 20,
                      ),
                      Text(
                        ' ${room.rating}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    room.shortDesc,
                    style: const TextStyle(color: AppColors.textSoft),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: room.facilities
                        .map(
                          (f) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.blush,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  kFacilities[f],
                                  size: 14,
                                  color: AppColors.hotPink,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  f,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.deepPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _info(Icons.square_foot, room.size),
                      _info(Icons.bed_outlined, room.beds),
                      _info(Icons.people_outline, '${room.maxGuests} guests'),
                    ],
                  ),
                ],
              ),
            ),

            // ----- Expansion Panel: more room information -----
            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionPanelList(
                elevation: 0,
                expandedHeaderPadding: EdgeInsets.zero,
                expansionCallback: (index, _) => setState(() {
                  if (isExpanded) {
                    _expanded.remove(room.id);
                  } else {
                    _expanded.add(room.id);
                  }
                }),
                children: [
                  ExpansionPanel(
                    canTapOnHeader: true,
                    isExpanded: isExpanded,
                    backgroundColor: const Color(0xFFFFF0F6),
                    headerBuilder: (context, open) => ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: AppColors.purple,
                      ),
                      title: Text(
                        open ? 'Hide details' : 'View details & facilities',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepPurple,
                        ),
                      ),
                    ),
                    body: _buildPanelBody(room),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSoft),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.textSoft),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelBody(Room room) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Description',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            room.description,
            style: const TextStyle(color: AppColors.textSoft, height: 1.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'Facilities',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          ...kFacilities.keys.map((f) {
            final has = room.facilities.contains(f);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    has ? Icons.check_circle : Icons.cancel_outlined,
                    size: 18,
                    color: has ? AppColors.hotPink : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    f,
                    style: TextStyle(
                      color: has ? AppColors.textDark : Colors.grey,
                      decoration: has ? null : TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          const Text(
            'Policies',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Check-in from 2:00 PM · Check-out by 12:00 PM\n'
            'Non-smoking · Free cancellation up to 24 hours before arrival',
            style: TextStyle(color: AppColors.textSoft, height: 1.5),
          ),
          const SizedBox(height: 14),
          GradientButton(
            text: 'Book This Room',
            icon: Icons.favorite,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColors.purple,
                content: Text('${room.name} added to your booking!'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const SoftCard(
      child: Column(
        children: [
          Icon(Icons.heart_broken_outlined, size: 48, color: AppColors.pink),
          SizedBox(height: 8),
          Text(
            'No rooms match your filters',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try raising your budget or removing a facility.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSoft),
          ),
        ],
      ),
    );
  }
}
