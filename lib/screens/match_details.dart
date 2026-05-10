import 'package:flutter/material.dart';
import '../theme/colors.dart';

// ── Dummy data models ────────────────────────────────────────────────────────

class _Player {
  final String name;
  final String position;
  bool isPaid;
  _Player(this.name, this.position, {this.isPaid = false});
}

// Top-level roster is now just a factory; actual mutable copy lives in State.
final _initialRoster = [
  _Player('Arjun Mehta', 'Striker', isPaid: false),
  _Player('Rohan Das', 'Midfielder', isPaid: false),
  _Player('Siddharth Rao', 'Goalkeeper', isPaid: false),
];

const _positions = ['Striker', 'Midfielder', 'Defender', 'Goalkeeper', 'Any'];

// ── Screen ───────────────────────────────────────────────────────────────────

class MatchDetailsScreen extends StatefulWidget {
  final String matchId;
  const MatchDetailsScreen({super.key, required this.matchId});

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> {
  final _costController = TextEditingController();
  double? _perPerson;

  // Mutable roster — copied from the factory list so State owns the data.
  late final List<_Player> _roster;

  @override
  void initState() {
    super.initState();
    _roster = List.of(_initialRoster);
    _costController.addListener(_recalculate);
  }

  void _recalculate() {
    final total = double.tryParse(_costController.text.trim());
    setState(() {
      _perPerson =
          (total != null && _roster.isNotEmpty)
              ? total / _roster.length
              : null;
    });
  }

  @override
  void dispose() {
    _costController.removeListener(_recalculate);
    _costController.dispose();
    super.dispose();
  }

  // ── Bottom sheet ─────────────────────────────────────────────────────────

  void _showRsvpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _RsvpSheet(),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Match Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Header card ────────────────────────────────────────────
          _MatchHeader(matchId: widget.matchId),

          // ── Expense splitter ───────────────────────────────────────
          _ExpenseSplitter(
            costController: _costController,
            perPerson: _perPerson,
            playerCount: _roster.length,
          ),

          // ── Roster list ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                const Text(
                  'Confirmed Players',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_roster.length}/14',
                    style: const TextStyle(
                      color: AppColors.turfGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _roster.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _PlayerTile(
                player: _roster[i],
                onToggle: (paid) => setState(() => _roster[i].isPaid = paid),
              ),
            ),
          ),
        ],
      ),

      // ── FAB ─────────────────────────────────────────────────────────────
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: FloatingActionButton.extended(
            onPressed: () => _showRsvpSheet(context),
            backgroundColor: AppColors.turfGreen,
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            label: const Text(
              "I'm In",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            icon: const Icon(Icons.check_circle_outline_rounded,
                color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// ── Header widget ─────────────────────────────────────────────────────────────

class _MatchHeader extends StatelessWidget {
  final String matchId;
  const _MatchHeader({required this.matchId});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: matchId,
      child: Material(
        color: Colors.transparent,
        child: Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Friday Night 8v8',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.turfGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '11/14 In',
                  style: TextStyle(
                    color: AppColors.turfGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Location row
          _InfoRow(icon: Icons.location_on_rounded, label: 'Koramangala Arena'),
          const SizedBox(height: 8),
          // Time row
          _InfoRow(icon: Icons.access_time_rounded, label: 'Tonight · 8:00 PM – 10:00 PM'),
        ],
      ),
      ), // closes Material
    ),  // closes Hero
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

// ── Player tile ───────────────────────────────────────────────────────────────

class _PlayerTile extends StatelessWidget {
  final _Player player;
  final ValueChanged<bool> onToggle;
  const _PlayerTile({required this.player, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final paid = player.isPaid;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: paid
            ? AppColors.turfGreen.withValues(alpha: 0.06)
            : AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: paid
            ? Border.all(
                color: AppColors.turfGreen.withValues(alpha: 0.3), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: paid ? 0.02 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: paid
                ? AppColors.turfGreen.withValues(alpha: 0.25)
                : AppColors.turfGreen.withValues(alpha: 0.15),
            child: Text(
              player.name[0],
              style: TextStyle(
                color: AppColors.turfGreen
                    .withValues(alpha: paid ? 1.0 : 0.9),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name & position
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: paid
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    decoration:
                        paid ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      player.position,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (paid) ...[
                      const SizedBox(width: 6),
                      const Text(
                        '· Paid ✓',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.turfGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Payment checkbox
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Paid',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: paid
                      ? AppColors.turfGreen
                      : AppColors.textSecondary,
                ),
              ),
              Checkbox(
                value: paid,
                activeColor: AppColors.turfGreen,
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                side: BorderSide(
                  color: paid
                      ? AppColors.turfGreen
                      : AppColors.textSecondary.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                onChanged: (v) => onToggle(v ?? false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Expense splitter widget ───────────────────────────────────────────────────

class _ExpenseSplitter extends StatelessWidget {
  final TextEditingController costController;
  final double? perPerson;
  final int playerCount;

  const _ExpenseSplitter({
    required this.costController,
    required this.perPerson,
    required this.playerCount,
  });

  @override
  Widget build(BuildContext context) {
    final perPersonText = perPerson != null
        ? '₹${perPerson!.toStringAsFixed(2)}'
        : '—';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.turfGreen.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Left: label + input ──────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Total Turf Cost',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: costController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    prefixStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    hintText: '0',
                    hintStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),

          // ── Divider ──────────────────────────────────────────────────
          Container(
            width: 1,
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: AppColors.turfGreen.withValues(alpha: 0.2),
          ),

          // ── Right: per-person cost ───────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.person_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Per Person',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: Text(
                  perPersonText,
                  key: ValueKey(perPersonText),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: perPerson != null
                        ? AppColors.turfGreen
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                '÷ $playerCount players',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── RSVP bottom sheet (StatefulWidget so it owns its state) ───────────────────

class _RsvpSheet extends StatefulWidget {
  const _RsvpSheet();

  @override
  State<_RsvpSheet> createState() => _RsvpSheetState();
}

class _RsvpSheetState extends State<_RsvpSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _guestController;
  String _selectedPosition = _positions.first;
  bool _bringingGuest = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _guestController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _guestController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      filled: true,
      fillColor: AppColors.background,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.turfGreen, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),

            // Title
            const Text(
              'RSVP for Match',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Your Name
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: _inputDecoration('Your Name', Icons.person_rounded),
            ),
            const SizedBox(height: 14),

            // Position dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedPosition,
              decoration:
                  _inputDecoration('Position', Icons.sports_soccer_rounded),
              dropdownColor: Colors.white,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              items: _positions
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedPosition = v);
              },
            ),
            const SizedBox(height: 14),

            // Bringing a +1 switch
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.group_add_rounded,
                      color: AppColors.textSecondary, size: 20),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Bringing a +1?',
                      style: TextStyle(
                          color: AppColors.textPrimary, fontSize: 14),
                    ),
                  ),
                  Switch(
                    value: _bringingGuest,
                    activeThumbColor: AppColors.turfGreen,
                    onChanged: (v) => setState(() => _bringingGuest = v),
                  ),
                ],
              ),
            ),

            // Guest name — animated visibility
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: _bringingGuest
                  ? Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: TextField(
                        controller: _guestController,
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: _inputDecoration(
                            'Guest Name', Icons.person_add_alt_1_rounded),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),

            // Confirm RSVP button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("You're in! See you on the pitch 🎉"),
                      backgroundColor: AppColors.turfGreen,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.turfGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Confirm RSVP',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
