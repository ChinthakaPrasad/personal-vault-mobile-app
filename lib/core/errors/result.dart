import 'package:personal_vault/core/errors/app_exception.dart';

/// A simple Result type for operations that can fail.
///
/// Avoids throwing exceptions for expected failure paths
/// (wrong password, validation errors, etc.).
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T get value => (this as Success<T>).data;
  AppException get error => (this as Failure<T>).exception;

  /// Maps the success value.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success(data: final d) => Success(transform(d)),
      Failure(exception: final e) => Failure(e),
    };
  }

  /// Flat-maps the success value.
  Result<R> flatMap<R>(Result<R> Function(T data) transform) {
    return switch (this) {
      Success(data: final d) => transform(d),
      Failure(exception: final e) => Failure(e),
    };
  }

  /// Returns the value or a fallback.
  T getOrElse(T Function() fallback) {
    return switch (this) {
      Success(data: final d) => d,
      Failure() => fallback(),
    };
  }

  /// Folds over both cases.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppException exception) onFailure,
  }) {
    return switch (this) {
      Success(data: final d) => onSuccess(d),
      Failure(exception: final e) => onFailure(e),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.exception);
  final AppException exception;
}
