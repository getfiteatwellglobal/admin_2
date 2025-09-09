import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ViewAllMemberScreens extends StatefulWidget {
  final String groupId;
  final String groupName;
  final String groupImage;

  const ViewAllMemberScreens({super.key, required this.groupId, required this.groupName, required this.groupImage});

  @override
  State<ViewAllMemberScreens> createState() => _ViewAllMemberScreensState();
}

class _ViewAllMemberScreensState extends State<ViewAllMemberScreens> {
  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            widget.groupImage.isNotEmpty
                ? CircleAvatar(
              child: Image.network(widget.groupImage),
            )
                : CircleAvatar(
              child: Icon(Icons.group),
            ),
            SizedBox(
              width: 20,
            ),
            Text('Group Members'),
          ],
        ),
        backgroundColor: Colors.white,
        actions: [IconButton(onPressed: () {}, icon: Icon(Icons.share))],
        centerTitle: true,
        bottom: PreferredSize(
            preferredSize: Size(MediaQuery.of(context).size.width, 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black),
                    gapPadding: 2
                  ),
                  prefixIcon: Icon(Icons.search,color: Colors.black,),
                  label: Text('Search Members'),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.black),
                    gapPadding: 2
                  ),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.black),
                    gapPadding: 2
                  )
                ),
              )
            ),
        ),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('groups')
            .doc(widget.groupId)
            .collection('joinedUsers')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return CircularProgressIndicator();
          final users = snapshot.data!.docs;
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index].data();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(Icons.person),),
                    title: Text(user['userName'],style: TextStyle(fontSize: 16),),
                    trailing: Icon(Icons.arrow_forward_ios_sharp),
                  ),
                ),
              );
            },
          );
        },
      )
      ,
    );
  }
}
