import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:universal_html/html.dart';

class CreateCouponScreen extends StatefulWidget {
  const CreateCouponScreen({super.key});

  @override
  State<CreateCouponScreen> createState() => _CreateCouponScreenState();
}

class _CreateCouponScreenState extends State<CreateCouponScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _termsController = TextEditingController();
  bool _isLoading = false;

  Future<void> createCoupon() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      try {
        await FirebaseFirestore.instance.collection('coupons').add({
          'code': _codeController.text.toString(),
          'terms': _termsController.text.toString(),
          'createdAt': DateTime.now()
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Coupon created successfully')),
        );

        _codeController.clear();
        _termsController.clear();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Coupon'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Coupon Code',border: OutlineInputBorder()),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter Code' : null,
              ),
              const SizedBox(
                height: 16,
              ),
              TextFormField(
                controller: _termsController,
                decoration:
                    const InputDecoration(labelText: 'Terms & Conditions',border: OutlineInputBorder()),
                maxLines: 4,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter Terms' : null,
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      height: 45,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: createCoupon,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)
                          ),
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white),
                        child: const Text('Create Coupon'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
