# SQLite3 Multiple Ciphers: изходен код

Чужд код. Не се редактира и не получава каре на проекта.

| | |
|---|---|
| Версия | SQLite3 Multiple Ciphers 2.8.0, със SQLite 3.54.1 |
| Архив | `sqlite3mc-2.8.0-sqlite-3.54.1-amalgamation.zip` |
| Адрес | https://github.com/utelle/SQLite3MultipleCiphers/releases/download/v2.8.0/sqlite3mc-2.8.0-sqlite-3.54.1-amalgamation.zip |
| Размер на архива | 4 094 587 байта |
| SHA-256 на архива | `426d5f6c1800f6da21bb2f6b8c1ec8f7cd219b48bc4d54319859e5c345444c0f` |
| SHA-256 на `sqlite3mc_amalgamation.c` | `c4da88e0004855f7c081dd59c2fbbed4bfa8feadb4363339e5b6c58b78dbac19` |
| Лиценз | MIT (`LICENSE`). SQLite е обществено достояние. Вградените части носят своите бележки вътре в `.c` файла. |

От архива е взет само `sqlite3mc_amalgamation.c`: той съдържа всичко нужно, а заглавните файлове и конзолата (`shell3mc`) не участват в сглобката. `LICENSE` не е от архива, там няма такъв файл; текстът е същият като в `assets/licenses/sqlite3mc_mit.txt`.

Компилира го hook-ът на пакета `sqlite3` според `hooks: user_defines:` в `pubspec.yaml`. Настройките при компилация са тези по подразбиране на пакета, същите като на готовия му файл.

## Обновяване

Тестовете на компютъра вървят с готовия файл, който носи пакетът `sqlite3`. В `sqlite3` 3.9.3 той е Multiple Ciphers 2.7.1, също със SQLite 3.54.1, а тук е 2.8.0. Настройките, шифрите и форматът съвпадат (сравнени на 23.12.2026). Версията на SQLite трябва да остане еднаква на двете места, затова при смяна на едното се сверява и другото.

1. Свали новия `sqlite3mc-<версия>-sqlite-<версия>-amalgamation.zip` от изданията на GitHub и сравни SHA-256 с посочения там.
2. Замени `sqlite3mc_amalgamation.c`, без да го променяш, и обнови таблицата горе.
3. Пусни `test/data/open_database_test.dart` и сглоби за Android.
4. Провери, че база от предишната версия се отваря с новата.
