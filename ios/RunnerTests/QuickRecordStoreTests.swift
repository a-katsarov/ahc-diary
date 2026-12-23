// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import Foundation
import Testing

@testable import Runner

/// Същите проверки като в android/app/src/test и общият пример за трите езика.
struct QuickRecordStoreTests {
  private let now = Date(timeIntervalSince1970: 1_797_942_000)
  private let fixtures = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("test/fixtures/quick_record")

  private func makeStore(state: String? = nil) throws -> QuickRecordStore {
    let folder = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let store = try #require(QuickRecordStore(directory: folder))
    if let state {
      try Data(state.utf8).write(to: folder.appendingPathComponent("state.json"))
    }
    return store
  }

  private func starts(_ store: QuickRecordStore) throws -> [URL] {
    try FileManager.default
      .contentsOfDirectory(at: store.directory, includingPropertiesForKeys: nil)
      .filter { $0.pathExtension == "start" }
  }

  @Test func sharedSampleIsReadAndWritten() throws {
    let state = try String(
      contentsOf: fixtures.appendingPathComponent("state.json"), encoding: .utf8)
    let store = try makeStore(state: state)
    let read = try #require(store.state())
    #expect(read.buttonChild == "child-2")
    #expect(read.children.map(\.number) == [1, 3])
    #expect(read.open["child-2"]?.time == "14:10")

    let sample = try #require(
      try FileManager.default
        .contentsOfDirectory(at: fixtures, includingPropertiesForKeys: nil)
        .first { $0.pathExtension == "start" })
    #expect(store.start("child-1", now: now))
    func keys(_ file: URL) throws -> Set<String> {
      let json = try JSONSerialization.jsonObject(with: Data(contentsOf: file))
      return Set(try #require(json as? [String: Any]).keys)
    }
    let written = try #require(try starts(store).first)
    #expect(try keys(written) == keys(sample))
  }

  @Test func withoutChosenLanguageFollowsThePhone() throws {
    let state = #"{"version":1,"theme":"system","children":[],"open":{}}"#
    let store = try makeStore(state: state)
    #expect(try #require(store.state()).language == nil)
  }

  @Test func secondTapConfirmsAndNeverUndoes() throws {
    let store = try makeStore()
    #expect(store.start("a", now: now))
    #expect(store.start("a", now: now.addingTimeInterval(4)))
    #expect(store.start("a", now: now.addingTimeInterval(59 * 60)))
    #expect(try starts(store).count == 1)
  }

  @Test func tapAfterAnHourIsKept() throws {
    let store = try makeStore()
    store.start("a", now: now)
    store.start("a", now: now.addingTimeInterval(60 * 60))
    #expect(try starts(store).count == 2)
  }

  @Test func undoWindow() throws {
    let store = try makeStore()
    store.start("a", now: now)
    #expect(!store.undo("a", now: now.addingTimeInterval(2.9)))
    #expect(!store.undo("a", now: now.addingTimeInterval(301)))
    #expect(store.undo("a", now: now.addingTimeInterval(3)))
    #expect(store.running("a", in: nil, now: now) == nil)
    #expect(try starts(store).count == 1)
  }

  @Test func failureIsReported() throws {
    let store = try makeStore()
    try FileManager.default.removeItem(at: store.directory)
    #expect(!store.start("a", now: now))
  }
}
