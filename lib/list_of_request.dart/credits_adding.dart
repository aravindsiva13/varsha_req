import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

const String baseUrl = "http://localhost:3000/CreditsAdding/create";

class CreditsListScreen extends StatefulWidget {
  const CreditsListScreen(
      {super.key, required int requestId, required String requestTitle});

  @override
  State<CreditsListScreen> createState() => _CreditsListScreenState();
}

class _CreditsListScreenState extends State<CreditsListScreen> {
  bool _loading = false;
  List<dynamic> _credits = [];
  int _currentPage = 1;
  final int _limit = 10;
  bool _hasNextPage = true;

  @override
  void initState() {
    super.initState();
    _fetchList();
  }

  Future<void> _fetchList() async {
    setState(() => _loading = true);
    try {
      final url = Uri.parse("http://localhost:3000/CreditsAdding/list");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _credits = data;
          _hasNextPage = data.length == _limit;
        });
      } else {
        debugPrint(
            "Failed fetch credits: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      debugPrint("Error fetching credits: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openDetails(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreditsDetailsScreen(item: item),
      ),
    );
  }

  void _openForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreditsFormScreen(onSubmit: _fetchList),
      ),
    );
    await _fetchList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF009688),
        title: const Text("Credits Adding"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _credits.isEmpty
              ? const Center(child: Text("No credits found"))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 8),
                        itemCount: _credits.length,
                        itemBuilder: (context, index) {
                          final c = _credits[index];
                          final clientName = c['clientName'] ?? '';
                          final clientId = c['clientId'] ?? '';
                          final portal = c['portal'] ?? '';
                          final resetInterval = c['creditResetInterval'] ?? '';
                          final credits = c['credits']?.toString() ?? '';

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            elevation: 4,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              title: Text(
                                clientName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),
                                  Text("Client ID: $clientId"),
                                  Text("Portal: $portal"),
                                  Text("Reset Interval: $resetInterval"),
                                  Text("Credits: $credits"),
                                ],
                              ),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () =>
                                  _openDetails(Map<String, dynamic>.from(c)),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: _currentPage > 1
                                ? () {
                                    setState(() => _currentPage--);
                                    _fetchList();
                                  }
                                : null,
                            child: const Text("Previous"),
                          ),
                          Text("Page $_currentPage"),
                          TextButton(
                            onPressed: _hasNextPage
                                ? () {
                                    setState(() => _currentPage++);
                                    _fetchList();
                                  }
                                : null,
                            child: const Text("Next"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF009688),
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CreditsDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> item;
  const CreditsDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final entries = item.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Credits Details"),
        backgroundColor: const Color(0xFF009688),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.separated(
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final e = entries[index];
            return Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              child: ListTile(
                title: Text(
                  e.key,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(e.value?.toString() ?? ""),
              ),
            );
          },
        ),
      ),
    );
  }
}

class CreditsFormScreen extends StatefulWidget {
  final VoidCallback onSubmit;
  const CreditsFormScreen({super.key, required this.onSubmit});

  @override
  State<CreditsFormScreen> createState() => _CreditsFormScreenState();
}

class _CreditsFormScreenState extends State<CreditsFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameController = TextEditingController();
  final _clientIdController = TextEditingController();
  String _portal = "iCloud";
  String? _resetInterval;
  String _addInitial = "No";
  final _balanceNowController = TextEditingController();
  final _creditsTypeController = TextEditingController();
  final _creditsController = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientIdController.dispose();
    _balanceNowController.dispose();
    _creditsTypeController.dispose();
    _creditsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_resetInterval == null || _resetInterval!.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Select Reset Interval")));
      return;
    }
    if (_addInitial == 'Yes' && (_balanceNowController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Enter Balance Now")));
      return;
    }

    final formData = {
      "clientName": _clientNameController.text.trim(),
      "clientId": _clientIdController.text.trim(),
      "portal": _portal,
      "creditResetInterval": _resetInterval,
      "addInitialBalance": _addInitial,
      "balanceNow":
          _addInitial == 'Yes' ? _balanceNowController.text.trim() : null,
      "creditsType": _creditsTypeController.text.trim(),
      "credits": _creditsController.text.trim(),
    };

    setState(() => _loading = true);
    try {
      final response = await http.post(
        Uri.parse("http://localhost:3000/CreditsAdding/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(formData),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Credits created successfully")),
        );
        widget.onSubmit();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.body}")),
        );
      }
    } catch (e) {
      debugPrint("Error creating credits: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Network error")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Credits"),
        backgroundColor: const Color(0xFF009688),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _clientNameController,
                      decoration:
                          const InputDecoration(labelText: "Client Name *"),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _clientIdController,
                      decoration:
                          const InputDecoration(labelText: "Client ID *"),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _portal,
                      decoration: const InputDecoration(labelText: "Portal *"),
                      items: const [
                        DropdownMenuItem(
                            value: "iCloud", child: Text("iCloud")),
                        DropdownMenuItem(
                            value: "eCloud", child: Text("eCloud")),
                      ],
                      onChanged: (v) => setState(() => _portal = v!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _resetInterval,
                      decoration: const InputDecoration(
                          labelText: "Credit Reset Interval *"),
                      items: const [
                        DropdownMenuItem(
                            value: "Monthly", child: Text("Monthly")),
                        DropdownMenuItem(value: "Daily", child: Text("Daily")),
                        DropdownMenuItem(
                            value: "Quarterly", child: Text("Quarterly")),
                        DropdownMenuItem(
                            value: "Yearly", child: Text("Yearly")),
                      ],
                      onChanged: (v) => setState(() => _resetInterval = v),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _addInitial,
                      decoration: const InputDecoration(
                          labelText: "Add Initial Balance *"),
                      items: const [
                        DropdownMenuItem(value: "Yes", child: Text("Yes")),
                        DropdownMenuItem(value: "No", child: Text("No")),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _addInitial = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    if (_addInitial == 'Yes') ...[
                      TextFormField(
                        controller: _balanceNowController,
                        decoration:
                            const InputDecoration(labelText: "Balance Now *"),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (_addInitial == 'Yes' &&
                              (v == null || v.trim().isEmpty)) {
                            return "Required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _creditsTypeController,
                      decoration:
                          const InputDecoration(labelText: "Credits Type *"),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _creditsController,
                      decoration: const InputDecoration(labelText: "Credits *"),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 18),
                    _loading
                        ? const Center(child: CircularProgressIndicator())
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF009688),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _submit,
                              child: const Text(
                                "Submit",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.white),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
