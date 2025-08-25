import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

String normalizePhone(String input) {
  final cleaned = input.replaceAll(RegExp(r'[^+0-9]'), '');
  if (cleaned.isEmpty) return cleaned;

  // If starts with 0 and no +, remove leading 0
  var v = cleaned;
  if (!v.startsWith('+') && v.startsWith('0')) {
    v = v.replaceFirst(RegExp(r'^0+'), '');
  }
  // Auto add country code if missing + (Hinglish: India default)
  if (!v.startsWith('+')) {
    v = '${Defaults.defaultCountryCode}$v';
  }
  return v;
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

bool get isAndroid => Platform.isAndroid;

Future<List<String>> loadTemplates() async {
  final sp = await SharedPreferences.getInstance();
  return sp.getStringList(AppStrings.templatesKey) ?? Defaults.defaultTemplates;
}

Future<void> saveTemplates(List<String> templates) async {
  final sp = await SharedPreferences.getInstance();
  await sp.setStringList(AppStrings.templatesKey, templates);
}

/// Temp contacts: simple Map<String,String> → name|phone as "name:::phone"
Future<List<Map<String, String>>> loadTempContacts() async {
  final sp = await SharedPreferences.getInstance();
  final raw = sp.getStringList(AppStrings.tempContactsKey) ?? [];
  return raw.map((e) {
    final parts = e.split(':::');
    return {'name': parts.first, 'phone': parts.length > 1 ? parts[1] : ''};
  }).toList();
}

Future<void> saveTempContacts(List<Map<String, String>> contacts) async {
  final sp = await SharedPreferences.getInstance();
  final raw = contacts.map((e) => '${e['name'] ?? ''}:::${e['phone'] ?? ''}').toList();
  await sp.setStringList(AppStrings.tempContactsKey, raw);
}
