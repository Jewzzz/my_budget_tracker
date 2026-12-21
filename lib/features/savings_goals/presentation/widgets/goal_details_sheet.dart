import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/currency/currency_context_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../accounts/presentation/cubit/accounts_cubit.dart';
import '../../../accounts/presentation/cubit/accounts_state.dart';
import '../../domain/entities/goal_contribution.dart';
import '../../domain/entities/savings_goal.dart';
import '../cubit/savings_goals_cubit.dart';
import 'create_goal_sheet.dart';

class GoalDetailsSheet extends StatefulWidget {
  final SavingsGoal goal;

  const GoalDetailsSheet({
    super.key,
    required this.goal,
  });

  @override
  State<GoalDetailsSheet> createState() => _GoalDetailsSheetState();
}

class _GoalDetailsSheetState extends State<GoalDetailsSheet> {
  late final Stream<List<GoalContribution>> _contributionsStream;

  @override
  void initState() {
    super.initState();
    _contributionsStream =
        context.read<SavingsGoalsCubit>().watchContributions(widget.goal.id);
  }

  SavingsGoal get goal => widget.goal;

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Savings Goal?'),
        content: Text(
          'Are you sure you want to delete "${goal.name}"? '
          '${goal.savedAmount.isPositive ? "\n\nNote: ${context.formatMoneyRead(goal.savedAmount)} is currently stored in this goal. Withdraw all funds first before deleting." : ""}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<SavingsGoalsCubit>().deleteGoal(goal.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<SavingsGoalsCubit>(),
        child: CreateGoalSheet(existingGoal: goal),
      ),
    ).then((_) {
      if (context.mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppRadius.sheetBorder,
          ),
          padding: EdgeInsets.only(
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            top: AppSpacing.md,
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
          ),
          child: ListView(
            controller: scrollController,
            children: [
              // Drag handle pill
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withAlpha(60),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title and Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      goal.name,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: goal.progressPercentage.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(goal.color)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Target vs Saved Summary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Saved: ${context.formatMoney(goal.savedAmount)} / ${context.formatMoney(goal.targetAmount)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${(goal.progressPercentage * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Color(goal.color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openEdit(context),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final isCompleted = goal.status == SavingsGoalStatus.completed;
                        context.read<SavingsGoalsCubit>().markCompleted(goal.id, !isCompleted);
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        goal.status == SavingsGoalStatus.completed
                            ? Icons.replay
                            : Icons.check_circle_outline,
                        size: 18,
                      ),
                      label: Text(
                        goal.status == SavingsGoalStatus.completed
                            ? 'Reactivate'
                            : 'Complete',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.outlined(
                    onPressed: () => _confirmDelete(context),
                    icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                    tooltip: 'Delete Goal',
                  ),
                ],
              ),
              const Divider(height: 32),

              // Contribution History Ledger
              Text(
                'Contribution History',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              StreamBuilder<List<GoalContribution>>(
                stream: _contributionsStream,
                builder: (context, snapshot) {
                  final contributions = snapshot.data ?? [];

                  if (contributions.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No contributions yet.\nUse Deposit to fund this goal.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }

                  return BlocBuilder<AccountsCubit, AccountsState>(
                    builder: (context, accState) {
                      final accounts = accState is AccountsLoaded ? accState.accounts : [];

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: contributions.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final c = contributions[index];
                          final isDeposit = c.type == GoalContributionType.deposit;
                          final account = accounts.where((a) => a.id == c.accountId).firstOrNull;

                          final color = isDeposit ? AppColors.income : AppColors.expense;
                          final signedAmount = isDeposit ? c.amount.abs() : -c.amount.abs();

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: color.withAlpha(35),
                              child: Icon(
                                isDeposit ? Icons.arrow_downward : Icons.arrow_upward,
                                color: color,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              isDeposit ? 'Deposit' : 'Withdrawal',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${account?.name ?? "Account"} • ${DateFormat.yMMMd().format(c.date.toLocal())}'
                              '${c.note != null && c.note!.isNotEmpty ? " • ${c.note}" : ""}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: Text(
                              context.formatMoney(signedAmount, showSign: true),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
