import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aquagas_dispatch/bloc/dispatcher/dispatcher_bloc.dart';
import 'package:aquagas_dispatch/core/theme/app_theme.dart';
import 'package:aquagas_dispatch/data/models/dispatcher_model.dart';

class DispatchersPage extends StatefulWidget {
  const DispatchersPage({super.key});

  @override
  State<DispatchersPage> createState() => _DispatchersPageState();
}

class _DispatchersPageState extends State<DispatchersPage> {
  @override
  void initState() {
    super.initState();
    context.read<DispatcherBloc>().add(const DispatchersLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Add Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'All Dispatchers',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  _showAddDispatcherDialog(context);
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Dispatcher'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Dispatchers Table
          const _DispatchersTable(),
        ],
      ),
    );
  }

  void _showAddDispatcherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => _AddDispatcherDialog(
        onSave: (dispatcher, password) {
          context.read<DispatcherBloc>().add(
                DispatcherAddRequested(dispatcher: dispatcher, password: password),
              );
          Navigator.pop(dialogContext);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────
// DISPATCHERS TABLE
// ─────────────────────────────────────────
class _DispatchersTable extends StatelessWidget {
  const _DispatchersTable();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DispatcherBloc, DispatcherState>(
      builder: (context, state) {
        return BlocListener<DispatcherBloc, DispatcherState>(
          listener: (context, dispatcherState) {
            if (dispatcherState.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(dispatcherState.successMessage!),
                  backgroundColor: AppColors.delivered,
                ),
              );
              Future.delayed(const Duration(seconds: 2), () {
                context
                    .read<DispatcherBloc>()
                    .add(const DispatcherMessagesCleared());
              });
            }
            if (dispatcherState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(dispatcherState.errorMessage!),
                  backgroundColor: AppColors.cancelled,
                ),
              );
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Table Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Name',
                          style: _headerStyle(),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'Phone',
                          style: _headerStyle(),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Email',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          'Vehicle',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Status',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          'Active Trips',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Trips Today',
                          style: _headerStyle(),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          'Actions',
                          style: _headerStyle(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Table Rows
                if (state.dispatchers.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No dispatchers found',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.dispatchers.length,
                    separatorBuilder: (_, __) => Divider(
                      color: AppColors.border,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final dispatcher = state.dispatchers[index];
                      return _DispatcherTableRow(dispatcher: dispatcher);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  TextStyle _headerStyle() {
    return const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
  }
}

// ─────────────────────────────────────────
// DISPATCHER TABLE ROW
// ─────────────────────────────────────────
class _DispatcherTableRow extends StatelessWidget {
  final DispatcherModel dispatcher;

  const _DispatcherTableRow({required this.dispatcher});

  Color _getStatusColor(DispatcherStatus status) {
    switch (status) {
      case DispatcherStatus.online:
        return AppColors.online;
      case DispatcherStatus.onDelivery:
        return AppColors.onDelivery;
      case DispatcherStatus.offline:
        return AppColors.offline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Name
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dispatcher.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // Phone
          Expanded(
            flex: 1,
            child: Text(
              dispatcher.phone,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Email
          Expanded(
            flex: 2,
            child: Text(
              dispatcher.email,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Vehicle
          SizedBox(
            width: 100,
            child: Text(
              dispatcher.vehicle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Status
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(dispatcher.status).withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _getStatusColor(dispatcher.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      dispatcher.status.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(dispatcher.status),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Active Trips
          SizedBox(
            width: 100,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Tooltip(
                message: 'Active delivery trips',
                child: Text(
                  '${dispatcher.trips.where((t) => t.endTime == null).length} active',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),

          // Trips Today
          SizedBox(
            width: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                dispatcher.tripsToday.toString(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // Actions
          SizedBox(
            width: 100,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Edit Button
                Tooltip(
                  message: 'Edit Dispatcher',
                  child: IconButton(
                    icon: const Icon(
                      Icons.edit_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      _showEditDispatcherDialog(context, dispatcher);
                    },
                  ),
                ),

                // Delete Button
                Tooltip(
                  message: 'Delete Dispatcher',
                  child: IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.cancelled,
                    ),
                    onPressed: () {
                      _showDeleteDialog(context, dispatcher);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDispatcherDialog(
      BuildContext context, DispatcherModel dispatcher) {
    showDialog(
      context: context,
      builder: (dialogContext) => _EditDispatcherDialog(
        dispatcher: dispatcher,
        onSave: (updatedDispatcher) {
          context.read<DispatcherBloc>().add(
                DispatcherUpdateRequested(dispatcher: updatedDispatcher),
              );
          Navigator.pop(dialogContext);
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, DispatcherModel dispatcher) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Dispatcher'),
        content: Text(
          'Are you sure you want to delete ${dispatcher.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cancelled,
            ),
            onPressed: () {
              context.read<DispatcherBloc>().add(
                    DispatcherDeleteRequested(dispatcherId: dispatcher.id),
                  );
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// ADD DISPATCHER DIALOG
// ─────────────────────────────────────────
class _AddDispatcherDialog extends StatefulWidget {
  final Function(DispatcherModel, String) onSave;

  const _AddDispatcherDialog({required this.onSave});

  @override
  State<_AddDispatcherDialog> createState() => _AddDispatcherDialogState();
}

class _AddDispatcherDialogState extends State<_AddDispatcherDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _vehicleController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  DispatcherStatus _selectedStatus = DispatcherStatus.online;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _vehicleController.dispose();
    _vehiclePlateController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    final dispatcher = DispatcherModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      vehicle: _vehicleController.text,
      vehiclePlate: _vehiclePlateController.text,
      status: _selectedStatus,
      tripsToday: 0,
    );

    widget.onSave(dispatcher, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Text('Add New Dispatcher'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter dispatcher name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Vehicle
              TextFormField(
                controller: _vehicleController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Name',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                  hintText: 'e.g., Toyota Van',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Vehicle Plate
              TextFormField(
                controller: _vehiclePlateController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Plate',
                  prefixIcon: Icon(Icons.format_list_numbered),
                  hintText: 'e.g., ABC-1234',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle plate';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              DropdownButtonFormField<DispatcherStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Initial Status',
                  prefixIcon: Icon(Icons.info_outline),
                ),
                items: DispatcherStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          child: const Text('Add Dispatcher'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────
// EDIT DISPATCHER DIALOG
// ─────────────────────────────────────────
class _EditDispatcherDialog extends StatefulWidget {
  final DispatcherModel dispatcher;
  final Function(DispatcherModel) onSave;

  const _EditDispatcherDialog({
    required this.dispatcher,
    required this.onSave,
  });

  @override
  State<_EditDispatcherDialog> createState() => _EditDispatcherDialogState();
}

class _EditDispatcherDialogState extends State<_EditDispatcherDialog> {
  late final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _vehicleController;
  late final TextEditingController _vehiclePlateController;
  late DispatcherStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dispatcher.name);
    _phoneController = TextEditingController(text: widget.dispatcher.phone);
    _emailController = TextEditingController(text: widget.dispatcher.email);
    _vehicleController = TextEditingController(text: widget.dispatcher.vehicle);
    _vehiclePlateController =
        TextEditingController(text: widget.dispatcher.vehiclePlate);
    _selectedStatus = widget.dispatcher.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _vehicleController.dispose();
    _vehiclePlateController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    final updatedDispatcher = widget.dispatcher.copyWith(
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      vehicle: _vehicleController.text,
      vehiclePlate: _vehiclePlateController.text,
      status: _selectedStatus,
    );

    widget.onSave(updatedDispatcher);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Text('Edit Dispatcher'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter dispatcher name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vehicleController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Name',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vehiclePlateController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Plate',
                  prefixIcon: Icon(Icons.format_list_numbered),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle plate';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<DispatcherStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  prefixIcon: Icon(Icons.info_outline),
                ),
                items: DispatcherStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}