import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ronda_par/features/meetups/domain/meetup.dart';
import 'package:ronda_par/features/meetups/data/mobilelab.dart';

import '../helpers.dart';

void main() {
  const origin = 'http://127.0.0.1:4566/';
  final m = sample().toggle(1200);
  final data = MeetupDto.encode(m);
  Matcher problem(String part) => throwsA(
    isA<Problem>().having((e) => e.message, 'mensaje', contains(part)),
  );
  LabRepository response(String body, [int status = 200]) => LabRepository(
    MockClient((_) async => http.Response.bytes(utf8.encode(body), status)),
    origin,
  );
  test('DTO plano conserva alias Unicode y reloj UTC', () {
    expect(data['startedMs'], 1200);
    expect(data['roundCount'], 3);
    expect(MeetupDto.encode(MeetupDto.decode({...data, 'extra': 1})), data);
  });
  test('rechaza respuestas incompatibles en vez de perder sesiones', () async {
    for (final patch in [
      {'id': 'a/b'},
      {
        'aliases': ['Uno', 9, 'Dos'],
      },
      {'completed': -1},
      {'minutes': '2'},
      {'title': null},
    ]) {
      expect(
        () => MeetupDto.decode({...data, ...patch}),
        problem('incompatible'),
      );
    }
    expect(
      () => MeetupDto.decode({...data}..remove('startedMs')),
      problem('incompatible'),
    );
    await expectLater(response('[]').all(), completion(isEmpty));
    await expectLater(response('null').all(), problem('lista'));
    await expectLater(response('<!doctype>').all(), problem('JSON'));
    await expectLater(
      response(jsonEncode([data, data])).all(),
      problem('repetidos'),
    );
    await expectLater(
      response(jsonEncode({...data, 'id': 'wrong'})).save(m),
      problem('identificador'),
    );
  });
  test('GET, alta por PUT idempotente, edición y borrado 204', () async {
    final calls = <String>[];
    final repo = LabRepository(
      MockClient((r) async {
        calls.add('${r.method} ${r.url}');
        expect(r.headers.containsKey('authorization'), isFalse);
        if (r.method == 'GET') {
          return http.Response.bytes(utf8.encode(jsonEncode([data])), 200);
        }
        if (r.method == 'DELETE') return http.Response('', 204);
        expect(r.headers['content-type'], contains('application/json'));
        expect(jsonDecode(utf8.decode(r.bodyBytes))['aliases'], m.people);
        return http.Response.bytes(r.bodyBytes, 200);
      }),
      origin,
    );
    expect((await repo.all()).single.people.last, 'Félix');
    expect((await repo.save(m)).startedAt, 1200);
    expect((await repo.save(m.advance())).completed, 1);
    await repo.remove(m.id);
    expect(calls, [
      'GET ${origin}api/meetups',
      'PUT ${origin}api/meetups/m1',
      'PUT ${origin}api/meetups/m1',
      'DELETE ${origin}api/meetups/m1',
    ]);
  });
  for (final code in [401, 403, 404, 409, 503]) {
    test('HTTP $code conserva el código y no muestra el cuerpo', () async {
      await expectLater(
        response('interno', code).all(),
        throwsA(
          isA<Problem>().having(
            (e) => e.message,
            'mensaje',
            allOf(contains('HTTP $code'), isNot(contains('interno'))),
          ),
        ),
      );
    });
  }
  test('rechaza origen inválido e identificadores con rutas', () async {
    final client = MockClient((r) async => fail('No debe salir a red'));
    for (final bad in [
      '',
      'http://user@test',
      'https://host/path',
      'https://host?x=1',
      'file://host',
    ]) {
      await expectLater(
        LabRepository(client, bad).all(),
        problem('MOBILELAB_URL'),
      );
    }
    await expectLater(
      LabRepository(client, origin).remove('a/b'),
      problem('Identificador'),
    );
  });
  test('distingue pérdida de conexión y demora', () async {
    await expectLater(
      LabRepository(
        MockClient((_) async => throw http.ClientException('sin red')),
        origin,
      ).all(),
      problem('Sin conexión'),
    );
    await expectLater(
      LabRepository(
        MockClient((_) => Completer<http.Response>().future),
        origin,
        timeout: const Duration(milliseconds: 5),
      ).all(),
      problem('tardó'),
    );
  });
}
