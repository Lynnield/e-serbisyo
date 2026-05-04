import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../services/service_service.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  final ServiceService serviceService = ServiceService();

  String selectedCategory = 'Plumbing';

  final List<String> categories = [
    'Plumbing',
    'Electrical',
    'Tutoring',
    'Cleaning',
    'Carpentry'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Service"),
        backgroundColor: const Color(0xFF0097A7),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Service Title"),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              items: categories
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
              decoration: const InputDecoration(labelText: "Category"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),

            const SizedBox(height: 10),

            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0097A7),
              ),
              onPressed: () async {
                await serviceService.addService(
                  Service(
                    id: DateTime.now().toString(),
                    title: titleController.text,
                    category: selectedCategory,
                    description: descriptionController.text,
                    price:
                        double.tryParse(priceController.text) ?? 0,
                    imagePath: "", // for now empty
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("Add Service"),
            )
          ],
        ),
      ),
    );
  }
}
