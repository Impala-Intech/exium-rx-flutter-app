import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/network/dio_error_mapper.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/data/models/doctor_model.dart';
import 'package:exium_rx_app/features/doctor/data/models/rx_model.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';

abstract class DoctorRemoteDataSource {
  Future<DoctorPage> getDoctors(QueryParams params);

  Future<DoctorModel> getDoctor(int id);

  Future<List<RxModel>> getDayRx(DateTime date);

  Future<RxPage> getRxHistory(QueryParams params);

  Future<List<MonthRx>> getMonthlyRx({required int year, int? doctorId});

  Future<void> createDoctor(CreateDoctorParams params);

  Future<RxModel> createRx({
    required int doctorId,
    required int quantity,
    required DateTime date,
  });

  Future<RxModel> updateRx(RxEntity rx, {required int quantity});

  Future<void> deleteRx(int id);

  /// Sets the status of all of [ids], or of none, and returns them.
  Future<List<RxModel>> setRxStatus(List<int> ids, RxStatus status);
}

class DoctorRemoteDataSourceImpl implements DoctorRemoteDataSource {
  const DoctorRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  // The most the API allows
  static const _maxPageSize = 100;

  @override
  Future<DoctorPage> getDoctors(QueryParams params) => _request(() async {
    final body = await _getList(ApiUrls.doctor, {
      ...params.toJson(),
      'sort': 'full_name',
      'order': 'asc',
    });
    return DoctorPage(
      doctors: body.rows.map(DoctorModel.fromJson).toList(),
      hasNext: body.hasNext,
    );
  });

  @override
  Future<DoctorModel> getDoctor(int id) => _request(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiUrls.doctor}/$id',
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return DoctorModel.fromJson(data['doctor'] as Map<String, dynamic>);
  });

  @override
  Future<List<RxModel>> getDayRx(DateTime date) => _request(() async {
    final entries = <RxModel>[];

    var hasNext = true;
    for (var page = 1; hasNext; page++) {
      final body = await _getList(ApiUrls.doctorRx, {
        'page': page,
        'size': _maxPageSize,
        // Oldest first, so one added meanwhile doesn't shift the pages
        'sort': 'created_at',
        'order': 'asc',
        ...rxDates(date, date),
      });
      entries.addAll(body.rows.map(RxModel.fromJson));
      hasNext = body.hasNext;
    }
    return entries;
  });

  @override
  Future<RxPage> getRxHistory(QueryParams params) => _request(() async {
    final body = await _getList(ApiUrls.doctorRx, {
      ...params.toJson(),
      ...rxDates(params.from, params.to),
      'sort': 'rx_date',
      'order': 'desc',
    });
    return RxPage(
      entries: body.rows.map(RxModel.fromJson).toList(),
      hasNext: body.hasNext,
    );
  });

  @override
  Future<List<MonthRx>> getMonthlyRx({required int year, int? doctorId}) =>
      _request(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          ApiUrls.monthlyRx,
          queryParameters: {'year': year, 'doctor_id': ?doctorId},
        );
        final data = response.data!['data'] as Map<String, dynamic>;
        return [
          for (final row in (data['months'] as List).cast<Map>())
            MonthRx(
              month: DateTime(year, row['month'] as int),
              quantity: row['quantity'] as int,
            ),
        ];
      });

  // TODO: the API still rejects this for an mio: POST /doctor is limited to a
  // superadmin and requires the area, region, zone and sm fields. It has to
  // allow the mio role and fill those in from the user's own area.
  @override
  Future<void> createDoctor(CreateDoctorParams params) => _request(
    () => _dio.post<dynamic>(
      ApiUrls.doctor,
      data: {
        'dr_master_id': params.masterId,
        'dr_child_id': params.childId,
        'full_name': params.fullName,
        'gender_idx': params.gender?.code,
        'degrees': params.degrees,
        'speciality': params.speciality,
        'chamber': params.chamber,
        'mobile': _normalizeMobile(params.mobile),
      },
    ),
  );

  @override
  Future<RxModel> createRx({
    required int doctorId,
    required int quantity,
    required DateTime date,
  }) => _request(
    () async => _rxOf(
      await _dio.post<Map<String, dynamic>>(
        ApiUrls.doctorRx,
        data: {
          'doctor_id': doctorId,
          'quantity': quantity,
          // Midnight UTC, which is 6:00 on the same day in Bangladesh
          'rx_date': _isoDate(date),
        },
      ),
    ),
  );

  @override
  Future<RxModel> updateRx(RxEntity rx, {required int quantity}) => _request(
    () async => _rxOf(
      await _dio.put<Map<String, dynamic>>(
        '${ApiUrls.doctorRx}/${rx.id}',
        // Replaces every field, so the brand would be cleared if left out
        data: {
          'brand_id': rx.brandId,
          'quantity': quantity,
          'rx_date': rx.time.toIso8601String(),
        },
      ),
    ),
  );

  @override
  Future<void> deleteRx(int id) =>
      _request(() => _dio.delete<dynamic>('${ApiUrls.doctorRx}/$id'));

  @override
  Future<List<RxModel>> setRxStatus(List<int> ids, RxStatus status) =>
      _request(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          ApiUrls.doctorRxStatus,
          data: {'ids': ids, 'status': status.name},
        );
        final data = response.data!['data'] as Map<String, dynamic>;
        return (data['doctor_rx'] as List)
            .cast<Map<String, dynamic>>()
            .map(RxModel.fromJson)
            .toList();
      });

  // Both endpoints answer with { data: { doctor_rx } }
  RxModel _rxOf(Response<Map<String, dynamic>> response) {
    final data = response.data!['data'] as Map<String, dynamic>;
    return RxModel.fromJson(data['doctor_rx'] as Map<String, dynamic>);
  }

  Future<({List<Map<String, dynamic>> rows, bool hasNext})> _getList(
    String path,
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    final body = response.data!;
    return (
      rows: (body['data'] as List).cast<Map<String, dynamic>>(),
      hasNext: (body['pagination'] as Map)['has_next'] as bool,
    );
  }

  Future<T> _request<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on DioException catch (error) {
      throw mapDioException(error);
    } on TypeError {
      throw const ServerException('Unexpected response from the server');
    }
  }

  /// The query of a date filter of the Rx endpoints, in the days in
  /// Bangladesh: a date alone would be the day in UTC.
  static Map<String, String> rxDates(DateTime? from, DateTime? to) => {
    if (from != null) 'rx_date_from': '${_isoDate(from)}T00:00:00+06:00',
    if (to != null) 'rx_date_to': '${_isoDate(to)}T23:59:59+06:00',
  };

  static String _isoDate(DateTime date) =>
      date.toIso8601String().substring(0, 10);

  // The same as the web: no "+", and a leading 0 when it was left out
  static String _normalizeMobile(String mobile) {
    final digits = mobile.replaceAll(RegExp(r"[\s'+-]"), '');
    return digits.startsWith('1') ? '0$digits' : digits;
  }
}
