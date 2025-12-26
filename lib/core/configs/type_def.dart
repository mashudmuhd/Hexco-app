import 'package:dartz/dartz.dart';
import 'package:hexco_app/common/failure.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultVoid = ResultFuture<void>;
typedef DataMap = Map<String, dynamic>;
typedef ResultStream<T> = ResultFuture<Stream<T>>;
