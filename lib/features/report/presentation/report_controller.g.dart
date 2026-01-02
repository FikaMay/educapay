// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$reportDataHash() => r'e3707bff15e20fdd7b3208cc9353e44c6fc63b59';

/// See also [reportData].
@ProviderFor(reportData)
final reportDataProvider =
    AutoDisposeFutureProvider<List<TransactionReportItem>>.internal(
      reportData,
      name: r'reportDataProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$reportDataHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ReportDataRef =
    AutoDisposeFutureProviderRef<List<TransactionReportItem>>;
String _$reportTotalHash() => r'8a03ea12ccc63926d5413b4f8983900e99b2d9f8';

/// See also [reportTotal].
@ProviderFor(reportTotal)
final reportTotalProvider = AutoDisposeFutureProvider<double>.internal(
  reportTotal,
  name: r'reportTotalProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$reportTotalHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ReportTotalRef = AutoDisposeFutureProviderRef<double>;
String _$reportFilterStateHash() => r'25ccbe147b80cfbc29de4052aff64f740cf08ae7';

/// See also [ReportFilterState].
@ProviderFor(ReportFilterState)
final reportFilterStateProvider =
    AutoDisposeNotifierProvider<ReportFilterState, ReportFilter>.internal(
      ReportFilterState.new,
      name: r'reportFilterStateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$reportFilterStateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ReportFilterState = AutoDisposeNotifier<ReportFilter>;
String _$reportPaymentControllerHash() =>
    r'711920a8587ebc59fb7c85ebb2c24273d04e9d4c';

/// See also [ReportPaymentController].
@ProviderFor(ReportPaymentController)
final reportPaymentControllerProvider =
    AutoDisposeNotifierProvider<ReportPaymentController, bool>.internal(
      ReportPaymentController.new,
      name: r'reportPaymentControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$reportPaymentControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ReportPaymentController = AutoDisposeNotifier<bool>;
String _$pdfControllerHash() => r'70b31387543f50aa7f5ba2bdae49c1453f667d39';

/// See also [PdfController].
@ProviderFor(PdfController)
final pdfControllerProvider =
    AutoDisposeNotifierProvider<PdfController, void>.internal(
      PdfController.new,
      name: r'pdfControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$pdfControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PdfController = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
