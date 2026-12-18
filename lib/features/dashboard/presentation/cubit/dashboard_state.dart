import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/dashboard_summary.dart';

/// State contract for [DashboardCubit]; sealed for exhaustive switches.
sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any load has been attempted.
class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// A load is in progress.
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// There are no transactions at all.
class DashboardEmpty extends DashboardState {
  const DashboardEmpty();
}

/// Dashboard figures for the active currency and recent transactions.
class DashboardLoaded extends DashboardState {
  final DashboardSummary summary;

  const DashboardLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

/// Loading failed; holds [Failure] so the UI can localize it.
class DashboardError extends DashboardState {
  final Failure failure;

  const DashboardError(this.failure);

  @override
  List<Object?> get props => [failure];
}
