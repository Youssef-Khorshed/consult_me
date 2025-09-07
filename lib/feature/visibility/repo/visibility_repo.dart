import 'dart:developer';

import 'package:consult_me/core/Api/end_point.dart';
import 'package:consult_me/core/error/fauiluire.dart';
import 'package:dartz/dartz.dart';

import '../../../core/Api/dio_concumer.dart';
import '../models/availability_model.dart';

abstract interface class AvailabilityRepo {
  Future<Either<Failure, List<AvailabilityModel>>> getAvailability();

  Future<Either<Failure, void>> deleteAvailability(int id);
}

class AvailabilityRepoImpl implements AvailabilityRepo {
  final DioConsumer dioConsumer;

  const AvailabilityRepoImpl(this.dioConsumer);

  @override
  Future<Either<Failure, void>> deleteAvailability(int id) async {
    try {
      final result = await dioConsumer.delete(EndPoint.deleteAvailability(id));
      return Right(null);
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AvailabilityModel>>> getAvailability() async {
    try {
      final result = await dioConsumer.get(EndPoint.getAvailability);

      // Since result is already the response.data (Map<String, dynamic>)
      // Access the "data" key directly
      final data = result["data"] as List;

      return Right(data.map((e) => AvailabilityModel.fromJson(e)).toList());
    } catch (e) {
      log("error availability: ${e.toString()}");
      return Left(ServerFailure(e.toString()));
    }
  }
}
