import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../services/service_service.dart';

class EditServiceScreen extends StatefulWidget {
  final Service service;

  const EditServiceScreen({super.key, required this.service});

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController priceController;

  final ServiceService serviceService = ServiceService();

  late String selectedCategory;

  final List<String> categories = [
    'Plumbing',
    'Electrical',
    'Tutoring',
    'Cleaning',
    'Carpentry'
  ];

  @override
  void initState() {
    super.initState();
    titleController =
        TextEditingController(text: widget.service.title);
    descriptionController =
        TextEditingController(text: widget.service.description);
    priceController =
        TextEditingController(text: widget.service.price.toString());
    selectedCategory = widget.service.category;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Service"),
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
                await serviceService.updateService(
                  widget.service.id,
                  Service(
                    id: widget.service.id,
                    title: titleController.text,
                    category: selectedCategory,
                    description: descriptionController.text,
                    price:
                        double.tryParse(priceController.text) ?? 0,
                    imagePath: widget.service.imagePath,
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("Update Service"),
            )
          ],
        ),
      ),
    );
  }
}
