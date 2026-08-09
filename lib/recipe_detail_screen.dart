import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const _kPrimary    = Color(0xFF55AD9B);
const _kSecondary  = Color(0xFF95D2B3);
const _kLight      = Color(0xFFD8EFD3);
const _kBackground = Color(0xFFF1F8E8);

class RecipeDetailScreen extends StatefulWidget {
  final Map<String, dynamic> recipe;
  const RecipeDetailScreen({required this.recipe});

  @override
  _RecipeDetailScreenState createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int servings = 2;
  bool isFavorite = false;

  Future<void> toggleFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final recipeId = widget.recipe['id'];
    if (recipeId == null) return;

    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(recipeId);

    if (isFavorite) {
      await favRef.delete();
    } else {
      await favRef.set({
        'name': widget.recipe['name'],
        'image': widget.recipe['image'],
        'cuisine': widget.recipe['cuisine'],
        'difficulty': widget.recipe['difficulty'],
        'addedAt': Timestamp.now(),
      });
    }

    setState(() => isFavorite = !isFavorite);
  }

  FlutterTts tts = FlutterTts();

  Future<void> speakRecipe(List steps) async {
    String text = "";
    for (int i = 0; i < steps.length; i++) {
      text += "Step ${i + 1}. ${steps[i]}. ";
    }
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.45);
    await tts.setPitch(1.0);
    await tts.speak(text);
  }

  Color _difficultyColor(String? d) {
    switch (d?.toLowerCase()) {
      case 'easy':   return Color(0xFF4CAF50);
      case 'medium': return Color(0xFFFF9800);
      case 'hard':   return Color(0xFFF44336);
      default:       return _kSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    var r = widget.recipe;
    List ingredients = r['ingredients'] ?? [];
    List steps = r['steps'] ?? [];

    return Scaffold(
      backgroundColor: _kBackground,
      body: CustomScrollView(
        slivers: [

          // ── Hero App Bar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: _kPrimary,
            iconTheme: IconThemeData(color: Colors.white),
            actions: [
              Container(
                margin: EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: toggleFavorite,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                r['name'] ?? "Recipe",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Colors.black45, blurRadius: 4),
                  ],
                ),
              ),
              background: r['image'] != null
                  ? Image.network(
                      r['image'],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: _kLight,
                        child: Icon(Icons.restaurant_menu,
                            size: 80, color: _kPrimary),
                      ),
                    )
                  : Container(
                      color: _kLight,
                      child: Icon(Icons.restaurant_menu,
                          size: 80, color: _kPrimary),
                    ),
            ),
          ),

          // ── Body content ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Info row ─────────────────────────────────────────
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _infoItem(Icons.timer, "${r['cookingTime'] ?? '?'}", "min"),
                        _vDivider(),
                        _infoItem(Icons.local_fire_department,
                            "${r['calories'] ?? '?'}", "kcal"),
                        _vDivider(),
                        _difficultyItem(r['difficulty']),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // ── Servings ─────────────────────────────────────────
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _kPrimary.withOpacity(0.08),
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.people_alt_outlined,
                            color: _kPrimary, size: 22),
                        SizedBox(width: 10),
                        Text(
                          "Servings",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                        Spacer(),
                        _servingBtn(Icons.remove, () {
                          if (servings > 1) setState(() => servings--);
                        }),
                        SizedBox(width: 14),
                        Text(
                          "$servings",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _kPrimary,
                          ),
                        ),
                        SizedBox(width: 14),
                        _servingBtn(Icons.add, () {
                          setState(() => servings++);
                        }),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // ── Audio buttons ────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => speakRecipe(steps),
                          icon: Icon(Icons.volume_up, size: 18),
                          label: Text(
                            "Listen Instructions",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kPrimary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () async => await tts.stop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          padding: EdgeInsets.all(13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.red.shade200),
                          ),
                          elevation: 0,
                        ),
                        child: Icon(Icons.stop_circle_outlined, size: 22),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // ── Ingredients card ─────────────────────────────────
                  _sectionCard(
                    icon: Icons.egg_alt_outlined,
                    title: "Ingredients",
                    child: Column(
                      children: ingredients.map((ing) => Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _kPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ing.toString(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF2D3748),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),

                  SizedBox(height: 16),

                  // ── Steps card ───────────────────────────────────────
                  _sectionCard(
                    icon: Icons.format_list_numbered_outlined,
                    title: "Steps",
                    child: Column(
                      children: steps.asMap().entries.map((e) => Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _kPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "${e.key + 1}",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  e.value.toString(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF2D3748),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),

                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(IconData icon, String value, String unit) {
    return Column(
      children: [
        Icon(icon, color: _kPrimary, size: 22),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF1B4332),
          ),
        ),
        Text(unit, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    );
  }

  Widget _difficultyItem(String? d) {
    Color c = _difficultyColor(d);
    return Column(
      children: [
        Icon(Icons.bar_chart, color: c, size: 22),
        SizedBox(height: 4),
        Text(
          d ?? "—",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: c,
          ),
        ),
        Text("level", style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    );
  }

  Widget _vDivider() => Container(
        height: 40,
        width: 1,
        color: _kLight,
      );

  Widget _servingBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: _kLight,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: _kPrimary),
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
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
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _kLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: _kPrimary, size: 18),
              ),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B4332),
                ),
              ),
            ],
          ),
          Divider(color: _kLight, height: 20),
          child,
        ],
      ),
    );
  }
}
