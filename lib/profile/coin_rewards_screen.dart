import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/profile/product_details_screen.dart';
import 'package:gitfit_admin/profile/product_list_screen.dart';
import 'package:gitfit_admin/profile/restaurants_details.screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../presentation/super_admin/meals_data/meal_provider.dart';
import 'coin_purches_screen.dart';

// ─── Theme constants ───────────────────────────────────────────────────────────
const Color _kBlue = Color(0xFF2563EB);
const Color _kGold = Color(0xFFDAB200);
const Color _kBg = Color(0xFFF3F4F6);

class CoinRewardsScreen extends StatefulWidget {
  const CoinRewardsScreen({super.key});

  @override
  State<CoinRewardsScreen> createState() => _CoinRewardsScreenState();
}

class _CoinRewardsScreenState extends State<CoinRewardsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late User _user;
  int _totalCoins = 0;
  String? _serviceMode;
  String _selectedCategory = 'All';
  List<Map<String, dynamic>> _restaurants = [];

  // ─── Static reward data ──────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> _featuredCards = [
    {
      'title': 'Amazon',
      'subtitle': 'Gift Card',
      'value': '\$5 Credit',
      'coins': 500,
      'color': Color(0xFFDAB200),
      'icon': Icons.card_giftcard,
    },
    {
      'title': 'Gym Pass',
      'subtitle': 'Digital Pass',
      'value': '1 Month',
      'coins': 200,
      'color': Color(0xFF111827),
      'icon': Icons.fitness_center,
    },
    {
      'title': 'Groceries',
      'subtitle': 'Gift Card',
      'value': '\$5 Credit',
      'coins': 400,
      'color': Color(0xFF2D7404),
      'icon': Icons.local_grocery_store,
    },
    {
      'title': 'Spa Session',
      'subtitle': 'Wellness',
      'value': '60 min',
      'coins': 750,
      'color': Color(0xFF9333EA),
      'icon': Icons.spa,
    },
  ];

  static const List<Map<String, dynamic>> _catalogRewards = [
    {
      'title': 'Massage Therapy (1 Hr)',
      'desc': '60-min session at partner spas',
      'coins': 500,
      'price': 75,
      'icon': Icons.self_improvement,
      'color': Color(0xFF9333EA),
      'category': 'Wellness',
    },
    {
      'title': 'Personal Training',
      'desc': '3 sessions with a certified trainer',
      'coins': 750,
      'price': 120,
      'icon': Icons.fitness_center,
      'color': Color(0xFF2563EB),
      'category': 'Fitness',
    },
    {
      'title': 'Teeth Whitening',
      'desc': 'Professional whitening session',
      'coins': 400,
      'price': 60,
      'icon': Icons.medical_services,
      'color': Color(0xFF0EA5E9),
      'category': 'Health',
    },
    {
      'title': 'Gym Free Trial',
      'desc': '1-month membership at partner gyms',
      'coins': 200,
      'price': 30,
      'icon': Icons.sports_gymnastics,
      'color': Color(0xFF16A34A),
      'category': 'Fitness',
    },
  ];

  static const List<String> _categories = [
    'All',
    'Wellness',
    'Fitness',
    'Health',
  ];

  // ─── Data fetching ───────────────────────────────────────────────────────────
  Future<void> _fetchUserData() async {
    try {
      final userDoc =
          await _firestore.collection('users').doc(_user.uid).get();
      if (userDoc.exists) {
        setState(() {
          _totalCoins = userDoc.get('total_coins') ?? 0;
        });
      }
    } catch (e) {
      debugPrint('Error fetching user data: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _user = _auth.currentUser!;
    _fetchUserData();
    loadRestaurants();
  }

  Future<void> loadRestaurants() async {
    final restaurants = await Provider.of<MealProvider>(context, listen: false)
        .fetchRestaurants();
    setState(() {
      _restaurants = restaurants;
    });
  }

  // ─── Redeem flow ─────────────────────────────────────────────────────────────
  void _openRedeemSheet(Map<String, dynamic> reward) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RedeemBottomSheet(
        reward: reward,
        totalCoins: _totalCoins,
        onConfirmCoins: () {
          final int cost = reward['coins'] as int;
          Navigator.pop(context);
          if (_totalCoins >= cost) {
            setState(() => _totalCoins -= cost);
            _showSuccessDialog(reward);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Not enough coins. Purchase more to redeem.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        onPurchase: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CoinPurchaseScreen()),
          );
        },
      ),
    );
  }

  void _showSuccessDialog(Map<String, dynamic> reward) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF22C55E), size: 44),
              ),
              const SizedBox(height: 16),
              Text('Reward Success!',
                  style: GoogleFonts.inter(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('Coupon Generated!',
                  style: GoogleFonts.inter(
                      fontSize: 15, color: Colors.grey[600])),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: _kBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'Claimed: ${reward['title']}',
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Use in your 'My Coupons' section.",
                      style: GoogleFonts.inter(
                          fontSize: 12, color: Colors.grey[500]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text('VIEW MY COUPONS',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        title: Text('Reward Hub',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Featured Rewards ──────────────────────────────────────
                  _sectionHeader('Featured Rewards'),
                  const SizedBox(height: 12),
                  _buildFeaturedCards(),
                  const SizedBox(height: 28),

                  // ── Reward Catalog ────────────────────────────────────────
                  _sectionHeader('Reward Catalog'),
                  const SizedBox(height: 12),
                  _buildCategoryChips(),
                  const SizedBox(height: 12),
                  _buildCatalog(),
                  const SizedBox(height: 28),

                  // ── Services ──────────────────────────────────────────────
                  _sectionHeader('Find Service Near You'),
                  const SizedBox(height: 12),
                  _buildServiceChips(),
                  const SizedBox(height: 12),
                  if (_serviceMode == 'restaurant') _buildRestaurantsList(),
                  if (_serviceMode != null && _serviceMode != 'restaurant')
                    _buildComingSoon(),
                  const SizedBox(height: 28),

                  // ── Order a Meal ──────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _sectionHeader('Order a Meal'),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProductListScreen()),
                        ),
                        child: Text('View All',
                            style: GoogleFonts.inter(
                                color: _kBlue, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildProductsRow(),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Balance card ────────────────────────────────────────────────────────────
  Widget _buildBalanceCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _kBlue.withOpacity(0.38),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome back,',
                        style: GoogleFonts.inter(
                            color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(
                      _user.displayName ??
                          _user.email?.split('@').first ??
                          'User',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withOpacity(0.2),
                backgroundImage: _user.photoURL != null
                    ? NetworkImage(_user.photoURL!)
                    : null,
                child: _user.photoURL == null
                    ? const Icon(Icons.person, color: Colors.white, size: 22)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on,
                        color: Color(0xFFFFD700), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      '$_totalCoins COINS',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _kBlue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  elevation: 0,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CoinPurchaseScreen()),
                ),
                child: Text('+ Buy Coins',
                    style:
                        GoogleFonts.inter(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Section header ──────────────────────────────────────────────────────────
  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
          fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
    );
  }

  // ─── Featured horizontal cards ───────────────────────────────────────────────
  Widget _buildFeaturedCards() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: _featuredCards.map((card) {
          return GestureDetector(
            onTap: () => _openRedeemSheet(card),
            child: Container(
              width: 155,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: card['color'] as Color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (card['color'] as Color).withOpacity(0.32),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(card['icon'] as IconData,
                      color: Colors.white.withOpacity(0.85), size: 28),
                  const SizedBox(height: 14),
                  Text(card['title'] as String,
                      style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                  const SizedBox(height: 3),
                  Text(card['subtitle'] as String,
                      style: GoogleFonts.inter(
                          color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text(card['value'] as String,
                      style: GoogleFonts.inter(
                          color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 12),
                  _coinBadge(card['coins'] as int),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _coinBadge(int coins) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on,
              color: Color(0xFFFFD700), size: 12),
          const SizedBox(width: 3),
          Text('$coins',
              style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ─── Category chips ──────────────────────────────────────────────────────────
  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          final selected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? Colors.black : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                    color: selected
                        ? Colors.black
                        : Colors.grey.shade300),
              ),
              child: Text(
                cat,
                style: GoogleFonts.inter(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Reward catalog list ─────────────────────────────────────────────────────
  Widget _buildCatalog() {
    final filtered = _selectedCategory == 'All'
        ? _catalogRewards
        : _catalogRewards
            .where((r) => r['category'] == _selectedCategory)
            .toList();

    if (filtered.isEmpty) {
      return _buildComingSoon();
    }

    return Column(
      children: filtered.map((reward) {
        return GestureDetector(
          onTap: () => _openRedeemSheet(reward),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: (reward['color'] as Color).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(reward['icon'] as IconData,
                      color: reward['color'] as Color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reward['title'] as String,
                        style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        reward['desc'] as String,
                        style: GoogleFonts.inter(
                            fontSize: 11, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.monetization_on,
                              color: _kGold, size: 13),
                          const SizedBox(width: 3),
                          Text(
                            '${reward['coins']} COINS',
                            style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _openRedeemSheet(reward),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    elevation: 0,
                    textStyle: GoogleFonts.inter(
                        fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  child: const Text('CLAIM'),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Service chips ───────────────────────────────────────────────────────────
  Widget _buildServiceChips() {
    return Wrap(
      spacing: 8,
      children: [
        _serviceChip('restaurant', 'Restaurant', Icons.restaurant),
        _serviceChip('spa', 'Spa', Icons.spa),
        _serviceChip('gym', 'Gym', Icons.fitness_center),
      ],
    );
  }

  Widget _serviceChip(String value, String label, IconData icon) {
    final selected = _serviceMode == value;
    return GestureDetector(
      onTap: () =>
          setState(() => _serviceMode = _serviceMode == value ? null : value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border:
              Border.all(color: selected ? Colors.black : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 15,
                color: selected ? Colors.white : Colors.black87),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.inter(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                )),
          ],
        ),
      ),
    );
  }

  // ─── Coming soon placeholder ─────────────────────────────────────────────────
  Widget _buildComingSoon() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.construction_rounded,
              color: Colors.grey[350], size: 36),
          const SizedBox(height: 8),
          Text('Coming Soon',
              style: GoogleFonts.inter(
                  color: Colors.grey[500], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ─── Products horizontal list ────────────────────────────────────────────────
  Widget _buildProductsRow() {
    return SizedBox(
      height: 180,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .limit(6)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: GoogleFonts.inter(color: Colors.grey)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
                child: Text('No products available.',
                    style: GoogleFonts.inter(color: Colors.grey)));
          }

          final products = snapshot.data!.docs;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final data =
                  products[index].data() as Map<String, dynamic>;
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(product: data)),
                ),
                child: Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(14)),
                        child: Image.network(
                          data['image'] ??
                              'https://via.placeholder.com/150',
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 100,
                            color: Colors.grey[200],
                            child: const Icon(Icons.fastfood,
                                color: Colors.grey),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['name'] ?? 'No Name',
                              style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '\$${data['price']?.toString() ?? '0.00'}',
                              style: GoogleFonts.inter(
                                  color: Colors.green[600],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ─── Restaurants list ─────────────────────────────────────────────────────────
  Widget _buildRestaurantsList() {
    return SizedBox(
      height: 340,
      child: ListView.builder(
        itemCount: _restaurants.length,
        itemBuilder: (context, index) {
          final restaurant = _restaurants[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RestaurantsDetailsScreen(
                    restaurantId: restaurant['id']),
              ),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.restaurant,
                        color: Colors.orange, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          restaurant['Name'] ?? 'No Name',
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          restaurant['Address'] ?? 'No Address',
                          style: GoogleFonts.inter(
                              color: Colors.grey[600], fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          restaurant['Phone'] ?? '',
                          style: GoogleFonts.inter(
                              color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: Colors.grey, size: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Redeem Bottom Sheet ───────────────────────────────────────────────────────
class _RedeemBottomSheet extends StatelessWidget {
  final Map<String, dynamic> reward;
  final int totalCoins;
  final VoidCallback onConfirmCoins;
  final VoidCallback onPurchase;

  const _RedeemBottomSheet({
    required this.reward,
    required this.totalCoins,
    required this.onConfirmCoins,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    final int cost = reward['coins'] as int;
    final int remaining = totalCoins - cost;
    final bool canAfford = totalCoins >= cost;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('Reward Details',
                style: GoogleFonts.inter(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              reward['title'] as String,
              style: GoogleFonts.inter(
                  color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 20),

            // Details box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _kBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _row('Item:', reward['title'] as String),
                  const SizedBox(height: 10),
                  _row('Cost:', '$cost COINS'),
                  const SizedBox(height: 10),
                  _row('Current Balance:', '$totalCoins COINS'),
                  const Divider(height: 20),
                  _row(
                    'Remaining:',
                    canAfford ? '$remaining COINS' : 'Insufficient',
                    valueColor: canAfford ? Colors.green[700] : Colors.red,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Confirm redemption
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canAfford ? onConfirmCoins : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kBlue,
                  disabledBackgroundColor: Colors.grey[300],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on,
                        color: Color(0xFFFFD700), size: 18),
                    const SizedBox(width: 8),
                    Text('CONFIRM REDEMPTION',
                        style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Purchase with credit card
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onPurchase,
                icon: const Icon(Icons.credit_card, size: 18),
                label: Text(
                  'PURCHASE (\$${reward['price']})',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                color: Colors.grey[600], fontSize: 13)),
        Text(value,
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: valueColor ?? Colors.black87)),
      ],
    );
  }
}
