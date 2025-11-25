import 'package:flutter/material.dart';

import '../models/meal_detail.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final bool isRandom;

  const MealDetailScreen({
    super.key,
    this.mealId,
    this.isRandom = false,
  }) : assert(isRandom || mealId != null,
  'mealId е задолжително ако isRandom е false');

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService _apiService = ApiService();
  MealDetail? _meal;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final meal = widget.isRandom
          ? await _apiService.fetchRandomMeal()
          : await _apiService.fetchMealDetail(widget.mealId!);

      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Грешка при вчитување рецепт: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isRandom ? 'Random рецепт' : 'Детален рецепт';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _meal == null
          ? const Center(child: Text('Нема податоци за рецептот.'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _meal!.thumbnail,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _meal!.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Состојки:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ..._meal!.ingredients.map(
                  (ing) => Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 2.0),
                child: Text('• ${ing.name} - ${ing.measure}'),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Инструкции:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _meal!.instructions,
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 16),
            if (_meal!.youtubeUrl != null &&
                _meal!.youtubeUrl!.trim().isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YouTube линк:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _meal!.youtubeUrl!,
                    style: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
