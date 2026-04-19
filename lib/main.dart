import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyD1RjBrm0U-V5w-ZdNkhN4qx_-w63kcmow",
        authDomain: "crowdiqwe.firebaseapp.com",
        projectId: "crowdiqwe",
        storageBucket: "crowdiqwe.firebasestorage.app",
        messagingSenderId: "197372840931",
        appId: "1:197372840931:web:b4e21a12a8490ad5992ed6",
        measurementId: "G-5438Y1SQKM",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const HybridCrowdApp());
}

// ─────────────────────── DESIGN TOKENS ───────────────────────
class AppColors {
  static const bg = Color(0xFF080C14);
  static const surface = Color(0xFF0F1826);
  static const card = Color(0xFF141E2E);
  static const border = Color(0xFF1E2D45);
  static const borderGlow = Color(0xFF1A3A5C);
  static const accent = Color(0xFF3D8EF0);
  static const accentGlow = Color(0x553D8EF0);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const textHigh = Color(0xFFEFF6FF);
  static const textMid = Color(0xFF94A3B8);
  static const textLow = Color(0xFF475569);
}

// ─────────────────────── DATA MODELS ───────────────────────
class TargetZone {
  String id, name;
  Offset position;
  Color color;
  IconData icon;
  int waitTimeMinutes;

  TargetZone({
    required this.id,
    required this.name,
    required this.position,
    required this.color,
    required this.icon,
    this.waitTimeMinutes = 0,
  });
}

class Agent {
  Offset position, velocity;
  String targetId;
  List<Offset> trail;
  double sideBias;

  Agent({
    required this.position,
    required this.velocity,
    required this.targetId,
    List<Offset>? trail,
    double? sideBias,
  }) : trail = trail ?? [],
       sideBias = sideBias ?? (Random().nextBool() ? 1.0 : -1.0);
}

// ─────────────────────── APP ROOT ───────────────────────
class HybridCrowdApp extends StatelessWidget {
  const HybridCrowdApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CrowdIQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        fontFamily: 'monospace',
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// ─────────────────────── LOGIN SCREEN ───────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showAdminForm = false;
  bool _wrongPass = false;
  String _role = '';

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _tryAdmin() async {
    setState(() => _wrongPass = false);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
        );
      }
    } catch (e) {
      setState(() => _wrongPass = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: true,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(flex: 2),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.accentGlow,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accent.withOpacity(0.5),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.stadium_rounded,
                          color: AppColors.accent,
                          size: 42,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Center(
                      child: Text(
                        'CrowdIQ',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textHigh,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Smart Venue Intelligence',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textLow,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    if (!_showAdminForm) ...[
                      const Text(
                        'Choose your role',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textMid,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _RoleCard(
                        icon: Icons.person_rounded,
                        iconColor: AppColors.success,
                        title: "I'm an Audience Member",
                        subtitle:
                            'Navigate, check wait times & find your way around',
                        selected: _role == 'audience',
                        onTap: () => setState(() => _role = 'audience'),
                      ),
                      const SizedBox(height: 12),
                      _RoleCard(
                        icon: Icons.admin_panel_settings_rounded,
                        iconColor: AppColors.accent,
                        title: "I'm an Admin / Organizer",
                        subtitle:
                            'Manage gates, vendors, staff & monitor crowd data',
                        selected: _role == 'admin',
                        onTap: () => setState(() => _role = 'admin'),
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton(
                        onPressed: _role.isEmpty
                            ? null
                            : () {
                                if (_role == 'audience') {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const HybridSimulationScreen(),
                                    ),
                                  );
                                } else {
                                  setState(() => _showAdminForm = true);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          disabledBackgroundColor: AppColors.border,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _role == 'admin'
                              ? 'Continue to Admin Login →'
                              : 'Enter Venue →',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderGlow),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Admin Access',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textHigh,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Default: username admin  |  password admin123',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textLow,
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _emailCtrl,
                              decoration: InputDecoration(
                                labelText: 'Email Address',
                                labelStyle: const TextStyle(
                                  color: AppColors.textMid,
                                ),
                                filled: true,
                                fillColor: AppColors.surface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                              ),
                              style: const TextStyle(color: AppColors.textHigh),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passCtrl,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                labelStyle: const TextStyle(
                                  color: AppColors.textMid,
                                ),
                                filled: true,
                                fillColor: AppColors.surface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: _wrongPass
                                        ? AppColors.danger
                                        : AppColors.border,
                                  ),
                                ),
                                errorText: _wrongPass
                                    ? 'Incorrect password. Try admin123'
                                    : null,
                              ),
                              style: const TextStyle(color: AppColors.textHigh),
                              onSubmitted: (_) => _tryAdmin(),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _tryAdmin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Sign In →',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () => setState(() {
                                _showAdminForm = false;
                                _wrongPass = false;
                              }),
                              child: const Text(
                                '← Back to role selection',
                                style: TextStyle(color: AppColors.textMid),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(flex: 3),
                    const Center(
                      child: Text(
                        'CrowdIQ v1.0  ·  Smart Venue Experience System',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textLow,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _RoleCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? iconColor.withOpacity(0.08) : AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? iconColor.withOpacity(0.6) : AppColors.border,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: selected ? AppColors.textHigh : AppColors.textMid,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLow,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (selected)
            Icon(Icons.check_circle_rounded, color: iconColor, size: 20),
        ],
      ),
    ),
  );
}

// ─────────────────────── ADMIN PANEL SCREEN ───────────────────────
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({Key? key}) : super(key: key);
  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  int _currentSection = 0;
  late TabController _tabCtrl;

  // Gate data
  final List<Map<String, dynamic>> _gates = [
    {'name': 'Gate A', 'capacity': 500, 'type': 'Entry', 'category': 'General'},
    {'name': 'Gate B', 'capacity': 300, 'type': 'Exit', 'category': 'VIP'},
    {
      'name': 'Gate C',
      'capacity': 400,
      'type': 'Entry/Exit',
      'category': 'General',
    },
  ];

  // Vendor data
  final List<Map<String, dynamic>> _vendors = [
    {
      'name': 'Food Stall A',
      'category': 'Fast Food',
      'prepTime': 3,
      'maxQueue': 30,
    },
    {
      'name': 'Food Stall B',
      'category': 'Beverages',
      'prepTime': 1,
      'maxQueue': 20,
    },
    {
      'name': 'Merch Store',
      'category': 'Merchandise',
      'prepTime': 5,
      'maxQueue': 15,
    },
  ];

  // Staff data
  final List<Map<String, dynamic>> _staff = [
    {'name': 'Admin User', 'role': 'Admin', 'email': 'admin@crowdiq.com'},
    {'name': 'John Security', 'role': 'Security', 'email': 'john@crowdiq.com'},
    {
      'name': 'Priya Manager',
      'role': 'Vendor Manager',
      'email': 'priya@crowdiq.com',
    },
  ];

  // Thresholds
  double _amberThreshold = 0.75;
  double _redThreshold = 0.90;
  bool _autoRedirect = true;
  double _maxDensityPerZone = 50;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
    _tabCtrl.addListener(
      () => setState(() => _currentSection = _tabCtrl.index),
    );
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _signOut() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.accentGlow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.accent,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'CrowdIQ Admin',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(
              Icons.logout_rounded,
              size: 16,
              color: AppColors.textMid,
            ),
            label: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.textMid, fontSize: 13),
            ),
            onPressed: _signOut,
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: AppColors.accent,
          labelColor: AppColors.accent,
          unselectedLabelColor: AppColors.textLow,
          tabs: const [
            Tab(
              icon: Icon(Icons.dashboard_rounded, size: 18),
              text: 'Dashboard',
            ),
            Tab(icon: Icon(Icons.map_rounded, size: 18), text: 'Gates'),
            Tab(icon: Icon(Icons.fastfood_rounded, size: 18), text: 'Vendors'),
            Tab(icon: Icon(Icons.group_rounded, size: 18), text: 'Staff'),
            Tab(icon: Icon(Icons.tune_rounded, size: 18), text: 'Rules'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildDashboard(),
          _buildGateManagement(),
          _buildVendorManagement(),
          _buildStaffRoles(),
          _buildRulesThresholds(),
        ],
      ),
    );
  }

  // ── Dashboard ──
  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textHigh,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  'Total Gates',
                  '${_gates.length}',
                  Icons.door_front_door_rounded,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  'Active Vendors',
                  '${_vendors.length}',
                  Icons.storefront_rounded,
                  AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  'Staff Count',
                  '${_staff.length}',
                  Icons.group_rounded,
                  AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  'Alert Zones',
                  '0',
                  Icons.warning_amber_rounded,
                  AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Gate Capacity Overview',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textHigh,
            ),
          ),
          const SizedBox(height: 12),
          ..._gates.map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CapacityRow(g['name'], g['capacity'], g['type']),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Recent Alerts',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textHigh,
            ),
          ),
          const SizedBox(height: 10),
          _AlertItem(
            Icons.check_circle_rounded,
            AppColors.success,
            'All zones operating normally',
            '2 min ago',
          ),
          _AlertItem(
            Icons.info_rounded,
            AppColors.accent,
            'Gate A traffic spike detected',
            '8 min ago',
          ),
          _AlertItem(
            Icons.warning_amber_rounded,
            AppColors.warning,
            'Food Stall A queue exceeded 80%',
            '15 min ago',
          ),
        ],
      ),
    );
  }

  // ── Gate Management ──
  Widget _buildGateManagement() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                'Gate Management',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddGateDialog(),
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: const Text(
                  'Add Gate',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _gates.length,
            itemBuilder: (_, i) => _GateCard(
              _gates[i],
              onDelete: () => setState(() => _gates.removeAt(i)),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddGateDialog() {
    final nameCtrl = TextEditingController();
    final capCtrl = TextEditingController();
    String type = 'Entry';
    String cat = 'General';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Add New Gate',
            style: TextStyle(
              color: AppColors.textHigh,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DialogField('Gate Name', nameCtrl),
              const SizedBox(height: 12),
              _DialogField(
                'Max Capacity',
                capCtrl,
                keyboard: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: type,
                dropdownColor: AppColors.card,
                decoration: _dialogDecoration('Type'),
                items: ['Entry', 'Exit', 'Entry/Exit']
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t,
                          style: const TextStyle(color: AppColors.textHigh),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setD(() => type = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: cat,
                dropdownColor: AppColors.card,
                decoration: _dialogDecoration('Ticket Category'),
                items: ['General', 'VIP', 'Staff']
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t,
                          style: const TextStyle(color: AppColors.textHigh),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setD(() => cat = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMid),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(
                  () => _gates.add({
                    'name': nameCtrl.text.isEmpty ? 'New Gate' : nameCtrl.text,
                    'capacity': int.tryParse(capCtrl.text) ?? 200,
                    'type': type,
                    'category': cat,
                  }),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
              ),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Vendor Management ──
  Widget _buildVendorManagement() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                'Vendor Management',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddVendorDialog(),
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: const Text(
                  'Add Stall',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _vendors.length,
            itemBuilder: (_, i) => _VendorCard(
              _vendors[i],
              onDelete: () => setState(() => _vendors.removeAt(i)),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddVendorDialog() {
    final nameCtrl = TextEditingController();
    final prepCtrl = TextEditingController();
    final queueCtrl = TextEditingController();
    String cat = 'Fast Food';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Add Vendor / Stall',
            style: TextStyle(
              color: AppColors.textHigh,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DialogField('Stall Name', nameCtrl),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: cat,
                dropdownColor: AppColors.card,
                decoration: _dialogDecoration('Category'),
                items:
                    ['Fast Food', 'Beverages', 'Snacks', 'Merchandise', 'Other']
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t,
                              style: const TextStyle(color: AppColors.textHigh),
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (v) => setD(() => cat = v!),
              ),
              const SizedBox(height: 12),
              _DialogField(
                'Prep Time (min)',
                prepCtrl,
                keyboard: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _DialogField(
                'Max Queue Size',
                queueCtrl,
                keyboard: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMid),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(
                  () => _vendors.add({
                    'name': nameCtrl.text.isEmpty ? 'New Stall' : nameCtrl.text,
                    'category': cat,
                    'prepTime': int.tryParse(prepCtrl.text) ?? 3,
                    'maxQueue': int.tryParse(queueCtrl.text) ?? 20,
                  }),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
              ),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Staff & Roles ──
  Widget _buildStaffRoles() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                'Staff & Roles',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddStaffDialog(),
                icon: const Icon(
                  Icons.person_add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text(
                  'Add Staff',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _staff.length,
            itemBuilder: (_, i) => _StaffCard(
              _staff[i],
              onDelete: () => setState(() => _staff.removeAt(i)),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddStaffDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String role = 'Security';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Add Staff Member',
            style: TextStyle(
              color: AppColors.textHigh,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DialogField('Full Name', nameCtrl),
              const SizedBox(height: 12),
              _DialogField(
                'Email',
                emailCtrl,
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: role,
                dropdownColor: AppColors.card,
                decoration: _dialogDecoration('Role'),
                items: ['Admin', 'Security', 'Vendor Manager']
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(
                          r,
                          style: const TextStyle(color: AppColors.textHigh),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setD(() => role = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMid),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(
                  () => _staff.add({
                    'name': nameCtrl.text.isEmpty ? 'New Staff' : nameCtrl.text,
                    'role': role,
                    'email': emailCtrl.text,
                  }),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
              ),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Rules & Thresholds ──
  Widget _buildRulesThresholds() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rules & Thresholds',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textHigh,
            ),
          ),
          const SizedBox(height: 20),
          _SectionCard('Alert Thresholds', [
            _ThresholdSlider(
              'Amber Alert Level',
              _amberThreshold,
              AppColors.warning,
              (v) => setState(() => _amberThreshold = v),
            ),
            const SizedBox(height: 8),
            _ThresholdSlider(
              'Red Alert Level',
              _redThreshold,
              AppColors.danger,
              (v) => setState(() => _redThreshold = v),
            ),
          ]),
          const SizedBox(height: 16),
          _SectionCard('Zone Density Limits', [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Max People per Zone: ${_maxDensityPerZone.toInt()}',
                    style: const TextStyle(
                      color: AppColors.textMid,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _maxDensityPerZone,
              min: 10,
              max: 200,
              divisions: 19,
              activeColor: AppColors.accent,
              inactiveColor: AppColors.border,
              onChanged: (v) => setState(() => _maxDensityPerZone = v),
            ),
          ]),
          const SizedBox(height: 16),
          _SectionCard('Automation Rules', [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Auto-Redirect Agents',
                        style: TextStyle(
                          color: AppColors.textHigh,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Automatically reroute crowd when a zone exceeds red threshold',
                        style: TextStyle(
                          color: AppColors.textLow,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _autoRedirect,
                  onChanged: (v) => setState(() => _autoRedirect = v),
                  activeColor: AppColors.success,
                ),
              ],
            ),
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✓ Rules saved successfully!'),
                  backgroundColor: Color(0xFF22C55E),
                ),
              ),
              icon: const Icon(
                Icons.save_rounded,
                color: Colors.white,
                size: 18,
              ),
              label: const Text(
                'Save All Rules',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──
  InputDecoration _dialogDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.textMid),
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
  );

  Widget _StatCard(String label, String value, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const Spacer(),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textLow),
            ),
          ],
        ),
      );

  Widget _CapacityRow(String name, int cap, String type) => Container(
    margin: const EdgeInsets.only(bottom: 4),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              name,
              style: const TextStyle(
                color: AppColors.textHigh,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            _PillBadge(type, AppColors.borderGlow),
            const SizedBox(width: 6),
            Text(
              '$cap max',
              style: const TextStyle(color: AppColors.textMid, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: 0.35,
          backgroundColor: AppColors.surface,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 4),
        const Text(
          '35% capacity used',
          style: TextStyle(fontSize: 10, color: AppColors.textLow),
        ),
      ],
    ),
  );

  Widget _AlertItem(IconData icon, Color color, String msg, String time) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(color: AppColors.textMid, fontSize: 12),
              ),
            ),
            Text(
              time,
              style: const TextStyle(fontSize: 10, color: AppColors.textLow),
            ),
          ],
        ),
      );

  Widget _SectionCard(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textHigh,
          ),
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );

  Widget _ThresholdSlider(
    String label,
    double val,
    Color color,
    ValueChanged<double> cb,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMid, fontSize: 13),
          ),
          const Spacer(),
          Text(
            '${(val * 100).toInt()}%',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
      Slider(
        value: val,
        min: 0.5,
        max: 1.0,
        divisions: 10,
        activeColor: color,
        inactiveColor: AppColors.border,
        onChanged: cb,
      ),
    ],
  );
}

Widget _GateCard(Map<String, dynamic> g, {required VoidCallback onDelete}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.door_front_door_rounded,
            color: AppColors.success,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                g['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${g['type']}  ·  ${g['category']}  ·  Cap: ${g['capacity']}',
                style: const TextStyle(fontSize: 11, color: AppColors.textLow),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.danger,
            size: 20,
          ),
          onPressed: onDelete,
        ),
      ],
    ),
  );
}

Widget _VendorCard(Map<String, dynamic> v, {required VoidCallback onDelete}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.warning.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: AppColors.warning,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                v['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${v['category']}  ·  Prep: ${v['prepTime']}m  ·  Max Queue: ${v['maxQueue']}',
                style: const TextStyle(fontSize: 11, color: AppColors.textLow),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.danger,
            size: 20,
          ),
          onPressed: onDelete,
        ),
      ],
    ),
  );
}

Widget _StaffCard(Map<String, dynamic> s, {required VoidCallback onDelete}) {
  Color roleColor = s['role'] == 'Admin'
      ? AppColors.accent
      : s['role'] == 'Security'
      ? AppColors.warning
      : AppColors.success;
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: roleColor.withOpacity(0.15),
          child: Text(
            s['name'].toString().substring(0, 1),
            style: TextStyle(color: roleColor, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    s['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textHigh,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PillBadge(s['role'], roleColor.withOpacity(0.2)),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                s['email'],
                style: const TextStyle(fontSize: 11, color: AppColors.textLow),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.danger,
            size: 20,
          ),
          onPressed: onDelete,
        ),
      ],
    ),
  );
}

Widget _DialogField(
  String label,
  TextEditingController ctrl, {
  TextInputType keyboard = TextInputType.text,
}) => TextField(
  controller: ctrl,
  keyboardType: keyboard,
  style: const TextStyle(color: AppColors.textHigh),
  decoration: InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.textMid),
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
  ),
);

// ─────────────────────── MAIN SCREEN ───────────────────────
class HybridSimulationScreen extends StatefulWidget {
  const HybridSimulationScreen({Key? key}) : super(key: key);

  @override
  State<HybridSimulationScreen> createState() => _HybridSimulationScreenState();
}

class _HybridSimulationScreenState extends State<HybridSimulationScreen>
    with SingleTickerProviderStateMixin {
  static const double gridSize = 50.0;
  static const int trailLength = 18;
  static const int densityBins = 20;

  List<Agent> agents = [];
  List<TargetZone> targets = [];
  late Ticker _ticker;
  double _lastTime = 0.0;
  final Random _random = Random();

  double _agentCount = 150;
  double _simulationSpeed = 1.0;
  bool _avoidCrowds = true;
  bool _showTrails = true;
  bool _isPaused = false;

  late Agent myUserAgent;
  TargetZone? mySelectedTarget;

  double maxDensity = 0;
  int congestionZones = 0;
  String globalInsightMessage = "All corridors clear.";
  String myWaitTimeMessage = "Select a destination below";
  String myDistanceMessage = "—";
  int myWaitMinutes = 0;
  bool hasArrived = false;

  @override
  void initState() {
    super.initState();
    _initTargets();
    myUserAgent = Agent(
      position: const Offset(25.0, 5.0),
      velocity: Offset.zero,
      targetId: 'entry',
    );
    mySelectedTarget = targets[0];
    _adjustAgentCount();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _initTargets() {
    targets = [
      TargetZone(
        id: 'entry',
        name: 'Entry Gate',
        position: const Offset(5.0, 5.0),
        color: AppColors.success,
        icon: Icons.door_front_door_rounded,
      ),
      TargetZone(
        id: 'food_a',
        name: 'Food Stall A',
        position: const Offset(15.0, 40.0),
        color: AppColors.warning,
        icon: Icons.fastfood_rounded,
      ),
      TargetZone(
        id: 'food_b',
        name: 'Food Stall B',
        position: const Offset(38.0, 38.0),
        color: const Color(0xFFFF8C00),
        icon: Icons.local_pizza_rounded,
      ),
      TargetZone(
        id: 'bath',
        name: 'Restrooms',
        position: const Offset(28.0, 22.0),
        color: const Color(0xFF38BDF8),
        icon: Icons.wc_rounded,
      ),
      TargetZone(
        id: 'exit',
        name: 'Exit',
        position: const Offset(45.0, 10.0),
        color: AppColors.danger,
        icon: Icons.exit_to_app_rounded,
      ),
    ];
  }

  void _adjustAgentCount() {
    int t = _agentCount.toInt();
    if (agents.length < t) {
      final ids = targets.map((z) => z.id).toList();
      for (int i = 0; i < t - agents.length; i++) {
        agents.add(
          Agent(
            position: Offset(
              _random.nextDouble() * gridSize,
              _random.nextDouble() * gridSize,
            ),
            velocity: Offset.zero,
            targetId: ids[_random.nextInt(ids.length)],
          ),
        );
      }
    } else if (agents.length > t) {
      agents.removeRange(t, agents.length);
    }
  }

  void _onTick(Duration elapsed) {
    if (_isPaused) return;
    double t = elapsed.inMilliseconds / 1000.0;
    double dt = (t - _lastTime).clamp(0.0, 0.1);
    _lastTime = t;
    _updatePhysics(dt * _simulationSpeed);
  }

  void _updatePhysics(double dt) {
    if (dt <= 0 || targets.isEmpty) return;
    final double binSize = gridSize / densityBins;
    final grid = List.generate(densityBins, (_) => List.filled(densityBins, 0));
    final all = [myUserAgent, ...agents];

    for (var a in all) {
      int bx = (a.position.dx / binSize).floor().clamp(0, densityBins - 1);
      int by = (a.position.dy / binSize).floor().clamp(0, densityBins - 1);
      grid[by][bx]++;
    }

    int currentMaxDensity = 0, blocked = 0;
    TargetZone? mostCrowded;
    int maxTD = 0;

    for (int y = 0; y < densityBins; y++)
      for (int x = 0; x < densityBins; x++) {
        if (grid[y][x] > currentMaxDensity) currentMaxDensity = grid[y][x];
        if (grid[y][x] > 7) blocked++;
      }

    for (var tz in targets) {
      int tx = (tz.position.dx / binSize).floor().clamp(0, densityBins - 1);
      int ty = (tz.position.dy / binSize).floor().clamp(0, densityBins - 1);
      if (grid[ty][tx] > maxTD) {
        maxTD = grid[ty][tx];
        mostCrowded = tz;
      }
      int ppl = all
          .where(
            (a) =>
                a.targetId == tz.id &&
                (a.position - tz.position).distance < 10.0,
          )
          .length;
      tz.waitTimeMinutes = (ppl * 0.5).ceil();
    }

    String newMsg = "All corridors clear.";
    if (blocked > 0 && mostCrowded != null && maxTD > 10)
      newMsg = "${mostCrowded.name} is overcrowded — rerouting agents.";

    const double maxSpeed = 8.0;
    const double sepRadius = 1.5;

    for (var a in all) {
      TargetZone tz = targets.firstWhere(
        (t) => t.id == a.targetId,
        orElse: () => targets.first,
      );
      Offset desired = tz.position - a.position;
      double dist = desired.distance;

      if (dist < 1.0) {
        if (a != myUserAgent)
          a.targetId = targets[_random.nextInt(targets.length)].id;
        continue;
      }

      Offset seek = (desired / dist) * maxSpeed;
      Offset sep = Offset.zero;
      int sc = 0;
      for (var o in all) {
        if (identical(a, o)) continue;
        Offset d = a.position - o.position;
        double l = d.distance;
        if (l > 0 && l < sepRadius) {
          sep += (d / l) * (sepRadius - l);
          sc++;
        }
      }
      if (sc > 0) sep = (sep / sc.toDouble()) * (maxSpeed * 1.5);

      Offset avoid = Offset.zero;
      double slow = 1.0;
      if (_avoidCrowds) {
        int ax = (a.position.dx / binSize).floor().clamp(0, densityBins - 1);
        int ay = (a.position.dy / binSize).floor().clamp(0, densityBins - 1);
        if (grid[ay][ax] > 5) {
          slow = 0.4;
          avoid = Offset(-seek.dy, seek.dx) * 0.8 * a.sideBias;
        }
      }

      a.velocity += ((seek + sep + avoid) - a.velocity) * dt * 5.0;
      double spd = a.velocity.distance, cap = maxSpeed * slow;
      if (spd > cap) a.velocity = (a.velocity / spd) * cap;
      a.position += a.velocity * dt;
      a.position = Offset(
        a.position.dx.clamp(0.0, gridSize),
        a.position.dy.clamp(0.0, gridSize),
      );

      if (_showTrails) {
        if (a.trail.isEmpty || (a.trail.last - a.position).distance > 0.5) {
          a.trail.add(a.position);
          if (a.trail.length > trailLength) a.trail.removeAt(0);
        }
      }
    }

    String waitMsg = "Select a destination below";
    String distMsg = "—";
    int wMin = 0;
    bool arrived = false;

    if (mySelectedTarget != null) {
      double d = (myUserAgent.position - mySelectedTarget!.position).distance;
      wMin = mySelectedTarget!.waitTimeMinutes;
      if (d < 1.0) {
        arrived = true;
        waitMsg = "Arrived at ${mySelectedTarget!.name}";
        distMsg = "0 m";
      } else {
        distMsg = "${(d * 10).toInt()} m";
        waitMsg =
            "${mySelectedTarget!.name}  ·  ${wMin > 0 ? '$wMin min wait' : 'No queue'}";
      }
    }

    if (mounted)
      setState(() {
        maxDensity = currentMaxDensity.toDouble();
        congestionZones = blocked;
        globalInsightMessage = newMsg;
        myWaitTimeMessage = waitMsg;
        myDistanceMessage = distMsg;
        myWaitMinutes = wMin;
        hasArrived = arrived;
      });
  }

  // ─────────────────────── BUILD ───────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [_buildTopBar(), _buildCanvas(), _buildControlPanel()],
        ),
      ),
    );
  }

  // ── Top Bar ──
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accentGlow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.accent.withOpacity(0.4)),
            ),
            child: const Icon(
              Icons.stadium_rounded,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "CrowdIQ",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textHigh,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  "Live Intelligence  ·  ${agents.length + 1} agents",
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLow,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          _TopBarBtn(
            icon: Icons.add_location_alt_rounded,
            tooltip: 'Add New Zone',
            onTap: () => _addNewZone(),
          ),
          const SizedBox(width: 8),
          _TopBarBtn(
            icon: _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            tooltip: _isPaused ? 'Resume' : 'Pause',
            onTap: () => setState(() => _isPaused = !_isPaused),
          ),
        ],
      ),
    );
  }

  // ── Add New Zone ──
  void _addNewZone() {
    setState(() {
      final colors = [
        const Color(0xFFEC4899),
        const Color(0xFF8B5CF6),
        const Color(0xFF06B6D4),
        const Color(0xFF84CC16),
      ];
      final icons = [
        Icons.sports_bar_rounded,
        Icons.medical_services_rounded,
        Icons.local_atm_rounded,
        Icons.info_rounded,
      ];
      final names = ['Bar & Drinks', 'First Aid', 'ATM', 'Info Desk'];
      int idx = (targets.length - 5).clamp(0, names.length - 1);
      final newId = 'zone_${targets.length}';
      targets.add(
        TargetZone(
          id: newId,
          name: names[idx % names.length],
          position: Offset(
            10.0 + _random.nextDouble() * 30.0,
            10.0 + _random.nextDouble() * 30.0,
          ),
          color: colors[idx % colors.length],
          icon: icons[idx % icons.length],
        ),
      );
    });
  }

  // ── Canvas ──
  Widget _buildCanvas() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.05),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  size: const Size(double.infinity, double.infinity),
                  painter: HybridPainter(
                    agents: agents,
                    myUserAgent: myUserAgent,
                    targets: targets,
                    showTrails: _showTrails,
                    gridSize: gridSize,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Control Panel ──
  Widget _buildControlPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Destination Row
          Row(
            children: [
              const Icon(
                Icons.navigation_rounded,
                color: AppColors.accent,
                size: 18,
              ),
              const SizedBox(width: 10),
              const Text(
                "Navigate to",
                style: TextStyle(
                  color: AppColors.textMid,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderGlow),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<TargetZone>(
                      value: mySelectedTarget,
                      isExpanded: true,
                      dropdownColor: AppColors.card,
                      icon: const Icon(
                        Icons.expand_more_rounded,
                        color: AppColors.textMid,
                        size: 18,
                      ),
                      items: targets
                          .map(
                            (TargetZone t) => DropdownMenuItem<TargetZone>(
                              value: t,
                              child: Row(
                                children: [
                                  Icon(t.icon, color: t.color, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    t.name,
                                    style: TextStyle(
                                      color: t.color,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null)
                          setState(() {
                            mySelectedTarget = v;
                            myUserAgent.targetId = v.id;
                            myUserAgent.trail.clear();
                            hasArrived = false;
                          });
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Crowd Size Slider
          _SliderRow(
            icon: Icons.groups_rounded,
            color: const Color(0xFF818CF8),
            label: "Crowd Size",
            value: "${_agentCount.toInt()} agents",
            sliderValue: _agentCount,
            min: 10,
            max: 500,
            divisions: 49,
            activeColor: const Color(0xFF818CF8),
            onChanged: (v) => setState(() {
              _agentCount = v;
              _adjustAgentCount();
            }),
          ),
          const SizedBox(height: 6),

          // Speed Slider
          _SliderRow(
            icon: Icons.bolt_rounded,
            color: AppColors.warning,
            label: "Sim Speed",
            value: "${_simulationSpeed.toStringAsFixed(1)}×",
            sliderValue: _simulationSpeed,
            min: 0.1,
            max: 3.0,
            activeColor: AppColors.warning,
            onChanged: (v) => setState(() => _simulationSpeed = v),
          ),
          const SizedBox(height: 10),

          // Toggle Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ToggleChip(
                icon: Icons.smart_toy_rounded,
                label: "Smart Avoidance",
                selected: _avoidCrowds,
                selectedColor: AppColors.success,
                onTap: () => setState(() => _avoidCrowds = !_avoidCrowds),
              ),
              _ToggleChip(
                icon: Icons.gesture_rounded,
                label: "Show Trails",
                selected: _showTrails,
                selectedColor: const Color(0xFF7C3AED),
                onTap: () => setState(() => _showTrails = !_showTrails),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────── SMALL WIDGETS ───────────────────────

class _TopBarBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _TopBarBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textMid, size: 18),
      ),
    ),
  );
}

class _PillBadge extends StatelessWidget {
  final String text;
  final Color bg;
  const _PillBadge(this.text, this.bg);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        color: AppColors.textHigh,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _SliderRow extends StatelessWidget {
  final IconData icon;
  final Color color, activeColor;
  final String label, value;
  final double sliderValue, min, max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  const _SliderRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.sliderValue,
    required this.min,
    required this.max,
    required this.activeColor,
    required this.onChanged,
    this.divisions,
  });
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 17),
      const SizedBox(width: 8),
      SizedBox(
        width: 92,
        child: Text(
          "$label  ",
          style: const TextStyle(color: AppColors.textMid, fontSize: 12),
        ),
      ),
      Expanded(
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            overlayShape: SliderComponentShape.noThumb,
            trackHeight: 3,
          ),
          child: Slider(
            value: sliderValue,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: activeColor,
            inactiveColor: AppColors.border,
            onChanged: onChanged,
          ),
        ),
      ),
      SizedBox(
        width: 52,
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: AppColors.textHigh,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _ToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;
  const _ToggleChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? selectedColor.withOpacity(0.15) : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? selectedColor.withOpacity(0.5) : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: selected ? selectedColor : AppColors.textLow,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? selectedColor : AppColors.textLow,
            ),
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────── CANVAS PAINTER ───────────────────────
class HybridPainter extends CustomPainter {
  final List<Agent> agents;
  final Agent myUserAgent;
  final List<TargetZone> targets;
  final bool showTrails;
  final double gridSize;

  HybridPainter({
    required this.agents,
    required this.myUserAgent,
    required this.targets,
    required this.showTrails,
    required this.gridSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / gridSize;
    final sy = size.height / gridSize;

    // ── Grid Lines (very subtle) ──
    final gridPaint = Paint()
      ..color = const Color(0x10FFFFFF)
      ..strokeWidth = 0.5;
    for (int i = 0; i <= 10; i++) {
      double x = size.width / 10 * i, y = size.height / 10 * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // ── Heatmap Glow ──
    final heatPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18)
      ..blendMode = BlendMode.screen;
    for (var a in agents) {
      double px = a.position.dx * sx, py = a.position.dy * sy;
      heatPaint.color = const Color(0x183D8EF0);
      canvas.drawCircle(Offset(px, py), 22, heatPaint);
      heatPaint.color = const Color(0x22EF4444);
      canvas.drawCircle(Offset(px, py), 10, heatPaint);
    }

    // ── Agent Trails ──
    if (showTrails) {
      final tPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2;
      for (var a in agents) {
        if (a.trail.length < 2) continue;
        TargetZone tz = targets.firstWhere(
          (t) => t.id == a.targetId,
          orElse: () => targets.first,
        );
        final path = Path()
          ..moveTo(a.trail.first.dx * sx, a.trail.first.dy * sy);
        for (int i = 1; i < a.trail.length; i++)
          path.lineTo(a.trail[i].dx * sx, a.trail[i].dy * sy);
        tPaint.color = tz.color.withOpacity(0.18);
        canvas.drawPath(path, tPaint);
      }
    }

    // ── Zone Markers ──
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    for (var tz in targets) {
      double cx = tz.position.dx * sx, cy = tz.position.dy * sy;

      // Glow ring
      canvas.drawCircle(
        Offset(cx, cy),
        20,
        Paint()
          ..color = tz.color.withOpacity(0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      // Outer ring
      canvas.drawCircle(
        Offset(cx, cy),
        12,
        Paint()
          ..color = tz.color.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      // Inner fill
      canvas.drawCircle(Offset(cx, cy), 8, Paint()..color = tz.color);
      // White core
      canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = Colors.white);

      // Label
      String label = tz.name;
      if (!tz.name.contains('Entry') && !tz.name.contains('Restroom')) {
        label += "\n⏱ ${tz.waitTimeMinutes}m";
      }
      tp.text = TextSpan(
        text: label,
        style: TextStyle(
          color: tz.color,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      );
      tp.layout();

      // Label background
      final Rect r = Rect.fromCenter(
        center: Offset(cx, cy - 21 - tp.height / 2),
        width: tp.width + 10,
        height: tp.height + 6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(5)),
        Paint()..color = const Color(0xCC060C18),
      );
      tp.paint(canvas, Offset(cx - tp.width / 2, cy - 21 - tp.height));
    }

    // ── Crowd Agents ──
    for (var a in agents) {
      TargetZone tz = targets.firstWhere(
        (t) => t.id == a.targetId,
        orElse: () => targets.first,
      );
      double px = a.position.dx * sx, py = a.position.dy * sy;
      canvas.drawCircle(
        Offset(px, py),
        4.0,
        Paint()..color = const Color(0xFF06101E),
      );
      canvas.drawCircle(
        Offset(px, py),
        2.8,
        Paint()..color = tz.color.withOpacity(0.85),
      );
    }

    // ── My User Trail ──
    if (myUserAgent.trail.length > 2) {
      final myT = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.0
        ..color = AppColors.accent.withOpacity(0.6);
      final path = Path()
        ..moveTo(
          myUserAgent.trail.first.dx * sx,
          myUserAgent.trail.first.dy * sy,
        );
      for (int i = 1; i < myUserAgent.trail.length; i++) {
        path.lineTo(myUserAgent.trail[i].dx * sx, myUserAgent.trail[i].dy * sy);
      }
      canvas.drawPath(path, myT);
    }

    // ── My User Dot ──
    double ux = myUserAgent.position.dx * sx, uy = myUserAgent.position.dy * sy;
    canvas.drawCircle(
      Offset(ux, uy),
      18,
      Paint()
        ..color = AppColors.accentGlow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      Offset(ux, uy),
      11,
      Paint()
        ..color = AppColors.accent.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(Offset(ux, uy), 8, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(ux, uy), 5.5, Paint()..color = AppColors.accent);

    // "You" label
    tp.text = const TextSpan(
      text: "YOU",
      style: TextStyle(
        color: AppColors.accent,
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
      ),
    );
    tp.layout();
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(ux, uy - 18),
          width: tp.width + 8,
          height: tp.height + 4,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xDD060C18),
    );
    tp.paint(canvas, Offset(ux - tp.width / 2, uy - 18 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant HybridPainter old) => true;
}
