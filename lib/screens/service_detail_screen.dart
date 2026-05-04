import 'package:flutter/material.dart';
import '../models/service_model.dart';

class ServiceDetailScreen extends StatelessWidget {
  final Service service;

  const ServiceDetailScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(service.title),
        backgroundColor: const Color(0xFF0097A7),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            service.imagePath.isNotEmpty
                ? Image.network(service.imagePath)
                : Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 80),
                  ),

            const SizedBox(height: 20),

            Text(
              service.title,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text("Category: ${service.category}"),
            Text("Price: ₱${service.price}"),

            const SizedBox(height: 20),

            const Text(
              "Description",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            Text(service.description),
          ],
        ),
      ),
    );
  }
}
