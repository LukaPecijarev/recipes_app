import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  List<Category> categories = [];
  List<Category> filteredCategories = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      final data = await apiService.getCategories();
      setState(() {
        categories = data;
        filteredCategories = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void filterCategories(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredCategories = categories;
      } else {
        filteredCategories = categories
            .where((category) =>
                category.strCategory.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> showRandomMeal() async {
    try {
      final meal = await apiService.getRandomMeal();
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MealDetailScreen(mealId: meal.idMeal),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
  title: const Text('Recipe Categories'),
  actions: [
    IconButton(
      icon: const Icon(Icons.favorite),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FavoritesScreen(),
          ),
        );
      },
      tooltip: 'Favorites',
    ),
    IconButton(
      icon: const Icon(Icons.notifications_active),
      onPressed: () {
        NotificationService.showDailyRecipeNotification(
          context,
          showRandomMeal,
        );
      },
      tooltip: 'Daily Recipe Notification',
    ),
    PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      tooltip: 'More options',
      onSelected: (value) {
        if (value == 'schedule') {
          NotificationService.showNotificationScheduled(context);
        } else if (value == 'random') {
          showRandomMeal();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'random',
          child: Row(
            children: [
              Icon(Icons.shuffle),
              SizedBox(width: 8),
              Text('Random Recipe'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'schedule',
          child: Row(
            children: [
              Icon(Icons.schedule),
              SizedBox(width: 8),
              Text('Schedule Daily Reminder'),
            ],
          ),
        ),
      ],
    ),
  ],
),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: filterCategories,
            decoration: InputDecoration(
              hintText: 'Search categories...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : filteredCategories.isEmpty
                  ? const Center(child: Text('No categories found'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: filteredCategories.length,
                      itemBuilder: (context, index) {
                        return CategoryCard(
                          category: filteredCategories[index],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MealsScreen(
                                  category: filteredCategories[index].strCategory,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
        ),
      ],
    ),
  );
}
}