// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$studentRepositoryHash() => r'd0529ab69b85191c349c8ff623d051c035fb1a33';

/// See also [studentRepository].
@ProviderFor(studentRepository)
final studentRepositoryProvider =
    AutoDisposeProvider<StudentRepository>.internal(
      studentRepository,
      name: r'studentRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$studentRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StudentRepositoryRef = AutoDisposeProviderRef<StudentRepository>;
String _$studentsByGradeHash() => r'574ff0c44ca995e7fbc302bb7e400c1e0d9112f3';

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

/// See also [studentsByGrade].
@ProviderFor(studentsByGrade)
const studentsByGradeProvider = StudentsByGradeFamily();

/// See also [studentsByGrade].
class StudentsByGradeFamily extends Family<AsyncValue<List<Student>>> {
  /// See also [studentsByGrade].
  const StudentsByGradeFamily();

  /// See also [studentsByGrade].
  StudentsByGradeProvider call(int grade) {
    return StudentsByGradeProvider(grade);
  }

  @override
  StudentsByGradeProvider getProviderOverride(
    covariant StudentsByGradeProvider provider,
  ) {
    return call(provider.grade);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'studentsByGradeProvider';
}

/// See also [studentsByGrade].
class StudentsByGradeProvider extends AutoDisposeStreamProvider<List<Student>> {
  /// See also [studentsByGrade].
  StudentsByGradeProvider(int grade)
    : this._internal(
        (ref) => studentsByGrade(ref as StudentsByGradeRef, grade),
        from: studentsByGradeProvider,
        name: r'studentsByGradeProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$studentsByGradeHash,
        dependencies: StudentsByGradeFamily._dependencies,
        allTransitiveDependencies:
            StudentsByGradeFamily._allTransitiveDependencies,
        grade: grade,
      );

  StudentsByGradeProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.grade,
  }) : super.internal();

  final int grade;

  @override
  Override overrideWith(
    Stream<List<Student>> Function(StudentsByGradeRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: StudentsByGradeProvider._internal(
        (ref) => create(ref as StudentsByGradeRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        grade: grade,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<Student>> createElement() {
    return _StudentsByGradeProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentsByGradeProvider && other.grade == grade;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, grade.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StudentsByGradeRef on AutoDisposeStreamProviderRef<List<Student>> {
  /// The parameter `grade` of this provider.
  int get grade;
}

class _StudentsByGradeProviderElement
    extends AutoDisposeStreamProviderElement<List<Student>>
    with StudentsByGradeRef {
  _StudentsByGradeProviderElement(super.provider);

  @override
  int get grade => (origin as StudentsByGradeProvider).grade;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
