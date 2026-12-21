import 'package:equatable/equatable.dart';
import '../../../../core/utils/date_boundaries.dart';
import '../../../../core/value_objects/money.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/day_grouped_transactions.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_filter.dart';

sealed class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => [];
}

class TransactionsInitial extends TransactionsState {
  const TransactionsInitial();
}

class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

class TransactionsLoaded extends TransactionsState {
  final List<Transaction> allTransactions;
  final List<Transaction> recentTransactions;
  final List<Category> categories;
  final TransactionFilter filter;
  final String? errorMessage;

  const TransactionsLoaded({
    this.allTransactions = const [],
    this.recentTransactions = const [],
    this.categories = const [],
    this.filter = const TransactionFilter(),
    this.errorMessage,
  });

  List<Transaction> get filteredTransactions {
    if (filter.isEmpty) return allTransactions;
    return allTransactions.where((t) => filter.matches(t, categories)).toList();
  }

  List<DayGroupedTransactions> get groupedTransactions {
    return DayGroupedTransactions.group(filteredTransactions);
  }

  /// Current local calendar month's total income and expense (excluding transfers).
  ({Money income, Money expense}) currentMonthTotals([DateTime? now]) {
    final current = now ?? DateTime.now();
    final range = DateBoundaries.localMonthRange(current.year, current.month);
    final startUtc = range.start.toUtc();
    final endUtc = range.end.toUtc();

    int incomeMinor = 0;
    int expenseMinor = 0;
    for (final t in allTransactions) {
      final utcDate = t.date.toUtc();
      if (!utcDate.isBefore(startUtc) && !utcDate.isAfter(endUtc)) {
        if (t.isIncome) incomeMinor += t.amount.minorUnits;
        if (t.isExpense) expenseMinor += t.amount.minorUnits;
      }
    }
    return (income: Money(incomeMinor), expense: Money(expenseMinor));
  }

  TransactionsLoaded copyWith({
    List<Transaction>? allTransactions,
    List<Transaction>? recentTransactions,
    List<Category>? categories,
    TransactionFilter? filter,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TransactionsLoaded(
      allTransactions: allTransactions ?? this.allTransactions,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      categories: categories ?? this.categories,
      filter: filter ?? this.filter,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        allTransactions,
        recentTransactions,
        categories,
        filter,
        errorMessage,
      ];
}

class TransactionsError extends TransactionsState {
  final String message;

  const TransactionsError(this.message);

  @override
  List<Object?> get props => [message];
}
