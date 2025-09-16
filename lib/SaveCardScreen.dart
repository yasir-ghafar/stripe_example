import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class SaveCardScreen extends StatefulWidget {
  const SaveCardScreen({Key? key}) : super(key: key);

  @override
  State<SaveCardScreen> createState() => _SaveCardScreenState();
}

class _SaveCardScreenState extends State<SaveCardScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  bool _isCardComplete = false;
  String? _savedPaymentMethodId;

  Future<void> _saveCard() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter card holder name")),
      );
      return;
    }

    if (!_isCardComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete card details")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: _nameController.text,
            ),
          ),
        ),
      );

      setState(() {
        _savedPaymentMethodId = paymentMethod.id;
      });

      // ✅ Send this ID to your backend
      debugPrint("PaymentMethod ID: ${paymentMethod.id}");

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Save Card"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Card Holder Name",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black26, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CardFormField(
                  onCardChanged: (card) {
                    setState(() {
                      _isCardComplete = card?.complete ?? false;
                    });
                  },
                  style: CardFormStyle(
                    textColor: Colors.black,
                    placeholderColor: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: (_isLoading ||
                    _nameController.text.isEmpty ||
                    !_isCardComplete)
                    ? null
                    : _saveCard,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save Card"),
              ),
              if (_savedPaymentMethodId != null) ...[
                const SizedBox(height: 20),
                Text(
                  "Saved Payment Method ID:\n$_savedPaymentMethodId",
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
