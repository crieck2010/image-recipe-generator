import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ImageRecipeApp());
}

/// Image Recipe Generator, Milestone 0 skeleton.
///
/// This is a structure-only home screen: it names the three areas of the
/// app and the milestone each arrives in. No feature logic lives here;
/// the engine (packages/recipe_engine) and the service interfaces
/// (packages/recipe_services) hold everything testable, per decision
/// D-002.
class ImageRecipeApp extends StatelessWidget {
  const ImageRecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Recipe Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Recipe Generator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'Photograph your fridge, pantry, or cupboards. The app '
            'identifies your ingredients and suggests every recipe you '
            'can cook with what you have.',
          ),
          SizedBox(height: 24),
          _AreaCard(
            title: 'Scan ingredients',
            detail: 'Take photos of your fridge, pantry, and cupboards, '
                'then review what the app recognized before anything is '
                'matched. Arrives in Milestone 4.',
          ),
          _AreaCard(
            title: 'My ingredients',
            detail: 'The ingredients you have on hand. Add and edit them '
                'by typing from Milestone 1; photo scans add to this '
                'list from Milestone 4.',
          ),
          _AreaCard(
            title: 'Recipes you can cook',
            detail: 'Every recipe that matches your ingredients, plus '
                'near matches when you are willing to buy a few more '
                'ingredients. Matching arrives in Milestone 1, the real '
                'recipe corpus in Milestone 2, and the buy-more option '
                'in Milestone 3.',
          ),
        ],
      ),
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(detail),
          ],
        ),
      ),
    );
  }
}
