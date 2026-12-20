import 'dart:convert';

import 'package:blood_donor/core/utils/push.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<String> forgotten;
  late List<Map<String, dynamic>> sent;
  setUp(() {
    forgotten = [];
    sent = [];
  });

  Future<bool> send(int status, String answer, {String token = 'old'}) =>
      Push.send(
          userId: 'u1',
          token: token,
          title: 'Blood Request',
          body: 'A+ is needed',
          client: MockClient((request) async {
            sent.add(jsonDecode(request.body));
            return http.Response(answer, status);
          }),
          forget: (id, token) async => forgotten.add('$id $token'));

  test('a notification arrives', () async {
    expect(await send(200, '{}'), isTrue);
    expect(sent.single['message']['token'], 'old');
    expect(sent.single['message']['notification'],
        {'title': 'Blood Request', 'body': 'A+ is needed'});
    expect(forgotten, isEmpty);
  });

  test('a dead token is taken away from its user', () async {
    expect(
        await send(
            404,
            '{"error":{"code":404,"message":"NotRegistered",'
            '"details":[{"errorCode":"UNREGISTERED"}]}}'),
        isFalse);
    expect(forgotten, ['u1 old']);
  });

  test('another error leaves the token alone', () async {
    expect(await send(503, '{"error":{"status":"UNAVAILABLE"}}'), isFalse);
    expect(await send(404, '{"error":{"status":"NOT_FOUND"}}'), isFalse);
    expect(forgotten, isEmpty);
  });

  test('nothing is sent to a user without a phone', () async {
    expect(await send(200, '{}', token: ''), isFalse);
    expect(sent, isEmpty);
  });
}
