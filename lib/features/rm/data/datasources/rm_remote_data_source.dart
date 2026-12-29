import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/network/dio_error_mapper.dart';
import 'package:exium_rx_app/features/doctor/data/datasources/doctor_remote_data_source.dart';
import 'package:exium_rx_app/features/doctor/data/models/rx_model.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';

abstract class RmRemoteDataSource {
  Future<RegionRxPage> getRegionRx(
    RegionRxFilter filter, {
    required int page,
    required int size,
  });

  Future<ColleagueDoctorsPage> getColleagueDoctors(
    RegionRxFilter filter, {
    required int page,
    required int size,
  });
}

class RmRemoteDataSourceImpl implements RmRemoteDataSource {
  const RmRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  // The API limits the list to the doctors of the user's areas, which for an
  // rm is their region
  @override
  Future<RegionRxPage> getRegionRx(
    RegionRxFilter filter, {
    required int page,
    required int size,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiUrls.doctorRx,
        queryParameters: {
          'page': page,
          'size': size,
          'sort': 'rx_date',
          'order': 'desc',
          if (filter.search.isNotEmpty) 'search': filter.search,
          'status': ?filter.status?.name,
          'user_id': ?filter.colleague?.userId,
          'doctor_id': ?filter.doctor?.id,
          ...DoctorRemoteDataSourceImpl.rxDates(filter.from, filter.to),
        },
      );
      final body = response.data!;
      final pagination = body['pagination'] as Map;
      return RegionRxPage(
        entries: (body['data'] as List)
            .cast<Map<String, dynamic>>()
            .map(RxModel.fromJson)
            .toList(),
        hasNext: pagination['has_next'] as bool,
        totalCount: pagination['total_count'] as int,
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    } on TypeError {
      throw const ServerException('Unexpected response from the server');
    }
  }

  // The search looks in the doctor's name and IDs only
  @override
  Future<ColleagueDoctorsPage> getColleagueDoctors(
    RegionRxFilter filter, {
    required int page,
    required int size,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiUrls.colleagueReport,
        queryParameters: {
          'page': page,
          'size': size,
          if (filter.search.isNotEmpty) 'search': filter.search,
          'status': ?filter.status?.name,
          'user_id': ?filter.colleague?.userId,
          ...DoctorRemoteDataSourceImpl.rxDates(filter.from, filter.to),
        },
      );
      final body = response.data!;
      final pagination = body['pagination'] as Map;
      final statusCounts = body['status_counts'] as Map?;
      return ColleagueDoctorsPage(
        doctors: [
          for (final row in (body['data'] as List).cast<Map>())
            ColleagueDoctor(
              doctorId: row['doctor_id'] as int,
              doctorName: (row['doctor'] as Map)['full_name'] as String,
              masterId: (row['doctor'] as Map)['dr_master_id'] as String?,
              areaName: (row['doctor'] as Map)['area_name'] as String?,
              quantity: row['quantity'] as int,
              entries: row['entries'] as int,
              // An older API leaves out both
              statuses: {
                for (final status in row['statuses'] as List? ?? const [])
                  ?RxStatus.values.asNameMap()[status],
              },
              pending: [
                for (final rx
                    in (row['pending'] as List? ?? const []).cast<Map>())
                  (id: rx['id'] as int, quantity: rx['quantity'] as int),
              ],
            ),
        ],
        hasNext: pagination['has_next'] as bool,
        totalCount: pagination['total_count'] as int,
        statusCounts: statusCounts == null
            ? null
            : {
                for (final status in RxStatus.values)
                  status: statusCounts[status.name] as int? ?? 0,
              },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    } on TypeError {
      throw const ServerException('Unexpected response from the server');
    }
  }
}
