import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/pages/booking_confirmation_page.dart';
import 'package:dr_pro/theme/app_colors.dart';

/// Complete appointment booking form with validation, slot selection,
/// booking summary, and duplicate demo submission prevention.
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    required this.doctor,
    this.defaultPatientName = 'Julfikar',
  });

  final Doctor doctor;
  final String defaultPatientName;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  late final TextEditingController _doctorController;
  late final TextEditingController _hospitalController;
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _gender = 'Male';
  DateTime _selectedDate = DateTime.now();
  late String _selectedSlot;
  late String _consultationType;

  static const List<String> _genders = <String>['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.defaultPatientName);
    _doctorController = TextEditingController(text: widget.doctor.name);
    _hospitalController = TextEditingController(
      text: widget.doctor.hospitalName,
    );
    _selectedSlot = widget.doctor.availableSlots.first;
    _consultationType = widget.doctor.supportsInClinic ? 'In-Clinic' : 'Online';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _doctorController.dispose();
    _hospitalController.dispose();
    _symptomsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const List<String> months = <String>[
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
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitBooking() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime chosen = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    if (chosen.isBefore(today)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please select today or a future appointment date.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final String mobile = _mobileController.text.trim();
    if (DoctorStore.instance.isDuplicateBooking(
      doctorId: widget.doctor.id,
      date: chosen,
      timeSlot: _selectedSlot,
      mobile: mobile,
    )) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'A booking for this doctor, date, and slot already exists.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final String suffix = (DateTime.now().millisecondsSinceEpoch % 9000 + 1000)
        .toString();
    final AppointmentBooking booking = AppointmentBooking(
      bookingId: 'DRP-${now.year}-$suffix',
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      doctorPhone: widget.doctor.phoneNumber,
      hospitalName: widget.doctor.hospitalName,
      patientName: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _gender,
      mobile: mobile,
      email: _emailController.text.trim(),
      date: chosen,
      timeSlot: _selectedSlot,
      consultationType: _consultationType,
      symptoms: _symptomsController.text.trim(),
      notes: _notesController.text.trim(),
      consultationFee: widget.doctor.consultationFee,
    );

    DoctorStore.instance.addBooking(booking);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BookingConfirmationPage(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Doctor doc = widget.doctor;

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.darkText,
          ),
        ),
        title: const Text(
          'Book Appointment',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppColors.lightGreenGradient,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: doc.avatarColor,
                        child: Text(
                          doc.initials,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              doc.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                            ),
                            Text(
                              '${doc.speciality} • ${doc.hospitalName}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${doc.consultationFee}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: _decoration('Patient Full Name *'),
                  validator: (String? val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Patient full name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: _decoration('Age *'),
                        validator: (String? val) {
                          final int? age = int.tryParse(val?.trim() ?? '');
                          if (age == null || age < 1 || age > 120) {
                            return 'Valid age (1–120)';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _gender,
                        decoration: _decoration('Gender *'),
                        items: _genders.map((String g) {
                          return DropdownMenuItem<String>(
                            value: g,
                            child: Text(g),
                          );
                        }).toList(),
                        onChanged: (String? val) {
                          if (val != null) {
                            setState(() => _gender = val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: _decoration('Mobile Number *'),
                  validator: (String? val) {
                    final String digits = (val ?? '').replaceAll(
                      RegExp(r'[^0-9]'),
                      '',
                    );
                    if (digits.length < 10 || digits.length > 13) {
                      return 'Enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _decoration('Email Address (optional)'),
                  validator: (String? val) {
                    final String trimmed = val?.trim() ?? '';
                    if (trimmed.isNotEmpty && !trimmed.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _doctorController,
                  readOnly: true,
                  decoration: _decoration('Selected Doctor *'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hospitalController,
                  readOnly: true,
                  decoration: _decoration('Hospital / Clinic *'),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Appointment Date *',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppColors.primaryEmerald,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _formatDate(_selectedDate),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                        const Text(
                          'Change',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Available Time Slot *',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: doc.availableSlots.map((String slot) {
                    final bool selected = _selectedSlot == slot;
                    return ChoiceChip(
                      label: Text(slot),
                      selected: selected,
                      selectedColor: AppColors.primaryEmerald,
                      backgroundColor: AppColors.cardBackground,
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryEmerald
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.darkText,
                      ),
                      onSelected: (_) => setState(() => _selectedSlot = slot),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Consultation Type *',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children:
                      <String>[
                        if (doc.supportsInClinic) 'In-Clinic',
                        if (doc.supportsOnline) 'Online',
                      ].map((String type) {
                        final bool selected = _consultationType == type;
                        return ChoiceChip(
                          label: Text(type),
                          selected: selected,
                          selectedColor: AppColors.lightMint,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primaryEmerald
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? AppColors.primaryEmerald
                                : AppColors.darkText,
                          ),
                          onSelected: (_) =>
                              setState(() => _consultationType = type),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _symptomsController,
                  maxLines: 3,
                  decoration: _decoration(
                    'Describe Symptoms or Health Problem *',
                  ),
                  validator: (String? val) {
                    if (val == null || val.trim().length < 4) {
                      return 'Please describe your symptoms';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: _decoration('Additional Notes (optional)'),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Booking Summary',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${doc.name} • ${doc.hospitalName}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_formatDate(_selectedDate)} at $_selectedSlot • $_consultationType',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Consultation Fee: ₹${doc.consultationFee}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _submitBooking,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryEmerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Confirm & Book Appointment',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.cardBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primaryEmerald,
          width: 1.5,
        ),
      ),
    );
  }
}
