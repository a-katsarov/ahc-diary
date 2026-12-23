// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'settings_store.dart';

enum ThemeChoice { system, light, dark }

/// Предпочитаните езици на телефона, подредени. Работи и в изолат на заден
/// план; ако там списъкът още е празен, важи последно видяният език. В тестове
/// се подменя.
List<Locale> Function() phoneLocales = () =>
    PlatformDispatcher.instance.locales;

/// Езиците на приложението. Докато човекът не избере, важи телефонът.
enum AppLanguage {
  english('en'),
  bulgarian('bg');

  const AppLanguage(this.code);

  final String code;

  static AppLanguage? ofCode(String? code) =>
      values.where((language) => language.code == code).firstOrNull;

  /// Първият поддържан от [locales], иначе английски.
  static AppLanguage of(Iterable<Locale> locales) =>
      locales
          .map((locale) => ofCode(locale.languageCode))
          .nonNulls
          .firstOrNull ??
      english;

  static AppLanguage ofPhone() => of(phoneLocales());
}

/// Общите настройки. Настройките на отделна функция се пазят от нея през
/// [settingsStoreProvider], с ключ `функция.име`.
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.languageChosen = false,
    this.theme = ThemeChoice.system,
    this.activeChildId,
    required this.deviceId,
    this.author,
    this.earlierAuthors = const {},
    this.hasDiary = false,
    this.keepsUnlinkedVideos = false,
    this.hidesUnlinkedVideos = false,
  });

  final AppLanguage language;

  /// Човекът е избрал сам: телефонът вече не го сменя.
  final bool languageChosen;
  final ThemeChoice theme;
  final String? activeChildId;
  final String deviceId;

  /// Кой въвежда на този телефон; екранът за това е в етап E.
  final String? author;

  /// Имената, с които този телефон е подписвал преди.
  final Set<String> earlierAuthors;

  /// Тук е отваряна база с дете или пациент.
  final bool hasDiary;

  /// Видео без запис се трие само с избор на родителя.
  final bool keepsUnlinkedVideos;

  /// Родителят е отложил избора: казва се само в „Архив“.
  final bool hidesUnlinkedVideos;
}

/// Задава се в `main`, след като файлът е прочетен.
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('settingsStoreProvider is set in main()'),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _language = 'app.language';
  static const _phoneLanguage = 'app.phoneLanguage';
  static const _theme = 'app.theme';
  static const _activeChild = 'app.activeChildId';
  static const _deviceId = 'app.deviceId';
  static const _author = 'app.author';
  static const _hidesUnlinked = 'video.hidesUnlinked';
  static const _earlierAuthors = 'app.earlierAuthors';

  SettingsStore get _store => ref.read(settingsStoreProvider);

  @override
  AppSettings build() {
    final store = ref.watch(settingsStoreProvider);
    if (store.get<String>(_deviceId) == null) {
      store.set(_deviceId, const Uuid().v7());
    }
    _rememberPhone(store);
    return _read(store);
  }

  /// Телефонът е с друг език.
  void phoneLanguageChanged() {
    if (!ref.mounted) return;
    _rememberPhone(_store);
    state = _read(_store);
  }

  static void _rememberPhone(SettingsStore store) {
    if (_chosen(store) != null || phoneLocales().isEmpty) return;
    final code = AppLanguage.ofPhone().code;
    // Без него само работата на заден план може да не знае езика.
    if (store.get<String>(_phoneLanguage) != code) {
      store.set(_phoneLanguage, code).ignore();
    }
  }

  static AppLanguage? _chosen(SettingsStore store) =>
      AppLanguage.ofCode(store.get<String>(_language));

  static AppLanguage _languageOf(SettingsStore store) =>
      _chosen(store) ??
      (phoneLocales().isEmpty
          ? AppLanguage.ofCode(store.get<String>(_phoneLanguage))
          : null) ??
      AppLanguage.ofPhone();

  /// Настройките без Riverpod, за работа на заден план. Записани са, след
  /// като приложението е отваряно поне веднъж.
  static AppSettings? readSaved(SettingsStore store) =>
      store.get<String>(_deviceId) == null ? null : _read(store);

  static AppSettings _read(SettingsStore store) => AppSettings(
    language: _languageOf(store),
    languageChosen: _chosen(store) != null,
    theme:
        ThemeChoice.values.asNameMap()[store.get<String>(_theme)] ??
        ThemeChoice.system,
    activeChildId: store.get<String>(_activeChild),
    deviceId: store.get<String>(_deviceId)!,
    author: store.get<String>(_author),
    earlierAuthors: earlierAuthorsIn(store),
    hasDiary: store.get<bool>(SettingsStore.diaryKey) ?? false,
    keepsUnlinkedVideos:
        store.get<bool>(SettingsStore.unlinkedVideosKey) ?? false,
    hidesUnlinkedVideos: store.get<bool>(_hidesUnlinked) ?? false,
  );

  Future<void> setLanguage(AppLanguage value) => _set(_language, value.code);

  Future<void> setTheme(ThemeChoice value) => _set(_theme, value.name);

  Future<void> setActiveChild(String? childId) => _set(_activeChild, childId);

  static Set<String> earlierAuthorsIn(SettingsStore store) => {
    ...?store.get<List<Object?>>(_earlierAuthors)?.whereType<String>(),
  };

  /// [rememberOld]: със старото име вече има подписани записи.
  Future<void> setAuthor(String? value, {bool rememberOld = false}) async {
    final old = state.author;
    if (rememberOld && old != null) {
      await _set(_earlierAuthors, [
        ...{...state.earlierAuthors, old},
      ]);
    }
    await _set(_author, value);
  }

  /// Нов дневник на мястото на липсващия. Белегът за видеата е пръв: без него
  /// на диска нищо друго не се сменя и грешката стига до родителя.
  Future<void> startNewDiary() async {
    await setKeepsUnlinkedVideos(true);
    // Без избрано дете липсващият файл вече не е изненада.
    await _set(SettingsStore.diaryKey, null);
    await _set(_activeChild, null);
  }

  Future<void> setKeepsUnlinkedVideos(bool value) async {
    await _set(SettingsStore.unlinkedVideosKey, value ? true : null);
    await hideUnlinkedVideos(false);
  }

  Future<void> hideUnlinkedVideos([bool value = true]) =>
      _set(_hidesUnlinked, value ? true : null);

  Future<void> setHasDiary(bool value) async {
    if (value == state.hasDiary) return;
    await _set(SettingsStore.diaryKey, value ? true : null);
  }

  Future<void> _set(String key, Object? value) {
    final done = _store.set(key, value);
    state = _read(_store);
    return done;
  }
}
