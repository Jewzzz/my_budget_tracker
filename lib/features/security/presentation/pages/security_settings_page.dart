import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../backup/presentation/pages/data_management_page.dart';
import '../cubit/security_cubit.dart';
import '../cubit/security_state.dart';

class SecuritySettingsPage extends StatelessWidget {
  const SecuritySettingsPage({super.key});

  void _showSetPinDialog(BuildContext context, {required bool isBiometricsAvailable}) {
    final cubit = context.read<SecurityCubit>();
    showDialog(
      context: context,
      builder: (_) => _SetPinDialog(
        cubit: cubit,
        isBiometricsAvailable: isBiometricsAvailable,
      ),
    );
  }

  void _showDisableAppLockDialog(BuildContext context) {
    final cubit = context.read<SecurityCubit>();
    showDialog(
      context: context,
      builder: (_) => _DisableAppLockDialog(cubit: cubit),
    );
  }

  void _showChangePinDialog(BuildContext context) {
    final cubit = context.read<SecurityCubit>();
    showDialog(
      context: context,
      builder: (_) => _ChangePinDialog(cubit: cubit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Settings'),
      ),
      body: BlocBuilder<SecurityCubit, SecurityState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              Text(
                'AUTHENTICATION & LOCK',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(120)),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withAlpha(80),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.lock_outline, color: theme.colorScheme.primary),
                      ),
                      title: const Text(
                        'App Lock',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Require PIN or biometric unlock when opening or resuming app',
                      ),
                      value: state.isAppLockEnabled,
                      onChanged: (enabled) {
                        if (enabled) {
                          _showSetPinDialog(
                            context,
                            isBiometricsAvailable: state.isBiometricsAvailable,
                          );
                        } else {
                          _showDisableAppLockDialog(context);
                        }
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withAlpha(80),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.fingerprint, color: theme.colorScheme.primary),
                      ),
                      title: const Text(
                        'Biometric Unlock',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        state.isBiometricsAvailable
                            ? 'Use fingerprint or face recognition'
                            : 'Biometrics not supported on this device',
                      ),
                      value: state.isBiometricsEnabled,
                      onChanged: state.isAppLockEnabled && state.isBiometricsAvailable
                          ? (val) => context.read<SecurityCubit>().toggleBiometrics(val)
                          : null,
                    ),
                    if (state.isAppLockEnabled && state.hasPinSet) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.pin_outlined),
                        ),
                        title: const Text(
                          'Change PIN',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text('Update your 4-to-6 digit security PIN'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showChangePinDialog(context),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              Text(
                'DATA & STORAGE',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(120)),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.backup_outlined),
                  ),
                  title: const Text(
                    'Data Backup & Export',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Export snapshots, restore from backup, or export CSV'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DataManagementPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SetPinDialog extends StatefulWidget {
  final SecurityCubit cubit;
  final bool isBiometricsAvailable;

  const _SetPinDialog({
    required this.cubit,
    required this.isBiometricsAvailable,
  });

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set App Lock PIN'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Enter 4-6 digit PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pin_outlined),
              ),
              validator: (val) {
                if (val == null || !RegExp(r'^\d{4,6}$').hasMatch(val)) {
                  return 'Must be 4 to 6 numeric digits';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirmController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.check_outlined),
              ),
              validator: (val) {
                if (val != _pinController.text) {
                  return 'PINs do not match';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.cubit.enableAppLock(
                _pinController.text.trim(),
                enableBiometrics: widget.isBiometricsAvailable,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('App Lock enabled successfully')),
              );
            }
          },
          child: const Text('Save PIN'),
        ),
      ],
    );
  }
}

class _DisableAppLockDialog extends StatefulWidget {
  final SecurityCubit cubit;

  const _DisableAppLockDialog({required this.cubit});

  @override
  State<_DisableAppLockDialog> createState() => _DisableAppLockDialogState();
}

class _DisableAppLockDialogState extends State<_DisableAppLockDialog> {
  final _pinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Disable App Lock'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your current PIN to disable App Lock:'),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Current PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pin_outlined),
              ),
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Please enter PIN';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final success = await widget.cubit.disableAppLock(_pinController.text.trim());
              if (context.mounted) {
                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('App Lock disabled')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Incorrect PIN')),
                  );
                }
              }
            }
          },
          child: const Text('Disable'),
        ),
      ],
    );
  }
}

class _ChangePinDialog extends StatefulWidget {
  final SecurityCubit cubit;

  const _ChangePinDialog({required this.cubit});

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  final _oldPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _oldPinController.dispose();
    _newPinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Security PIN'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _oldPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Current PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pin_outlined),
              ),
              validator: (val) => val == null || val.isEmpty ? 'Enter current PIN' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _newPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'New 4-6 digit PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_reset_outlined),
              ),
              validator: (val) {
                if (val == null || !RegExp(r'^\d{4,6}$').hasMatch(val)) {
                  return 'Must be 4 to 6 numeric digits';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirmController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Confirm New PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.check_outlined),
              ),
              validator: (val) {
                if (val != _newPinController.text) {
                  return 'PINs do not match';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final success = await widget.cubit.changePin(
                _oldPinController.text.trim(),
                _newPinController.text.trim(),
              );
              if (context.mounted) {
                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN updated successfully')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Incorrect current PIN')),
                  );
                }
              }
            }
          },
          child: const Text('Update PIN'),
        ),
      ],
    );
  }
}
