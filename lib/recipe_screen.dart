import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'recipe_detail_screen.dart';

const _kPrimary    = Color(0xFF55AD9B);
const _kSecondary  = Color(0xFF95D2B3);
const _kLight      = Color(0xFFD8EFD3);
const _kBackground = Color(0xFFF1F8E8);

class AllRecipesScreen extends StatefulWidget {
  final String initialSearch;
  AllRecipesScreen({this.initialSearch = ""});

  @override
  _AllRecipesScreenState createState() => _AllRecipesScreenState();
}

class _AllRecipesScreenState extends State<AllRecipesScreen> {
  List<Map<String, dynamic>> recipes = [];
  List<Map<String, dynamic>> filteredRecipes = [];

  String searchQuery = "";
  TextEditingController searchController = TextEditingController();

  String selectedCuisine    = "All";
  String selectedDiet       = "All";
  String selectedDifficulty = "All";

  final List<String> cuisines     = ["All", "Indian", "Italian", "Chinese", "Mexican"];
  final List<String> diets        = ["All", "Vegetarian", "Vegan", "Keto", "Gluten-Free"];
  final List<String> difficulties = ["All", "Easy", "Medium", "Hard"];

  @override
  void initState() {
    super.initState();
    searchQuery = widget.initialSearch;
    searchController.text = widget.initialSearch;
    fetchRecipes();
  }

  Future<void> fetchRecipes() async {
    var snapshot = await FirebaseFirestore.instance.collection('recipes').get();
    setState(() {
      recipes = snapshot.docs
          .map((doc) => {...doc.data(), "id": doc.id})
          .toList();
      applyFilters();
    });
  }

  void applyFilters() {
    setState(() {
      filteredRecipes = recipes.where((r) {
        bool matchSearch = r['name']
            .toString()
            .toLowerCase()
            .contains(searchQuery.toLowerCase());
        bool matchCuisine    = selectedCuisine    == "All" || r['cuisine']    == selectedCuisine;
        bool matchDiet       = selectedDiet       == "All" || r['diet']       == selectedDiet;
        bool matchDifficulty = selectedDifficulty == "All" || r['difficulty'] == selectedDifficulty;
        return matchSearch && matchCuisine && matchDiet && matchDifficulty;
      }).toList();
    });
  }

  // ── Styled filter chip dropdown ───────────────────────────────────────────
  Widget _filterChip(String label, String value, List<String> options, Function(String?) onChanged) {
    return Container(
      margin: EdgeInsets.only(right: 8),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: value == "All" ? Colors.white : _kLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: value == "All" ? _kSecondary : _kPrimary,
          width: 1.5,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: Icon(Icons.keyboard_arrow_down, size: 16, color: _kPrimary),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: value == "All" ? Colors.grey[700] : _kPrimary,
          ),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Difficulty badge colour ───────────────────────────────────────────────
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
    return Scaffold(
      backgroundColor: _kBackground,
      appBar: AppBar(
        title: Text(
          "All Recipes",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: _kPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [

          // ── Search + filters container ──────────────────────────────────
          Container(
            color: _kPrimary,
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  )
                ],
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Search recipes...",
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: _kPrimary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                ),
                onChanged: (val) {
                  searchQuery = val;
                  applyFilters();
                },
              ),
            ),
          ),

          // ── Filter row ─────────────────────────────────────────────────
          Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  _filterChip("Cuisine", selectedCuisine, cuisines, (val) {
                    selectedCuisine = val!;
                    applyFilters();
                  }),
                  _filterChip("Diet", selectedDiet, diets, (val) {
                    selectedDiet = val!;
                    applyFilters();
                  }),
                  _filterChip("Difficulty", selectedDifficulty, difficulties, (val) {
                    selectedDifficulty = val!;
                    applyFilters();
                  }),
                ],
              ),
            ),
          ),

          Divider(height: 1, color: _kLight),

          // ── Recipe list ─────────────────────────────────────────────────
          Expanded(
            child: filteredRecipes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: _kSecondary),
                        SizedBox(height: 12),
                        Text(
                          "No recipes found",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(14),
                    itemCount: filteredRecipes.length,
                    itemBuilder: (context, index) {
                      var recipe = filteredRecipes[index];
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
                          child: Row(
                            children: [
                              // Image
                              ClipRRect(
                                borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(18)),
                                child: recipe['image'] != null
                                    ? Image.network(
                                        recipe['image'],
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _imagePlaceholder(),
                                      )
                                    : _imagePlaceholder(),
                              ),

                              SizedBox(width: 12),

                              // Details
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        recipe['name'] ?? "",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF1B4332),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        recipe['cuisine'] ?? "",
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 12,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Wrap(
                                        spacing: 5,
                                        runSpacing: 4,
                                        children: [
                                          _tag(Icons.local_fire_department,
                                              "${recipe['calories'] ?? '?'} kcal",
                                              _kLight, _kPrimary),
                                          _tag(Icons.timer,
                                              "${recipe['cookingTime'] ?? '?'}m",
                                              _kLight, _kPrimary),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: _difficultyColor(
                                                      recipe['difficulty'])
                                                  .withOpacity(0.15),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              recipe['difficulty'] ?? "",
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: _difficultyColor(
                                                    recipe['difficulty']),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: _kPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.arrow_forward,
                                      color: Colors.white, size: 16),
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
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 100,
      height: 100,
      color: _kLight,
      child: Icon(Icons.restaurant_menu, color: _kPrimary, size: 32),
    );
  }

  Widget _tag(IconData icon, String label, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: fg),
          SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 10, color: fg, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
