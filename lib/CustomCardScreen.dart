import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class CustomCardFormScreen extends StatefulWidget {
  const CustomCardFormScreen({Key? key}) : super(key: key);

  @override
  State<CustomCardFormScreen> createState() => _CustomCardFormScreenState();
}

class _CustomCardFormScreenState extends State<CustomCardFormScreen> {
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final _countryController = TextEditingController();
  final _zipController = TextEditingController();

  bool _isLoading = false;
  String? _paymentMethodId;

  Future<void> _saveCard() async {
    setState(() => _isLoading = true);

    try {
      // 🔑 Create card params from fields
      final card = CardDetails(
        number: _numberController.text,
        expirationMonth: int.parse(_expiryController.text.split('/')[0]),
        expirationYear: int.parse(_expiryController.text.split('/')[1]),
        cvc: _cvcController.text,
      );

      // Tell Stripe about these details
      await Stripe.instance.dangerouslyUpdateCardDetails(card);

      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: _nameController.text,
              email: "customer@example.com",
              address: Address(
                country: _countryController.text,
                postalCode: _zipController.text,
                city: '',
                line2: '',
                line1: '',
                state: '',
              ),
            ),
          ),
        ),
      );

      setState(() => _paymentMethodId = paymentMethod.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Card saved: ${paymentMethod.id}")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Billing Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField("Card Holder Name", _nameController),
            _buildTextField("Card Number", _numberController,
                inputType: TextInputType.number),
            Row(
              children: [
                Expanded(
                    child: _buildTextField("MM/YY", _expiryController,
                        inputType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(
                    child: _buildTextField("CVV", _cvcController,
                        inputType: TextInputType.number)),
              ],
            ),
            _buildTextField("Billing Country", _countryController),
            _buildTextField("Zip Code", _zipController,
                inputType: TextInputType.number),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveCard,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Complete Booking"),
            ),
            if (_paymentMethodId != null) ...[
              const SizedBox(height: 20),
              Text("Saved PaymentMethod ID: $_paymentMethodId"),
            ]
          ],
        ),
      ),
    );
  }
}