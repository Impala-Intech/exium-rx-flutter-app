import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/data/datasources/doctor_remote_data_source.dart';
import 'package:exium_rx_app/features/doctor/data/models/rx_model.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);

  final (int, Object) Function(RequestOptions) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeAdapter adapter;

  DoctorRemoteDataSource sourceWith(
    (int, Object) Function(RequestOptions) respond,
  ) {
    adapter = FakeAdapter(respond);
    return DoctorRemoteDataSourceImpl(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );
  }

  test('reads a page of doctors', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': [
            {
              'id': 1,
              'dr_master_id': 'M1',
              'dr_child_id': 'C1',
              'full_name': 'Test Doctor',
              'degrees': 'MBBS',
              'speciality': null,
            },
          ],
          'pagination': {'has_next': true},
        },
      ),
    );

    final page = await source.getDoctors(
      const QueryParams(page: 2, size: 20, search: 'test'),
    );

    expect(page.hasNext, isTrue);
    expect(page.doctors.single.fullName, 'Test Doctor');
    expect(page.doctors.single.degrees, 'MBBS');
    expect(adapter.requests.single.uri.queryParameters, {
      'page': '2',
      'size': '20',
      'search': 'test',
      'sort': 'full_name',
      'order': 'asc',
    });
  });

  Map<String, dynamic> rxJson(int id) => {
    'id': id,
    'doctor_id': 7,
    'quantity': 4,
    'rx_date': '2026-03-09T00:00:00.000Z',
    'status': 'pending',
    'brand_id': 3,
    'brand': {'name': 'Exium'},
    'doctor': {'full_name': 'Test Doctor'},
  };

  test('reads every page of a day', () async {
    final source = sourceWith(
      (options) => (
        200,
        {
          'data': [rxJson(options.queryParameters['page'] as int)],
          'pagination': {'has_next': options.queryParameters['page'] == 1},
        },
      ),
    );

    final entries = await source.getDayRx(DateTime(2026, 3, 9));

    expect(entries.map((rx) => rx.id), [1, 2]);
    // The + has to survive the encoding
    expect(
      adapter.requests.first.uri.queryParameters,
      containsPair('rx_date_from', '2026-03-09T00:00:00+06:00'),
    );
  });

  test('reads the history with the date in Bangladesh', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': [
            {
              'id': 1,
              'doctor_id': 1,
              'quantity': 4,
              // 1:00 the next day in Bangladesh
              'rx_date': '2026-03-08T19:00:00.000Z',
              'status': null,
              'brand': null,
              'doctor': {'full_name': 'Test Doctor'},
            },
          ],
          'pagination': {'has_next': false},
        },
      ),
    );

    final page = await source.getRxHistory(
      QueryParams(
        page: 1,
        size: 20,
        from: DateTime(2026, 3, 1),
        to: DateTime(2026, 3, 9),
      ),
    );

    expect(
      adapter.requests.single.uri.queryParameters,
      allOf(
        containsPair('rx_date_from', '2026-03-01T00:00:00+06:00'),
        containsPair('rx_date_to', '2026-03-09T23:59:59+06:00'),
      ),
    );

    expect(
      page.entries.single,
      isA<RxEntity>()
          .having((rx) => rx.date, 'date', DateTime(2026, 3, 9))
          .having((rx) => rx.status, 'status', RxStatus.pending)
          .having((rx) => rx.doctorName, 'doctorName', 'Test Doctor'),
    );
  });

  test('reads the total of each month', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': {
            'months': [
              {'month': 3, 'quantity': 40},
            ],
          },
        },
      ),
    );

    expect(await source.getMonthlyRx(year: 2026, doctorId: 7), [
      MonthRx(month: DateTime(2026, 3), quantity: 40),
    ]);
    await source.getMonthlyRx(year: 2026);
    expect(adapter.requests.first.path, '/api/v1/doctor-rx/monthly');
    expect(adapter.requests.map((request) => request.uri.queryParameters), [
      {'year': '2026', 'doctor_id': '7'},
      {'year': '2026'},
    ]);
  });

  test('reads the total of each doctor', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': [
            {
              'doctor_id': 7,
              'quantity': 40,
              'doctor': {'full_name': 'Test Doctor'},
            },
          ],
          'pagination': {'has_next': true},
        },
      ),
    );

    final page = await source.getDoctorsRx(
      QueryParams(
        page: 1,
        size: 20,
        from: DateTime(2026, 3),
        to: DateTime(2026, 3, 31),
      ),
    );

    expect(
      page,
      const DoctorRxPage(
        doctors: [
          DoctorRx(doctorId: 7, doctorName: 'Test Doctor', quantity: 40),
        ],
        hasNext: true,
      ),
    );
    expect(adapter.requests.single.path, '/api/v1/doctor-rx/by-doctor');
    expect(adapter.requests.single.uri.queryParameters, {
      'page': '1',
      'size': '20',
      'rx_date_from': '2026-03-01T00:00:00+06:00',
      'rx_date_to': '2026-03-31T23:59:59+06:00',
    });
  });

  test('sends only the date of a new prescription', () async {
    final source = sourceWith(
      (_) => (
        201,
        {
          'data': {'doctor_rx': rxJson(5)},
        },
      ),
    );

    final rx = await source.createRx(
      doctorId: 7,
      quantity: 4,
      date: DateTime(2026, 3, 9),
    );

    expect(rx.id, 5);
    expect(adapter.requests.single.data, {
      'doctor_id': 7,
      'quantity': 4,
      'rx_date': '2026-03-09',
    });
  });

  test('keeps the brand and time of a changed prescription', () async {
    final source = sourceWith(
      (_) => (
        200,
        {
          'data': {'doctor_rx': rxJson(5)},
        },
      ),
    );
    final rx = RxModel.fromJson(rxJson(5));

    await source.updateRx(rx, quantity: 9);

    final request = adapter.requests.single;
    expect((request.method, request.path), ('PUT', '/api/v1/doctor-rx/5'));
    expect(request.data, {
      'brand_id': 3,
      'quantity': 9,
      'rx_date': '2026-03-09T00:00:00.000Z',
    });
  });

  test('passes on why a doctor was rejected', () async {
    final source = sourceWith((_) => (403, {'message': 'Not allowed'}));

    await expectLater(
      source.createDoctor(
        const CreateDoctorParams(
          masterId: 'M1',
          childId: 'C1',
          fullName: 'Test Doctor',
          mobile: '+1712 345678',
        ),
      ),
      throwsA(
        isA<ServerException>().having(
          (e) => e.message,
          'message',
          'Not allowed',
        ),
      ),
    );
    expect(adapter.requests.single.data, containsPair('mobile', '01712345678'));
  });
}
