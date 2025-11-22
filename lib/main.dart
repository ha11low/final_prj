import 'dart:io';
import 'package:flutter/material.dart';


// wazzuP, i removed aLl my commentS and instead wrote theM down somewherE
//so thaTs why maybe U wont C them here

// i tried my best lel




void main() {
  runApp(ScoutingApp());
}

class ScoutingApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Tabs(),
    );
  }
}

class Tabs extends StatefulWidget {
  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> {
  int navbarIndex = 0;

  final navbarNames = ['Match Data', 'Extra'];

  final tabAGridLabels = [
    'Scored Oven',
    'Missed Oven',
    'Scored Delivery',
    'Missed Delivery',
    'Scored Assembly',
    'Missed Assembly',
    'Penalties',
    'Scored Throw',
  ];

  late final List<TextEditingController> textControllers;
  final TextEditingController teamNameController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    textControllers = List.generate(tabAGridLabels.length, (_) => TextEditingController());
  }

  @override
  void dispose() {
    for (var c in textControllers) {
      c.dispose();
    }
    teamNameController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void clearAllFields() {
    teamNameController.clear();
    notesController.clear();
    for (var c in textControllers) {
      c.clear();
    }
    setState(() {});
  }

  OutlineInputBorder yellowBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.yellowAccent, width: 2),
    );
  }

  OutlineInputBorder grayBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey, width: 2),
    );
  }

  Future<void> exportToNotes() async {
    String data = 'Team Name: ${teamNameController.text}\n\n';
    for (int i = 0; i < tabAGridLabels.length; i++) {
      data += '${tabAGridLabels[i]}: ${textControllers[i].text}\n';
    }
    data += '\nNotes:\n${notesController.text}\n';

    String appleScript = '''
    tell application 'Notes'
        tell account 'iCloud'
            make new note at folder 'Notes' with properties {name:'Scout Data', body:"${data.replaceAll('', '\\')}'}
        end tell
    end tell
    ''';

    await Process.run('osascript', ['-e', appleScript]);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Successfully exported')),
    );
  }

  late final pages = [
    SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: teamNameController,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Team Name',
              hintStyle: TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.yellowAccent, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.yellowAccent, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.yellowAccent, width: 2),
              ),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellowAccent,
            ),
            onPressed: clearAllFields,
            child: Text(
              'Clear Data',
              style: TextStyle(color: Colors.black),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.greenAccent,
            ),
            onPressed: exportToNotes,
            child: Text(
              'Export',
              style: TextStyle(color: Colors.black),
            ),
          ),
          SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 2,
            ),
            itemCount: tabAGridLabels.length,
            itemBuilder: (context, i) {
              return Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.yellowAccent, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tabAGridLabels[i],
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: textControllers[i],
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Info',
                        hintStyle: TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.white10,
                        border: grayBorder(),
                        enabledBorder: grayBorder(),
                        focusedBorder: grayBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 30),
          TextField(
            controller: notesController,
            minLines: 3,
            maxLines: 8,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Notes',
              hintStyle: TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white10,
              border: yellowBorder(),
              enabledBorder: yellowBorder(),
              focusedBorder: yellowBorder(),
            ),
          ),
        ],
      ),
    ),
    Center(
      child: Text(
        'About the developer:',
        style: TextStyle(color: Colors.white, fontSize: 24),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(
        index: navbarIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: navbarIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => navbarIndex = i),
        items: [
          for (final name in navbarNames)
            BottomNavigationBarItem(icon: Icon(Icons.circle), label: name),
        ],
      ),
    );
  }
}