import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../models/deal.dart';
import '../providers/deal_provider.dart';
import '../providers/contact_provider.dart';
import '../data/static_data.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/loading_overlay.dart';

class DealDetailScreen extends StatefulWidget {
  final Deal? deal;

  const DealDetailScreen({super.key, this.deal});

  @override
  State<DealDetailScreen> createState() => _DealDetailScreenState();
}

class _DealDetailScreenState extends State<DealDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _valueController;
  late TextEditingController _notesController;
  late String _contactId;
  late String _contactName;
  late String _pipelineStage;
  late DateTime _expectedCloseDate;
  late String _priority;
  bool _isEditing = false;
  bool _isLoading = false;
  bool _isNew = false;

  @override
  void initState() {
    super.initState();
    _isNew = widget.deal == null;
    _isEditing = _isNew;
    _nameController = TextEditingController(text: widget.deal?.name ?? '');
    _valueController = TextEditingController(
        text: widget.deal?.value.toStringAsFixed(0) ?? '0');
    _notesController = TextEditingController(text: widget.deal?.notes ?? '');
    _contactId = widget.deal?.contactId ?? StaticData.contacts.first.id;
    _contactName =
        widget.deal?.contactName ?? StaticData.contacts.first.name;
    _pipelineStage = widget.deal?.pipelineStage ?? 'Lead';
    _expectedCloseDate = widget.deal?.expectedCloseDate ??
        DateTime.now().add(const Duration(days: 30));
    _priority = widget.deal?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expectedCloseDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryColor,
              surface: AppTheme.surfaceColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _expectedCloseDate = picked);
    }
  }

  Future<void> _saveDeal() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final dealProvider = context.read<DealProvider>();
      final deal = Deal(
        id: widget.deal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        contactId: _contactId,
        contactName: _contactName,
        pipelineStage: _pipelineStage,
        value: double.tryParse(_valueController.text) ?? 0,
        expectedCloseDate: _expectedCloseDate,
        notes: _notesController.text.trim(),
        priority: _priority,
        createdAt: widget.deal?.createdAt ?? DateTime.now(),
      );

      if (_isNew) {
        await dealProvider.addDeal(deal);
      } else {
        await dealProvider.updateDeal(deal);
      }

      setState(() {
        _isLoading = false;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isNew ? 'Deal created' : 'Deal updated'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        if (_isNew) Navigator.pop(context);
      }
    }
  }

  Future<void> _deleteDeal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text(
          'Delete Deal',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this deal? This action cannot be undone.',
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

    if (confirmed == true && widget.deal != null) {
      setState(() => _isLoading = true);
      await context.read<DealProvider>().deleteDeal(widget.deal!.id);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deal deleted'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Color _getStageColor(String stage) {
    switch (stage.toLowerCase()) {
      case 'lead':
        return Colors.blue;
      case 'discovery':
        return Colors.purple;
      case 'proposal':
        return AppTheme.warningColor;
      case 'negotiation':
        return Colors.orange;
      case 'closed won':
        return AppTheme.successColor;
      case 'closed lost':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat =
        NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final contacts = context.watch<ContactProvider>().contacts;

    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text(_isNew ? 'New Deal' : 'Deal Details'),
          actions: [
            if (!_isNew && !_isEditing)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => setState(() => _isEditing = true),
              ),
            if (!_isNew)
              IconButton(
                icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                onPressed: _deleteDeal,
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
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getStageColor(_pipelineStage).withOpacity(0.3),
                        AppTheme.cardColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.handshake,
                              color: AppTheme.primaryColor,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isNew ? 'Create New Deal' : 'Deal Value',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _isNew
                                      ? 'Fill in the details'
                                      : currencyFormat.format(
                                          double.tryParse(
                                                  _valueController.text) ??
                                              0),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (!_isNew) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                _getStageColor(_pipelineStage).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _pipelineStage,
                            style: TextStyle(
                              color: _getStageColor(_pipelineStage),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.1),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _nameController,
                  label: 'Deal Name',
                  hint: 'Enter deal name',
                  prefixIcon: Icons.business_center,
                  enabled: _isEditing,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Deal name is required';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: const Duration(milliseconds: 100)),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Associated Contact',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.cardColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _contactId,
                          isExpanded: true,
                          dropdownColor: AppTheme.surfaceColor,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16,
                          ),
                          items: contacts.map((contact) {
                            return DropdownMenuItem<String>(
                              value: contact.id,
                              child: Text(contact.name),
                            );
                          }).toList(),
                          onChanged: _isEditing
                              ? (value) {
                                  if (value != null) {
                                    final contact = contacts
                                        .firstWhere((c) => c.id == value);
                                    setState(() {
                                      _contactId = value;
                                      _contactName = contact.name;
                                    });
                                  }
                                }
                              : null,
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 150)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _valueController,
                  label: 'Deal Value (\$)',
                  hint: 'Enter deal value',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  enabled: _isEditing,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (double.tryParse(value) == null) {
                        return 'Enter a valid number';
                      }
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: const Duration(milliseconds: 200)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown(
                        label: 'Pipeline Stage',
                        value: _pipelineStage,
                        items: StaticData.pipelineStages,
                        enabled: _isEditing,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _pipelineStage = value);
                          }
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
                ).animate().fadeIn(delay: const Duration(milliseconds: 250)),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expected Close Date',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _isEditing ? _selectDate : null,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.cardColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              DateFormat('EEEE, MMMM dd, yyyy')
                                  .format(_expectedCloseDate),
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 300)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _notesController,
                  label: 'Notes',
                  hint: 'Enter notes about this deal',
                  maxLines: 4,
                  enabled: _isEditing,
                ).animate().fadeIn(delay: const Duration(milliseconds: 350)),
                const SizedBox(height: 32),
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
                                    widget.deal?.name ?? '';
                                _valueController.text = widget.deal?.value
                                        .toStringAsFixed(0) ??
                                    '0';
                                _notesController.text =
                                    widget.deal?.notes ?? '';
                                _contactId = widget.deal?.contactId ??
                                    StaticData.contacts.first.id;
                                _contactName = widget.deal?.contactName ??
                                    StaticData.contacts.first.name;
                                _pipelineStage =
                                    widget.deal?.pipelineStage ?? 'Lead';
                                _expectedCloseDate =
                                    widget.deal?.expectedCloseDate ??
                                        DateTime.now()
                                            .add(const Duration(days: 30));
                                _priority = widget.deal?.priority ?? 'Medium';
                              });
                            },
                          ),
                        ),
                      if (!_isNew) const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: _isNew ? 'Create Deal' : 'Save Changes',
                          onPressed: _saveDeal,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}