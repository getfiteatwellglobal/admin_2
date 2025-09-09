import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'dart:io';

class RecipeStep extends StatefulWidget {
  final Uint8List? recipeImage;
  final Future<void> Function() onPickImage;
  final String initialRecipeName;
  final List<String> initialIngredients;
  final List<String> initialDirections;
  final Function(String, List<String>, List<String>) onDataChanged;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const RecipeStep({
    super.key,
    required this.recipeImage,
    required this.onPickImage,
    required this.initialRecipeName,
    required this.initialIngredients,
    required this.initialDirections,
    required this.onDataChanged,
    required this.onBack,
    required this.onNext,
  });

  @override
  State<RecipeStep> createState() => _RecipeStepState();
}

class _RecipeStepState extends State<RecipeStep> {
  late final TextEditingController _nameController;
  final List<TextEditingController> _ingredientControllers = [];
  final List<TextEditingController> _directionControllers = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: widget.initialRecipeName);

    // Initialize ingredients
    _ingredientControllers.addAll(
      widget.initialIngredients.map((i) => TextEditingController(text: i)),
    );
    if (_ingredientControllers.isEmpty) _addIngredient();

    // Initialize directions
    _directionControllers.addAll(
      widget.initialDirections.map((d) => TextEditingController(text: d)),
    );
    if (_directionControllers.isEmpty) _addDirection();
  }

  void _addIngredient() {
    if (_isProcessing) return;
    setState(() {
      _ingredientControllers.add(TextEditingController());
      _saveData();
    });
  }

  void _removeIngredient(int index) {
    if (_isProcessing) return;
    setState(() {
      _ingredientControllers.removeAt(index).dispose();
      _saveData();
    });
  }

  void _addDirection() {
    if (_isProcessing) return;
    setState(() {
      _directionControllers.add(TextEditingController());
      _saveData();
    });
  }

  void _removeDirection(int index) {
    if (_isProcessing) return;
    setState(() {
      _directionControllers.removeAt(index).dispose();
      _saveData();
    });
  }

  List<String> _getIngredients() => _ingredientControllers
      .map((c) => c.text.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  List<String> _getDirections() => _directionControllers
      .map((c) => c.text.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  void _saveData() {
    widget.onDataChanged(
      _nameController.text,
      _getIngredients(),
      _getDirections(),
    );
  }

  Future<void> _validateAndProceed() async {
    if (_isProcessing) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isProcessing = true);
    try {
      widget.onNext();
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            _buildHeader(),
            const SizedBox(height: 20),

            // Recipe Name
            _buildRecipeNameField(),
            const SizedBox(height: 24),

            // Image Picker
            _buildImagePicker(),
            const SizedBox(height: 24),

            // Ingredients Section
            _buildIngredientsSection(),
            const SizedBox(height: 24),

            // Directions Section
            _buildDirectionsSection(),
            const SizedBox(height: 32),

            // Navigation Buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      'Recipe Details',
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.black
      ),
    );
  }

  Widget _buildRecipeNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Recipe Name*',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        prefixIcon: const Icon(Icons.restaurant),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      onChanged: (_) => _saveData(),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a recipe name';
        }
        return null;
      },
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recipe Image',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _isProcessing ? null : widget.onPickImage,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: widget.recipeImage != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                widget.recipeImage!,
                fit: BoxFit.cover,
              ),
            )
                : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo,
                  size: 40,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  "Tap to upload recipe image",
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ingredients',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text("Add Ingredient"),
              onPressed: _isProcessing ? null : _addIngredient,
              style: TextButton.styleFrom(
                foregroundColor: Colors.green[800],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._ingredientControllers.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: e.value,
                  enabled: !_isProcessing,
                  decoration: InputDecoration(
                    hintText: 'Ingredient ${e.key + 1}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    prefixIcon: const Icon(Icons.circle, size: 12),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: _isProcessing
                          ? null
                          : () => _removeIngredient(e.key),
                    ),
                  ),
                  onChanged: (_) => _saveData(),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildDirectionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Preparation Steps',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text("Add Step"),
              onPressed: _isProcessing ? null : _addDirection,
              style: TextButton.styleFrom(
                foregroundColor: Colors.green[800],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._directionControllers.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16, right: 8),
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.green[100],
                  child: Text(
                    '${e.key + 1}',
                    style: TextStyle(
                      color: Colors.green[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: e.value,
                  enabled: !_isProcessing,
                  decoration: InputDecoration(
                    hintText: 'Describe step ${e.key + 1}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: _isProcessing
                          ? null
                          : () => _removeDirection(e.key),
                    ),
                  ),
                  maxLines: 2,
                  onChanged: (_) => _saveData(),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: _isProcessing ? null : widget.onBack,
          child: const Text('Back'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[800],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: _isProcessing ? null : _validateAndProceed,
          child: _isProcessing
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : const Text('Next'),
        ),
      ],
    );
  }
}
