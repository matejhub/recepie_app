import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {

  final String? mealId;

  const MealDetailScreen({super.key, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<Meal> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.mealId == null
        ? ApiService.fetchRandomMeal()
        : ApiService.fetchMealDetail(widget.mealId!);
  }

  Future<void> _openYoutube(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не може да се отвори линкот')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Рецепт на денот' : 'Рецепт'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder<Meal>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Грешка при вчитување'));
          }

          final meal = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  meal.thumbnail,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 250,
                    child: Center(child: Icon(Icons.restaurant, size: 60)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (meal.category.isNotEmpty)
                            Chip(
                              avatar: const Icon(Icons.category, size: 18),
                              label: Text(meal.category),
                            ),
                          if (meal.area.isNotEmpty)
                            Chip(
                              avatar: const Icon(Icons.public, size: 18),
                              label: Text(meal.area),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('Состојки',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      ...meal.ingredients.map(
                            (ing) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text('${ing.name} - ${ing.measure}'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Инструкции',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(meal.instructions),
                      if (meal.youtubeUrl.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: () => _openYoutube(meal.youtubeUrl),
                            icon: const Icon(Icons.play_circle_fill),
                            label: const Text('Гледај на YouTube'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}