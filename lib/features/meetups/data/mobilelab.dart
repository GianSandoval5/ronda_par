import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/meetup.dart';

class MeetupDto {
  static Map<String, Object?> encode(Meetup item) => {
    'id': item.id,
    'title': item.title,
    'aliases': item.people,
    'roundCount': item.rounds,
    'minutes': item.minutes,
    'completed': item.completed,
    'elapsedSeconds': item.spent,
    'startedMs': item.startedAt,
  };
  static Meetup decode(Object? data) {
    try {
      final d = data as Map<String, dynamic>;
      if (!d.containsKey('startedMs')) throw const FormatException();
      return Meetup(
        id: d['id'] as String,
        title: d['title'] as String,
        people: (d['aliases'] as List).cast<String>(),
        rounds: d['roundCount'] as int,
        minutes: d['minutes'] as int,
        completed: d['completed'] as int,
        spent: d['elapsedSeconds'] as int,
        startedAt: d['startedMs'] as int?,
      );
    } catch (_) {
      throw const Problem(
        'Hay una sesión incompatible. Revisa los datos de MobileLab.',
      );
    }
  }
}

class LabRepository implements MeetupRepository {
  LabRepository(
    this.client,
    this.origin, {
    this.timeout = const Duration(seconds: 8),
  });
  final http.Client client;
  final String origin;
  final Duration timeout;

  Future<Object?> _send(String method, {String? id, Meetup? item}) async {
    final base = Uri.tryParse(origin.trim());
    if (base == null ||
        !['http', 'https'].contains(base.scheme) ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        (base.path.isNotEmpty && base.path != '/')) {
      throw const Problem(
        'Revisa MOBILELAB_URL. Usa solo el origen del servicio.',
      );
    }
    final uri = base.replace(
      path: '/api/meetups${id == null ? '' : '/${checkedId(id)}'}',
    );
    try {
      final request = http.Request(method, uri);
      if (item != null) {
        request.headers['content-type'] = 'application/json; charset=utf-8';
        request.bodyBytes = utf8.encode(jsonEncode(MeetupDto.encode(item)));
      }
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Problem(
          'MobileLab respondió HTTP ${response.statusCode}. Actualiza y vuelve a intentar.',
        );
      }
      if (method == 'DELETE') return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const Problem(
        'MobileLab tardó demasiado. Actualiza para comprobar el estado.',
      );
    } on FormatException {
      throw const Problem('La respuesta de MobileLab no es JSON válido.');
    } on Problem {
      rethrow;
    } catch (_) {
      throw const Problem(
        'Sin conexión. Inicia MobileLab y revisa la dirección.',
      );
    }
  }

  @override
  Future<List<Meetup>> all() async {
    final raw = await _send('GET');
    if (raw is! List) throw const Problem('Se esperaba una lista de sesiones.');
    final sessions = raw.map(MeetupDto.decode).toList();
    if (sessions.map((m) => m.id).toSet().length != sessions.length) {
      throw const Problem('Hay identificadores repetidos.');
    }
    return sessions;
  }

  @override
  Future<Meetup> save(Meetup item) async {
    final result = MeetupDto.decode(
      await _send('PUT', id: item.id, item: item),
    );
    if (result.id != item.id) {
      throw const Problem('El identificador recibido no coincide.');
    }
    return result;
  }

  @override
  Future<void> remove(String id) async {
    await _send('DELETE', id: id);
  }
}
