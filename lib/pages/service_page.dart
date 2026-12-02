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
  Future<void> _openServiceForm(
    BuildContext context, {
    dynamic id,
    String? title,
    String? subtitle,
    String? iconName,
  }) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _ServiceFormDialog(
        isEdit: id != null,
        initialTitle: title,
        initialSubtitle: subtitle,
        initialIconName: iconName,
        iconOptions: iconOptions,
      ),
    );

    if (result == null) return; // user pressed Cancel
    if (!mounted) return;

    if (id == null) {
      await _addService(result['title']!, result['subtitle']!, result['icon']!);
    } else {
      await _updateService(
        id,
        result['title']!,
        result['subtitle']!,
        result['icon']!,
      );
    }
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

class _ServiceFormDialog extends StatefulWidget {
  final bool isEdit;
  final String? initialTitle;
  final String? initialSubtitle;
  final String? initialIconName;
  final Map<String, IconData> iconOptions;

  const _ServiceFormDialog({
    required this.isEdit,
    required this.iconOptions,
    this.initialTitle,
    this.initialSubtitle,
    this.initialIconName,
  });

  @override
  State<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<_ServiceFormDialog> {
  static const Color primaryGreen = Color.fromARGB(255, 10, 101, 16);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late String _selectedIconName;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _subtitleController = TextEditingController(
      text: widget.initialSubtitle ?? '',
    );
    _selectedIconName = widget.iconOptions.containsKey(widget.initialIconName)
        ? widget.initialIconName!
        : 'Other';
  }

  @override
  void dispose() {
    // Runs only after the dialog is completely removed from the tree
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEdit ? "Edit Service" : "Add Service",
        style: const TextStyle(
          color: primaryGreen,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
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
              TextFormField(
                controller: _subtitleController,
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
              DropdownButtonFormField<String>(
                initialValue: _selectedIconName,
                decoration: const InputDecoration(
                  labelText: "Select Icon",
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    color: primaryGreen,
                  ),
                ),
                items: widget.iconOptions.keys.map((name) {
                  return DropdownMenuItem(
                    value: name,
                    child: Row(
                      children: [
                        Icon(widget.iconOptions[name], color: primaryGreen),
                        const SizedBox(width: 10),
                        Text(name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedIconName = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            Navigator.pop(context, {
              'title': _titleController.text.trim(),
              'subtitle': _subtitleController.text.trim(),
              'icon': _selectedIconName,
            });
          },
          child: Text(widget.isEdit ? "Update" : "Add"),
        ),
      ],
    );
  }
}
