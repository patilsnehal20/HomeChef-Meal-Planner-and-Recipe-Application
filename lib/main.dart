import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:homechef/recipe_detail_screen.dart';
import 'package:homechef/recipe_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'home_page.dart';
import 'login.dart';
import 'meal_planner_screen.dart';

/// 🔥 NEW IMPORTS FOR FCM
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';

const _kPrimary    = Color(0xFF55AD9B);
const _kSecondary  = Color(0xFF95D2B3);
const _kLight      = Color(0xFFD8EFD3);
const _kBackground = Color(0xFFF1F8E8);

/// 🔥 BACKGROUND HANDLER (REQUIRED FOR CLOSED APP NOTIFICATIONS)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background notification: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  /// 🔥 ENABLE BACKGROUND NOTIFICATIONS
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  /// 🔥 REQUEST PERMISSION + SAVE TOKEN
  Future<void> setupFCM() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    /// request notification permission
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    /// get device token
    String? token = await messaging.getToken();
    print("FCM TOKEN: $token");

    /// save token to firestore (if logged in)
    if (FirebaseAuth.instance.currentUser != null) {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .set({"fcmToken": token}, SetOptions(merge: true));
    }

    /// receive notification when app is open
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Foreground notification: ${message.notification?.title}");
    });
  }

  @override
  Widget build(BuildContext context) {
    /// initialize FCM
    setupFCM();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _kPrimary),
        scaffoldBackgroundColor: _kBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: _kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _kPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _kPrimary, width: 2),
          ),
        ),
      ),
      home: LoginScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  final String username;
  MainScreen({required this.username});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  late final List<Widget> screens = [
    HomePage(username: widget.username),
    RecipeScreen(),
    AllRecipesScreen(),
    MealPlannerScreen(),
  ];

  void openChatbot() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: _kBackground,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ChatbotScreen(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],

      /// CHATBOT FLOATING BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: openChatbot,
        backgroundColor: _kPrimary,
        elevation: 4,
        child: Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: _kPrimary.withOpacity(0.12),
              blurRadius: 12,
              offset: Offset(0, -3),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: _kPrimary,
          unselectedItemColor: Colors.grey[400],
          selectedLabelStyle:
              TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle: TextStyle(fontSize: 11),
          elevation: 0,
          onTap: (index) {
            setState(() => currentIndex = index);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu_outlined),
              activeIcon: Icon(Icons.restaurant_menu),
              label: "Recipes",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book),
              label: "All Recipes",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: "Meal Planner",
            ),
          ],
        ),
      ),
    );
  }
}

// ================= RECIPES SCREEN =================
class RecipeScreen extends StatefulWidget {
  @override
  _RecipeScreenState createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  List recipes = [];
  List selectedIngredients = [];

  List<Map<String, String>> allIngredients = [
    {"name": "rice",   "image": "assets/images/rice.png"},
    {"name": "carrot", "image": "assets/images/carrot.png"},
    {"name": "beans",  "image": "assets/images/beans.png"},
    {"name": "paneer", "image": "assets/images/paneer(1).png"},
    {"name": "butter", "image": "assets/images/butter.png"},
    {"name": "tomato", "image": "assets/images/tomato.png"},
    {"name": "egg",    "image": "assets/images/egg.png"},
    {"name": "oil",    "image": "assets/images/oil.png"},
  ];

  Future<void> fetchRecipes() async {
    var snapshot =
        await FirebaseFirestore.instance.collection('recipes').get();
    var filtered = snapshot.docs.where((doc) {
      var data = doc.data();
      List ingredients = data['ingredients'];
      List<String> ingredientList =
          ingredients.map((e) => e.toString().toLowerCase()).toList();
      return selectedIngredients.every((selected) {
        return ingredientList.any((item) => item.contains(selected));
      });
    }).map((doc) => doc.data()).toList();

    setState(() => recipes = filtered);
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _kLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: _kPrimary),
          SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: _kPrimary,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBackground,
      appBar: AppBar(
        title: Text("HomeChef",
            style:
                TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _kPrimary,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Select Ingredients",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4332),
              ),
            ),

            SizedBox(height: 12),

            // 🔥 INGREDIENT GRID
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: allIngredients.map((item) {
                String name = item['name']!;
                String image = item['image']!;
                bool isSelected = selectedIngredients.contains(name);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        selectedIngredients.remove(name);
                      } else {
                        selectedIngredients.add(name);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    width: 80,
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? _kSecondary : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            isSelected ? _kPrimary : Colors.grey.shade200,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Image.asset(image, height: 40),
                        SizedBox(height: 5),
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Color(0xFF1B4332)
                                : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: fetchRecipes,
                icon: Icon(Icons.search, size: 18),
                label: Text(
                  "Generate Recipes",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
              ),
            ),

            SizedBox(height: 14),

            // 🔥 RECIPE CARDS
            Expanded(
              child: recipes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_menu,
                              size: 56, color: _kSecondary),
                          SizedBox(height: 12),
                          Text(
                            "Select ingredients to find recipes",
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: recipes.length,
                      itemBuilder: (context, index) {
                        var recipe = recipes[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RecipeDetailScreen(
                                  recipe: Map<String, dynamic>.from(recipe),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: _kPrimary.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // IMAGE
                                ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(18)),
                                  child: Image.network(
                                    recipe['image'],
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 160,
                                      color: _kLight,
                                      child: Icon(Icons.restaurant_menu,
                                          color: _kPrimary, size: 40),
                                    ),
                                  ),
                                ),

                                Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        recipe['name'],
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1B4332),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        children: [
                                          _infoChip(Icons.timer,
                                              "${recipe['cookingTime']} min"),
                                          _infoChip(Icons.bar_chart,
                                              recipe['difficulty']),
                                          _infoChip(
                                              Icons.local_fire_department,
                                              "${recipe['calories']} kcal"),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
}

// ================= CHATBOT SCREEN =================
class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  TextEditingController controller = TextEditingController();
  List<Map<String, String>> messages = [];

  static const String apiKey = "AIzaSyD9bwTFRPbUCg318JnFBxBVd4CUv4slkk";

  Future<String> getBotResponse(String userMessage) async {
    try {
      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": userMessage}
              ]
            }
          ]
        }),
      );

      print(response.body);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data["candidates"][0]["content"]["parts"][0]["text"];
      } else {
        return getFallbackResponse(userMessage);
      }
    } catch (e) {
      return getFallbackResponse(userMessage);
    }
  }

  String getFallbackResponse(String userMessage) {
    List<String> fallbackReplies = [
      "Hmm, interesting question! What do you think about it?",
      "That's something worth thinking about 🤔",
      "I'd say it depends, but what's your take?",
      "Can you tell me more about that?",
      "That's a good one! Let's explore it together.",
      "I'm not completely sure, but it sounds interesting!",
    ];
    fallbackReplies.shuffle();
    return fallbackReplies.first;
  }

  void sendMessage() async {
    String userText = controller.text;
    if (userText.isEmpty) return;

    setState(() {
      messages.add({"sender": "user", "text": userText});
      messages.add({"sender": "bot", "text": "Typing..."});
    });

    controller.clear();

    String reply = await getBotResponse(userText);

    setState(() {
      messages.removeLast();
      messages.add({"sender": "bot", "text": reply});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Handle
        Container(
          margin: EdgeInsets.only(top: 12, bottom: 4),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        // Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _kLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.chat_bubble_outline,
                    color: _kPrimary, size: 20),
              ),
              SizedBox(width: 10),
              Text(
                "HomeChef Assistant",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B4332),
                ),
              ),
            ],
          ),
        ),

        Divider(height: 1, color: _kLight),

        // Messages
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: messages.length,
            itemBuilder: (_, i) {
              var msg = messages[i];
              bool isUser = msg["sender"] == "user";

              return Align(
                alignment: isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.only(
                    bottom: 8,
                    left: isUser ? 60 : 0,
                    right: isUser ? 0 : 60,
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser ? _kPrimary : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      )
                    ],
                  ),
                  child: Text(
                    msg["text"]!,
                    style: TextStyle(
                      color: isUser ? Colors.white : Color(0xFF2D3748),
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Input row
        Container(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: _kLight)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: "Ask me anything...",
                    hintStyle:
                        TextStyle(color: Colors.grey[400], fontSize: 14),
                    filled: true,
                    fillColor: _kBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onSubmitted: (_) => sendMessage(),
                ),
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: sendMessage,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _kPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
