import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../Colorcodes/colorcode.dart';
import '../util/responsive_utils.dart';
import 'upi_management_page.dart';

// ---------------------------------------------------------------------------
// PaymentPreferenceHelper – persists the default payment method in SQLite
// ---------------------------------------------------------------------------
class PaymentPreferenceHelper {
  static const _table = 'payment_prefs';
  static const _keyType = 'payment_type';
  static const _keyUpiId = 'selected_upi_id';

  /// Ensure the settings table exists (shares the same DB as UpiDbHelper).
  static Future<void> _ensureTable(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS $_table'
      '(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    );
  }

  static Future<void> save({
    required String type,
    String? upiId,
  }) async {
    final db = await UpiDbHelper.database;
    await _ensureTable(db);

    await db.insert(
      _table,
      {'key': _keyType, 'value': type},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (type == 'upi' && upiId != null) {
      await db.insert(
        _table,
        {'key': _keyUpiId, 'value': upiId},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      // Clear stored UPI ID when Wallet is chosen
      await db.delete(_table, where: 'key = ?', whereArgs: [_keyUpiId]);
    }
  }

  static Future<({String type, String? upiId})> load() async {
    final db = await UpiDbHelper.database;
    await _ensureTable(db);

    final rows = await db.query(
      _table,
      where: 'key IN (?, ?)',
      whereArgs: [_keyType, _keyUpiId],
    );

    String type = 'wallet';
    String? upiId;
    for (final row in rows) {
      if (row['key'] == _keyType) type = row['value'] as String;
      if (row['key'] == _keyUpiId) upiId = row['value'] as String;
    }
    return (type: type, upiId: upiId);
  }
}

// ---------------------------------------------------------------------------
// DefaultPaymentMethodPage
// ---------------------------------------------------------------------------
class DefaultPaymentMethodPage extends StatefulWidget {
  const DefaultPaymentMethodPage({super.key});

  @override
  State<DefaultPaymentMethodPage> createState() =>
      _DefaultPaymentMethodPageState();
}

class _DefaultPaymentMethodPageState extends State<DefaultPaymentMethodPage> {
  String _selectedType = 'wallet';
  String? _selectedUpiId;
  List<Map<String, dynamic>> _upiHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final pref = await PaymentPreferenceHelper.load();
    final history = await UpiDbHelper.fetchAll();
    if (mounted) {
      setState(() {
        _selectedType = pref.type;
        _selectedUpiId = pref.upiId;
        _upiHistory = history;
        _isLoading = false;
      });
    }
  }

  Future<void> _selectWallet() async {
    await PaymentPreferenceHelper.save(type: 'wallet');
    if (mounted) {
      setState(() {
        _selectedType = 'wallet';
        _selectedUpiId = null;
      });
    }
  }

  Future<void> _selectUpi(String upiId) async {
    await PaymentPreferenceHelper.save(type: 'upi', upiId: upiId);
    if (mounted) {
      setState(() {
        _selectedType = 'upi';
        _selectedUpiId = upiId;
      });
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.vfacedarkblue, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Default Payment Method',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primarySkyBlue),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(
                  ResponsiveUtils.getPadding(context, 16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Section label ─────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, left: 4),
                    child: Text(
                      'SELECT A PAYMENT METHOD',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getFontSize(context, 11),
                        fontWeight: FontWeight.w700,
                        color: AppColors.subtitleGray,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),

                  // ── Wallet card ───────────────────────────────────────────
                  _PaymentOptionCard(
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: AppColors.vfacedarkblue,
                    iconBg: AppColors.primarySkyBlue.withOpacity(0.12),
                    title: 'Wallet',
                    subtitle: 'Pay using your VFace wallet balance',
                    isSelected: _selectedType == 'wallet',
                    onTap: _selectWallet,
                  ),

                  const SizedBox(height: 12),

                  // ── UPI card ──────────────────────────────────────────────
                  _PaymentOptionCard(
                    icon: Icons.account_balance_rounded,
                    iconColor: const Color(0xFF7B1FA2),
                    iconBg: const Color(0xFF9C27B0).withOpacity(0.10),
                    title: 'UPI',
                    subtitle: 'Pay using a saved UPI ID',
                    isSelected: _selectedType == 'upi',
                    onTap: () {
                      if (_upiHistory.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'No saved UPI IDs. Add one from UPI Management.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }
                      // Expand UPI section – just set the type; user picks ID below
                      if (mounted) setState(() => _selectedType = 'upi');
                    },
                  ),

                  // ── UPI sub-list (visible when UPI is selected) ───────────
                  if (_selectedType == 'upi' && _upiHistory.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 4),
                      child: Text(
                        'CHOOSE A UPI ID',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getFontSize(context, 11),
                          fontWeight: FontWeight.w700,
                          color: AppColors.subtitleGray,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    ...List.generate(_upiHistory.length, (i) {
                      final entry = _upiHistory[i];
                      final upi = entry['upi'] as String;
                      final isActive = _selectedUpiId == upi;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _UpiIdTile(
                          upiId: upi,
                          isSelected: isActive,
                          onTap: () => _selectUpi(upi),
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 24),

                  // ── Active default banner ─────────────────────────────────
                  _ActiveDefaultBanner(
                    type: _selectedType,
                    upiId: _selectedUpiId,
                  ),
                ],
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable: Payment option card (Wallet / UPI)
// ---------------------------------------------------------------------------
class _PaymentOptionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOptionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? AppColors.primarySkyBlue
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.primarySkyBlue.withOpacity(0.15)
                  : Colors.black.withOpacity(0.05),
              blurRadius: isSelected ? 12 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            // Selected indicator
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isSelected
                  ? Container(
                      key: const ValueKey('check'),
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primarySkyBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check,
                          color: Colors.white, size: 16),
                    )
                  : Container(
                      key: const ValueKey('empty'),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.grey[300]!, width: 2),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable: UPI ID tile inside the sub-list
// ---------------------------------------------------------------------------
class _UpiIdTile extends StatelessWidget {
  final String upiId;
  final bool isSelected;
  final VoidCallback onTap;

  const _UpiIdTile({
    required this.upiId,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.vfacedarkblue.withOpacity(0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.vfacedarkblue
                : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primarySkyBlue,
                    AppColors.vfacedarkblue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.alternate_email,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                upiId,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.w500,
                  color: isSelected
                      ? AppColors.vfacedarkblue
                      : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.vfacedarkblue, size: 22),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable: Active default banner shown at the bottom
// ---------------------------------------------------------------------------
class _ActiveDefaultBanner extends StatelessWidget {
  final String type;
  final String? upiId;

  const _ActiveDefaultBanner({required this.type, required this.upiId});

  @override
  Widget build(BuildContext context) {
    final isWallet = type == 'wallet';
    final label = isWallet
        ? 'Wallet'
        : (upiId != null ? upiId! : 'UPI (no ID selected)');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primarySkyBlue, AppColors.vfacedarkblue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Default',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
