import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateAccountScreen extends StatefulWidget {
  final User? user; // مستخدم Firebase، قد يكون null لو إنشاء حساب عادي

  CreateAccountScreen({this.user});

  @override
  _CreateAccountScreenState createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController secondNameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  int passwordStrength = 0;
  bool showPasswordStrength = false; // حالة ظهور المؤشر

  String emailFromUser = '';

  // قائمة المحافظات العراقية بالإنجليزية
  final List<String> iraqiProvinces = [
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

  String? selectedProvince;

  int calculatePasswordStrength(String pass) {
    int strength = 0;
    if (pass.length >= 8) strength++;
    if (RegExp(r'[A-Z]').hasMatch(pass)) strength++;
    if (RegExp(r'[0-9]').hasMatch(pass)) strength++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(pass)) strength++;
    return strength;
  }

  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) return "Username is required";
    if (value.length < 4) return "Username must be at least 4 characters";
    if (value.contains(' ')) return "Username cannot contain spaces";
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return "Username can contain only letters, numbers, and _";
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      emailFromUser = widget.user!.email ?? '';
      usernameController.text =
          widget.user!.displayName?.replaceAll(' ', '_') ?? '';
      firstNameController.text = '';
      secondNameController.text = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset("assets/3.png", height: 50),
                    const Text(
                      "Create account",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Image.asset("assets/2.png", height: 50),
                  ],
                ),
                const SizedBox(height: 20),

                _buildTextField("First Name", controller: firstNameController),
                _buildTextField(
                  "Second Name",
                  controller: secondNameController,
                ),
                _buildTextField(
                  "Username",
                  controller: usernameController,
                  validator: validateUsername,
                ),
                _buildTextField("Phone Number", controller: phoneController),
                _buildPasswordField("Password", controller: passwordController),

                // Dropdown for Location instead of text field
                Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      hintText: "Location",
                      filled: true,
                      fillColor: Colors.pink[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    value: selectedProvince,
                    items: iraqiProvinces.map((province) {
                      return DropdownMenuItem<String>(
                        value: province,
                        child: Text(province),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedProvince = value;
                        locationController.text = value ?? '';
                      });
                    },
                    validator: (value) => value == null || value.isEmpty
                        ? "Location is required"
                        : null,
                  ),
                ),

                const SizedBox(height: 15),
                Text("Personal card"),
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.pink[100],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(Icons.add_photo_alternate_outlined, size: 60),
                ),

                const SizedBox(height: 15),

                ElevatedButton.icon(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      try {
                        // تحقق من تفرد اسم المستخدم
                        final usernameQuery = await _firestore
                            .collection('users')
                            .where(
                              'username',
                              isEqualTo: usernameController.text,
                            )
                            .get();

                        if (usernameQuery.docs.isNotEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Username already taken!")),
                          );
                          return;
                        }

                        String emailToUse = emailFromUser;
                        String passwordToUse = passwordController.text;

                        if (emailToUse.isEmpty) {
                          if (usernameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Username is required")),
                            );
                            return;
                          }
                          emailToUse = "${usernameController.text}@example.com";
                        }

                        if (passwordToUse.isEmpty) {
                          passwordToUse = 'DefaultPassword123!';
                        }

                        if (widget.user == null) {
                          await _auth.createUserWithEmailAndPassword(
                            email: emailToUse,
                            password: passwordToUse,
                          );
                        }

                        // حفظ اسم المستخدم في مجموعة userNames (اختياري)
                        await _firestore
                            .collection('usernames')
                            .doc(usernameController.text)
                            .set({'uid': _auth.currentUser!.uid});

                        // حفظ بيانات المستخدم
                        await _firestore
                            .collection('users')
                            .doc(_auth.currentUser!.uid)
                            .set({
                              'firstName': firstNameController.text,
                              'secondName': secondNameController.text,
                              'username': usernameController.text,
                              'phone': phoneController.text,
                              'location': locationController.text,
                              'email': emailToUse,
                            });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Account created successfully!"),
                          ),
                        );

                        Navigator.pushReplacementNamed(context, '/home');
                      } catch (e) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text("Error: $e")));
                      }
                    }
                  },
                  label: Text("Next"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[300],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 130,
                      vertical: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint, {
    bool isPassword = false,
    Widget? suffix,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    TextEditingController? controller,
    void Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        onChanged: onChanged,
        validator:
            validator ??
            (value) =>
                value == null || value.isEmpty ? "$hint is required" : null,
        decoration: InputDecoration(
          hintText: hint,
          suffix: suffix,
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: Colors.pink[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(String hint, {TextEditingController? controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextFormField(
            controller: controller,
            obscureText: true,
            onChanged: (value) {
              setState(() {
                showPasswordStrength = value.isNotEmpty;
                passwordStrength = calculatePasswordStrength(value);
              });
            },
            validator: (value) =>
                value == null || value.isEmpty ? "$hint is required" : null,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.pink[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          showPasswordStrength
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: List.generate(4, (index) {
                    Color color;
                    if (index < passwordStrength) {
                      switch (passwordStrength) {
                        case 1:
                          color = Colors.red;
                          break;
                        case 2:
                          color = Colors.orange;
                          break;
                        case 3:
                          color = Colors.yellow;
                          break;
                        case 4:
                          color = Colors.green;
                          break;
                        default:
                          color = Colors.grey;
                      }
                    } else {
                      color = Colors.grey[300]!;
                    }
                    return Container(
                      margin: EdgeInsets.symmetric(horizontal: 2),
                      width: 30,
                      height: 5,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    );
                  }),
                )
              : SizedBox.shrink(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    secondNameController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    locationController.dispose();
    super.dispose();
  }
}
