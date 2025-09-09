import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/profile/product_details_screen.dart';
import 'package:gitfit_admin/profile/product_list_screen.dart';
import 'package:gitfit_admin/profile/restaurants_details.screen.dart';
import 'package:provider/provider.dart';

import '../presentation/super_admin/meals_data/meal_provider.dart';
import '../utils/colors.dart';
import 'coin_purches_screen.dart';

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
  String? _mode;
  List<Map<String, dynamic>> _restaurants = [];

  /// Fetch data from firebase
  Future<void> _fetchUserData() async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(_user.uid).get();
      if (userDoc.exists) {
        setState(() {
          _totalCoins = userDoc.get('total_coins') ?? 0;
        });
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _user = _auth.currentUser!;
    // _fetchUserData();
    loadRestaurants();
  }

  Future<void> loadRestaurants() async {
    final restaurants = await Provider.of<MealProvider>(context, listen: false)
        .fetchRestaurants();
    setState(() {
      _restaurants = restaurants;
    });
  }

  @override
  Widget build(BuildContext context) {
    // final List<ProductList> product = [
    //   ProductList(name: 'User 1', profileImage: 'assets/gr.jpeg'),
    //   ProductList(name: 'User 2', profileImage: 'assets/ci.jpeg'),
    // ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Rewards"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Column(
                  //   children: [
                  //     Lottie.asset('assets/deposit.json', width: 80, height: 80),
                  //     Text(
                  //       'Deposit',
                  //     ),
                  //   ],
                  // ),
                  // Column(
                  //   children: [
                  //     Image.asset('assets/redeem.jpeg', width: 80, height: 80),
                  //     Text(
                  //       'Redeem',
                  //     ),
                  //   ],
                  // ),

                  // Column(
                  //   children: [
                  //     Lottie.asset('assets/reward.json',
                  //         width: 80, height: 80, fit: BoxFit.cover),
                  //     Text(
                  //       'Earn Reward',
                  //     ),
                  //   ],
                  // ),
                ],
              ),
              // const SizedBox(height: 20),
              // Container(
              //   padding: const EdgeInsets.all(10),
              //   decoration: BoxDecoration(
              //     // color: Colors.grey.withOpacity(.3),
              //     borderRadius: BorderRadius.circular(10),
              //     border: Border.all(
              //         color:
              //             Colors.grey.withOpacity(.3)), // Add grey border here
              //   ),
              //   child: Column(
              //     children: [
              //       Row(
              //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //         children: [
              //           Row(
              //             children: [
              //               Image.asset(
              //                 'assets/coin.jpeg',
              //                 width: 30,
              //                 height: 30,
              //                 fit: BoxFit.cover,
              //               ),
              //               SizedBox(width: 5),
              //               Text(
              //                 '$_totalCoins coins',
              //                 style:
              //                     TextStyle(color: Colors.black, fontSize: 18),
              //               ),
              //             ],
              //           ),
              //           ElevatedButton(
              //             style: ElevatedButton.styleFrom(
              //                 foregroundColor: Colors.white,
              //                 backgroundColor:
              //                     AppColors.primaryColor.withOpacity(0.8)),
              //             onPressed: () {
              //               Navigator.push(
              //                   context,
              //                   MaterialPageRoute(
              //                       builder: (context) =>
              //                           CoinPurchaseScreen()));
              //             },
              //             child: Text(
              //               'Purchase Coins',
              //               style: TextStyle(
              //                   color: AppColors.whiteColor,
              //                   fontWeight: FontWeight.bold,
              //                   fontSize: 16),
              //             ),
              //           ),
              //         ],
              //       ),
              //       Row(
              //         children: [
              //           const Spacer(),
              //         ],
              //       ),
              //     ],
              //   ),
              // ),
              // const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Featured Rewards',
                    style: TextStyle(fontSize: 18),
                  ),
                  // CountdownTimer(),
                ],
              ),
              const SizedBox(height: 15),
              // Gift Cards
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Container(
                      width: 200,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: Color(0xffDAB200),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Amazon',
                                      style: TextStyle(color: Colors.white)),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Text('Gift Card',
                                      style: TextStyle(color: Colors.white)),
                                ],
                              ),
                              Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('\$5',
                                      style: TextStyle(color: Colors.white)),
                                  Text('Credit',
                                      style: TextStyle(color: Colors.white)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 200,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Gym Pass",
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            height: 08,
                          ),
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '',
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Text('Digital Pass',
                                      style: TextStyle(color: Colors.white)),
                                ],
                              ),
                              Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  // Text('\$5',
                                  //     style: TextStyle(color: Colors.white)),
                                  // Text('Credit',
                                  // style: TextStyle(color: Colors.white)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 200,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 45, 116, 4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Groceries',
                                      style: TextStyle(color: Colors.white)),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Text('Gift Card',
                                      style: TextStyle(color: Colors.white)),
                                ],
                              ),
                              Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('\$5',
                                      style: TextStyle(color: Colors.white)),
                                  Text('Credit',
                                      style: TextStyle(color: Colors.white)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Gift Cards Over
              const SizedBox(height: 20),

              Text(
                'Find Service Near You',
                style: TextStyle(fontSize: 18),
              ),

              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Restaurant'),
                    selected: _mode == 'restaurant',
                    onSelected: (_) => setState(() {
                      _mode = 'restaurant';
                    }),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  ChoiceChip(
                    label: const Text('Spa'),
                    selected: _mode == 'spa',
                    onSelected: (_) => setState(() {
                      _mode = 'spa';
                    }),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  ChoiceChip(
                    label: const Text('Gym'),
                    selected: _mode == 'gym',
                    onSelected: (_) => setState(() {
                      _mode = 'gym';
                    }),
                  ),
                ],
              ),

              _mode == 'restaurant'
                  ? _buildRestaurantsList()
                  : const SizedBox(
                      height: 30,
                      child: Center(
                        child: Text('No Data Found..'),
                      ),
                    ),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ProductListScreen()),
                  );
                },
                child: Text(
                  'Order Meal',
                  style: TextStyle(
                    color: Color(0xff6D31ED),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 05),
              SizedBox(
                height: 200, // Adjust height as needed
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('products')
                      .limit(6) // Fetch only 2 products
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                          child: Text('No products available.'));
                    }

                    var products = snapshot.data!.docs;

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        var data =
                            products[index].data() as Map<String, dynamic>;
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  product: data,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: MediaQuery.of(context).size.width * .44,
                            margin: const EdgeInsets.symmetric(horizontal: 8.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.grey,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Product Image
                                Container(
                                  height: 120,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: DecorationImage(
                                      image: NetworkImage(
                                        data['image'] ??
                                            'https://via.placeholder.com/150', // Default image URL
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8.0),
                                // Product Name
                                Text(
                                  data['name'] ?? 'No Name',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4.0),
                                // Product Price
                                Text(
                                  '\$${data['price']?.toString() ?? '0.00'}',
                                  style: const TextStyle(
                                    color: Colors.green,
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
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      // floatingActionButton: TextButton(
      //   onPressed: () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(builder: (context) => ProductListScreen()),
      //     );
      //   },
      //   child: Text(
      //     'View All',
      //     style: TextStyle(
      //       color: Color(0xff6D31ED),
      //       fontWeight: FontWeight.bold,
      //       fontSize: 16,
      //     ),
      //   ),
      // ),
    );
  }

  Widget _buildCategoryItem(
      BuildContext context, String imageUrl, String label, String route) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: 5),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildRestaurantsList() {
    return SizedBox(
      height: 300,
      child: ListView.builder(
        itemCount: _restaurants.length,
        itemBuilder: (context, index) {
          final restaurants = _restaurants[index];
          return GestureDetector(
            onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantsDetailsScreen(restaurantId: restaurants['id'])));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurants['Name'] ?? 'No Name',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        restaurants['Address'] ?? 'No Address',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        restaurants['Email'] ?? 'No Email',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        restaurants['Phone'] ?? 'No Phone',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
