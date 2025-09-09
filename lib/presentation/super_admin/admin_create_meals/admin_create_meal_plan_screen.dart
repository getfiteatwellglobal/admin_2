import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminCreateMealPlanScreen extends StatefulWidget {
  const AdminCreateMealPlanScreen({super.key});

  @override
  State<AdminCreateMealPlanScreen> createState() => _AdminCreateMealPlanScreenState();
}

class _AdminCreateMealPlanScreenState extends State<AdminCreateMealPlanScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late DateTime _currentDate;
  late List<DateTime> _weekDays;
  final Map<String, Map<String, String>> _meals = {
    'SUN': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
    'MON': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
    'TUE': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
    'WED': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
    'THU': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
    'FRI': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
    'SAT': {'date': '', 'breakfast': '', 'lunch': '', 'dinner': '', 'snacks': ''},
  };

  final List<String> breakfastOptions = [
    'Oats with ground flaxseed, chia, almond butter, and berries',
    'Tofu scramble with kale, mushrooms, and bell peppers',
    'Green smoothie (spinach, cucumber, hemp seeds, ½ banana, avocado)',
    'Quinoa porridge with cinnamon, sunflower seeds, and apple slices',
    'Buckwheat pancakes (no flour) with almond yogurt and fresh berries',
    'Chia pudding with unsweetened almond milk, blueberries, and walnuts',
    'Savory avocado toast on sprouted grain bread with tomato and arugula',
    'Steel-cut oats with pumpkin seeds, cinnamon, and chopped pear',
    'Savory breakfast bowl: black beans, sautéed spinach, sweet potato cubes',
    'Chia pudding layered with almond yogurt and strawberries',
    'Green smoothie (kale, frozen berries, avocado, chia, hemp milk)',
    'Tofu + veggie breakfast tacos (corn tortilla, red cabbage, cilantro)',
    'Banana-almond overnight oats with cinnamon and flax',
    'Buckwheat porridge with walnuts, raisins, and plant milk',
    'Chia seed + hemp milk pudding with sliced kiwi and almond slivers',
    'Tofu and spinach breakfast burrito in a low-carb wrap',
    'Oats with unsweetened cocoa, banana slices, and peanut butter swirl',
    'Green smoothie (collard greens, avocado, frozen mango, flax)',
    'Millet porridge with cinnamon, pumpkin seeds, and diced apples',
    'Savory chickpea pancake (besan) with tomato-cucumber salsa',
    'Vegan protein oats with almond milk, blueberries, and walnuts',
    'Vegan breakfast burrito (tofu, black beans, spinach in low-carb wrap)',
    'Steel-cut oats with chia, almond butter, cinnamon, and pears',
    'Chickpea flour omelet with mushrooms, onions, and tomato',
    'Protein smoothie (frozen berries, spinach, flax, pea protein)',
    'Amaranth porridge with ground pumpkin seeds and diced apple',
    'Avocado toast on sprouted grain bread with sesame seeds and lemon',
    'Almond yogurt bowl with chia, walnuts, and raspberries',
  ];

  final List<String> lunchOptions = [
    'Chickpea salad with tahini dressing, cucumbers, kale, and olives',
    'Lentil and quinoa bowl with sweet potato, spinach, and lemon',
    'Tofu stir-fry with broccoli, carrots, bell peppers, and brown rice',
    'Hummus veggie wrap in a collard green or low-carb wrap',
    'Black bean and corn salad with tomato, avocado, and lime',
    'Roasted veggie and chickpea nourish bowl with tahini-lemon dressing',
    'Tempeh lettuce cups with shredded cabbage, carrots, ginger-lime drizzle',
    'Quinoa chickpea salad with cucumbers, tomatoes, and lemon vinaigrette',
    'Spicy lentil soup with side of avocado toast on sprouted grain bread',
    'Roasted veggie wrap (eggplant, bell pepper, hummus, greens)',
    'Warm black bean + butternut squash bowl with kale and pepitas',
    'Stuffed sweet potato with white beans, tahini, and broccoli',
    'Mixed greens with tofu, beets, shredded carrots, olive oil dressing',
    'Cauliflower + lentil tacos with guacamole and cilantro',
    'Lentil, roasted red pepper, and arugula bowl with balsamic drizzle',
    'Sweet potato + black bean burrito bowl with avocado and greens',
    'Roasted cauliflower and chickpeas with quinoa and tahini',
    'Zoodle (zucchini noodle) salad with edamame and sesame ginger dressing',
    'Moroccan lentil stew with carrots and spinach',
    'Mediterranean plate: hummus, olives, tomatoes, cucumber, and tabbouleh',
    'Vegan sushi rolls (nori with brown rice, avocado, cucumber, tofu)',
    'Wild rice salad with chickpeas, bell peppers, spinach, lemon-tahini',
    'Roasted root veggie bowl with lentils and avocado-lime dressing',
    'Mediterranean chickpea wrap with hummus, olives, cucumbers',
    'Thai peanut quinoa salad with shredded cabbage and tofu',
    'Creamy lentil soup with mixed greens and sunflower seeds',
    'Black bean bowl with roasted corn, cilantro, avocado, and lime',
    'Cold soba noodle salad with edamame and sesame dressing',
  ];

  final List<String> dinnerOptions = [
    'Vegan chili with black beans, lentils, and zucchini',
    'Stuffed bell peppers with quinoa, mushrooms, and lentils',
    'Eggplant and tofu curry with brown rice',
    'Zucchini noodles with walnut pesto and chickpeas',
    'Sweet potato and kale stew with black-eyed peas',
    'Baked falafel with tabbouleh and tahini sauce',
    'Spaghetti squash with lentil marinara and spinach',
    'Mushroom + lentil shepherd’s pie with mashed cauliflower topping',
    'Chickpea curry with spinach + brown rice',
    'Tofu stir-fry with snap peas, bok choy, and ginger garlic sauce',
    'Vegan gumbo with okra, kidney beans, tomatoes, and wild rice',
    'Thai peanut veggie noodles (zucchini, carrots, red cabbage)',
    'Sweet potato + lentil stew with kale and tomatoes',
    'Grilled eggplant and tempeh over couscous with parsley-lemon dressing',
    'Thai curry with tofu, broccoli, and red bell pepper over brown rice',
    'Mushroom + chickpea stew over millet',
    'Stuffed zucchini boats with lentils, tomatoes, and spinach',
    'Tempeh stir-fry with green beans and cashew-lime sauce',
    'Pasta (chickpea or lentil-based) with walnut basil pesto and cherry tomatoes',
    'Creamy butternut squash soup with grilled tofu strips',
    'Baked eggplant + tomato casserole with lentils and side salad',
    'Vegan stew (butter beans, sweet potato, kale, garlic, onion)',
    'Tempeh fajitas with bell peppers and guacamole',
    'Baked tofu with roasted broccoli and quinoa',
    'Spaghetti squash with mushroom lentil bolognese',
    'Moroccan veggie tagine with chickpeas over millet',
    'Tofu pad Thai with spiralized zucchini and crushed peanuts',
    'Stir-fried bok choy + mushrooms with brown rice and sesame-ginger sauce',
  ];

  final List<String> snacksOptions = [
    'Handful of almonds + cucumber slices',
    'Apple slices with sunflower seed butter',
    'Hummus with celery and carrots',
    'Roasted chickpeas (spiced)',
    'Trail mix (unsweetened dried coconut, pumpkin seeds, cacao nibs)',
    'Chia seed gel + raspberries',
    'Vegan protein smoothie shot (hemp + almond milk + spinach)',
    'Celery sticks + almond butter',
    '¼ cup mixed seeds (pumpkin, flax, sunflower)',
    'Sliced cucumber + guacamole',
    'Small protein shake (hemp, chia, plant milk, cocoa)',
    'Carrot sticks with cashew dip',
    'Baked spiced tofu cubes + a few grapes',
    'Apple slices with tahini drizzle',
    'Baby carrots + tahini dip',
    'Roasted edamame with lemon and sea salt',
    'Apple slices + 1 tbsp almond butter',
    'Vegan protein ball (dates, flax, cocoa, oats)',
    'Cherry tomatoes + hummus',
    'Baked tofu cubes + cucumber slices',
    'Trail mix (pumpkin seeds, walnuts, coconut flakes)',
    'Celery sticks with sunflower seed butter',
    'Chia and almond milk mini pudding',
    'Sliced bell peppers and hummus',
    'Roasted chickpeas with smoked paprika',
    '½ avocado with lime and hemp seeds',
    'Vegan protein mini smoothie',
    'Baked falafel bites + cucumber',
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _currentDate = DateTime.now();
      _loadWeekDays();
      _loadMealPlan();
  }

  void _loadWeekDays() {
    final firstDay = _currentDate.subtract(Duration(days: _currentDate.weekday % 7));
    _weekDays = List.generate(7, (index) => firstDay.add(Duration(days: index)));

    // Store dates in meals map
    for (int i = 0; i < 7; i++) {
      final dayName = DateFormat('EEE').format(_weekDays[i]).toUpperCase();
      _meals[dayName]!['date'] = _weekDays[i].toIso8601String();
    }
  }

  Future<void> _loadMealPlan() async{
    try{
      final snapshot = await _firestore.collection('mealPlans').doc(_getWeekId()).get();

      if(snapshot.exists){
        final data = snapshot.data() as Map<String, dynamic>;
        setState(() {
          for(var day in data.keys){
            if(_meals.containsKey(day)){
              _meals[day] = Map<String, String>.from(data[day]);
            }
          }
        });
      }

    }catch(e){
      print('Error loading meal ${e.toString()}');
    }
  }

  Future<void> _saveMealPlan() async {
    try {
      // Convert to a format that includes dates
      Map<String, dynamic> dataToSave = {};
      _meals.forEach((day, meals) {
        dataToSave[day] = meals;
      });

      await _firestore.collection('mealPlans').doc(_getWeekId()).set(dataToSave);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal plan saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving meal plan: $e')),
      );
    }
  }

  String _getWeekId() {
    final year = _currentDate.year;
    final weekNumber = _getWeekNumber(_currentDate);
    return '${year}_$weekNumber';
  }

  int _getWeekNumber(DateTime date){
    final firstDay = DateTime(date.year, 1, 1);
    final daysDiff = date.difference(firstDay).inDays;
    return ((daysDiff + firstDay.weekday) / 7 ).ceil();
  }

  void _navigateToWeek(int offset){
    setState(() {
      _currentDate = _currentDate.add(Duration(days: offset * 7));
      _loadWeekDays();
      _loadMealPlan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create meal plan'),
        actions: [
          IconButton(onPressed: () => _navigateToWeek(-1), icon: const Icon(Icons.arrow_back)),
          IconButton(onPressed: () => _navigateToWeek(1), icon: const Icon(Icons.arrow_forward))
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Here are the meals we'll include in your plan. You can make any adjustments here!",
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              _buildMealTypesHeader(),
              const Divider(),
              ..._buildWeekDays(),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _saveMealPlan,
                  child: const Text('Create'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMealTypesHeader() {
    return const Row(
      children: [
        Expanded(flex: 2, child: SizedBox()),
        Expanded(
          flex: 3,
          child: Text('BREAKFAST', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          flex: 3,
          child: Text('LUNCH', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          flex: 3,
          child: Text('DINNER', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          flex: 3,
          child: Text('SNACKS', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  List<Widget> _buildWeekDays() {
    return _weekDays.map((date) {
      final dayName = DateFormat('EEE').format(date).toUpperCase();
      final dateStr = DateFormat('M/d').format(date);

      return Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(dateStr),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: _meals[dayName]!['breakfast']!.isEmpty ? null : _meals[dayName]!['breakfast'],
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select breakfast',
                  ),
                  items: breakfastOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value.length > 20 ? '${value.substring(0, 20)}...' : value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _meals[dayName]!['breakfast'] = value ?? '';
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: _meals[dayName]!['lunch']!.isEmpty ? null : _meals[dayName]!['lunch'],
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select lunch',
                  ),
                  items: lunchOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value.length > 20 ? '${value.substring(0, 20)}...' : value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _meals[dayName]!['lunch'] = value ?? '';
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: _meals[dayName]!['dinner']!.isEmpty ? null : _meals[dayName]!['dinner'],
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select dinner',
                  ),
                  items: dinnerOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value.length > 20 ? '${value.substring(0, 20)}...' : value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _meals[dayName]!['dinner'] = value ?? '';
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: _meals[dayName]!['snacks']!.isEmpty ? null : _meals[dayName]!['snacks'],
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select snacks',
                  ),
                  items: snacksOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value.length > 20 ? '${value.substring(0, 20)}...' : value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _meals[dayName]!['snacks'] = value ?? '';
                    });
                  },
                ),
              ),
            ],
          ),
          const Divider(),
        ],
      );
    }).toList();
  }
}
