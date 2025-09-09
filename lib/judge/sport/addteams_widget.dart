import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/material.dart';

import '../selectcontact/selectcontact.dart';

class TeamManagementWidget extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onTeamsUpdated;

  const TeamManagementWidget({super.key, required this.onTeamsUpdated});
  @override
  _TeamManagementWidgetState createState() => _TeamManagementWidgetState();
}

class _TeamManagementWidgetState extends State<TeamManagementWidget> {
  final TextEditingController _teamNameController = TextEditingController();
  List<Map<String, dynamic>> teams = [];
  List<Contact> selectedReferees = [];

  // Function to open the contact selection screen
  Future<void> _openSelectreferescreen(int teamIndex) async {
    final List<Contact>? contacts = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Selectcontactscreen()),
    );

    if (contacts != null) {
      setState(() {
        teams[teamIndex]['players'].addAll(contacts.map((contact) {
          return contact.structuredName!.displayName ?? 'No Name';
        }).toList());
      });
    }
  }

  void _addTeam() {
    String teamName = _teamNameController.text.trim();
    if (teamName.isNotEmpty) {
      setState(() {
        teams.add({
          'teamName': teamName,
          'players': [],
          'isExpanded': false, // Track if the ExpansionTile is expanded
        });
      });
      _teamNameController.clear();
    }
  }

  void _removeTeam(int teamIndex) {
    setState(() {
      teams.removeAt(teamIndex);
    });
  }

  void _removePlayer(int teamIndex, int playerIndex) {
    setState(() {
      teams[teamIndex]['players'].removeAt(playerIndex);
    });
  }

  void _toggleExpansion(int teamIndex) {
    setState(() {
      teams[teamIndex]['isExpanded'] = !teams[teamIndex]['isExpanded'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Add Team Section
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextFormField(
                  controller: _teamNameController,
                  decoration: InputDecoration(
                    labelText: "Team Name",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.group, color: Colors.black),
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _addTeam,
                  child: Text(
                    "Add Team",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),

        // Display Teams and Players
        Expanded(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: teams.length,
            itemBuilder: (context, teamIndex) {
              var team = teams[teamIndex];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8),
                elevation: 4,
                child: ExpansionTile(
                  leading: Icon(Icons.group, color: Colors.black),
                  title: Text(
                    team['teamName'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // subtitle: Text("Add Players"),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeTeam(teamIndex),
                  ),
                  initiallyExpanded: true, // Set initial expansion state
                  onExpansionChanged: (isExpanded) {
                    _toggleExpansion(teamIndex); // Update expansion state
                  },
                  children: [
                    // Add Players from Contacts
                    ElevatedButton(
                      onPressed: () => _openSelectreferescreen(teamIndex),
                      child: Text(
                        "Add Players from Contacts",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding:
                            EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                    ),
                    SizedBox(height: 10),

                    // Display Players
                    if (team['players'].isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "No players added yet.",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else
                      ...team['players'].map<Widget>((player) {
                        int playerIndex = team['players'].indexOf(player);
                        return ListTile(
                          leading: Icon(Icons.person, color: Colors.blue[700]),
                          title: Text(player),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _removePlayer(teamIndex, playerIndex),
                          ),
                        );
                      }).toList(),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
