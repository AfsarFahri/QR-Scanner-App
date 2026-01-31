import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'tickets_provider.dart';

class AddTicketDialog extends StatefulWidget {
  const AddTicketDialog({super.key});

  @override
  State<AddTicketDialog> createState() => _AddTicketDialogState();
}

class _AddTicketDialogState extends State<AddTicketDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addTicket() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);
    final success = await context.read<TicketProvider>().addTicket(name);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ticket Added')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to add ticket')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Ticket'),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Ticket Name',
          hintText: 'e.g. Movie',
          fillColor: Theme.of(context).brightness == Brightness.light
              ? const Color.fromARGB(255, 224, 223, 228)
              : const Color.fromARGB(255, 34, 34, 40),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _addTicket, child: const Text('Add')),
      ],
    );
  }
}
