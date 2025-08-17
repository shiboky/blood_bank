import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddPostScreen extends StatefulWidget {
  final String username;
  final String userImage;

  const AddPostScreen({
    super.key,
    required this.username,
    required this.userImage,
  });

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedType = 'need';
  String _selectedBloodType = 'A+';
  String _description = '';
  String _location = '';
  String _phone = '';
  String? _selectedGovernorate;

  final List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  // قائمة المحافظات العراقية بالإنجليزية
  final List<String> iraqiGovernorates = [
    "Baghdad",
    "Basra",
    "Mosul",
    "Erbil",
    "Sulaymaniyah",
    "Najaf",
    "Karbala",
    "Dhi Qar",
    "Anbar",
    "Diyala",
    "Kirkuk",
    "Maysan",
    "Babylon",
    "Qadisiyyah",
    "Wasit",
    "Nineveh",
    "Saladin",
    "Halabja",
  ];

  Future<void> _savePost() async {
    if (_formKey.currentState!.validate() && _selectedGovernorate != null) {
      _formKey.currentState!.save();

      await FirebaseFirestore.instance.collection('posts').add({
        'type': _selectedType,
        'bloodType': _selectedBloodType,
        'description': _description,
        'location': _location,
        'phone': _phone,
        'username': widget.username,
        'userImage': widget.userImage,
        'governorate': _selectedGovernorate,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post added successfully')));

      Navigator.pop(
        context,
        true,
      ); // لإعلام الشاشة الرئيسية بأنه تم إضافة منشور
    } else if (_selectedGovernorate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a governorate')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Post type
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Post Type',
                  border: OutlineInputBorder(),
                ),
                value: _selectedType,
                items: const [
                  DropdownMenuItem(value: 'need', child: Text('Needs Blood')),
                  DropdownMenuItem(value: 'give', child: Text('Gives Blood')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 16),

              // Blood type
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Blood Type',
                  border: OutlineInputBorder(),
                ),
                value: _selectedBloodType,
                items: bloodTypes
                    .map(
                      (bt) => DropdownMenuItem(
                        value: bt,
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/blood_types/$bt.png',
                              width: 24,
                              height: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(bt),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedBloodType = val);
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (val) => _description = val ?? '',
                validator: (val) => (val == null || val.isEmpty)
                    ? 'Please enter description'
                    : null,
              ),
              const SizedBox(height: 16),

              // Location (text field)
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(),
                ),
                onSaved: (val) => _location = val ?? '',
                validator: (val) => (val == null || val.isEmpty)
                    ? 'Please enter location'
                    : null,
              ),
              const SizedBox(height: 16),

              // Phone
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                onSaved: (val) => _phone = val ?? '',
                validator: (val) => (val == null || val.isEmpty)
                    ? 'Please enter phone number'
                    : null,
              ),
              const SizedBox(height: 16),

              // Governorate dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Governorate',
                  border: OutlineInputBorder(),
                ),
                value: _selectedGovernorate,
                items: iraqiGovernorates
                    .map(
                      (gov) => DropdownMenuItem(value: gov, child: Text(gov)),
                    )
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedGovernorate = val;
                  });
                },
                validator: (val) =>
                    val == null ? 'Please select a governorate' : null,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _savePost,
                child: const Text('Add Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
