import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/network/dio_error_mapper.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';

abstract class ReportRemoteDataSource {
  Future<List<Colleague>> getColleagues();

  Future<MonthReport> getMonthReport({
    required DateTime month,
    DateTime? compareMonth,
    String? userId,
  });
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  const ReportRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<Colleague>> getColleagues() => _request(() async {
    final data = await _get(ApiUrls.colleagues, const {});
    return [
      for (final row in (data['colleagues'] as List).cast<Map>())
        Colleague(
          userId: row['user_id'] as String,
          fullName: row['full_name'] as String,
          designation: row['designation'] as String?,
          areaName: row['area_name'] as String?,
          regionName: row['region_name'] as String?,
          rm: switch (row['rm_id']) {
            final String rmId => ColleagueRm(
              userId: rmId,
              fullName: row['rm_name'] as String? ?? rmId,
              designation: row['rm_designation'] as String?,
              regionName: row['region_name'] as String?,
            ),
            _ => null,
          },
        ),
    ];
  });

  @override
  Future<MonthReport> getMonthReport({
    required DateTime month,
    DateTime? compareMonth,
    String? userId,
  }) => _request(() async {
    final data = await _get(ApiUrls.monthReport, {
      'month': yearMonth(month),
      if (compareMonth != null) 'compare_month': yearMonth(compareMonth),
      'user_id': ?userId,
    });
    final report = data['report'] as Map;
    return MonthReport(
      month: month,
      compareMonth: compareMonth,
      quantity: report['quantity'] as int,
      compareQuantity: report['compare_quantity'] as int?,
      doctors: [
        for (final row in (report['doctors'] as List).cast<Map>())
          DoctorMonthRx(
            doctorId: row['doctor_id'] as int,
            doctorName: (row['doctor'] as Map)['full_name'] as String,
            quantity: row['quantity'] as int,
            compareQuantity: row['compare_quantity'] as int?,
          ),
      ],
    );
  });

  /// "2026-12", as the API takes a month.
  static String yearMonth(DateTime month) =>
      '${month.year.toString().padLeft(4, '0')}-'
      '${month.month.toString().padLeft(2, '0')}';

  // Both endpoints answer with { data: { ... } }
  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    return response.data!['data'] as Map<String, dynamic>;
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
}
