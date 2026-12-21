import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';

abstract class Usecase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams {}

class QueryParams {
  final int page;
  final int size;
  final String? search;

  const QueryParams({required this.page, required this.size, this.search});

  Map<String, dynamic> toJson() {
    return {
      "page": page,
      "size": size,
      if (search != null && search!.isNotEmpty) 'search': search,
    };
  }
}
