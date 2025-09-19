import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:gitfit_admin/presentation/super_admin/coupons/restaurant_create_coupon_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/groups/group_detail_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/meals_data/add_new_meals.dart';
import 'package:gitfit_admin/presentation/super_admin/meals_data/meal_list_screen.dart';
import 'package:intl/intl.dart';

class DisplayData extends StatefulWidget {
  const DisplayData({Key? key}) : super(key: key);

  @override
  State<DisplayData> createState() => _DisplayDataState();
}

class _DisplayDataState extends State<DisplayData> {
  String? _selectedCategory;
  String _searchQuery = '';
  int _currentPage = 0;
  final int _itemsPerPage = 10;

  final _hHeaderCtrl = ScrollController();
  final _hBodyCtrl = ScrollController();
  final _hFooterCtrl = ScrollController();

  final _vCtrl = ScrollController();

  final _focusNode = FocusNode();
  bool _shiftDown = false;

  bool _isSyncingH = false;

  static const double _tableWidth = 1800;

  static const _headerStyle = TextStyle(
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontSize: 12,
    letterSpacing: 0.2,
  );

  static const _cellStyle = TextStyle(
    color: Colors.black,
    fontSize: 13,
    height: 1.2,
  );

  @override
  void initState() {
    super.initState();
    RawKeyboard.instance.addListener(_handleRawKey);
    _hHeaderCtrl.addListener(() => _syncHorizontal(from: _hHeaderCtrl));
    _hBodyCtrl.addListener(() => _syncHorizontal(from: _hBodyCtrl));
    _hFooterCtrl.addListener(() => _syncHorizontal(from: _hFooterCtrl));
  }

  void _handleRawKey(RawKeyEvent e) {
    final isDown = e is RawKeyDownEvent;
    final isUp = e is RawKeyUpEvent;
    if (isDown && e.isShiftPressed) {
      if (!_shiftDown) setState(() => _shiftDown = true);
    } else if (isUp && !e.isShiftPressed) {
      if (_shiftDown) setState(() => _shiftDown = false);
    }
  }

  void _syncHorizontal({required ScrollController from}) {
    if (_isSyncingH) return;
    _isSyncingH = true;
    final off = from.hasClients ? from.offset : 0.0;

    void _jump(ScrollController c) {
      if (identical(c, from)) return;
      if (!c.hasClients) return;
      final max = c.position.maxScrollExtent;
      c.jumpTo(off.clamp(0.0, max));
    }

    _jump(_hHeaderCtrl);
    _jump(_hBodyCtrl);
    _jump(_hFooterCtrl);

    _isSyncingH = false;
  }

  Widget _wrapHorizontalWheel({
    required ScrollController controller,
    required Widget child,
  }) {
    return Listener(
      onPointerSignal: (ps) {
        if (ps is PointerScrollEvent && controller.hasClients) {
          double delta = ps.scrollDelta.dx;
          if (delta == 0 && _shiftDown) {
            delta = ps.scrollDelta.dy;
          }

          if (delta != 0) {
            final target = (controller.offset + delta)
                .clamp(0.0, controller.position.maxScrollExtent);
            controller.jumpTo(target);
          }
        }
      },
      child: child,
    );
  }

  @override
  void dispose() {
    RawKeyboard.instance.removeListener(_handleRawKey);

    _hHeaderCtrl.dispose();
    _hBodyCtrl.dispose();
    _hFooterCtrl.dispose();
    _vCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Widget _headerCell(String label,
      {double? width,
        bool expanded = false,
        TextAlign align = TextAlign.left}) {
    final text = Text(label.toUpperCase(),
        style: _headerStyle, textAlign: align, overflow: TextOverflow.ellipsis);
    if (expanded) return Expanded(child: text);
    if (width != null) return SizedBox(width: width, child: text);
    return Expanded(child: text);
  }

  Widget _bodyCell(Widget child,
      {double? width,
        bool expanded = false,
        TextAlign align = TextAlign.left}) {
    final content = DefaultTextStyle.merge(
      style: _cellStyle,
      child: Align(
        alignment: align == TextAlign.right
            ? Alignment.centerRight
            : (align == TextAlign.center
            ? Alignment.center
            : Alignment.centerLeft),
        child: child,
      ),
    );
    if (expanded) return Expanded(child: content);
    if (width != null) return SizedBox(width: width, child: content);
    return Expanded(child: content);
  }

  Future<void> _handleGroupButtonPressed(BuildContext context, DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    final excelDocId = doc.id;

    if (data.containsKey('groupId') && (data['groupId'] ?? '').toString().isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group already exists for this data')),
      );
      return;
    }

    final edited = await showDialog<Map<String, dynamic>?>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final nameCtrl = TextEditingController(text: data['Name']?.toString() ?? '');
        final descCtrl = TextEditingController(text: data['note']?.toString() ?? '');
        final latCtrl = TextEditingController(text: (data['Latitude'] ?? data['latitude'])?.toString() ?? '');
        final lngCtrl = TextEditingController(text: (data['Longitude'] ?? data['longitude'])?.toString() ?? '');
        final schoolCtrl = TextEditingController(text: data['schoolName']?.toString() ?? '');
        String selectedCategory = data['category']?.toString() ?? '';
        String privacy = 'public';
        if (data['privacy'] != null) privacy = data['privacy'].toString();

        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Create Group - Details'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Group Name
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Group Name'),
                  ),
                  const SizedBox(height: 8),

                  // Description
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),

                  // Category (free text - you can replace with Dropdown if you have categories list)
                  TextField(
                    readOnly: true,
                    controller: TextEditingController(text: selectedCategory, ),
                    decoration: const InputDecoration(labelText: 'Category'),
                    onChanged: (v) => setState(() => selectedCategory = v),
                  ),

                  const SizedBox(height: 8),

                  // Latitude & Longitude
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: latCtrl,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Latitude'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: lngCtrl,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Longitude'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // School name shown only if category == 'School'
                  if (selectedCategory.toLowerCase() == 'school' ||
                      selectedCategory.toLowerCase() == 'schools')
                    TextField(
                      controller: schoolCtrl,
                      decoration: const InputDecoration(labelText: 'School Name'),
                    ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop(null); // cancelled
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  // Validate at least name
                  if (nameCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Please enter a group name')),
                    );
                    return;
                  }

                  // Build map of edited values and return it
                  Navigator.of(ctx).pop(<String, dynamic>{
                    'groupName': nameCtrl.text.trim(),
                    'description': descCtrl.text.trim(),
                    'category': selectedCategory.trim(),
                    'privacy': privacy,
                    'groupImage': data['groupImage'] ?? data['ImageUrl'] ?? '',
                    'latitude': latCtrl.text.trim().isEmpty ? null : double.tryParse(latCtrl.text.trim()),
                    'longitude': lngCtrl.text.trim().isEmpty ? null : double.tryParse(lngCtrl.text.trim()),
                    'schoolName': schoolCtrl.text.trim(),
                  });
                },
                child: const Text('Create'),
              ),
            ],
          );
        });
      },
    );
    if (edited == null) return;

    // Proceed to create group with edited data
    final scaffold = ScaffoldMessenger.of(context);
    try {
      scaffold.showSnackBar(const SnackBar(content: Text('Creating group...')));

      final currentUser = FirebaseAuth.instance.currentUser;
      final adminId = currentUser?.uid ?? 'admin_unknown';

      final groupData = <String, dynamic>{
        'groupName': edited['groupName'] ?? (data['Name'] ?? 'Unnamed Group'),
        'description': edited['description'] ?? (data['note'] ?? ''),
        'category': edited['category'] ?? (data['category'] ?? ''),
        'groupImage': edited['groupImage'] ?? data['groupImage'] ?? data['ImageUrl'] ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'privacy': edited['privacy'] ?? 'public',
        'adminId': adminId,
        'latitude': edited['latitude'] ?? (data['Latitude'] ?? data['latitude']),
        'longitude': edited['longitude'] ?? (data['Longitude'] ?? data['longitude']),
        'memberCount': 1,
        'venueId': excelDocId,
        'venueSnapshot': {
          'name': data['Name'] ?? '',
          'email': data['Email'] ?? '',
          'phone': data['Phone'] ?? '',
        },
        // include schoolName when applicable
        if ((edited['category'] ?? '').toString().toLowerCase() == 'school')
          'schoolName': edited['schoolName'] ?? data['schoolName'] ?? '',
      };

      final groupRef = await FirebaseFirestore.instance.collection('groups').add(groupData);

      await groupRef.update({'id': groupRef.id});

      await FirebaseFirestore.instance.collection('excel_data').doc(excelDocId).update({
        'groupId': groupRef.id,
        'groupCreatedAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('groups')
          .doc(groupRef.id)
          .collection('joinedUsers')
          .doc(adminId)
          .set({
        'userName': currentUser?.displayName ?? 'Admin',
        'email': currentUser?.email ?? '',
        'joinedAt': FieldValue.serverTimestamp(),
        'userId': adminId,
        'role': 'admin',
        'groupId': groupRef.id,
      });

      scaffold.showSnackBar(const SnackBar(content: Text('Group created successfully')));

    } catch (e, st) {
      debugPrint('Error creating group from excel_data: $e\n$st');
      scaffold.showSnackBar(SnackBar(content: Text('Failed to create group: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Venue Management'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Search by name or email',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                          _currentPage = 0;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    // Category Dropdown
                    Row(
                      children: [
                        const Text('Category:',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 16),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('categories')
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              );
                            }
                            final categoryList = snapshot.data!.docs
                                .map((doc) =>
                            (doc.data() as Map<String, dynamic>)[
                            'categoryName'] as String)
                                .toList();
                            return DropdownButton<String?>(
                              value: _selectedCategory,
                              hint: const Text('All'),
                              underline: const SizedBox(),
                              items: [
                                const DropdownMenuItem<String?>(
                                    value: null, child: Text('All')),
                                ...categoryList.map((cat) =>
                                    DropdownMenuItem<String?>(
                                        value: cat, child: Text(cat))),
                              ],
                              onChanged: (value) => setState(() {
                                _selectedCategory = value;
                                _currentPage = 0;
                              }),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Table + pagination
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('excel_data')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final filteredDocs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final category = data['category']?.toString() ?? '';
                    if (_selectedCategory != null &&
                        category != _selectedCategory) return false;

                    if (_searchQuery.isNotEmpty) {
                      final name =
                      (data['Name'] ?? '').toString().toLowerCase();
                      final email =
                      (data['Email'] ?? '').toString().toLowerCase();
                      if (!name.contains(_searchQuery) &&
                          !email.contains(_searchQuery)) return false;
                    }
                    return true;
                  }).toList();

                  final totalPages =
                  (filteredDocs.length / _itemsPerPage).ceil();
                  final startIndex = _currentPage * _itemsPerPage;
                  final endIndex = (startIndex + _itemsPerPage)
                      .clamp(0, filteredDocs.length);
                  final paginatedDocs =
                  filteredDocs.sublist(startIndex, endIndex);

                  return ScrollConfiguration(
                    behavior:
                    const ScrollBehavior().copyWith(overscroll: false),
                    child: Focus(
                      focusNode: _focusNode,
                      autofocus: true,
                      child: Shortcuts(
                        shortcuts: <LogicalKeySet, Intent>{
                          LogicalKeySet(LogicalKeyboardKey.arrowLeft):
                          const ScrollIntent(direction: AxisDirection.left),
                          LogicalKeySet(LogicalKeyboardKey.arrowRight):
                          const ScrollIntent(
                              direction: AxisDirection.right),
                          LogicalKeySet(LogicalKeyboardKey.pageUp):
                          const ScrollIntent(direction: AxisDirection.left),
                          LogicalKeySet(LogicalKeyboardKey.pageDown):
                          const ScrollIntent(
                              direction: AxisDirection.right),
                          LogicalKeySet(LogicalKeyboardKey.home):
                          const ScrollIntent(direction: AxisDirection.up),
                          LogicalKeySet(LogicalKeyboardKey.end):
                          const ScrollIntent(direction: AxisDirection.down),
                        },
                        child: Actions(
                          actions: <Type, Action<Intent>>{
                            ScrollIntent: CallbackAction<ScrollIntent>(
                              onInvoke: (intent) {
                                const step = 220.0;
                                double t = _hBodyCtrl.hasClients
                                    ? _hBodyCtrl.offset
                                    : 0.0;
                                if (intent.direction == AxisDirection.left) {
                                  t -= step;
                                }
                                if (intent.direction == AxisDirection.right) {
                                  t += step;
                                }
                                if (intent.direction == AxisDirection.up) {
                                  t = 0;
                                }
                                if (intent.direction == AxisDirection.down &&
                                    _hBodyCtrl.hasClients) {
                                  t = _hBodyCtrl.position.maxScrollExtent;
                                }
                                if (_hBodyCtrl.hasClients) {
                                  _hBodyCtrl.animateTo(
                                    t.clamp(0.0,
                                        _hBodyCtrl.position.maxScrollExtent),
                                    duration:
                                    const Duration(milliseconds: 150),
                                    curve: Curves.easeOut,
                                  );
                                }
                                return null;
                              },
                            ),
                          },

                          // >>> MAIN VERTICAL LAYOUT
                          child: Column(
                            children: [
                              // HEADER (horizontal)
                              _wrapHorizontalWheel(
                                controller: _hHeaderCtrl,
                                child: SingleChildScrollView(
                                  controller: _hHeaderCtrl,
                                  scrollDirection: Axis.horizontal,
                                  child: Container(
                                    width: _tableWidth,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        _headerCell('Name', expanded: true),
                                        _headerCell('Email', expanded: true),
                                        _headerCell('Phone', expanded: true),
                                        _headerCell('Address',
                                            expanded: true),
                                        _headerCell('Department',
                                            expanded: true),
                                        _headerCell('Student Count',
                                            expanded: true),
                                        _headerCell('Latitude',
                                            expanded: true),
                                        _headerCell('Longitude',
                                            expanded: true),
                                        _headerCell('Category',
                                            expanded: true),
                                        _headerCell('Admin Note',
                                            expanded: true),
                                        _headerCell('Uploaded At',
                                            expanded: true),
                                        _headerCell('Actions',
                                            expanded: true, align: TextAlign.center),
                                        _headerCell('Meals', expanded: true, align: TextAlign.center),
                                        _headerCell('Coupons',
                                            expanded: true, align: TextAlign.center),
                                        _headerCell('Groups',
                                            expanded: true, align: TextAlign.center),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // BODY (fills remaining height) inside a horizontal scroller
                              Expanded(
                                child: _wrapHorizontalWheel(
                                  controller: _hBodyCtrl,
                                  child: Scrollbar(
                                    controller: _hBodyCtrl,
                                    thumbVisibility: false,
                                    child: SingleChildScrollView(
                                      controller: _hBodyCtrl,
                                      scrollDirection: Axis.horizontal,
                                      child: Container(
                                        width: _tableWidth,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                          BorderRadius.circular(12),
                                          border: Border.all(
                                              color: Colors.black12),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Scrollbar(
                                          controller: _vCtrl,
                                          thumbVisibility: true,
                                          child: ListView.separated(
                                            controller: _vCtrl,
                                            padding: EdgeInsets.zero,
                                            itemCount: paginatedDocs.length,
                                            primary: false,
                                            physics:
                                            const ClampingScrollPhysics(),
                                            separatorBuilder: (_, __) =>
                                            const Divider(
                                                height: 1,
                                                color: Colors.black12),
                                            itemBuilder: (context, index) {
                                              final doc =
                                              paginatedDocs[index];
                                              final data = doc.data()
                                              as Map<String, dynamic>;
                                              final uploadedAt =
                                              data['uploadedAt'];
                                              final formattedDate =
                                              uploadedAt is Timestamp
                                                  ? DateFormat.yMMMd()
                                                  .add_jm()
                                                  .format(uploadedAt
                                                  .toDate())
                                                  : 'N/A';
                                              final rowBg = index.isEven
                                                  ? Colors.white
                                                  : const Color(0xFFF7F7F7);

                                              return Material(
                                                color: rowBg,
                                                child: InkWell(
                                                  hoverColor: Colors.black
                                                      .withOpacity(0.035),
                                                  onTap: () => showEditDialog(
                                                      context, doc),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 14,
                                                        vertical: 10),
                                                    child: Row(
                                                      children: [
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Name'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Email'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Phone'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Address'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Department'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                          Center(
                                                            child: Text(
                                                                '${data['Student Count'] ?? '-'}'),
                                                          ),
                                                          expanded: true,
                                                        ),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Latitude'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['Longitude'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['category'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                '${data['note'] ?? '-'}'),
                                                            expanded: true),
                                                        _bodyCell(
                                                            Text(
                                                                formattedDate),
                                                            expanded: true),

                                                        // Actions
                                                        _bodyCell(
                                                          Center(
                                                            child: Row(
                                                              mainAxisSize:
                                                              MainAxisSize
                                                                  .min,
                                                              children: [
                                                                IconButton(
                                                                  tooltip:
                                                                  'Edit Info',
                                                                  icon: const Icon(
                                                                      Icons
                                                                          .edit,
                                                                      color: Colors
                                                                          .blueAccent),
                                                                  onPressed: () =>
                                                                      showEditDialog(
                                                                          context,
                                                                          doc),
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                if (data.containsKey(
                                                                    'emailSentAt'))
                                                                  Row(
                                                                    mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                    children: [
                                                                      const Icon(
                                                                          Icons
                                                                              .check_circle,
                                                                          color:
                                                                          Colors.green),
                                                                      const SizedBox(
                                                                          width:
                                                                          4),
                                                                      Text(
                                                                        'Sent',
                                                                        style: const TextStyle(
                                                                            fontSize:
                                                                            11),
                                                                      ),
                                                                    ],
                                                                  )
                                                                else
                                                                  IconButton(
                                                                    tooltip:
                                                                    'Send Email',
                                                                    icon: const Icon(
                                                                        Icons
                                                                            .email),
                                                                    onPressed:
                                                                        () async {
                                                                      await FirebaseFirestore
                                                                          .instance
                                                                          .collection(
                                                                          'excel_data')
                                                                          .doc(doc
                                                                          .id)
                                                                          .update({
                                                                        'emailSentAt':
                                                                        Timestamp.now()
                                                                      });
                                                                      if (mounted) {
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          const SnackBar(
                                                                              content: Text('Email sent successfully')),
                                                                        );
                                                                      }
                                                                      setState(
                                                                              () {});
                                                                    },
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                          expanded: true,
                                                          align:
                                                          TextAlign.center,
                                                        ),

                                                        // Meals
                                                        _bodyCell(
                                                          Center(
                                                            child: IconButton(
                                                              onPressed: data[
                                                              'category'] ==
                                                                  'Restaurants'
                                                                  ? () => Navigator
                                                                  .push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (_) => MealListScreen(
                                                                      restaurantId: doc.id),
                                                                ),
                                                              )
                                                                  : null,
                                                              icon: const Icon(Icons
                                                                  .restaurant_menu),
                                                              color: data['category'] ==
                                                                  'Restaurants'
                                                                  ? Colors.black
                                                                  : Colors
                                                                  .transparent,
                                                            ),
                                                          ),
                                                          expanded: true,
                                                          align:
                                                          TextAlign.center,
                                                        ),

                                                        // Coupons
                                                        _bodyCell(
                                                          Center(
                                                            child: IconButton(
                                                              onPressed: data[
                                                              'category'] ==
                                                                  'Restaurants'
                                                                  ? () => Navigator
                                                                  .push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (_) => RestaurantCreateCouponScreen(
                                                                      restaurantId: doc.id),
                                                                ),
                                                              )
                                                                  : null,
                                                              icon: const Icon(
                                                                  Icons
                                                                      .local_offer),
                                                              color: data['category'] ==
                                                                  'Restaurants'
                                                                  ? Colors.black
                                                                  : Colors
                                                                  .transparent,
                                                            ),
                                                          ),
                                                          expanded: true,
                                                          align:
                                                          TextAlign.center,
                                                        ),

                                                        // Group
                                                        _bodyCell(
                                                          Center(
                                                            child: IconButton(
                                                              onPressed: (){
                                                                _handleGroupButtonPressed(context, doc);
                                                              },
                                                              icon: const Icon(Icons.groups),color:  Colors.black,
                                                            ),
                                                          ),
                                                          expanded: true,
                                                          align:
                                                          TextAlign.center,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                              Icons.chevron_left),
                                          onPressed: _currentPage > 0
                                              ? () => setState(
                                                  () => _currentPage--)
                                              : null,
                                        ),
                                        Text(
                                          'Page ${_currentPage + 1} of ${totalPages == 0 ? 1 : totalPages}',
                                          style: const TextStyle(
                                              fontWeight:
                                              FontWeight.w600),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                              Icons.chevron_right),
                                          onPressed: _currentPage <
                                              totalPages - 1
                                              ? () => setState(
                                                  () => _currentPage++)
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                      'Showing ${paginatedDocs.length} of ${filteredDocs.length} items'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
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

  void showEditDialog(BuildContext context, QueryDocumentSnapshot doc) {
    final data = Map<String, dynamic>.from(doc.data() as Map);

    final _nameController = TextEditingController(text: data['Name']);
    final _emailController = TextEditingController(text: data['Email']);
    final _phoneController = TextEditingController(text: data['Phone']);
    final _addressController = TextEditingController(text: data['Address']);
    final _departmentController =
        TextEditingController(text: data['Department']);
    final _studentCountController =
        TextEditingController(text: data['Student Count']);
    final _latitudeController = TextEditingController(text: data['Latitude']);
    final _longitudeController = TextEditingController(text: data['Longitude']);
    final _categoryController = TextEditingController(text: data['category']);
    final _noteController = TextEditingController(text: data['note']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text("Edit Venue Info",
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Wrap(
                runSpacing: 12,
                spacing: 20,
                children: [
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                          labelText: 'Name', border: OutlineInputBorder()),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                          labelText: 'Email', border: OutlineInputBorder()),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                          labelText: 'Phone', border: OutlineInputBorder()),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                          labelText: 'Address', border: OutlineInputBorder()),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _departmentController,
                      decoration: const InputDecoration(
                          labelText: 'Department',
                          border: OutlineInputBorder()),
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _studentCountController,
                      decoration: const InputDecoration(
                          labelText: 'Student Count',
                          border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _latitudeController,
                      decoration: const InputDecoration(
                          labelText: 'Latitude', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _longitudeController,
                      decoration: const InputDecoration(
                          labelText: 'Longitude', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextField(
                      controller: _categoryController,
                      decoration: const InputDecoration(
                          labelText: 'Category', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Admin Note',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('excel_data')
                  .doc(doc.id)
                  .update({
                'Name': _nameController.text.trim(),
                'Email': _emailController.text.trim(),
                'Phone': _phoneController.text.trim(),
                'Address': _addressController.text.trim(),
                'Department': _departmentController.text.trim(),
                'Student Count': _studentCountController.text.trim(),
                'Latitude': _latitudeController.text.trim(),
                'Longitude': _longitudeController.text.trim(),
                'category': _categoryController.text.trim(),
                'note': _noteController.text.trim(),
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Updated successfully')),
              );

              setState(() {}); // Refresh table view
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}
