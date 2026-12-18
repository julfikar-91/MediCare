import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/data/lab_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/models/lab_test_models.dart';
import 'package:dr_pro/pages/lab_test_detail_page.dart';
import 'package:dr_pro/services/location_and_dialer_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Lab Tests & Diagnostics discovery screen with category & collection filters,
/// West Bengal district awareness, Call Lab, and instant profile-based booking.
class LabTestsPage extends StatefulWidget {
  const LabTestsPage({super.key});

  @override
  State<LabTestsPage> createState() => _LabTestsPageState();
}

class _LabTestsPageState extends State<LabTestsPage> {
  final TextEditingController _searchController = TextEditingController();

  LocationInfo _selectedLocation = DoctorStore.westBengalLocations.first;
  String _selectedCategory = 'All';
  String _collectionFilter = 'All'; // All, Home Pickup, Lab Visit

  @override
  void initState() {
    super.initState();
    LabStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    LabStore.instance.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  List<LabTest> get _filteredTests {
    final String q = _searchController.text.trim().toLowerCase();
    return LabStore.demoLabTests.where((LabTest test) {
      if (_selectedCategory != 'All' && test.category != _selectedCategory) {
        return false;
      }
      if (_collectionFilter == 'Home Pickup' && !test.homeCollectionAvailable) {
        return false;
      }
      if (q.isNotEmpty) {
        final bool match =
            test.name.toLowerCase().contains(q) ||
            test.category.toLowerCase().contains(q) ||
            test.labName.toLowerCase().contains(q) ||
            test.district.toLowerCase().contains(q) ||
            test.city.toLowerCase().contains(q);
        if (!match) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> _callLab(LabTest test) async {
    final bool launched = await LocationAndDialerService.launchDialer(
      test.phoneNumber,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open device dialer for ${test.phoneNumber}.',
            ),
            backgroundColor: AppColors.darkText,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _openDetail(LabTest test) {
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) => LabTestDetailPage(test: test),
      ),
    );
  }

  Future<void> _pickDistrict() async {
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
                  'Select Diagnostic Area',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 10),
                ...DoctorStore.westBengalLocations.map((LocationInfo loc) {
                  final bool selected =
                      loc.district == _selectedLocation.district;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: selected
                          ? AppColors.primaryEmerald
                          : AppColors.lightMint,
                      child: Icon(
                        Icons.location_on_rounded,
                        color: selected
                            ? Colors.white
                            : AppColors.primaryEmerald,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      loc.displayLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(loc.fullLabel),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryEmerald,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedLocation = loc);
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

  @override
  Widget build(BuildContext context) {
    final List<LabTest> tests = _filteredTests;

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
          'Lab Tests',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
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
                      'Lab Tests & Diagnostics',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Book home sample pickup or lab visits near you.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pickDistrict,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.lightGreenGradient,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.location_on_rounded,
                              size: 20,
                              color: AppColors.primaryEmerald,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Labs near ${_selectedLocation.displayLabel}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.primaryEmerald,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search blood test, package, or lab...',
                          hintStyle: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.secondaryText,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryEmerald,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: LabStore.categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final String cat = LabStore.categories[index];
                          final bool selected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: selected,
                            selectedColor: AppColors.primaryEmerald,
                            backgroundColor: AppColors.cardBackground,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primaryEmerald
                                  : AppColors.border,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.darkText,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: <String>['All', 'Home Pickup', 'Lab Visit'].map(
                        (String mode) {
                          final bool selected = _collectionFilter == mode;
                          return FilterChip(
                            label: Text(mode),
                            selected: selected,
                            selectedColor: AppColors.lightMint,
                            side: const BorderSide(color: AppColors.border),
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primaryEmerald
                                  : AppColors.darkText,
                            ),
                            onSelected: (_) =>
                                setState(() => _collectionFilter = mode),
                          );
                        },
                      ).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${tests.length} Test${tests.length == 1 ? '' : 's'} Available',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (tests.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.lightMint,
                        child: Icon(
                          Icons.science_outlined,
                          size: 30,
                          color: AppColors.primaryEmerald,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No lab tests found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _selectedCategory = 'All';
                            _collectionFilter = 'All';
                          });
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryEmerald,
                        ),
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.builder(
                  itemCount: tests.length,
                  itemBuilder: (BuildContext context, int index) {
                    final LabTest test = tests[index];
                    final bool isBooked = LabStore.instance.isLabTestBooked(
                      test.id,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _LabTestCard(
                        test: test,
                        isBooked: isBooked,
                        onTap: () => _openDetail(test),
                        onCallLab: () => _callLab(test),
                        onBookTap: () => _openDetail(test),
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

class _LabTestCard extends StatelessWidget {
  const _LabTestCard({
    required this.test,
    required this.isBooked,
    required this.onTap,
    required this.onCallLab,
    required this.onBookTap,
  });

  final LabTest test;
  final bool isBooked;
  final VoidCallback onTap;
  final VoidCallback onCallLab;
  final VoidCallback onBookTap;

  @override
  Widget build(BuildContext context) {
    return FluidTap(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0D2B6EF2),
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
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.biotech_outlined,
                    size: 24,
                    color: AppColors.primaryEmerald,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        test.name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${test.includedTestsCount} Parameters • ${test.fastingInfo}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryEmerald,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${test.labName} • ${test.city}, ${test.district}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Reports in ${test.reportTime}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ),
                if (test.homeCollectionAvailable)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.creamBackground,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'Home Pickup',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
              ],
            ),
            const Divider(height: 20, color: AppColors.border),
            Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '₹${test.originalPrice}',
                      style: const TextStyle(
                        fontSize: 11,
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    Text(
                      '₹${test.price}',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: onCallLab,
                  icon: const Icon(Icons.call_rounded, size: 16),
                  label: const Text('Call Lab'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryEmerald,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onBookTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: isBooked
                        ? AppColors.lightMint
                        : AppColors.primaryEmerald,
                    foregroundColor: isBooked
                        ? AppColors.primaryEmerald
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isBooked ? 'Booked ✓' : 'Book Test',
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
