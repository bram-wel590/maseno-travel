import 'dart:async';

// Keep compatibility with Flutter SDKs that do not include material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'kenyan_towns.dart';
import 'models.dart';
import 'email_auth_page.dart';
import 'supabase_service.dart';

const _demoMode = bool.fromEnvironment('DEMO_MODE');
const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://wzaugepalhbksqqowymm.supabase.co',
);
const _supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue: 'sb_publishable__1yNGwIeOIkiYgBIAADwmA_P81mXig3',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!_demoMode &&
      _supabaseUrl.isNotEmpty &&
      _supabasePublishableKey.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabasePublishableKey,
    );
  }
  runApp(const MasenoTravelsApp());
}

const _forest = Color(0xFF123D32);
const _green = Color(0xFF176B52);
const _mint = Color(0xFFE7F2EC);
const _orange = Color(0xFFE99B45);
const _ink = Color(0xFF19231F);
const _muted = Color(0xFF78837D);
const _paper = Color(0xFFF7F8F5);

class MasenoTravelsApp extends StatelessWidget {
  const MasenoTravelsApp({
    super.key,
    this.demoMode = _demoMode,
  });

  final bool demoMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maseno Travels',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          primary: _green,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _paper,
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _paper,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: demoMode
          ? const MasenoHome(demoMode: true)
          : _supabaseUrl.isEmpty || _supabasePublishableKey.isEmpty
              ? const _ConfigurationRequiredPage()
              : const _AuthenticatedApp(),
    );
  }
}

class _AuthenticatedApp extends StatefulWidget {
  const _AuthenticatedApp();

  @override
  State<_AuthenticatedApp> createState() => _AuthenticatedAppState();
}

class _AuthenticatedAppState extends State<_AuthenticatedApp> {
  final _client = Supabase.instance.client;
  late Session? _session = _client.auth.currentSession;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = _client.auth.onAuthStateChange.listen((state) {
      if (mounted) setState(() => _session = state.session);
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_session == null) return const EmailAuthPage();
    return MasenoHome(
      emailAddress: _client.auth.currentUser?.email,
      onSignOut: () => _client.auth.signOut(),
    );
  }
}

class _ConfigurationRequiredPage extends StatelessWidget {
  const _ConfigurationRequiredPage();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_outlined, size: 52, color: _green),
                  SizedBox(height: 16),
                  Text(
                    'Connect your Supabase project',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _forest,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Run with SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY '
                    'configured as Dart defines. For a local-only preview, '
                    'run with --dart-define=DEMO_MODE=true.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

const _trips = <BusTrip>[
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Kisumu',
    departure: '07:30',
    arrival: '15:00',
    duration: '7h 30m',
    price: 1500,
    rating: 4.8,
    busType: 'Executive • AC',
    plateNumber: 'KDK 123V',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Kisumu',
    departure: '09:00',
    arrival: '16:45',
    duration: '7h 45m',
    price: 1250,
    rating: 4.6,
    busType: 'Standard • USB',
    plateNumber: 'KCG 290M',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Mombasa',
    departure: '21:00',
    arrival: '06:30',
    duration: '9h 30m',
    price: 2000,
    rating: 4.7,
    busType: 'Sleeper • AC',
    plateNumber: 'KED 111N',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Eldoret',
    departure: '08:15',
    arrival: '14:45',
    duration: '6h 30m',
    price: 1300,
    rating: 4.5,
    busType: 'Executive • USB',
    plateNumber: 'KDZ 234K',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Kisumu',
    to: 'Kakamega',
    departure: '10:00',
    arrival: '12:00',
    duration: '2h',
    price: 500,
    rating: 4.4,
    busType: 'Standard',
    plateNumber: 'KED 987L',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Nakuru',
    departure: '06:45',
    arrival: '09:30',
    duration: '2h 45m',
    price: 900,
    rating: 4.6,
    busType: 'Executive • AC',
    plateNumber: 'KEA 432S',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Malindi',
    departure: '20:00',
    arrival: '06:30',
    duration: '10h 30m',
    price: 2300,
    rating: 4.7,
    busType: 'Sleeper • AC',
    plateNumber: 'KEG 327H',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Maseno',
    departure: '08:30',
    arrival: '16:00',
    duration: '7h 30m',
    price: 1450,
    rating: 4.7,
    busType: 'Executive • AC',
    plateNumber: 'KAW 437X',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Kisumu',
    to: 'Luanda',
    departure: '09:30',
    arrival: '11:00',
    duration: '1h 30m',
    price: 400,
    rating: 4.5,
    busType: 'Standard',
    plateNumber: 'KBC 878A',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Mombasa',
    to: 'Voi',
    departure: '07:00',
    arrival: '10:30',
    duration: '3h 30m',
    price: 850,
    rating: 4.5,
    busType: 'Executive • USB',
    plateNumber: 'KDT 120D',
  ),
  BusTrip(
    operatorName: 'Maseno Coaches',
    from: 'Nairobi',
    to: 'Busia',
    departure: '21:00',
    arrival: '06:00',
    duration: '9h',
    price: 1800,
    rating: 4.6,
    busType: 'Sleeper • AC',
    plateNumber: 'KCD 238G',
  ),
];

class MasenoHome extends StatefulWidget {
  const MasenoHome({
    super.key,
    this.demoMode = false,
    this.emailAddress,
    this.onSignOut,
  });

  final bool demoMode;
  final String? emailAddress;
  final Future<void> Function()? onSignOut;

  @override
  State<MasenoHome> createState() => _MasenoHomeState();
}

class _MasenoHomeState extends State<MasenoHome> {
  int _tab = 0;
  final List<BusBooking> _bookings = [];
  SupabaseService? _service;
  bool _loadingBookings = false;
  String? _bookingsError;

  @override
  void initState() {
    super.initState();
    if (!widget.demoMode) {
      _service = SupabaseService(Supabase.instance.client);
      _refreshBookings();
    }
  }

  Future<void> _refreshBookings() async {
    final service = _service;
    if (service == null) return;
    setState(() {
      _loadingBookings = true;
      _bookingsError = null;
    });
    try {
      final bookings = await service.bookings();
      if (!mounted) return;
      setState(() {
        _bookings
          ..clear()
          ..addAll(bookings);
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _bookingsError = 'Could not load your bookings: $error');
    } finally {
      if (mounted) setState(() => _loadingBookings = false);
    }
  }

  void _saveBooking(BusBooking booking) {
    setState(() {
      _bookings.removeWhere((saved) => saved.reference == booking.reference);
      _bookings.insert(0, booking);
      _tab = 1;
    });
  }

  Future<void> _openSearch(
    String from,
    String to,
    DateTime date,
    int passengers,
  ) async {
    try {
      final matching = widget.demoMode
          ? _trips.where((trip) => trip.from == from && trip.to == to).toList()
          : await _service!.findTrips(from, to);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TripResultsPage(
            trips: matching,
            travelDate: date,
            passengers: passengers,
            onBookingUpdated: _saveBooking,
            demoMode: widget.demoMode,
            service: _service,
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not search trips: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onSearch: _openSearch,
        demoMode: widget.demoMode,
        service: _service,
      ),
      BookingsPage(
        bookings: _bookings,
        loading: _loadingBookings,
        error: _bookingsError,
        onRefresh: _refreshBookings,
        demoMode: widget.demoMode,
      ),
      AccountPage(
        emailAddress: widget.emailAddress,
        onSignOut: widget.onSignOut,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: Colors.white,
        indicatorColor: _mint,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'My trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    required this.onSearch,
    required this.demoMode,
    this.service,
    super.key,
  });

  final void Function(String, String, DateTime, int) onSearch;
  final bool demoMode;
  final SupabaseService? service;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> _towns = List.of(kenyanTowns);

  String _from = 'Nairobi';
  String _to = 'Kisumu';
  DateTime _date = DateTime.now();
  int _passengers = 1;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    if (!widget.demoMode) _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      final locations = await widget.service!.locations();
      if (!mounted || locations.isEmpty) return;
      setState(() {
        final allTowns = <String>{...kenyanTowns, ...locations}.toList()
          ..sort();
        _towns
          ..clear()
          ..addAll(allTowns);
        if (!_towns.contains(_from)) _from = _towns.first;
        if (!_towns.contains(_to) || _to == _from) {
          _to = _towns.length > 1 ? _towns[1] : _towns.first;
        }
      });
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _locationError = 'Could not load routes: $error');
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateTime.now()) ? DateTime.now() : _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
      helpText: 'Choose your travel date',
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _brandHeader(),
              const SizedBox(height: 28),
              _hero(),
              const SizedBox(height: 24),
              _bookingCard(),
              if (_locationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _locationError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 24),
              _trustRow(),
              if (widget.demoMode) ...[
                const SizedBox(height: 30),
                _popularHeader(),
                const SizedBox(height: 14),
                _popularRoutes(),
                const SizedBox(height: 18),
              ],
              _localNote(),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _brandHeader() => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _forest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.directions_bus, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MASENO',
                style: TextStyle(
                  color: _forest,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              Text(
                'TRAVELS',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.4,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_on, size: 15, color: _green),
                SizedBox(width: 4),
                Text('Kenya', style: TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      );

  Widget _hero() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFE9F0E7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'YOUR JOURNEY, MADE EASY',
              style: TextStyle(
                color: _green,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'See Kenya.\nFeel at home.',
            style: TextStyle(
              color: _forest,
              fontSize: 35,
              height: 1.04,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.3,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Book your next ride across the country.',
            style: TextStyle(color: _muted, fontSize: 14),
          ),
        ],
      );

  Widget _bookingCard() => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(23),
          boxShadow: [
            BoxShadow(
              color: const Color.fromRGBO(18, 61, 50, 0.06),
              blurRadius: 22,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Where are you headed?',
              style: TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _locationField('FROM', _from)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => setState(() {
                      final currentFrom = _from;
                      _from = _to;
                      _to = currentFrom;
                    }),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: _mint,
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.swap_horiz, color: _green, size: 20),
                    ),
                  ),
                ),
                Expanded(child: _locationField('TO', _to)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _dateField()),
                const SizedBox(width: 10),
                Expanded(child: _passengerField()),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _forest,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  if (_from == _to) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Choose two different towns.')),
                    );
                    return;
                  }
                  widget.onSearch(_from, _to, _date, _passengers);
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search, size: 19),
                    SizedBox(width: 8),
                    Text(
                      'Find a bus',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _locationField(String label, String selected) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selected,
              icon: const Icon(Icons.keyboard_arrow_down, size: 18),
              style: const TextStyle(
                color: _ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
              items: _towns
                  .map((town) =>
                      DropdownMenuItem(value: town, child: Text(town)))
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  if (label == 'FROM') {
                    _from = value;
                  } else {
                    _to = value;
                  }
                });
              },
            ),
          ),
        ],
      );

  Widget _dateField() => InkWell(
        onTap: _pickDate,
        borderRadius: BorderRadius.circular(14),
        child: _fieldShell(
          icon: Icons.calendar_month_outlined,
          label: 'TRAVEL DATE',
          value: _formatDate(_date),
        ),
      );

  Widget _passengerField() => _fieldShell(
        icon: Icons.person_outline,
        label: 'PASSENGERS',
        value: '$_passengers ${_passengers == 1 ? 'person' : 'people'}',
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _counterButton(
              icon: Icons.remove,
              onTap:
                  _passengers > 1 ? () => setState(() => _passengers--) : null,
            ),
            const SizedBox(width: 3),
            _counterButton(
              icon: Icons.add,
              onTap:
                  _passengers < 5 ? () => setState(() => _passengers++) : null,
            ),
          ],
        ),
      );

  Widget _fieldShell({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: _paper,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: _green),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      );

  Widget _counterButton({required IconData icon, VoidCallback? onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Icon(
          icon,
          size: 15,
          color: onTap == null ? const Color(0xFFB5BDB8) : _green,
        ),
      );

  Widget _trustRow() => Row(
        children: [
          _trustItem(Icons.verified_user_outlined, 'Trusted\noperators'),
          _trustItem(Icons.payments_outlined, 'Pay with\nM-Pesa'),
          _trustItem(Icons.support_agent, 'Local\nsupport'),
        ],
      );

  Widget _trustItem(IconData icon, String title) => Expanded(
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration:
                  const BoxDecoration(color: _mint, shape: BoxShape.circle),
              child: Icon(icon, size: 17, color: _green),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _popularHeader() => const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Popular routes',
          style:
              TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w900),
        ),
      );

  Widget _popularRoutes() => SizedBox(
        height: 136,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _routeCard(
              'Nairobi',
              'Kisumu',
              'From KES 1,250',
              Icons.waves,
              const Color(0xFFE9F2EC),
            ),
            const SizedBox(width: 12),
            _routeCard(
              'Nairobi',
              'Mombasa',
              'From KES 2,000',
              Icons.wb_sunny_outlined,
              const Color(0xFFFFF1DF),
            ),
            const SizedBox(width: 12),
            _routeCard(
              'Nairobi',
              'Eldoret',
              'From KES 1,300',
              Icons.landscape_outlined,
              const Color(0xFFEBEEF8),
            ),
          ],
        ),
      );

  Widget _routeCard(
    String from,
    String to,
    String price,
    IconData icon,
    Color tint,
  ) =>
      InkWell(
        onTap: () => widget.onSearch(from, to, _date, _passengers),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 200,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 31,
                    height: 31,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 17, color: _forest),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$from  →  $to',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                price,
                style: const TextStyle(
                  color: _green,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Comfortable rides across Kenya',
                style: TextStyle(color: _muted, fontSize: 9),
              ),
            ],
          ),
        ),
      );

  Widget _localNote() => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _forest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(Icons.favorite, color: _orange, size: 20),
            SizedBox(width: 11),
            Expanded(
              child: Text(
                'Proudly connecting Kenya, one journey at a time.',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            Text('🇰🇪', style: TextStyle(fontSize: 20)),
          ],
        ),
      );
}

class TripResultsPage extends StatelessWidget {
  const TripResultsPage({
    required this.trips,
    required this.travelDate,
    required this.passengers,
    required this.onBookingUpdated,
    required this.demoMode,
    this.service,
    super.key,
  });

  final List<BusTrip> trips;
  final DateTime travelDate;
  final int passengers;
  final ValueChanged<BusBooking> onBookingUpdated;
  final bool demoMode;
  final SupabaseService? service;

  @override
  Widget build(BuildContext context) {
    final route = trips.isEmpty
        ? 'No buses found'
        : '${trips.first.from} to ${trips.first.to}';
    return Scaffold(
      appBar: AppBar(title: const Text('Available buses')),
      body: trips.isEmpty
          ? _EmptyState(
              icon: Icons.route_outlined,
              title: 'No trips on this route yet',
              message:
                  'Try a popular route such as Nairobi to Kisumu or Nairobi to Mombasa.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              children: [
                Text(
                  route,
                  style: const TextStyle(
                    fontSize: 23,
                    color: _forest,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_formatDate(travelDate)}  •  $passengers ${passengers == 1 ? 'passenger' : 'passengers'}',
                  style: const TextStyle(color: _muted, fontSize: 13),
                ),
                const SizedBox(height: 20),
                ...trips.map(
                  (trip) => Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: _TripCard(
                      trip: trip,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SeatSelectionPage(
                            trip: trip,
                            travelDate: travelDate,
                            passengers: passengers,
                            onBookingUpdated: onBookingUpdated,
                            demoMode: demoMode,
                            service: service,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (demoMode)
                  const Text(
                    'Schedules and fares shown are sample listings for this prototype.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
              ],
            ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  final BusTrip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _mint,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.directions_bus, color: _green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.operatorName,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${trip.busType} • ${trip.plateNumber}',
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.star, color: _orange, size: 16),
                const SizedBox(width: 3),
                Text(
                  trip.rating.toStringAsFixed(1),
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _timeColumn(trip.departure, trip.from),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        trip.duration,
                        style: const TextStyle(color: _muted, fontSize: 10),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Expanded(child: Divider(height: 1)),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: _mint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.directions_bus,
                              color: _green,
                              size: 13,
                            ),
                          ),
                          const Expanded(child: Divider(height: 1)),
                        ],
                      ),
                    ],
                  ),
                ),
                _timeColumn(trip.arrival, trip.to, rightAlign: true),
              ],
            ),
            const SizedBox(height: 15),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'KES ${_money(trip.price)}',
                    style: const TextStyle(
                      color: _forest,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _forest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                  ),
                  onPressed: onTap,
                  child: const Text('Select seats'),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _timeColumn(String time, String place, {bool rightAlign = false}) =>
      SizedBox(
        width: 72,
        child: Column(
          crossAxisAlignment:
              rightAlign ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              time,
              style: const TextStyle(
                color: _ink,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              place,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _muted, fontSize: 11),
            ),
          ],
        ),
      );
}

class SeatSelectionPage extends StatefulWidget {
  const SeatSelectionPage({
    required this.trip,
    required this.travelDate,
    required this.passengers,
    required this.onBookingUpdated,
    required this.demoMode,
    this.service,
    super.key,
  });

  final BusTrip trip;
  final DateTime travelDate;
  final int passengers;
  final ValueChanged<BusBooking> onBookingUpdated;
  final bool demoMode;
  final SupabaseService? service;

  @override
  State<SeatSelectionPage> createState() => _SeatSelectionPageState();
}

class _SeatSelectionPageState extends State<SeatSelectionPage> {
  final Set<String> _occupied = {};
  final Set<String> _selected = {};
  bool _loadingSeats = true;
  String? _seatError;
  static const _rows = ['A', 'B', 'C', 'D', 'E', 'F'];

  @override
  void initState() {
    super.initState();
    if (widget.demoMode) {
      _occupied.addAll({'A2', 'B3', 'C1', 'D4', 'E2', 'F3'});
      _loadingSeats = false;
    } else {
      _loadTakenSeats();
    }
  }

  Future<void> _loadTakenSeats() async {
    try {
      final seats = await widget.service!.takenSeats(
        widget.trip.id!,
        widget.travelDate,
      );
      if (mounted) setState(() => _occupied.addAll(seats));
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _seatError = 'Could not load seat availability: $error');
      }
    } finally {
      if (mounted) setState(() => _loadingSeats = false);
    }
  }

  void _toggleSeat(String seat) {
    setState(() {
      if (_selected.contains(seat)) {
        _selected.remove(seat);
      } else if (_selected.length < widget.passengers) {
        _selected.add(seat);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Select only ${widget.passengers} seats.'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.trip.price * widget.passengers;
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your seats')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                const Icon(Icons.directions_bus, color: _green, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${widget.trip.operatorName} • ${widget.trip.from} to ${widget.trip.to}',
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loadingSeats
                ? const Center(child: CircularProgressIndicator())
                : _seatError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _seatError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _muted),
                          ),
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'FRONT',
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Icon(
                                  Icons.directions_bus,
                                  color: const Color.fromRGBO(23, 107, 82, 0.5),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: _rows
                                    .map(
                                      (row) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 5),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _seat('${row}1'),
                                            const SizedBox(width: 10),
                                            _seat('${row}2'),
                                            const SizedBox(width: 35),
                                            _seat('${row}3'),
                                            const SizedBox(width: 10),
                                            _seat('${row}4'),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const Divider(height: 24),
                            const Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                _SeatLegend(
                                    color: Color(0xFFEAF2EC),
                                    label: 'Available'),
                                _SeatLegend(color: _green, label: 'Selected'),
                                _SeatLegend(
                                    color: Color(0xFFE6E8E6), label: 'Taken'),
                              ],
                            ),
                          ],
                        ),
                      ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 13, 20, 18),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selected.isEmpty
                            ? 'Select ${widget.passengers} ${widget.passengers == 1 ? 'seat' : 'seats'}'
                            : 'Seat${_selected.length == 1 ? '' : 's'} ${(_selected.toList()..sort()).join(', ')}',
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      'KES ${_money(total)}',
                      style: const TextStyle(
                        color: _forest,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _loadingSeats ||
                            _seatError != null ||
                            _selected.length != widget.passengers
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => MpesaCheckoutPage(
                                  trip: widget.trip,
                                  travelDate: widget.travelDate,
                                  seats: (_selected.toList()..sort()),
                                  passengers: widget.passengers,
                                  onBookingUpdated: widget.onBookingUpdated,
                                  demoMode: widget.demoMode,
                                  service: widget.service,
                                ),
                              ),
                            ),
                    child: const Text('Continue to payment'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _seat(String seat) {
    final taken = _occupied.contains(seat);
    final chosen = _selected.contains(seat);
    final color = taken
        ? const Color(0xFFE6E8E6)
        : chosen
            ? _green
            : const Color(0xFFEAF2EC);
    return InkWell(
      onTap: taken ? null : () => _toggleSeat(seat),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 42,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: chosen ? _green : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          seat,
          style: TextStyle(
            color: taken
                ? _muted
                : chosen
                    ? Colors.white
                    : _forest,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  const _SeatLegend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
        ],
      );
}

class MpesaCheckoutPage extends StatefulWidget {
  const MpesaCheckoutPage({
    required this.trip,
    required this.travelDate,
    required this.seats,
    required this.passengers,
    required this.onBookingUpdated,
    required this.demoMode,
    this.service,
    super.key,
  });

  final BusTrip trip;
  final DateTime travelDate;
  final List<String> seats;
  final int passengers;
  final ValueChanged<BusBooking> onBookingUpdated;
  final bool demoMode;
  final SupabaseService? service;

  @override
  State<MpesaCheckoutPage> createState() => _MpesaCheckoutPageState();
}

class _MpesaCheckoutPageState extends State<MpesaCheckoutPage> {
  final _phoneController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _startPayment() async {
    final phone = _phoneController.text.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^(?:\+254|0)(?:7|1)\d{8}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid Kenyan number, e.g. 0712 345 678.'),
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      if (widget.demoMode) {
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (!mounted) return;
        final reference =
            'DEMO${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
        widget.onBookingUpdated(
          BusBooking(
            trip: widget.trip,
            travelDate: widget.travelDate,
            seats: List.unmodifiable(widget.seats),
            phoneNumber: phone,
            reference: reference,
          ),
        );
        await _showResult(
          title: 'Demo booking created',
          message: 'Reference $reference\n\nNo M-Pesa payment was sent.',
          icon: Icons.info_outline,
        );
        return;
      }

      final phoneNumber = phone.startsWith('+')
          ? phone.substring(1)
          : phone.startsWith('0')
              ? '254${phone.substring(1)}'
              : phone;
      final request = await widget.service!.startPayment(
        tripId: widget.trip.id!,
        travelDate: widget.travelDate,
        seats: widget.seats,
        phoneNumber: phoneNumber,
      );
      if (!mounted) return;
      final booking = BusBooking(
        id: request.bookingId,
        trip: widget.trip,
        travelDate: widget.travelDate,
        seats: List.unmodifiable(widget.seats),
        phoneNumber: phoneNumber,
        reference: request.reference,
        amountKes: request.amountKes,
        status: 'pending_payment',
      );
      widget.onBookingUpdated(booking);
      unawaited(_monitorPayment(request, booking));
      await _showResult(
        title: 'Check your phone',
        message: '${request.customerMessage}\n'
            'Amount: KES ${_money(request.amountKes)}.\n\n'
            'Your booking will only be confirmed after M-Pesa verifies payment. '
            'Reference ${request.reference}.',
        icon: Icons.phone_android,
      );
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start payment: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _monitorPayment(
    PaymentRequest request,
    BusBooking booking,
  ) async {
    final service = widget.service!;
    for (var attempt = 0; attempt < 40; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 3));
      try {
        final status = await service.paymentStatus(request.bookingId);
        if (status != 'pending_payment') {
          widget.onBookingUpdated(
            BusBooking(
              id: booking.id,
              trip: booking.trip,
              travelDate: booking.travelDate,
              seats: booking.seats,
              phoneNumber: booking.phoneNumber,
              reference: booking.reference,
              amountKes: booking.amountKes,
              status: status,
            ),
          );
          return;
        }
      } on Exception catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not refresh payment status: $error')),
          );
        }
        return;
      }
    }
  }

  Future<void> _showResult({
    required String title,
    required String message,
    required IconData icon,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(icon, color: _green, size: 44),
        title: Text(title),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).popUntil((route) => route.isFirst),
            child: const Text('View my trips'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.trip.price * widget.passengers;
    return Scaffold(
      appBar: AppBar(title: const Text('M-Pesa checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _forest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOTAL TO PAY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'KES ${_money(total)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '${widget.trip.operatorName}  •  ${widget.trip.from} to ${widget.trip.to}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(widget.travelDate)}  •  Seats ${widget.seats.join(', ')}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Pay by M-Pesa',
            style: TextStyle(
              color: _ink,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Enter the Safaricom number to receive a payment prompt.',
            style: TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 13,
            decoration: const InputDecoration(
              counterText: '',
              prefixIcon: Icon(Icons.phone_android, color: _green),
              labelText: 'M-Pesa phone number',
              hintText: '0712 345 678',
            ),
          ),
          const SizedBox(height: 15),
          if (widget.demoMode)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF9A5A12), size: 19),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Demo only — this will not send an M-Pesa request or charge your number.',
                      style: TextStyle(
                        color: Color(0xFF754B1C),
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _isProcessing ? null : _startPayment,
              child: _isProcessing
                  ? const SizedBox(
                      width: 21,
                      height: 21,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      widget.demoMode
                          ? 'Simulate checkout • KES ${_money(total)}'
                          : 'Pay with M-Pesa • KES ${_money(total)}',
                    ),
            ),
          ),
          const SizedBox(height: 10),
          if (!widget.demoMode)
            const Text(
              'Payment is confirmed only after the M-Pesa callback is verified.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 10, height: 1.4),
            ),
        ],
      ),
    );
  }
}

class BookingsPage extends StatelessWidget {
  const BookingsPage({
    required this.bookings,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.demoMode,
    super.key,
  });

  final List<BusBooking> bookings;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;
  final bool demoMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        title: const Text(
          'My trips',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          if (error != null)
            MaterialBanner(
              content: Text(error!),
              actions: [
                TextButton(onPressed: onRefresh, child: const Text('Retry')),
              ],
            ),
          Expanded(
            child: loading && bookings.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : bookings.isEmpty
                    ? _EmptyState(
                        icon: Icons.confirmation_number_outlined,
                        title: 'Your next trip starts here',
                        message:
                            'Your bookings will appear here after you complete checkout.',
                      )
                    : RefreshIndicator(
                        onRefresh: onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                          children: [
                            const Text(
                              'Upcoming journeys',
                              style: TextStyle(color: _muted, fontSize: 13),
                            ),
                            const SizedBox(height: 14),
                            ...bookings.map(
                              (booking) => Container(
                                margin: const EdgeInsets.only(bottom: 13),
                                padding: const EdgeInsets.all(17),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.confirmation_number,
                                          color: _green,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            booking.trip.operatorName,
                                            style: const TextStyle(
                                              color: _ink,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          _bookingStatusLabel(
                                              booking.status, demoMode),
                                          style: TextStyle(
                                            color: booking.status == 'confirmed'
                                                ? _green
                                                : const Color(0xFF9A5A12),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 15),
                                    Text(
                                      '${booking.trip.from}  →  ${booking.trip.to}',
                                      style: const TextStyle(
                                        color: _forest,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_formatDate(booking.travelDate)}  •  Seats ${booking.seats.join(', ')}',
                                      style: const TextStyle(
                                          color: _muted, fontSize: 12),
                                    ),
                                    const SizedBox(height: 11),
                                    const Divider(height: 1),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Ref ${booking.reference}  •  KES ${_money(booking.totalKes)}',
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({
    this.emailAddress,
    this.onSignOut,
    super.key,
  });

  final String? emailAddress;
  final Future<void> Function()? onSignOut;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _paper,
        appBar: AppBar(
          title: const Text(
            'Your account',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _forest,
                borderRadius: BorderRadius.circular(21),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 13),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Karibu to Maseno Travels',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        emailAddress ?? 'Guest account',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            _accountOption(Icons.support_agent, 'Customer support'),
            _accountOption(Icons.help_outline, 'Help & FAQs'),
            _accountOption(Icons.policy_outlined, 'Terms & privacy'),
            if (onSignOut != null)
              OutlinedButton.icon(
                onPressed: onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            const SizedBox(height: 16),
            const Text(
              'Maseno Travels • Kenya',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11),
            ),
          ],
        ),
      );

  Widget _accountOption(IconData icon, String label) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(icon, color: _green),
            title: Text(
              label,
              style: const TextStyle(
                color: _ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: _muted, size: 20),
            onTap: () {},
          ),
        ),
      );
}

String _bookingStatusLabel(String status, bool demoMode) {
  if (demoMode) return 'DEMO';
  switch (status) {
    case 'confirmed':
      return 'CONFIRMED';
    case 'pending_payment':
      return 'PAYMENT PENDING';
    case 'payment_failed':
      return 'PAYMENT FAILED';
    case 'payment_review':
      return 'PAYMENT REVIEW';
    default:
      return 'UNKNOWN';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: _mint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _green, size: 30),
              ),
              const SizedBox(height: 17),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _forest,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                message,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: _muted, fontSize: 13, height: 1.5),
              ),
            ],
          ),
        ),
      );
}

String _formatDate(DateTime date) {
  const months = [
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
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _money(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
