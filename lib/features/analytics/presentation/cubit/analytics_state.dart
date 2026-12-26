import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/analytics_summary.dart';

/// State contract for [AnalyticsCubit]; sealed for exhaustive switches.
sealed class AnalyticsState extends Equatable {
  const AnalyticsState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any load has been attempted.
class AnalyticsInitial extends AnalyticsState {
  const AnalyticsInitial();
}

/// A load is in progress.
class AnalyticsLoading extends AnalyticsState {
  const AnalyticsLoading();
}

/// There are no transactions at all.
class AnalyticsEmpty extends AnalyticsState {
  const AnalyticsEmpty();
}

/// Analytics figures for the active currency and selected month.
class AnalyticsLoaded extends AnalyticsState {
  final AnalyticsSummary summary;

  const AnalyticsLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

/// Loading failed; holds [Failure] so the UI can localize it.
class AnalyticsError extends AnalyticsState {
  final Failure failure;

  const AnalyticsError(this.failure);

  @override
  List<Object?> get props => [failure];
}
