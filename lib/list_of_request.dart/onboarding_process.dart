import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen(
      {super.key, required int requestId, required String requestTitle});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _loading = false;
  List<dynamic> _onboardingList = [];
  int _currentPage = 1;
  final int _limit = 5;
  bool _hasNextPage = true;

  @override
  void initState() {
    super.initState();
    _fetchOnboardingList();
  }

  Future<void> _fetchOnboardingList() async {
    setState(() => _loading = true);
    try {
      final url = Uri.parse("http://localhost:3000/OnboardingMid/list");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _onboardingList = data;
          _hasNextPage = data.length == _limit;
        });
      } else {
        print("Failed to fetch: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      print("Error fetching list: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openDetails(Map<String, dynamic> onboarding) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OnboardingDetailsScreen(onboarding: onboarding),
      ),
    );
  }

  void _openForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OnboardingFormScreen(onSubmit: _fetchOnboardingList),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF009688),
        title: const Text("Onboarding"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _onboardingList.isEmpty
              ? const Center(child: Text("No Onboarding Records found"))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _onboardingList.length,
                        itemBuilder: (context, index) {
                          final ob = _onboardingList[index];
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
                                ob["displayName"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Email: ${ob["emailId"] ?? ""}"),
                                  Text("Phone: ${ob["phoneNumber"] ?? ""}"),
                                  Text("MID: ${ob["mid"] ?? ""}"),
                                ],
                              ),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 18),
                              onTap: () =>
                                  _openDetails(Map<String, dynamic>.from(ob)),
                            ),
                          );
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _currentPage > 1
                              ? () {
                                  setState(() => _currentPage--);
                                  _fetchOnboardingList();
                                }
                              : null,
                          child: const Text("Previous"),
                        ),
                        Text("Page $_currentPage"),
                        TextButton(
                          onPressed: _hasNextPage
                              ? () {
                                  setState(() => _currentPage++);
                                  _fetchOnboardingList();
                                }
                              : null,
                          child: const Text("Next"),
                        ),
                      ],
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

class OnboardingDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> onboarding;
  const OnboardingDetailsScreen({super.key, required this.onboarding});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Onboarding Details"),
        backgroundColor: const Color(0xFF009688),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: onboarding.entries.map((entry) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              child: ListTile(
                title: Text(
                  entry.key,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(entry.value?.toString() ?? ""),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class OnboardingFormScreen extends StatefulWidget {
  final VoidCallback onSubmit;
  const OnboardingFormScreen({super.key, required this.onSubmit});

  @override
  State<OnboardingFormScreen> createState() => _OnboardingFormScreenState();
}

class _OnboardingFormScreenState extends State<OnboardingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _midController = TextEditingController();

  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final formData = {
      "displayName": _displayNameController.text,
      "clientPhoneNumber": _phoneController.text,
      "clientMailId": _emailController.text,
      "machineId": _midController.text,
    };

    setState(() => _loading = true);
    try {
      final response = await http.post(
        Uri.parse("http://localhost:3000/OnboardingMid/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(formData),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Onboarding created successfully")),
        );
        widget.onSubmit();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.body}")),
        );
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Onboarding Request"),
        backgroundColor: const Color(0xFF009688),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _displayNameController,
                decoration: const InputDecoration(labelText: "Display Name *"),
                validator: (v) =>
                    v!.isEmpty ? "Display Name is required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email ID *"),
                validator: (v) => v!.isEmpty ? "Email ID is required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: "Phone Number *"),
                validator: (v) =>
                    v!.isEmpty ? "Phone Number is required" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _midController,
                decoration: const InputDecoration(labelText: "MID *"),
                validator: (v) => v!.isEmpty ? "MID is required" : null,
              ),
              const SizedBox(height: 20),
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF009688),
                      ),
                      onPressed: _submit,
                      child: const Text("Submit"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
