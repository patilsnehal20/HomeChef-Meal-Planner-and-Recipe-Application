import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

const _kPrimary    = Color(0xFF55AD9B);
const _kSecondary  = Color(0xFF95D2B3);
const _kLight      = Color(0xFFD8EFD3);
const _kBackground = Color(0xFFF1F8E8);

class MealPlannerScreen extends StatefulWidget {
  @override
  _MealPlannerScreenState createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  double userCalorieGoal = 0;

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> loadUserCalorieGoal() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    var doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();
    if (doc.exists) {
      setState(() {
        userCalorieGoal = (doc["calories"] ?? 0).toDouble();
      });
    }
  }

  List<String> days = [
    "Monday", "Tuesday", "Wednesday", "Thursday",
    "Friday", "Saturday", "Sunday"
  ];

  String selectedDay = "Monday";

  Map<String, Map<String, String>> weeklyPlan = {
    "Monday":    {"Breakfast": "", "Lunch": "", "Dinner": ""},
    "Tuesday":   {"Breakfast": "", "Lunch": "", "Dinner": ""},
    "Wednesday": {"Breakfast": "", "Lunch": "", "Dinner": ""},
    "Thursday":  {"Breakfast": "", "Lunch": "", "Dinner": ""},
    "Friday":    {"Breakfast": "", "Lunch": "", "Dinner": ""},
    "Saturday":  {"Breakfast": "", "Lunch": "", "Dinner": ""},
    "Sunday":    {"Breakfast": "", "Lunch": "", "Dinner": ""},
  };

  TimeOfDay breakfastTime = TimeOfDay(hour: 8,  minute: 0);
  TimeOfDay lunchTime     = TimeOfDay(hour: 13, minute: 0);
  TimeOfDay dinnerTime    = TimeOfDay(hour: 20, minute: 0);

  int calculateDayCalories(List<Map<String, dynamic>> recipes) {
    int total = 0;
    for (var meal in ["Breakfast", "Lunch", "Dinner"]) {
      String recipeName = weeklyPlan[selectedDay]![meal]!;
      if (recipeName.isNotEmpty) {
        var recipe = recipes.firstWhere(
          (r) => r["name"] == recipeName,
          orElse: () => {},
        );
        if (recipe.isNotEmpty) {
          total += (recipe["calories"] ?? 0) as int;
        }
      }
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    initNotifications();
    loadMealPlan();
    loadUserCalorieGoal();
  }

  void initNotifications() async {
    tz.initializeTimeZones();
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await notificationsPlugin.initialize(settings);
  }

  Future<void> scheduleNotification(String title, TimeOfDay time) async {
    final now = DateTime.now();
    final scheduled = DateTime(
      now.year, now.month, now.day, time.hour, time.minute,
    );
    await notificationsPlugin.zonedSchedule(
      title.hashCode,
      title,
      "Time for your planned meal 🍽",
      tz.TZDateTime.from(scheduled, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meal_channel', 'Meal Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> saveMealPlan() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .set({"mealPlanner": weeklyPlan}, SetOptions(merge: true));
  }

  Future<void> loadMealPlan() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    var doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();
    if (doc.exists && doc.data()!.containsKey("mealPlanner")) {
      Map data = doc["mealPlanner"];
      setState(() {
        weeklyPlan = data.map(
            (day, meals) => MapEntry(day, Map<String, String>.from(meals)));
      });
    }
  }

  // ── Meal type metadata ──────────────────────────────────────────────────
  IconData _mealIcon(String meal) {
    switch (meal) {
      case "Breakfast": return Icons.wb_sunny_outlined;
      case "Lunch":     return Icons.lunch_dining_outlined;
      case "Dinner":    return Icons.nights_stay_outlined;
      default:          return Icons.restaurant_menu;
    }
  }

  Color _mealColor(String meal) {
    switch (meal) {
      case "Breakfast": return Color(0xFFFF9800);
      case "Lunch":     return _kPrimary;
      case "Dinner":    return Color(0xFF7C3AED);
      default:          return _kPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBackground,
      appBar: AppBar(
        title: Text(
          "Meal Planner",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: _kPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Day selector ────────────────────────────────────────────
            Text(
              "Select Day",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _kPrimary.withOpacity(0.1),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  )
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: selectedDay,
                items: days
                    .map((day) => DropdownMenuItem(
                          value: day,
                          child: Text(day,
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1B4332))),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedDay = value!);
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.calendar_today_outlined,
                      color: _kPrimary, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                ),
                dropdownColor: Colors.white,
              ),
            ),

            SizedBox(height: 24),

            // ── Meal cards ──────────────────────────────────────────────
            Text(
              "Meals for $selectedDay",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4332),
              ),
            ),
            SizedBox(height: 12),

            mealCard(selectedDay, "Breakfast"),
            mealCard(selectedDay, "Lunch"),
            mealCard(selectedDay, "Dinner"),

            SizedBox(height: 24),

            // ── Meal times ──────────────────────────────────────────────
            Text(
              "Meal Times & Reminders",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4332),
              ),
            ),
            SizedBox(height: 12),

            _styledTimeTile(
                "Breakfast Time", Icons.wb_sunny_outlined,
                Color(0xFFFF9800), breakfastTime, (time) {
              setState(() => breakfastTime = time);
              scheduleNotification("Breakfast Reminder", time);
            }),

            _styledTimeTile(
                "Lunch Time", Icons.lunch_dining_outlined,
                _kPrimary, lunchTime, (time) {
              setState(() => lunchTime = time);
              scheduleNotification("Lunch Reminder", time);
            }),

            _styledTimeTile(
                "Dinner Time", Icons.nights_stay_outlined,
                Color(0xFF7C3AED), dinnerTime, (time) {
              setState(() => dinnerTime = time);
              scheduleNotification("Dinner Reminder", time);
            }),

            SizedBox(height: 30),

            // ── Save button ─────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await saveMealPlan();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              color: Colors.white),
                          SizedBox(width: 8),
                          Text("Meal planner saved! 🍽"),
                        ],
                      ),
                      backgroundColor: _kPrimary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
                icon: Icon(Icons.save_outlined, color: Colors.white),
                label: Text(
                  "Set Meal Planner",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                ),
              ),
            ),

            SizedBox(height: 12),

            // ── Test notification ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await notificationsPlugin.show(
                    0,
                    "Meal Reminder",
                    "Time for your planned meal 🍽",
                    const NotificationDetails(
                      android: AndroidNotificationDetails(
                        'meal_channel', 'Meal Reminders',
                        importance: Importance.max,
                        priority: Priority.high,
                      ),
                    ),
                  );
                },
                icon: Icon(Icons.notifications_outlined, color: _kPrimary),
                label: Text(
                  "Test Notification",
                  style: TextStyle(
                      color: _kPrimary, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: _kPrimary, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── Styled meal card ──────────────────────────────────────────────────────
  Widget mealCard(String day, String mealType) {
    String recipeName = weeklyPlan[day]![mealType]!;
    bool hasRecipe = recipeName.isNotEmpty;
    Color mc = _mealColor(mealType);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: mc.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => showRecipePicker(day, mealType),
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                // Icon badge
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: mc.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_mealIcon(mealType), color: mc, size: 24),
                ),
                SizedBox(width: 14),

                // Meal info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealType,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500],
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        hasRecipe ? recipeName : "Tap to select a recipe",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: hasRecipe
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: hasRecipe
                              ? Color(0xFF1B4332)
                              : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  hasRecipe ? Icons.edit_outlined : Icons.add_circle_outline,
                  color: mc,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Styled time tile ──────────────────────────────────────────────────────
  Widget _styledTimeTile(
    String title,
    IconData icon,
    Color color,
    TimeOfDay time,
    Function(TimeOfDay) onPicked,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF1B4332),
          ),
        ),
        subtitle: Text(
          time.format(context),
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 13),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            "Change",
            style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
        ),
        onTap: () async {
          TimeOfDay? picked =
              await showTimePicker(context: context, initialTime: time);
          if (picked != null) onPicked(picked);
        },
      ),
    );
  }

  // ── Recipe picker bottom sheet ────────────────────────────────────────────
  void showRecipePicker(String day, String mealType) async {
    var snapshot =
        await FirebaseFirestore.instance.collection('recipes').get();
    List<Map<String, dynamic>> recipes =
        snapshot.docs.map((doc) => doc.data()).toList();
    int currentCalories = calculateDayCalories(recipes);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.78,
          decoration: BoxDecoration(
            color: _kBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: EdgeInsets.only(top: 12, bottom: 6),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _mealColor(mealType).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_mealIcon(mealType),
                          color: _mealColor(mealType), size: 20),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Pick a Recipe",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                        Text(
                          "$mealType · $day",
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Calorie progress
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: _kPrimary.withOpacity(0.08),
                          blurRadius: 6,
                          offset: Offset(0, 3))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Calories",
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600]),
                          ),
                          Text(
                            "$currentCalories / ${userCalorieGoal.toInt()} kcal",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _kPrimary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: userCalorieGoal == 0
                              ? 0
                              : (currentCalories / userCalorieGoal)
                                  .clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: _kLight,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_kPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 14),

              // Recipe list
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    var recipe = recipes[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: _kPrimary.withOpacity(0.07),
                              blurRadius: 5,
                              offset: Offset(0, 2))
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            setState(() {
                              weeklyPlan[day]![mealType] = recipe["name"];
                            });
                            await saveMealPlan();
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: recipe['image'] != null &&
                                          recipe['image'].toString().isNotEmpty
                                      ? Image.network(
                                          recipe['image'],
                                          width: 56,
                                          height: 56,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _pickerPlaceholder(),
                                        )
                                      : _pickerPlaceholder(),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        recipe["name"] ?? "",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF1B4332),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "${recipe['cuisine'] ?? ''} · ${recipe['difficulty'] ?? ''}",
                                        style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: _kLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    "${recipe['calories'] ?? 0} kcal",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _kPrimary,
                                    ),
                                  ),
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
        );
      },
    );
  }

  Widget _pickerPlaceholder() => Container(
        width: 56,
        height: 56,
        color: _kLight,
        child: Icon(Icons.restaurant_menu, color: _kPrimary, size: 24),
      );
}
