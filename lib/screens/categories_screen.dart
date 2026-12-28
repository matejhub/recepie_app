import 'package:flutter/material.dart';
import '../models/meal_category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<MealCategory>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории на јадења'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Рандом рецепт',
            icon: const Icon(Icons.casino),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  // no mealId = random recipe
                  builder: (_) => const MealDetailScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категории...',
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          Expanded(
            child: FutureBuilder<List<MealCategory>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Грешка при вчитување'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => setState(() {
                            _future = ApiService.fetchCategories();
                          }),
                          child: const Text('Обиди се повторно'),
                        ),
                      ],
                    ),
                  );
                }

                final categories = (snapshot.data ?? [])
                    .where((c) =>
                    c.name.toLowerCase().contains(_query.toLowerCase()))
                    .toList();

                if (categories.isEmpty) {
                  return const Center(child: Text('Нема резултати'));
                }

                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return CategoryCard(
                      category: category,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MealsScreen(category: category.name),
                          ),
                        );
                      },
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