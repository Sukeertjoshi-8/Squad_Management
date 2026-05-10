import 'package:flutter/material.dart';
import '../theme/colors.dart';

// ── Static option lists ───────────────────────────────────────────────────────

const _sports = [
  'Badminton', 'Basketball', 'Cricket', 'Football',
  'Pickleball', 'Tennis', 'Volleyball', 'Others',
];

const _durations = [
  '1 Hour', '1.5 Hours', '2 Hours', '2.5 Hours', '3 Hours', 'Other',
];

const _visibilities = [
  'Private (Invite Only)',
  'Public (Open to local area)',
];

const _sportPlayerDefaults = <String, String>{
  'Badminton':   '4',
  'Basketball':  '10',
  'Cricket':     '22',
  'Football':    '14',
  'Pickleball':  '4',
  'Tennis':      '4',
  'Volleyball':  '12',
  'Others':      '10',
};

// ── Screen ───────────────────────────────────────────────────────────────────

class CreateMatchScreen extends StatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final _formKey               = GlobalKey<FormState>();
  final _titleController       = TextEditingController();
  final _locationController    = TextEditingController();
  final _dateController        = TextEditingController();
  final _timeController        = TextEditingController();
  final _totalPlayersController = TextEditingController();
  final _turfCostController    = TextEditingController();
  final _customSportController = TextEditingController();
  final _customDurationController = TextEditingController();

  String? _selectedSport;
  String? _selectedDuration;
  String  _selectedVisibility = _visibilities.first;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _totalPlayersController.dispose();
    _turfCostController.dispose();
    _customSportController.dispose();
    _customDurationController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? hint,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      hintStyle:  const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.turfGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );
  }

  DropdownButtonFormField<String> _dropdown({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> options,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: _fieldDecoration(label: label, icon: icon),
      dropdownColor: AppColors.card,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      items: options
          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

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
          'Create Match',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // ── Scrollable fields ────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const SizedBox(height: 8),

                  // 1 · Match Title
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _fieldDecoration(
                      label: 'Match Title',
                      icon: Icons.sports_soccer_rounded,
                      hint: 'e.g. Friday Night 8v8',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a match title'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // 2 · Location
                  TextFormField(
                    controller: _locationController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _fieldDecoration(
                      label: 'Location',
                      icon: Icons.location_on_rounded,
                      hint: 'e.g. Turf Arena, Block 7',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a location'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // 3 · Date
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _fieldDecoration(
                      label: 'Date',
                      icon: Icons.calendar_today_rounded,
                      hint: 'Tap to pick',
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppColors.turfGreen,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (date != null) {
                        _dateController.text =
                            '${date.day}/${date.month}/${date.year}';
                      }
                    },
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Pick a date'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // 4 · Start Time
                  TextFormField(
                    controller: _timeController,
                    readOnly: true,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _fieldDecoration(
                      label: 'Start Time',
                      icon: Icons.access_time_rounded,
                      hint: 'Tap to pick',
                    ),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppColors.turfGreen,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (!context.mounted) return;
                      if (time != null) {
                        _timeController.text = time.format(context);
                      }
                    },
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Pick a start time'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // 5 · Duration
                  _dropdown(
                    value: _selectedDuration,
                    label: 'Duration',
                    icon: Icons.hourglass_bottom_rounded,
                    options: _durations,
                    onChanged: (v) => setState(() => _selectedDuration = v),
                    validator: (v) =>
                        (v == null) ? 'Select a duration' : null,
                  ),

                  // 5b · Custom duration — slides in when "Other" selected
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: _selectedDuration == 'Other'
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: TextFormField(
                              controller: _customDurationController,
                              style: const TextStyle(
                                  color: AppColors.textPrimary),
                              decoration: _fieldDecoration(
                                label: 'Enter Custom Duration',
                                icon: Icons.timer_outlined,
                                hint: 'e.g. 45 mins, 4 hours',
                              ),
                              validator: (v) {
                                if (_selectedDuration == 'Other' &&
                                    (v == null || v.trim().isEmpty)) {
                                  return 'Please specify the duration';
                                }
                                return null;
                              },
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 16),

                  // 6 · Sport Type
                  _dropdown(
                    value: _selectedSport,
                    label: 'Sport Type',
                    icon: Icons.sports_rounded,
                    options: _sports,
                    onChanged: (v) {
                      setState(() {
                        _selectedSport = v;
                        // Auto-fill player count
                        if (v != null) {
                          _totalPlayersController.text =
                              _sportPlayerDefaults[v] ?? '';
                        }
                      });
                    },
                    validator: (v) =>
                        (v == null) ? 'Select a sport' : null,
                  ),

                  // 6b · Custom sport — slides in when "Others" selected
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: _selectedSport == 'Others'
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: TextFormField(
                              controller: _customSportController,
                              textCapitalization: TextCapitalization.words,
                              style: const TextStyle(
                                  color: AppColors.textPrimary),
                              decoration: _fieldDecoration(
                                label: 'Enter Custom Sport',
                                icon: Icons.edit_rounded,
                                hint: 'e.g. Kabaddi',
                              ),
                              validator: (v) {
                                if (_selectedSport == 'Others' &&
                                    (v == null || v.trim().isEmpty)) {
                                  return 'Please specify the sport';
                                }
                                return null;
                              },
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 16),

                  // 7 · Total Players (auto-filled, still editable)
                  TextFormField(
                    controller: _totalPlayersController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _fieldDecoration(
                      label: 'Total Players',
                      icon: Icons.group_rounded,
                      hint: 'e.g. 14',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Enter player count';
                      }
                      if (int.tryParse(v.trim()) == null) {
                        return 'Must be a number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 8 · Total Turf Cost (optional)
                  TextFormField(
                    controller: _turfCostController,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _fieldDecoration(
                      label: 'Total Turf Cost',
                      icon: Icons.currency_rupee_rounded,
                      hint: 'e.g. 2000',
                      prefixText: '₹  ',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return null; // optional
                      }
                      if (double.tryParse(v.trim()) == null) {
                        return 'Must be a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 9 · Visibility
                  _dropdown(
                    value: _selectedVisibility,
                    label: 'Match Visibility',
                    icon: Icons.visibility_rounded,
                    options: _visibilities,
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _selectedVisibility = v);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // ── Save button ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // TODO: persist match data
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Match saved!'),
                          backgroundColor: AppColors.turfGreen,
                        ),
                      );
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.turfGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Match',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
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
