import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/features/report/data/datasources/report_remote_data_source.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../doctor/data/doctor_remote_data_source_test.dart' show FakeAdapter;

void main() {
  late FakeAdapter adapter;

  ReportRemoteDataSource sourceWith(
    (int, Object) Function(RequestOptions) respond,
  ) {
    adapter = FakeAdapter(respond);
    return ReportRemoteDataSourceImpl(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );
  }

  test('reads the colleagues', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': {
            'colleagues': [
              {
                'user_id': 'U00001',
                'full_name': 'Mio User',
                'designation': 'Medical Information Officer',
                'area_name': 'Area 1',
                'region_name': 'Region A',
              },
              {
                'user_id': 'U00002',
                'full_name': 'U00002',
                'designation': null,
                'area_name': null,
                'region_name': null,
              },
            ],
          },
        },
      ),
    );

    expect(await source.getColleagues(), const [
      Colleague(
        userId: 'U00001',
        fullName: 'Mio User',
        designation: 'Medical Information Officer',
        areaName: 'Area 1',
        regionName: 'Region A',
      ),
      Colleague(userId: 'U00002', fullName: 'U00002'),
    ]);
    expect(adapter.requests.single.uri.path, '/api/v1/user/colleagues');
  });

  test('reads a month compared with another, of a colleague', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': {
            'report': {
              'quantity': 12,
              'compare_quantity': 5,
              'doctors': [
                {
                  'doctor_id': 7,
                  'doctor': {'full_name': 'Test Doctor'},
                  'quantity': 12,
                  'compare_quantity': 0,
                },
                {
                  'doctor_id': 8,
                  'doctor': {'full_name': 'Other Doctor'},
                  'quantity': 0,
                  'compare_quantity': 5,
                },
              ],
            },
          },
        },
      ),
    );

    final report = await source.getMonthReport(
      month: DateTime(2026, 3),
      compareMonth: DateTime(2026, 2),
      userId: 'U00001',
    );

    expect(
      report,
      MonthReport(
        month: DateTime(2026, 3),
        compareMonth: DateTime(2026, 2),
        quantity: 12,
        compareQuantity: 5,
        doctors: const [
          DoctorMonthRx(
            doctorId: 7,
            doctorName: 'Test Doctor',
            quantity: 12,
            compareQuantity: 0,
          ),
          DoctorMonthRx(
            doctorId: 8,
            doctorName: 'Other Doctor',
            quantity: 0,
            compareQuantity: 5,
          ),
        ],
      ),
    );
    expect(adapter.requests.single.uri.path, '/api/v1/doctor-rx/month-report');
    expect(adapter.requests.single.uri.queryParameters, {
      'month': '2026-03',
      'compare_month': '2026-02',
      'user_id': 'U00001',
    });
  });

  test('leaves out the month to compare and the user when not set', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': {
            'report': {
              'quantity': 0,
              'compare_quantity': null,
              'doctors': <Object>[],
            },
          },
        },
      ),
    );

    final report = await source.getMonthReport(month: DateTime(2026, 11));

    expect(report.compareQuantity, isNull);
    expect(adapter.requests.single.uri.queryParameters, {'month': '2026-11'});
  });

  test('reports an unexpected answer', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': {'report': null},
        },
      ),
    );

    expect(
      source.getMonthReport(month: DateTime(2026, 11)),
      throwsA(isA<ServerException>()),
    );
  });
}
