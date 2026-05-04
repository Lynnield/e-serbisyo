import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/service_service.dart';
import '../models/service_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService authService = AuthService();

  String selectedCategory = 'All';

  List<String> categories = [
    'All',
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
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFF0097A7),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0097A7),
        onPressed: _showAddServiceDialog,
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          // CATEGORY FILTER
          DropdownButton<String>(
            value: selectedCategory,
            items: categories
                .map((cat) =>
                    DropdownMenuItem(value: cat, child: Text(cat)))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedCategory = value!;
              });
            },
          ),

          const SizedBox(height: 10),

          // STREAM BUILDER (FIXED PART)
          Expanded(
            child: StreamBuilder<List<Service>>(
              stream: ServiceService().getServices(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No services yet"));
                }

                List<Service> services = snapshot.data!;

                List<Service> filteredServices =
                    selectedCategory == 'All'
                        ? services
                        : services
                            .where((s) => s.category == selectedCategory)
                            .toList();

                if (filteredServices.isEmpty) {
                  return const Center(child: Text("No services found"));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filteredServices.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final service = filteredServices[index];

                    return GestureDetector(
                      onTap: () => _showServiceDetails(service),
                      child: Card(
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  child: Image.asset(
                                    service.imagePath,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: Text(
                                    service.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),

                            // MENU BUTTON
                            Positioned(
                              right: 0,
                              child: PopupMenuButton(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    _showEditDialog(service);
                                  } else if (value == 'delete') {
                                    await ServiceService()
                                        .deleteService(service.id);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                      value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(
                                      value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

  // ADD SERVICE
  void _showAddServiceDialog() {
    TextEditingController title = TextEditingController();
    TextEditingController description = TextEditingController();
    TextEditingController price = TextEditingController();

    String category = 'Plumbing';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Service"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: "Title"),
                ),

                DropdownButton<String>(
                  value: category,
                  items: categories
                      .where((c) => c != 'All')
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      category = val!;
                    });
                  },
                ),

                TextField(
                  controller: description,
                  decoration:
                      const InputDecoration(labelText: "Description"),
                ),

                TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: "Price"),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await ServiceService().addService(
                  Service(
                    id: DateTime.now().toString(),
                    title: title.text,
                    category: category,
                    description: description.text,
                    price: double.tryParse(price.text) ?? 0,
                    imagePath: 'assets/sample.jpg',
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("Save"),
            )
          ],
        );
      },
    );
  }

  // EDIT SERVICE
  void _showEditDialog(Service service) {
    TextEditingController title =
        TextEditingController(text: service.title);
    TextEditingController description =
        TextEditingController(text: service.description);
    TextEditingController price =
        TextEditingController(text: service.price.toString());

    String category = service.category;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Service"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: title),
                DropdownButton<String>(
                  value: category,
                  items: categories
                      .where((c) => c != 'All')
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    category = val!;
                  },
                ),
                TextField(controller: description),
                TextField(controller: price),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await ServiceService().updateService(
                  service.id,
                  Service(
                    id: service.id,
                    title: title.text,
                    category: category,
                    description: description.text,
                    price: double.tryParse(price.text) ?? 0,
                    imagePath: service.imagePath,
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("Update"),
            )
          ],
        );
      },
    );
  }

  // DETAILS
  void _showServiceDetails(Service service) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(service.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(service.imagePath),
              const SizedBox(height: 10),
              Text("Category: ${service.category}"),
              Text("Price: ₱${service.price}"),
              const SizedBox(height: 10),
              Text(service.description),
            ],
          ),
        );
      },
    );
  }
}
