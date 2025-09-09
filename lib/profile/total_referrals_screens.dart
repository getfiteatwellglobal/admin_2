import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TotalReferralsScreens extends StatefulWidget {
  const TotalReferralsScreens({super.key});

  @override
  State<TotalReferralsScreens> createState() => _TotalReferralsScreensState();
}

class _TotalReferralsScreensState extends State<TotalReferralsScreens> {
  List<Map<String, dynamic>> referredUsers = [];
  bool isLoading = true;
  
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchReferredUsers();
  }
  
  Future<void> fetchReferredUsers() async{
    try{
      final currentUser = FirebaseAuth.instance.currentUser;
      if(currentUser != null){
        final snapshot = await FirebaseFirestore.instance.collection('users').where('referredBy', isEqualTo: currentUser.uid).get();
        final users = snapshot.docs.map((doc){
          final data = doc.data();
          return {
            'name': '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}',
            'email': data['email'] ?? ''
          };
        }).toList();
        
        setState(() {
          referredUsers = users;
          isLoading = false;
        });
      }
    } catch(e){
      print('Error fetching users ${e.toString()}');
      setState(() {
        isLoading = false;
      });
    } 
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Total Referrals'),
        centerTitle: true,
      ),
      body: isLoading 
          ? Center(child: CircularProgressIndicator(),)
          : referredUsers.isEmpty 
          ? Center(child: Text('No referrals found'),) 
          : Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
            Text('Total Referrals: ${referredUsers.length}',style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
            const SizedBox(height: 16,),
            Expanded(
              child: ListView.builder(
                itemCount: referredUsers.length,
                  itemBuilder: (context, index) {
                    final user = referredUsers[index];
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        title: Text(user['name']),
                        subtitle: Text(user['email']),
                      ),
                    );
                  },),
            )
                    ],
                  ),
          ),
    );
  }
}
