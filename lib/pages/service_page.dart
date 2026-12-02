import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  static const Color primaryGreen = Color.fromARGB(255, 10, 101, 16);

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> services = [];

  bool _isLoading = true;

  // Predefined icons
  final Map<String, IconData> iconOptions = {
    "Car Rental": Icons.car_rental,
    "Support": Icons.support_agent,
    "Pickup/Drop": Icons.location_on,
    "Payment": Icons.payment,
    "Other": Icons.miscellaneous_services,
  };

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  // ============================
  // READ: Fetch Services
  // ============================
  Future<void> _fetchServices() async {
    try {
      final data = await supabase
          .from('services')
          .select()
          .order('id', ascending: true);

      if (!mounted) return;

      setState(() {
        services = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage("Error loading services: $e");
    }
  }

  // ============================
  // CREATE: Add New Service
  // ============================
  Future<void> _addService(
    String title,
    String subtitle,
    String iconName,
  ) async {
    try {
      await supabase.from('services').insert({
        'title': title,
        'subtitle': subtitle,
        'icon_name': iconName,
      });

      await _fetchServices();

      if (!mounted) return;

      _showMessage("Service added successfully!");
    } catch (e) {
      if (!mounted) return;
      _showMessage("Error adding service: $e");
    }
  }

  // ============================
  // UPDATE: Edit Existing Service
  // ============================
  Future<void> _updateService(
    dynamic id,
    String title,
    String subtitle,
    String iconName,
  ) async {
    try {
      await supabase
          .from('services')
          .update({'title': title, 'subtitle': subtitle, 'icon_name': iconName})
          .eq('id', id);

      await _fetchServices();

      if (!mounted) return;

      _showMessage("Service updated successfully!");
    } catch (e) {
      if (!mounted) return;
      _showMessage("Error updating service: $e");
    }
  }

  // ============================
  // DELETE: Remove Service
  // ============================
  Future<void> _deleteService(dynamic id) async {
    try {
      await supabase.from('services').delete().eq('id', id);

      await _fetchServices();

      if (!mounted) return;

      _showMessage("Service deleted successfully!");
    } catch (e) {
      if (!mounted) return;
      _showMessage("Error deleting service: $e");
    }
  }

  // Display messages
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: primaryGreen),
    );
  }

  // ============================
  // MAIN UI
  // ============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text(
          "Our Services",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),

      // Add Service Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        onPressed: () => _openServiceForm(context),
        child: const Icon(Icons.add),
      ),

      // Display Services
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : services.isEmpty
          ? const Center(
              child: Text(
                "No services available.\nTap + to add a service.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : RefreshIndicator(
              color: primaryGreen,
              onRefresh: _fetchServices,
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: services.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final service = services[index];

                  return _serviceCard(
                    service['id'],
                    service['icon_name'] ?? 'Other',
                    service['title'] ?? '',
                    service['subtitle'] ?? '',
                  );
                },
              ),
            ),
    );
  }

  // ============================
  // SERVICE CARD
  // ============================
  Widget _serviceCard(
    dynamic id,
    String iconName,
    String title,
    String subtitle,
  ) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            // Service Icon
            Icon(
              iconOptions[iconName] ?? Icons.miscellaneous_services,
              size: 38,
              color: primaryGreen,
            ),

            const SizedBox(width: 15),

            // Service Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),

            // Edit and Delete Buttons
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: primaryGreen),
                  onPressed: () {
                    _openServiceForm(
                      context,
                      id: id,
                      title: title,
                      subtitle: subtitle,
                      iconName: iconName,
                    );
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    _confirmDelete(id);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================
  // CREATE + UPDATE FORM
  // ============================
  void _openServiceForm(
    BuildContext context, {
    dynamic id,
    String? title,
    String? subtitle,
    String? iconName,
  }) {
    final titleController = TextEditingController(text: title ?? '');

    final subtitleController = TextEditingController(text: subtitle ?? '');

    final formKey = GlobalKey<FormState>();

    String selectedIconName = iconOptions.containsKey(iconName)
        ? iconName!
        : 'Other';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                id == null ? "Add Service" : "Edit Service",
                style: const TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: "Service Title",
                          prefixIcon: Icon(Icons.title, color: primaryGreen),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter service title";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 15),

                      // Description
                      TextFormField(
                        controller: subtitleController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Description",
                          prefixIcon: Icon(
                            Icons.description_outlined,
                            color: primaryGreen,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter description";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 15),

                      // Icon Selection
                      DropdownButtonFormField<String>(
                        initialValue: selectedIconName,
                        decoration: const InputDecoration(
                          labelText: "Select Icon",
                          prefixIcon: Icon(
                            Icons.category_outlined,
                            color: primaryGreen,
                          ),
                        ),
                        items: iconOptions.keys.map((name) {
                          return DropdownMenuItem(
                            value: name,
                            child: Row(
                              children: [
                                Icon(iconOptions[name], color: primaryGreen),
                                const SizedBox(width: 10),
                                Text(name),
                              ],
                            ),
                          );
                        }).toList(),

                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedIconName = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                // Cancel
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    titleController.dispose();
                    subtitleController.dispose();
                  },
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                // Add / Update
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    final serviceTitle = titleController.text.trim();

                    final serviceSubtitle = subtitleController.text.trim();

                    Navigator.pop(dialogContext);

                    titleController.dispose();
                    subtitleController.dispose();

                    if (id == null) {
                      await _addService(
                        serviceTitle,
                        serviceSubtitle,
                        selectedIconName,
                      );
                    } else {
                      await _updateService(
                        id,
                        serviceTitle,
                        serviceSubtitle,
                        selectedIconName,
                      );
                    }
                  },
                  child: Text(id == null ? "Add" : "Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================
  // DELETE CONFIRMATION
  // ============================
  void _confirmDelete(dynamic id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Service"),
        content: const Text("Are you sure you want to delete this service?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              _deleteService(id);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
