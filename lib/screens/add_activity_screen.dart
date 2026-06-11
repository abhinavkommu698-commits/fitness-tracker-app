import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter exercise name';
    return null;
  }

  String? _validateType(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter exercise type';
    return null;
  }

  String? _validateDuration(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter duration';
    if (int.tryParse(value) == null) return 'Enter a valid number';
    if (int.parse(value) <= 0) return 'Duration must be greater than 0';
    return null;
  }

  String? _validateCalories(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter calories';
    if (int.tryParse(value) == null) return 'Enter a valid number';
    if (int.parse(value) <= 0) return 'Calories must be greater than 0';
    return null;
  }

  Future<void> _saveActivity() async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ActivityProvider>();
      try {
        await provider.addActivity(
          exerciseName: _nameController.text.trim(),
          exerciseType: _typeController.text.trim(),
          durationMinutes: int.parse(_durationController.text.trim()),
          caloriesBurned: int.parse(_caloriesController.text.trim()),
          date: DateTime.now(),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Activity saved successfully')),
          );
          _nameController.clear();
          _typeController.clear();
          _durationController.clear();
          _caloriesController.clear();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Activity'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Exercise Name'),
                validator: _validateName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Exercise Type'),
                validator: _validateType,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                keyboardType: TextInputType.number,
                validator: _validateDuration,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caloriesController,
                decoration: const InputDecoration(labelText: 'Calories Burned'),
                keyboardType: TextInputType.number,
                validator: _validateCalories,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saveActivity,
                  child: const Text('Save Activity'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
