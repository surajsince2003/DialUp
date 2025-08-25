import 'dart:async';
import 'package:flutter/services.dart';
import 'package:call_log/call_log.dart' as calllog;

class CallLogService {
  static const MethodChannel _channel = MethodChannel('app.call_log');

  static Future<List<calllog.CallLogEntry>> fetchRecent({int limit = 100}) async {
    final Iterable<calllog.CallLogEntry> entries = await calllog.CallLog.get();
    final list = entries.toList()
      ..sort((a, b) => (b.timestamp ?? 0).compareTo(a.timestamp ?? 0));
    return (list.length > limit) ? list.sublist(0, limit) : list;
  }

  static Future<bool> deleteEntry(calllog.CallLogEntry entry) async {
    try {
      final ok = await _channel.invokeMethod<bool>('delete', {
        'number': entry.number ?? '',
        'timestamp': entry.timestamp ?? 0,
      });
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> canDelete() async {
    try {
      return await _channel.invokeMethod<bool>('canDelete') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestDialerRole() async {
    try {
      return await _channel.invokeMethod<bool>('requestDialerRole') ?? false;
    } catch (_) {
      return false;
    }
  }
}

