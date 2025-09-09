import 'dart:typed_data';

import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../shared/customtextfield.dart';

class EventInfoStep extends StatelessWidget {
  final TextEditingController hosterNameController;
  final TextEditingController hosterPhoneController;
  final TextEditingController battleNameController;
  final TextEditingController hostVenueController;
  final List<Contact> selectedJudges;
  final List<Contact> selectedContestants;
  final VoidCallback onAddJudge;
  final VoidCallback onAddContestant;
  final Function(Contact) onRemoveJudge;
  final Function(Contact) onRemoveContestant;
  final Uint8List? firstImage;
  final Uint8List? secondImage;
  final Future<void> Function() onPickFirstImage;
  final Future<void> Function() onPickSecondImage;
  final VoidCallback onNext;
  final VoidCallback onAddExternalJudge;
  final VoidCallback onAddExternalContestant;

  const EventInfoStep({
    super.key,
    required this.hosterNameController,
    required this.hosterPhoneController,
    required this.battleNameController,
    required this.hostVenueController,
    required this.selectedJudges,
    required this.selectedContestants,
    required this.onAddJudge,
    required this.onRemoveJudge,
    required this.onAddContestant,
    required this.onRemoveContestant,
    required this.firstImage,
    required this.secondImage,
    required this.onPickFirstImage,
    required this.onPickSecondImage,
    required this.onNext,
    required this.onAddExternalJudge,
    required this.onAddExternalContestant,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hoster Information Section
            const Text(
              "Hoster Information",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: hosterNameController,
              hint: "Hoster Name",
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter hoster name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: hosterPhoneController,
              hint: "Hoster Phone",
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter hoster phone';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Event Information Section
            const Text(
              "Event Information",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: battleNameController,
              hint: "Battle Name",
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a battle name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: hostVenueController,
              hint: "Host Venue",
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a venue';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Judges Section
            _buildContactSection(
              title: "Judges",
              buttonText: "Add Internal Judges",
              buttonText2: "Add External Judges",
              contacts: selectedJudges,
              onAdd: onAddJudge,
              onAddExternal: onAddExternalJudge,
              onRemove: onRemoveJudge,
              emptyText: "No judges added",
            ),
            const SizedBox(height: 24),

            // Contestants Section
            _buildContactSection(
              title: "Contestants",
              buttonText: "Add Internal Contestants",
              buttonText2: "Add External Contestants",
              contacts: selectedContestants,
              onAdd: onAddContestant,
              onAddExternal: onAddExternalContestant,
              onRemove: onRemoveContestant,
              emptyText: "No contestants added",
            ),
            const SizedBox(height: 24),

            // Image Upload Section
            const Text(
              "Event Flyer",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildImageUploader(
                    imageBytes: firstImage,
                    onTap: onPickFirstImage,
                    label: "Primary Image*",
                    isRequired: false,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageUploader(
                    imageBytes: secondImage,
                    onTap: onPickSecondImage,
                    label: "Secondary Image",
                    isRequired: false,
                  ),
                ),
              ],
            ),

            // Next Button
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white),
              onPressed: onNext,
              child: const Text(
                "Next",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection({
    required String title,
    required String buttonText,
    required String buttonText2,
    required List<Contact> contacts,
    required VoidCallback onAdd,
    required VoidCallback onAddExternal,
    required Function(Contact) onRemove,
    required String emptyText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.add, size: 20),
          label: Text(buttonText),
          style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white),
          onPressed: onAdd,
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          icon: const Icon(Icons.add, size: 20),
          label: Text(buttonText2),
          style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white),
          onPressed: onAddExternal,
        ),
        const SizedBox(height: 8),
        if (contacts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              emptyText,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          )
        else
          Column(
            children: contacts
                .map((contact) => ListTile(
                      title: Text(
                        contact.displayName ?? 'No Name',
                        style: const TextStyle(fontSize: 16),
                      ),
                      subtitle: Text(
                        contact.phones.isNotEmpty
                            ? contact.phones.first.number ?? 'No phone'
                            : 'No phone',
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => onRemove(contact),
                      ),
                    ))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildImageUploader({
    required Uint8List? imageBytes, // use bytes for web
    required VoidCallback onTap,
    required String label,
    required bool isRequired,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
            if (isRequired)
              const Text(
                '*',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(
                color: imageBytes == null && isRequired
                    ? Colors.red
                    : Colors.grey[300]!,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: imageBytes == null
                ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo,
                  size: 40,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  "Tap to upload",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            )
                : ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: kIsWeb
                  ? Image.memory(imageBytes, fit: BoxFit.cover)
                  : Image.memory(imageBytes, fit: BoxFit.cover),
            ),
          ),
        ),
        if (imageBytes == null && isRequired)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'This image is required',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
