import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/pages/doctor_profile_page.dart';
import 'package:dr_pro/services/location_and_dialer_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';
import 'package:dr_pro/widgets/specialty_illustration.dart';

typedef DoctorVoiceListenHandler = Future<void> Function({
  required ValueChanged<String> onTranscript,
  required VoidCallback onCompleted,
  required VoidCallback onUnavailable,
});

/// Doctor Discovery & Smart Suggestions screen with automatic location detection,
/// pill search, quick filter chips, crafted specialty cards, and rich doctor cards.
class ConsultDoctorPage extends StatefulWidget {
  const ConsultDoctorPage({
    super.key,
    this.defaultPatientName = 'Julfikar',
    this.initialSpeciality,
    this.skipAutoLocationForTest = false,
    this.voiceListenOverride,
  });

  final String defaultPatientName;
  final String? initialSpeciality;
  final bool skipAutoLocationForTest;
  final DoctorVoiceListenHandler? voiceListenOverride;

  @override
  State<ConsultDoctorPage> createState() => _ConsultDoctorPageState();
}

class _ConsultDoctorPageState extends State<ConsultDoctorPage>
    with SingleTickerProviderStateMixin {
  static const Color _bgCanvas = Color(0xFFF8FAFC);
  static const Color _navyText = Color(0xFF0F172A);
  static const Color _slateText = Color(0xFF64748B);
  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _blueStroke = Color(0xFFDBEAFE);

  final TextEditingController _searchController = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  bool _isListening = false;

  LocationInfo _selectedLocation = DoctorStore.westBengalLocations.first;
  bool _isDetectingLocation = false;
  bool _locationPermissionDenied = false;
  bool _filterByLocationDistrict = false;

  String? _selectedSpeciality;
  String? _filterDistrict;
  int? _maxFee;
  int _minExperience = 0;
  double _minRating = 0;
  bool _availableTodayOnly = false;
  String _consultationMode = 'All';
  DoctorSortOption _sortOption = DoctorSortOption.recommended;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.24).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _selectedSpeciality = widget.initialSpeciality;
    DoctorStore.instance.addListener(_onStoreChanged);
    if (!widget.skipAutoLocationForTest) {
      _detectLocation();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    DoctorStore.instance.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _detectLocation() async {
    setState(() {
      _isDetectingLocation = true;
    });

    final LocationDetectionResult result =
        await LocationAndDialerService.detectDeviceLocation();

    if (!mounted) {
      return;
    }

    setState(() {
      _isDetectingLocation = false;
      if (result.status == LocationDetectionStatus.granted &&
          result.location != null) {
        _selectedLocation = result.location!;
        _locationPermissionDenied = false;
      } else {
        _locationPermissionDenied =
            result.status == LocationDetectionStatus.denied ||
            result.status == LocationDetectionStatus.serviceDisabled;
      }
    });
  }

  List<Doctor> get _filteredDoctors {
    final String query = _searchController.text.trim().toLowerCase();

    final List<Doctor> filtered = DoctorStore.demoDoctors.where((Doctor doc) {
      if (_selectedSpeciality != null &&
          doc.speciality != _selectedSpeciality) {
        return false;
      }
      if (_filterDistrict != null &&
          doc.district.toLowerCase() != _filterDistrict!.toLowerCase()) {
        return false;
      }
      if (_filterByLocationDistrict &&
          doc.district.toLowerCase() !=
              _selectedLocation.district.toLowerCase()) {
        return false;
      }
      if (_maxFee != null && doc.consultationFee > _maxFee!) {
        return false;
      }
      if (doc.experienceYears < _minExperience) {
        return false;
      }
      if (DoctorStore.instance.averageRatingForDoctor(doc) < _minRating) {
        return false;
      }
      if (_availableTodayOnly && !doc.isAvailableToday) {
        return false;
      }
      if (_consultationMode == 'Online' && !doc.supportsOnline) {
        return false;
      }
      if (_consultationMode == 'In-Clinic' && !doc.supportsInClinic) {
        return false;
      }
      if (query.isNotEmpty) {
        final bool matches =
            doc.name.toLowerCase().contains(query) ||
            doc.speciality.toLowerCase().contains(query) ||
            doc.hospitalName.toLowerCase().contains(query) ||
            doc.district.toLowerCase().contains(query) ||
            doc.city.toLowerCase().contains(query) ||
            doc.pinCode.toLowerCase().contains(query);
        if (!matches) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((Doctor a, Doctor b) {
      switch (_sortOption) {
        case DoctorSortOption.recommended:
          final int aLocal =
              a.district.toLowerCase() ==
                  _selectedLocation.district.toLowerCase()
              ? 0
              : 1;
          final int bLocal =
              b.district.toLowerCase() ==
                  _selectedLocation.district.toLowerCase()
              ? 0
              : 1;
          if (aLocal != bLocal) {
            return aLocal.compareTo(bLocal);
          }
          return DoctorStore.instance
              .averageRatingForDoctor(b)
              .compareTo(DoctorStore.instance.averageRatingForDoctor(a));
        case DoctorSortOption.nearestFirst:
          final int aCity =
              a.city.toLowerCase() == _selectedLocation.city.toLowerCase()
              ? 0
              : 1;
          final int bCity =
              b.city.toLowerCase() == _selectedLocation.city.toLowerCase()
              ? 0
              : 1;
          if (aCity != bCity) {
            return aCity.compareTo(bCity);
          }
          final int aDist =
              a.district.toLowerCase() ==
                  _selectedLocation.district.toLowerCase()
              ? 0
              : 1;
          final int bDist =
              b.district.toLowerCase() ==
                  _selectedLocation.district.toLowerCase()
              ? 0
              : 1;
          return aDist.compareTo(bDist);
        case DoctorSortOption.highestRated:
          return DoctorStore.instance
              .averageRatingForDoctor(b)
              .compareTo(DoctorStore.instance.averageRatingForDoctor(a));
        case DoctorSortOption.mostExperienced:
          return b.experienceYears.compareTo(a.experienceYears);
        case DoctorSortOption.lowestFee:
          return a.consultationFee.compareTo(b.consultationFee);
      }
    });

    return filtered;
  }

  Future<void> _handleCallNow(Doctor doctor) async {
    final bool launched = await LocationAndDialerService.launchDialer(
      doctor.phoneNumber,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open device dialer for ${doctor.phoneNumber}.',
            ),
            backgroundColor: _navyText,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _openDoctorProfile(Doctor doctor) {
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) => DoctorProfilePage(
          doctor: doctor,
          defaultPatientName: widget.defaultPatientName,
        ),
      ),
    );
  }

  void _showVoiceUnavailableFeedback() {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryEmerald,
          content: Text('Microphone permission is needed for voice search'),
        ),
      );
  }

  Future<void> _toggleVoiceSearch() async {
    HapticFeedback.selectionClick();
    if (_isListening) {
      await _stopVoiceSearch();
      return;
    }

    setState(() => _isListening = true);
    _pulseController.repeat(reverse: true);

    if (widget.voiceListenOverride != null) {
      await widget.voiceListenOverride!(
        onTranscript: (String words) {
          if (!mounted || !_isListening) {
            return;
          }
          final String trimmed = words.trim();
          if (trimmed.isNotEmpty) {
            setState(() {
              _searchController.value = TextEditingValue(
                text: trimmed,
                selection: TextSelection.collapsed(offset: trimmed.length),
              );
            });
          }
        },
        onCompleted: () {
          if (mounted) {
            _stopVoiceSearch(stopEngine: false);
          }
        },
        onUnavailable: () {
          if (mounted) {
            _stopVoiceSearch(stopEngine: false);
            _showVoiceUnavailableFeedback();
          }
        },
      );
      return;
    }

    try {
      final bool available = await _speech.initialize(
        onStatus: (String status) {
          if (!mounted) {
            return;
          }
          if (status == 'done' || status == 'notListening') {
            _stopVoiceSearch(stopEngine: false);
          }
        },
        onError: (_) {
          if (mounted) {
            _stopVoiceSearch(stopEngine: false);
          }
        },
      );

      if (!mounted || !_isListening) {
        return;
      }

      if (!available) {
        await _stopVoiceSearch(stopEngine: false);
        _showVoiceUnavailableFeedback();
        return;
      }

      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          if (!mounted) {
            return;
          }
          final String words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            setState(() {
              _searchController.value = TextEditingValue(
                text: words,
                selection: TextSelection.collapsed(offset: words.length),
              );
            });
          }
          if (result.finalResult) {
            _stopVoiceSearch(stopEngine: false);
          }
        },
        listenOptions: SpeechListenOptions(partialResults: true),
      );
    } catch (_) {
      if (mounted) {
        await _stopVoiceSearch(stopEngine: false);
        _showVoiceUnavailableFeedback();
      }
    }
  }

  Future<void> _stopVoiceSearch({bool stopEngine = true}) async {
    _pulseController.stop();
    _pulseController.reset();
    if (mounted && _isListening) {
      setState(() => _isListening = false);
    }
    if (stopEngine) {
      try {
        await _speech.stop();
      } catch (_) {
        // Safe no-op if speech engine is inactive.
      }
    }
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedSpeciality = null;
      _filterDistrict = null;
      _filterByLocationDistrict = false;
      _maxFee = null;
      _minExperience = 0;
      _minRating = 0;
      _availableTodayOnly = false;
      _consultationMode = 'All';
      _sortOption = DoctorSortOption.recommended;
    });
  }

  Future<void> _showLocationPicker() async {
    final TextEditingController customCityController = TextEditingController();
    final TextEditingController customDistrictController =
        TextEditingController();
    final TextEditingController customPinController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Select Location',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _navyText,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _detectLocation();
                      },
                      icon: const Icon(
                        Icons.my_location_rounded,
                        size: 18,
                        color: _royalBlue,
                      ),
                      label: const Text(
                        'Auto Detect',
                        style: TextStyle(
                          color: _royalBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'West Bengal Districts',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _slateText,
                  ),
                ),
                const SizedBox(height: 8),
                ...DoctorStore.westBengalLocations.map((LocationInfo loc) {
                  final bool isSelected =
                      _selectedLocation.district == loc.district &&
                      _selectedLocation.city == loc.city;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: isSelected
                          ? _royalBlue
                          : AppColors.lightMint,
                      child: Icon(
                        Icons.location_on_rounded,
                        color: isSelected ? Colors.white : _royalBlue,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      loc.displayLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _navyText,
                      ),
                    ),
                    subtitle: Text(
                      loc.fullLabel,
                      style: const TextStyle(fontSize: 12, color: _slateText),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: _royalBlue,
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedLocation = loc;
                        _locationPermissionDenied = false;
                      });
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
                const Divider(color: AppColors.border),
                const SizedBox(height: 8),
                const Text(
                  'Or Enter Custom Location',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _slateText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: customCityController,
                        decoration: const InputDecoration(
                          labelText: 'City / Town',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: customDistrictController,
                        decoration: const InputDecoration(
                          labelText: 'District',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: customPinController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'PIN Code (optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () {
                        final String district = customDistrictController.text
                            .trim();
                        final String city = customCityController.text.trim();
                        if (district.isEmpty && city.isEmpty) {
                          return;
                        }
                        setState(() {
                          _selectedLocation = LocationInfo(
                            city: city.isEmpty ? district : city,
                            district: district.isEmpty ? city : district,
                            state: 'West Bengal',
                            pinCode: customPinController.text.trim().isEmpty
                                ? null
                                : customPinController.text.trim(),
                            isAutoDetected: false,
                          );
                          _locationPermissionDenied = false;
                        });
                        Navigator.of(sheetContext).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: _royalBlue,
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    customCityController.dispose();
    customDistrictController.dispose();
    customPinController.dispose();
  }

  Future<void> _showSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Sort Doctors By',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _navyText,
                  ),
                ),
                const SizedBox(height: 10),
                ...DoctorSortOption.values.map((DoctorSortOption opt) {
                  final bool selected = _sortOption == opt;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      opt.label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? _royalBlue : _navyText,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_rounded, color: _royalBlue)
                        : null,
                    onTap: () {
                      setState(() => _sortOption = opt);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFilterSheet() async {
    String? tempDistrict = _filterDistrict;
    int? tempMaxFee = _maxFee;
    int tempMinExp = _minExperience;
    double tempMinRating = _minRating;
    bool tempTodayOnly = _availableTodayOnly;
    String tempMode = _consultationMode;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Expanded(
                            child: Text(
                              'Filter Doctors',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _navyText,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                tempDistrict = null;
                                tempMaxFee = null;
                                tempMinExp = 0;
                                tempMinRating = 0;
                                tempTodayOnly = false;
                                tempMode = 'All';
                              });
                            },
                            child: const Text('Clear All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'District',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children:
                            <String?>[
                              null,
                              'North 24 Parganas',
                              'Kolkata',
                              'South 24 Parganas',
                              'Howrah',
                              'Hooghly',
                            ].map((String? dist) {
                              return ChoiceChip(
                                label: Text(dist ?? 'All Districts'),
                                selected: tempDistrict == dist,
                                selectedColor: AppColors.lightMint,
                                onSelected: (_) {
                                  setSheetState(() => tempDistrict = dist);
                                },
                              );
                            }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Consultation Fee',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children:
                            <({String label, int? value})>[
                              (label: 'Any', value: null),
                              (label: 'Up to ₹500', value: 500),
                              (label: 'Up to ₹750', value: 750),
                              (label: 'Up to ₹1000', value: 1000),
                            ].map((opt) {
                              return ChoiceChip(
                                label: Text(opt.label),
                                selected: tempMaxFee == opt.value,
                                selectedColor: AppColors.lightMint,
                                onSelected: (_) {
                                  setSheetState(() => tempMaxFee = opt.value);
                                },
                              );
                            }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Experience & Rating',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: <int>[0, 10, 15].map((int exp) {
                          return ChoiceChip(
                            label: Text(exp == 0 ? 'Any Exp' : '$exp+ yrs'),
                            selected: tempMinExp == exp,
                            selectedColor: AppColors.lightMint,
                            onSelected: (_) {
                              setSheetState(() => tempMinExp = exp);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: <double>[0, 4.7, 4.8].map((double r) {
                          return ChoiceChip(
                            label: Text(r == 0 ? 'Any Rating' : '$r★ & up'),
                            selected: tempMinRating == r,
                            selectedColor: AppColors.lightMint,
                            onSelected: (_) {
                              setSheetState(() => tempMinRating = r);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Available Today Only',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        value: tempTodayOnly,
                        activeThumbColor: _royalBlue,
                        onChanged: (bool val) {
                          setSheetState(() => tempTodayOnly = val);
                        },
                      ),
                      const Text(
                        'Consultation Mode',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: <String>['All', 'In-Clinic', 'Online'].map((
                          String mode,
                        ) {
                          return ChoiceChip(
                            label: Text(mode),
                            selected: tempMode == mode,
                            selectedColor: AppColors.lightMint,
                            onSelected: (_) {
                              setSheetState(() => tempMode = mode);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              _filterDistrict = tempDistrict;
                              _maxFee = tempMaxFee;
                              _minExperience = tempMinExp;
                              _minRating = tempMinRating;
                              _availableTodayOnly = tempTodayOnly;
                              _consultationMode = tempMode;
                            });
                            Navigator.of(sheetContext).pop();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _royalBlue,
                          ),
                          child: const Text('Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _specialtyIconColor(String name) {
    switch (name) {
      case 'Cardiologist':
        return const Color(0xFFEF4444);
      case 'Dermatologist':
        return const Color(0xFF0EA5E9);
      case 'Pediatrician':
        return const Color(0xFFF59E0B);
      case 'Neurologist':
        return const Color(0xFF8B5CF6);
      default:
        return _royalBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Doctor> doctors = _filteredDoctors;

    return Scaffold(
      backgroundColor: _bgCanvas,
      appBar: AppBar(
        backgroundColor: _bgCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: _navyText,
          ),
        ),
        titleSpacing: 0,
        title: const Text(
          'Consult Doctor',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: _navyText,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: _showLocationPicker,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: _royalBlue,
                    ),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 132),
                      child: Text(
                        _selectedLocation.district,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _navyText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Find the Right Doctor',
                      style: TextStyle(
                        fontSize: 24,
                        letterSpacing: -0.5,
                        fontWeight: FontWeight.w800,
                        color: _navyText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Book appointments with trusted doctors near you',
                      style: TextStyle(fontSize: 13.5, color: _slateText),
                    ),
                    const SizedBox(height: 14),

                    // Elevation-free Location Card with subtle blue-tinted stroke
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _showLocationPicker,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _blueStroke, width: 1.2),
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                size: 19,
                                color: _royalBlue,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _isDetectingLocation
                                        ? 'Detecting your current location...'
                                        : 'Doctors near ${_selectedLocation.displayLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: _navyText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _locationPermissionDenied
                                        ? 'Permission denied • Tap to select district'
                                        : _selectedLocation.fullLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: _slateText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: _slateText,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Pill-shaped Search Input
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: _isListening
                            ? const Color(0xFFF0FDF4)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _isListening
                              ? AppColors.successGreen
                              : AppColors.border,
                          width: _isListening ? 1.5 : 1.0,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: _isListening
                              ? 'Listening... Speak now'
                              : 'Search doctor, specialty or hospital...',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            fontWeight: _isListening
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: _isListening
                                ? AppColors.successGreen
                                : _slateText,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: _isListening
                                ? AppColors.successGreen
                                : _slateText,
                            size: 21,
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              if (_searchController.text.isNotEmpty)
                                IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              Container(
                                width: 1,
                                height: 22,
                                color: AppColors.border,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _toggleVoiceSearch,
                                  child: Tooltip(
                                    message: _isListening
                                        ? 'Stop listening'
                                        : 'Voice Search',
                                    child: SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: <Widget>[
                                          if (_isListening)
                                            ScaleTransition(
                                              scale: _pulseScale,
                                              child: Container(
                                                width: 34,
                                                height: 34,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: AppColors.successGreen
                                                      .withValues(alpha: 0.22),
                                                ),
                                              ),
                                            ),
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: _isListening
                                                  ? AppColors.successGreen
                                                  : Colors.transparent,
                                            ),
                                            child: Icon(
                                              _isListening
                                                  ? Icons.mic_rounded
                                                  : Icons.mic_none_rounded,
                                              color: _isListening
                                                  ? Colors.white
                                                  : _slateText,
                                              size: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Horizontal Filter Row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _QuickFilterChip(
                            icon: Icons.tune_rounded,
                            label: 'Filters',
                            selected:
                                _filterDistrict != null ||
                                _maxFee != null ||
                                _minExperience > 0 ||
                                _consultationMode != 'All',
                            onTap: _showFilterSheet,
                          ),
                          const SizedBox(width: 8),
                          _QuickFilterChip(
                            label: _sortOption.label,
                            trailingIcon: Icons.keyboard_arrow_down_rounded,
                            selected:
                                _sortOption != DoctorSortOption.recommended,
                            onTap: _showSortSheet,
                          ),
                          const SizedBox(width: 8),
                          _QuickFilterChip(
                            label: 'Top Rated',
                            selected: _minRating >= 4.8,
                            onTap: () => setState(() {
                              _minRating = _minRating >= 4.8 ? 0 : 4.8;
                            }),
                          ),
                          const SizedBox(width: 8),
                          _QuickFilterChip(
                            label: 'Available Today',
                            selected: _availableTodayOnly,
                            onTap: () => setState(() {
                              _availableTodayOnly = !_availableTodayOnly;
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Specialties Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text(
                          'Specialties',
                          style: TextStyle(
                            fontSize: 16,
                            letterSpacing: -0.2,
                            fontWeight: FontWeight.w700,
                            color: _navyText,
                          ),
                        ),
                        InkWell(
                          onTap: () =>
                              setState(() => _selectedSpeciality = null),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              'See All',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _royalBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Specialties Horizontal Row
                    SizedBox(
                      height: 94,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: DoctorStore.specialities.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (BuildContext context, int index) {
                          if (index == 0) {
                            final bool selected = _selectedSpeciality == null;
                            return _SpecialityCard(
                              label: 'All',
                              icon: Icons.grid_view_rounded,
                              iconColor: _royalBlue,
                              selected: selected,
                              onTap: () =>
                                  setState(() => _selectedSpeciality = null),
                            );
                          }
                          final SpecialityCategory cat =
                              DoctorStore.specialities[index - 1];
                          final bool selected = _selectedSpeciality == cat.name;
                          return _SpecialityCard(
                            label: cat.name,
                            icon: cat.icon,
                            iconColor: _specialtyIconColor(cat.name),
                            selected: selected,
                            onTap: () => setState(() {
                              _selectedSpeciality = selected ? null : cat.name;
                            }),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Doctor Listing Header + Sort By
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Text(
                                '${doctors.length} Doctor${doctors.length == 1 ? '' : 's'} Available in ',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: _navyText,
                                ),
                              ),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    _selectedLocation.district,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _navyText,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _showSortSheet,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Text(
                                  'Sort by: ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _slateText,
                                  ),
                                ),
                                Text(
                                  _sortOption.label,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _royalBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (doctors.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.lightMint,
                        child: Icon(
                          Icons.search_off_rounded,
                          size: 32,
                          color: _royalBlue,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'No doctors found',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _navyText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Try changing your search query, specialty, or selected district.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: _slateText),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _resetFilters,
                        style: FilledButton.styleFrom(
                          backgroundColor: _royalBlue,
                        ),
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverList.builder(
                  itemCount: doctors.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Doctor doc = doctors[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _DoctorCard(
                        doctor: doc,
                        rating: DoctorStore.instance.averageRatingForDoctor(
                          doc,
                        ),
                        reviewCount: DoctorStore.instance.reviewCountForDoctor(
                          doc,
                        ),
                        isBooked: DoctorStore.instance.isDoctorBooked(doc.id),
                        onTap: () => _openDoctorProfile(doc),
                        onCallNow: () => _handleCallNow(doc),
                        onBookNow: () => _openDoctorProfile(doc),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: 15,
                color: selected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF0F172A),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF0F172A),
              ),
            ),
            if (trailingIcon != null) ...<Widget>[
              const SizedBox(width: 3),
              Icon(
                trailingIcon,
                size: 16,
                color: selected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF64748B),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpecialityCard extends StatelessWidget {
  const _SpecialityCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FluidTap(
      onTap: onTap,
      pressedScale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 92,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
            width: selected ? 1.4 : 1,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x080F172A),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SpecialtyIllustration(specialty: label, size: 42),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.rating,
    required this.reviewCount,
    required this.onTap,
    required this.onCallNow,
    required this.onBookNow,
    this.isBooked = false,
  });

  final Doctor doctor;
  final double rating;
  final int reviewCount;
  final VoidCallback onTap;
  final VoidCallback onCallNow;
  final VoidCallback onBookNow;
  final bool isBooked;

  @override
  Widget build(BuildContext context) {
    final bool hasPortrait = doctor.id == 'doc_1';

    return FluidTap(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: doctor.avatarColor,
                      backgroundImage: hasPortrait
                          ? const AssetImage('assets/images/dr_anirban.png')
                          : null,
                      child: hasPortrait
                          ? null
                          : Text(
                              doctor.initials,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    if (doctor.isAvailableToday)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              doctor.name,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.star_rounded,
                                  size: 13,
                                  color: Color(0xFFD97706),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '$rating ($reviewCount)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${doctor.speciality} • ${doctor.experienceYears} yrs exp',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doctor.qualifications,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.local_hospital_outlined,
                  size: 15,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${doctor.hospitalName} • ${doctor.city}, ${doctor.district}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: doctor.isAvailableToday
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.access_time_rounded,
                          size: 13.5,
                          color: doctor.isAvailableToday
                              ? const Color(0xFF047857)
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            doctor.isAvailableToday
                                ? 'Available Today • ${doctor.nextAvailableSlot}'
                                : 'Next: ${doctor.nextAvailableSlot}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: doctor.isAvailableToday
                                  ? const Color(0xFF047857)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$reviewCount reviews',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const Divider(height: 22, color: Color(0xFFE2E8F0)),
            Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Consultation Fee',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    Text(
                      '₹${doctor.consultationFee}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: onCallNow,
                  icon: const Icon(
                    Icons.call_outlined,
                    size: 16,
                    color: Color(0xFF1D4ED8),
                  ),
                  label: const Text('Call Now'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F172A),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onBookNow,
                  style: FilledButton.styleFrom(
                    backgroundColor: isBooked
                        ? const Color(0xFFEFF6FF)
                        : const Color(0xFF1D4ED8),
                    foregroundColor: isBooked
                        ? const Color(0xFF1D4ED8)
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    isBooked ? 'Booked ✓' : 'Book Now',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
