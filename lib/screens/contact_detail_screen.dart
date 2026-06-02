import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../models/contact.dart';
import '../providers/contact_provider.dart';
import '../data/static_data.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/loading_overlay.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact? contact;

  const ContactDetailScreen({super.key, this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _companyController;
  late TextEditingController _notesController;
  late String _status;
  late String _priority;
  bool _isEditing = false;
  bool _isLoading = false;
  bool _isNew = false;

  @override
  void initState() {
    super.initState();
    _isNew = widget.contact == null;
    _isEditing = _isNew;
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _emailController =
        TextEditingController(text: widget.contact?.email ?? '');
    _phoneController =
        TextEditingController(text: widget.contact?.phone ?? '');
    _companyController =
        TextEditingController(text: widget.contact?.company ?? '');
    _notesController =
        TextEditingController(text: widget.contact?.notes ?? '');
    _status = widget.contact?.status ?? 'Active';
    _priority = widget.contact?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveContact() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final contactProvider = context.read<ContactProvider>();
      final contact = Contact(
        id: widget.contact?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        company: _companyController.text.trim(),
        notes: _notesController.text.trim(),
        status: _status,
        priority: _priority,
        interactions: widget.contact?.interactions ?? [],
        createdAt: widget.contact?.createdAt ?? DateTime.now(),
      );

      if (_isNew) {
        await contactProvider.addContact(contact);
      } else {
        await contactProvider.updateContact(contact);
      }

      setState(() {
        _isLoading = false;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isNew ? 'Contact created' : 'Contact updated'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        if (_isNew) Navigator.pop(context);
      }
    }
  }

  Future<void> _deleteContact() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text(
          'Delete Contact',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this contact? This action cannot be undone.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.contact != null) {
      setState(() => _isLoading = true);
      await context.read<ContactProvider>().deleteContact(widget.contact!.id);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact deleted'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _showAddInteractionDialog() {
    String type = 'Email';
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: const Text(
            'Add Interaction',
            style: TextStyle(color: AppTheme.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomDropdown(
                label: 'Type',
                value: type,
                items: StaticData.interactionTypes,
                onChanged: (value) {
                  setDialogState(() => type = value!);
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: descriptionController,
                label: 'Description',
                hint: 'Enter interaction details',
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (descriptionController.text.isNotEmpty &&
                    widget.contact != null) {
                  final interaction = Interaction(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    type: type,
                    description: descriptionController.text.trim(),
                    date: DateTime.now(),
                  );
                  await context.read<ContactProvider>().addInteraction(
                        widget.contact!.id,
                        interaction,
                      );
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {});
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text(_isNew ? 'New Contact' : 'Contact Details'),
          actions: [
            if (!_isNew && !_isEditing)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => setState(() => _isEditing = true),
              ),
            if (!_isNew)
              IconButton(
                icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                onPressed: _deleteContact,
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                    child: Text(
                      _nameController.text.isNotEmpty
                          ? _nameController.text[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ).animate().scale(),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _nameController,
                  label: 'Name',
                  hint: 'Enter contact name',
                  prefixIcon: Icons.person_outline,
                  enabled: _isEditing,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: const Duration(milliseconds: 100)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Enter email address',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  enabled: _isEditing,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: const Duration(milliseconds: 150)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone',
                  hint: 'Enter phone number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  enabled: _isEditing,
                ).animate().fadeIn(delay: const Duration(milliseconds: 200)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _companyController,
                  label: 'Company',
                  hint: 'Enter company name',
                  prefixIcon: Icons.business_outlined,
                  enabled: _isEditing,
                ).animate().fadeIn(delay: const Duration(milliseconds: 250)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown(
                        label: 'Status',
                        value: _status,
                        items: StaticData.contactStatuses,
                        enabled: _isEditing,
                        onChanged: (value) {
                          if (value != null) setState(() => _status = value);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomDropdown(
                        label: 'Priority',
                        value: _priority,
                        items: StaticData.priorities,
                        enabled: _isEditing,
                        onChanged: (value) {
                          if (value != null) setState(() => _priority = value);
                        },
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 300)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _notesController,
                  label: 'Notes',
                  hint: 'Enter notes about this contact',
                  maxLines: 4,
                  enabled: _isEditing,
                ).animate().fadeIn(delay: const Duration(milliseconds: 350)),
                const SizedBox(height: 24),
                if (_isEditing)
                  Row(
                    children: [
                      if (!_isNew)
                        Expanded(
                          child: CustomButton(
                            text: 'Cancel',
                            isOutlined: true,
                            onPressed: () {
                              setState(() {
                                _isEditing = false;
                                _nameController.text =
                                    widget.contact?.name ?? '';
                                _emailController.text =
                                    widget.contact?.email ?? '';
                                _phoneController.text =
                                    widget.contact?.phone ?? '';
                                _companyController.text =
                                    widget.contact?.company ?? '';
                                _notesController.text =
                                    widget.contact?.notes ?? '';
                                _status = widget.contact?.status ?? 'Active';
                                _priority =
                                    widget.contact?.priority ?? 'Medium';
                              });
                            },
                          ),
                        ),
                      if (!_isNew) const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: _isNew ? 'Create Contact' : 'Save Changes',
                          onPressed: _saveContact,
                        ),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(delay: const Duration(milliseconds: 400)),
                if (!_isNew && !_isEditing) ...[
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Interaction History',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _showAddInteractionDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.contact?.interactions.isEmpty ?? true)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No interactions yet',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...widget.contact!.interactions.map(
                      (interaction) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.primaryColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  _getInteractionIcon(interaction.type),
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      interaction.type,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      interaction.description,
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      DateFormat('MMM dd, yyyy - HH:mm')
                                          .format(interaction.date),
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getInteractionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'email':
        return Icons.email;
      case 'call':
        return Icons.phone;
      case 'meeting':
        return Icons.calendar_today;
      case 'note':
        return Icons.note;
      default:
        return Icons.message;
    }
  }
}