import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/cash_flow_report.dart';
import '../../domain/entities/category_breakdown_report.dart';
import '../../domain/entities/net_worth_trend_report.dart';
import '../../domain/entities/reports_timeframe.dart';
import '../../domain/repositories/reports_repository.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  final ReportsRepository _reportsRepository;
  StreamSubscription<void>? _changesSubscription;

  ReportsCubit(this._reportsRepository) : super(const ReportsInitial());

  ReportsTimeframe _currentTimeframe = ReportsTimeframe.thisMonth;
  DateTimeRange? _currentCustomRange;
  ReportsView _currentView = ReportsView.cashFlow;

  ReportsTimeframe get currentTimeframe => _currentTimeframe;
  DateTimeRange? get currentCustomRange => _currentCustomRange;
  ReportsView get currentView => _currentView;

  void _ensureSubscribed() {
    if (_changesSubscription != null) return;
    try {
      _changesSubscription = _reportsRepository.watchReportChanges().listen(
        (_) {
          if (!isClosed) {
            _refreshSilently();
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Allow tests with mock repositories that do not stub watchReportChanges
    }
  }

  Future<void> _refreshSilently() async {
    try {
      final results = await Future.wait<Object>([
        _reportsRepository.getCashFlowReport(
          _currentTimeframe,
          customStart: _currentCustomRange?.start,
          customEnd: _currentCustomRange?.end,
        ),
        _reportsRepository.getCategoryBreakdownReport(
          _currentTimeframe,
          customStart: _currentCustomRange?.start,
          customEnd: _currentCustomRange?.end,
        ),
        _reportsRepository.getNetWorthTrendReport(
          _currentTimeframe,
          customStart: _currentCustomRange?.start,
          customEnd: _currentCustomRange?.end,
        ),
      ]);
      if (isClosed) return;
      emit(
        ReportsLoaded(
          timeframe: _currentTimeframe,
          customRange: _currentCustomRange,
          selectedView: _currentView,
          cashFlowReport: results[0] as CashFlowReport,
          categoryBreakdownReport: results[1] as CategoryBreakdownReport,
          netWorthTrendReport: results[2] as NetWorthTrendReport,
        ),
      );
    } catch (_) {
      // Preserve last valid report state on background refresh error
    }
  }

  Future<void> loadReports() async {
    _ensureSubscribed();
    emit(const ReportsLoading());
    try {
      final results = await Future.wait<Object>([
        _reportsRepository.getCashFlowReport(
          _currentTimeframe,
          customStart: _currentCustomRange?.start,
          customEnd: _currentCustomRange?.end,
        ),
        _reportsRepository.getCategoryBreakdownReport(
          _currentTimeframe,
          customStart: _currentCustomRange?.start,
          customEnd: _currentCustomRange?.end,
        ),
        _reportsRepository.getNetWorthTrendReport(
          _currentTimeframe,
          customStart: _currentCustomRange?.start,
          customEnd: _currentCustomRange?.end,
        ),
      ]);

      if (isClosed) return;
      emit(
        ReportsLoaded(
          timeframe: _currentTimeframe,
          customRange: _currentCustomRange,
          selectedView: _currentView,
          cashFlowReport: results[0] as CashFlowReport,
          categoryBreakdownReport: results[1] as CategoryBreakdownReport,
          netWorthTrendReport: results[2] as NetWorthTrendReport,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(ReportsError('Failed to load financial reports: $e'));
    }
  }

  void changeView(ReportsView view) {
    _currentView = view;
    if (state is ReportsLoaded) {
      emit((state as ReportsLoaded).copyWith(selectedView: view));
    } else {
      loadReports();
    }
  }

  Future<void> changeTimeframe(
    ReportsTimeframe timeframe, {
    DateTimeRange? customRange,
  }) async {
    _currentTimeframe = timeframe;
    _currentCustomRange = customRange;
    await loadReports();
  }

  @override
  Future<void> close() async {
    await _changesSubscription?.cancel();
    return super.close();
  }
}
