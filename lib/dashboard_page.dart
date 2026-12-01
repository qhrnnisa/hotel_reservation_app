import 'package:flutter/material.dart';

import 'animations.dart';
import 'app_theme.dart';
import 'room_data.dart';
import 'validators.dart';
import 'widgets.dart';

/// Page 3: Dashboard – greeting, hotel info, navigation and booking dates.
class DashboardPage extends StatefulWidget {
  final String userName;
  const DashboardPage({super.key, this.userName = 'Lovely Guest'});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameCtrl = TextEditingController();
  final _guestEmailCtrl = TextEditingController();
  final _checkInCtrl = TextEditingController();
  final _checkOutCtrl = TextEditingController();

  DateTime? _checkIn;
  DateTime? _checkOut;
  int _adults = 2;
  int _children = 0;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String _fmt(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

  int get _nights => (_checkIn != null && _checkOut != null)
      ? _checkOut!.difference(_checkIn!).inDays
      : 0;

  @override
  void dispose() {
    _guestNameCtrl.dispose();
    _guestEmailCtrl.dispose();
    _checkInCtrl.dispose();
    _checkOutCtrl.dispose();
    super.dispose();
  }

  // ---------------- Date Picker ----------------
  Future<void> _pickDate({required bool isCheckIn}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = isCheckIn
        ? today
        : (_checkIn ?? today).add(const Duration(days: 1));
    final initial = isCheckIn
        ? (_checkIn ?? today)
        : (_checkOut != null && !_checkOut!.isBefore(first)
              ? _checkOut!
              : first);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: today.add(const Duration(days: 365)),
      helpText: isCheckIn ? 'SELECT CHECK-IN DATE' : 'SELECT CHECK-OUT DATE',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.purple,
            onPrimary: Colors.white,
            secondary: AppColors.pink,
            onSurface: AppColors.textDark,
          ),
        ),
        child: child!,
      ),
    );

    if (!mounted || picked == null) return;
    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
        _checkInCtrl.text = _fmt(picked);
        // Reset check-out if it is no longer after check-in
        if (_checkOut != null && !_checkOut!.isAfter(picked)) {
          _checkOut = null;
          _checkOutCtrl.clear();
        }
      } else {
        _checkOut = picked;
        _checkOutCtrl.text = _fmt(picked);
      }
    });
  }

  void _bookNow() {
    if (!_formKey.currentState!.validate()) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.favorite, color: AppColors.hotPink, size: 40),
        title: const Text('Booking Request Sent'),
        content: Text(
          'Thank you, ${_guestNameCtrl.text.trim()}!\n\n'
          'Check-in: ${_checkInCtrl.text}\n'
          'Check-out: ${_checkOutCtrl.text}\n'
          'Stay: $_nights night(s) · $_adults adult(s), $_children child(ren)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.purple),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/rooms');
            },
            child: const Text('Choose Room'),
          ),
        ],
      ),
    );
  }

  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.purple,
        content: Text('$feature – coming soon!'),
      ),
    );
  }

  void _showProfileSheet(String name) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.blush,
              child: Icon(Icons.person, size: 38, color: AppColors.hotPink),
            ),
            const SizedBox(height: 10),
            Text(
              name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Bloom Member · Gold Tier',
              style: TextStyle(color: AppColors.textSoft),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.hotPink),
              title: const Text('Log Out'),
              onTap: () =>
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (route) => false),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Name passed from the Login page (falls back to the default)
    final args = ModalRoute.of(context)?.settings.arguments;
    final name = args is String ? args : widget.userName;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                // Each section fades & slides in one after another
                children: [
                  FadeSlideIn(child: _buildGreeting(name)),
                  const SizedBox(height: 20),
                  FadeSlideIn(delayMs: 120, child: _buildBanner()),
                  const SizedBox(height: 22),
                  FadeSlideIn(delayMs: 240, child: _buildQuickActions()),
                  const SizedBox(height: 22),
                  FadeSlideIn(delayMs: 360, child: _buildAboutCard()),
                  const SizedBox(height: 22),
                  FadeSlideIn(delayMs: 480, child: _buildBookingCard()),
                  const SizedBox(height: 22),
                  FadeSlideIn(
                    delayMs: 600,
                    child: SectionTitle(
                      'Featured Rooms',
                      actionText: 'See all',
                      onAction: () => Navigator.pushNamed(context, '/rooms'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeSlideIn(delayMs: 700, child: _buildFeaturedRooms()),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.hotPink,
        unselectedItemColor: AppColors.textSoft,
        onTap: (i) {
          if (i == 1) Navigator.pushNamed(context, '/rooms');
          if (i == 2) _comingSoon('My Bookings');
          if (i == 3) _showProfileSheet(name);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bed_rounded),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note_rounded),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ---------------- Sections ----------------

  Widget _buildGreeting(String name) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Hello, $name!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Waving hand animation
                  const Wiggle(
                    child: Icon(
                      Icons.waving_hand_rounded,
                      color: AppColors.gold,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Ready for a pretty little getaway?',
                style: TextStyle(color: AppColors.textSoft),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _comingSoon('Notifications'),
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.purple,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            gradient: AppGradients.primary,
            shape: BoxShape.circle,
          ),
          child: const CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.face_retouching_natural,
              color: AppColors.hotPink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: Stack(
          children: [
            const Positioned.fill(child: HotelImage(kHotelBanner)),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.overlayTop, AppColors.overlayBottom],
                  ),
                ),
              ),
            ),
            // Twinkling sparkles on the hotel banner
            const Positioned.fill(
              child: SparkleOverlay(count: 16, maxSize: 12, seed: 21),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.gold,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '4.9 · 5-Star Boutique',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Blush & Bloom Hotel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Waterfront, Kuching, Sarawak',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.white85),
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
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        _QuickAction(
          icon: Icons.bed_rounded,
          label: 'Rooms',
          onTap: () => Navigator.pushNamed(context, '/rooms'),
        ),
        _QuickAction(
          icon: Icons.spa_rounded,
          label: 'Spa',
          onTap: () => _comingSoon('Spa'),
        ),
        _QuickAction(
          icon: Icons.restaurant_rounded,
          label: 'Dining',
          onTap: () => _comingSoon('Dining'),
        ),
        _QuickAction(
          icon: Icons.local_offer_rounded,
          label: 'Offers',
          onTap: () => _comingSoon('Offers'),
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('About the Hotel'),
          const SizedBox(height: 8),
          const Text(
            'A pastel paradise by the river. Enjoy blossom-themed rooms, a '
            'rooftop infinity pool, a full-service spa and afternoon high tea '
            'served daily in our Lavender Lounge.',
            style: TextStyle(color: AppColors.textSoft, height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: kFacilities.entries
                .map((e) => _Amenity(icon: e.value, label: e.key))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard() {
    return SoftCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Plan Your Stay'),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('guestName'),
              controller: _guestNameCtrl,
              decoration: pinkInput(
                label: 'Guest Name',
                icon: Icons.person_outline,
              ),
              validator: Validators.guestName,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('guestEmail'),
              controller: _guestEmailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: pinkInput(
                label: 'Guest Email',
                icon: Icons.email_outlined,
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('checkIn'),
                    controller: _checkInCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(isCheckIn: true),
                    decoration: pinkInput(
                      label: 'Check-in',
                      hint: 'Select date',
                      icon: Icons.calendar_month_rounded,
                    ),
                    validator: (_) => Validators.checkIn(_checkIn),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: const Key('checkOut'),
                    controller: _checkOutCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(isCheckIn: false),
                    decoration: pinkInput(
                      label: 'Check-out',
                      hint: 'Select date',
                      icon: Icons.event_available_rounded,
                    ),
                    validator: (_) => Validators.checkOut(_checkIn, _checkOut),
                  ),
                ),
              ],
            ),
            if (_nights > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: AppGradients.soft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$_nights night(s) of pure bliss',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.deepPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            _Counter(
              label: 'Adults',
              value: _adults,
              min: 1,
              onChanged: (v) => setState(() => _adults = v),
            ),
            _Counter(
              label: 'Children',
              value: _children,
              min: 0,
              onChanged: (v) => setState(() => _children = v),
            ),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Book Now',
              icon: Icons.favorite_border,
              onPressed: _bookNow,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedRooms() {
    final featured = [kRooms[1], kRooms[3], kRooms[5]];
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: featured.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final room = featured[i];
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/rooms'),
            child: Container(
              width: 190,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: AppColors.shadow, blurRadius: 10),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: HotelImage(
                      room.image,
                      height: 120,
                      width: 190,
                      fallbackIcon: Icons.bed,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${room.rating}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'RM ${room.price} / night',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.hotPink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------- Small private widgets ----------------

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                gradient: AppGradients.soft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.lavender),
              ),
              child: Icon(icon, color: AppColors.purple, size: 28),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Amenity extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Amenity({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.blush,
            child: Icon(icon, color: AppColors.hotPink, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textSoft),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  const _Counter({
    required this.label,
    required this.value,
    required this.min,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.people_alt_outlined, color: AppColors.pink),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ),
        IconButton(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.purple,
        ),
        Text(
          '$value',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: value < 6 ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.purple,
        ),
      ],
    );
  }
}
