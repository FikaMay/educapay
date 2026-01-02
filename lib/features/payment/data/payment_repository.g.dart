// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$paymentRepositoryHash() => r'13886013a3e2c08a661faf91e24fdca1432b9467';

/// See also [paymentRepository].
@ProviderFor(paymentRepository)
final paymentRepositoryProvider =
    AutoDisposeProvider<PaymentRepository>.internal(
      paymentRepository,
      name: r'paymentRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$paymentRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PaymentRepositoryRef = AutoDisposeProviderRef<PaymentRepository>;
String _$allCategoriesHash() => r'4dd6c039d7302306d714b22aef588747b5a3cd41';

/// See also [allCategories].
@ProviderFor(allCategories)
final allCategoriesProvider =
    AutoDisposeStreamProvider<List<PaymentCategory>>.internal(
      allCategories,
      name: r'allCategoriesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$allCategoriesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllCategoriesRef = AutoDisposeStreamProviderRef<List<PaymentCategory>>;
String _$studentBillsHash() => r'cfcd502d8695708538a1f2585b32052e777ade33';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [studentBills].
@ProviderFor(studentBills)
const studentBillsProvider = StudentBillsFamily();

/// See also [studentBills].
class StudentBillsFamily extends Family<AsyncValue<List<BillWithCategory>>> {
  /// See also [studentBills].
  const StudentBillsFamily();

  /// See also [studentBills].
  StudentBillsProvider call(int studentId) {
    return StudentBillsProvider(studentId);
  }

  @override
  StudentBillsProvider getProviderOverride(
    covariant StudentBillsProvider provider,
  ) {
    return call(provider.studentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'studentBillsProvider';
}

/// See also [studentBills].
class StudentBillsProvider
    extends AutoDisposeStreamProvider<List<BillWithCategory>> {
  /// See also [studentBills].
  StudentBillsProvider(int studentId)
    : this._internal(
        (ref) => studentBills(ref as StudentBillsRef, studentId),
        from: studentBillsProvider,
        name: r'studentBillsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$studentBillsHash,
        dependencies: StudentBillsFamily._dependencies,
        allTransitiveDependencies:
            StudentBillsFamily._allTransitiveDependencies,
        studentId: studentId,
      );

  StudentBillsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.studentId,
  }) : super.internal();

  final int studentId;

  @override
  Override overrideWith(
    Stream<List<BillWithCategory>> Function(StudentBillsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: StudentBillsProvider._internal(
        (ref) => create(ref as StudentBillsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        studentId: studentId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<BillWithCategory>> createElement() {
    return _StudentBillsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentBillsProvider && other.studentId == studentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, studentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StudentBillsRef on AutoDisposeStreamProviderRef<List<BillWithCategory>> {
  /// The parameter `studentId` of this provider.
  int get studentId;
}

class _StudentBillsProviderElement
    extends AutoDisposeStreamProviderElement<List<BillWithCategory>>
    with StudentBillsRef {
  _StudentBillsProviderElement(super.provider);

  @override
  int get studentId => (origin as StudentBillsProvider).studentId;
}

String _$todayIncomeHash() => r'238f72406e57b588212934ea6ea6a170ccfb8025';

/// See also [todayIncome].
@ProviderFor(todayIncome)
final todayIncomeProvider = AutoDisposeStreamProvider<double>.internal(
  todayIncome,
  name: r'todayIncomeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todayIncomeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TodayIncomeRef = AutoDisposeStreamProviderRef<double>;
String _$studentTransactionsHash() =>
    r'c0752361dc51633ae438bbcdc59404cfa4ee107b';

/// See also [studentTransactions].
@ProviderFor(studentTransactions)
const studentTransactionsProvider = StudentTransactionsFamily();

/// See also [studentTransactions].
class StudentTransactionsFamily
    extends Family<AsyncValue<List<TransactionWithDetails>>> {
  /// See also [studentTransactions].
  const StudentTransactionsFamily();

  /// See also [studentTransactions].
  StudentTransactionsProvider call(int studentId) {
    return StudentTransactionsProvider(studentId);
  }

  @override
  StudentTransactionsProvider getProviderOverride(
    covariant StudentTransactionsProvider provider,
  ) {
    return call(provider.studentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'studentTransactionsProvider';
}

/// See also [studentTransactions].
class StudentTransactionsProvider
    extends AutoDisposeStreamProvider<List<TransactionWithDetails>> {
  /// See also [studentTransactions].
  StudentTransactionsProvider(int studentId)
    : this._internal(
        (ref) => studentTransactions(ref as StudentTransactionsRef, studentId),
        from: studentTransactionsProvider,
        name: r'studentTransactionsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$studentTransactionsHash,
        dependencies: StudentTransactionsFamily._dependencies,
        allTransitiveDependencies:
            StudentTransactionsFamily._allTransitiveDependencies,
        studentId: studentId,
      );

  StudentTransactionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.studentId,
  }) : super.internal();

  final int studentId;

  @override
  Override overrideWith(
    Stream<List<TransactionWithDetails>> Function(
      StudentTransactionsRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: StudentTransactionsProvider._internal(
        (ref) => create(ref as StudentTransactionsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        studentId: studentId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<TransactionWithDetails>>
  createElement() {
    return _StudentTransactionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentTransactionsProvider && other.studentId == studentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, studentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StudentTransactionsRef
    on AutoDisposeStreamProviderRef<List<TransactionWithDetails>> {
  /// The parameter `studentId` of this provider.
  int get studentId;
}

class _StudentTransactionsProviderElement
    extends AutoDisposeStreamProviderElement<List<TransactionWithDetails>>
    with StudentTransactionsRef {
  _StudentTransactionsProviderElement(super.provider);

  @override
  int get studentId => (origin as StudentTransactionsProvider).studentId;
}

String _$allTransactionsHash() => r'c7e0500c4d0867959b64006f7489396d1eb98564';

/// See also [allTransactions].
@ProviderFor(allTransactions)
final allTransactionsProvider =
    AutoDisposeStreamProvider<List<TransactionGlobalModel>>.internal(
      allTransactions,
      name: r'allTransactionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$allTransactionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllTransactionsRef =
    AutoDisposeStreamProviderRef<List<TransactionGlobalModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
