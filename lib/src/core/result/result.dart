import 'package:dartz/dartz.dart';
import 'package:er_pmis_mobile/src/core/result/failure.dart';

typedef Result<T> = Either<Failure, T>;
