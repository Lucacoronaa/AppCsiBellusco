import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:squadra_csi/features/events/data/event_providers.dart';
import 'package:squadra_csi/features/events/domain/event_failure.dart';
import 'package:squadra_csi/features/events/domain/event_validators.dart';
import 'package:squadra_csi/features/team/presentation/team_providers.dart';

class AddVenueDialog extends ConsumerStatefulWidget {
  const AddVenueDialog({super.key});

  @override
  ConsumerState<AddVenueDialog> createState() => _AddVenueDialogState();
}

class _AddVenueDialogState extends ConsumerState<AddVenueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isSaving = false;
  bool _hasError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final team = ref.read(currentTeamProvider).value;
    if (team == null) {
      return;
    }

    setState(() {
      _isSaving = true;
      _hasError = false;
    });

    try {
      final venue = await ref
          .read(venueRepositoryProvider)
          .addVenue(
            teamId: team.id,
            name: _nameController.text,
            address: _addressController.text,
          );
      if (mounted) {
        Navigator.of(context).pop(venue);
      }
    } on EventFailure {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuovo campo'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Es. Oratorio San Luigi',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => isValidVenueName(value ?? '')
                  ? null
                  : 'Inserisci il nome del campo.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Indirizzo',
                hintText: 'Via, numero e paese',
              ),
              validator: (value) => isValidAddress(value ?? '')
                  ? null
                  : 'Inserisci un indirizzo completo.',
            ),
            if (_hasError) ...[
              const SizedBox(height: 12),
              Text(
                'Salvataggio non riuscito. Riprova.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Annulla'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: const Text('Salva'),
        ),
      ],
    );
  }
}
