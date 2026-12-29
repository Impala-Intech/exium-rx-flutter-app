import 'package:dio/dio.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/rm/data/datasources/rm_remote_data_source.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../doctor/data/doctor_remote_data_source_test.dart' show FakeAdapter;

void main() {
  test('reads a page of the region with the filters', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        {
          'data': [
            {
              'id': 5,
              'doctor_id': 1,
              'doctor': {'full_name': 'Test Doctor'},
              'quantity': 3,
              'rx_date': '2026-03-09T00:00:00.000Z',
              'status': 'approved',
              'brand_id': null,
              'brand': null,
              'user': {
                'user_id': 'U00001',
                'user_information': {'full_name': 'Mio User'},
              },
            },
            {
              'id': 6,
              'doctor_id': 2,
              'doctor': {'full_name': 'Other Doctor'},
              'quantity': 1,
              'rx_date': '2026-03-08T00:00:00.000Z',
              'status': null,
              'user': {'user_id': 'U00002', 'user_information': null},
            },
          ],
          'pagination': {'has_next': true, 'total_count': 42},
        },
      ),
    );
    final source = RmRemoteDataSourceImpl(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );

    final page = await source.getRegionRx(
      RegionRxFilter(
        search: 'test',
        status: RxStatus.approved,
        from: DateTime(2026, 3),
        to: DateTime(2026, 3, 31),
        colleague: const ColleagueChoice.one(
          Colleague(userId: 'U00001', fullName: 'Mio User'),
        ),
        doctor: const DoctorEntity(
          id: 7,
          masterId: 'M1',
          childId: 'C1',
          fullName: 'Test Doctor',
        ),
      ),
      page: 2,
      size: 20,
    );

    expect(page.hasNext, isTrue);
    expect(page.totalCount, 42);
    expect(page.entries.map((rx) => rx.addedBy), ['Mio User', 'U00002']);
    expect(page.entries.last.status, RxStatus.pending);
    expect(adapter.requests.single.uri.path, '/api/v1/doctor-rx');
    expect(adapter.requests.single.uri.queryParameters, {
      'page': '2',
      'size': '20',
      'sort': 'rx_date',
      'order': 'desc',
      'search': 'test',
      'status': 'approved',
      'user_id': 'U00001',
      'doctor_id': '7',
      'rx_date_from': '2026-03-01T00:00:00+06:00',
      'rx_date_to': '2026-03-31T23:59:59+06:00',
    });
  });

  test('leaves out the filters that are not set', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        {
          'data': <Object>[],
          'pagination': {'has_next': false, 'total_count': 0},
        },
      ),
    );
    final source = RmRemoteDataSourceImpl(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );

    await source.getRegionRx(const RegionRxFilter(), page: 1, size: 20);

    expect(adapter.requests.single.uri.queryParameters, {
      'page': '1',
      'size': '20',
      'sort': 'rx_date',
      'order': 'desc',
    });
  });

  test('reads a page of the colleague report with the filters', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        {
          'data': [
            {
              'doctor_id': 1,
              'quantity': 9,
              'entries': 3,
              'statuses': ['pending', 'approved'],
              'pending': [
                {'id': 8, 'quantity': 4},
              ],
              'doctor': {
                'full_name': 'Test Doctor',
                'dr_master_id': 'M1',
                'area_name': 'Area A',
              },
            },
            {
              'doctor_id': 2,
              'quantity': 0,
              'entries': 0,
              'doctor': {'full_name': 'Quiet Doctor'},
            },
          ],
          'pagination': {'has_next': false, 'total_count': 2},
          'status_counts': {'pending': 1, 'approved': 2, 'disapproved': 0},
        },
      ),
    );
    final source = RmRemoteDataSourceImpl(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );

    final page = await source.getColleagueDoctors(
      RegionRxFilter(
        search: 'test',
        status: RxStatus.approved,
        from: DateTime(2026, 3),
        to: DateTime(2026, 3, 31),
        colleague: const ColleagueChoice.one(
          Colleague(userId: 'U00001', fullName: 'Mio User'),
        ),
      ),
      page: 1,
      size: 20,
    );

    expect(page.totalCount, 2);
    expect(page.statusCounts, {
      RxStatus.pending: 1,
      RxStatus.approved: 2,
      RxStatus.disapproved: 0,
    });
    expect(page.doctors.first.areaName, 'Area A');
    expect(page.doctors.first.statuses, {RxStatus.pending, RxStatus.approved});
    expect(page.doctors.first.pending, [(id: 8, quantity: 4)]);
    expect(page.doctors.last.quantity, 0);
    // Left out by an older API
    expect(page.doctors.last.pending, isEmpty);
    expect(
      adapter.requests.single.uri.path,
      '/api/v1/doctor-rx/colleague-report',
    );
    expect(adapter.requests.single.uri.queryParameters, {
      'page': '1',
      'size': '20',
      'search': 'test',
      'status': 'approved',
      'user_id': 'U00001',
      'rx_date_from': '2026-03-01T00:00:00+06:00',
      'rx_date_to': '2026-03-31T23:59:59+06:00',
    });
  });
}
