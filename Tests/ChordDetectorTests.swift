import Testing
@testable import PianoRoom

struct ChordDetectorTests {
    @Test func majorAndMinorTriads() {
        #expect(ChordDetector.name(for: [60, 64, 67]) == "C")
        #expect(ChordDetector.name(for: [57, 60, 64]) == "Am")
        #expect(ChordDetector.name(for: [61, 65, 68]) == "C#")
    }

    @Test func seventhChords() {
        #expect(ChordDetector.name(for: [48, 55, 60, 64, 71]) == "Cmaj7")
        #expect(ChordDetector.name(for: [45, 52, 57, 60, 67]) == "Am7")
        #expect(ChordDetector.name(for: [43, 50, 55, 59, 65]) == "G7")
    }

    @Test func inversionsAreWrittenWithSlash() {
        #expect(ChordDetector.name(for: [64, 67, 72]) == "C/E")
        #expect(ChordDetector.name(for: [67, 72, 76]) == "C/G")
        #expect(ChordDetector.name(for: [60, 64, 69]) == "Am/C")
    }

    @Test func lowestNoteDecidesBetweenSameNotes() {
        #expect(ChordDetector.name(for: [48, 52, 55, 57]) == "C6")
        #expect(ChordDetector.name(for: [45, 48, 52, 55]) == "Am7")
        #expect(ChordDetector.name(for: [48, 50, 55]) == "Csus2")
        #expect(ChordDetector.name(for: [43, 48, 50]) == "Gsus4")
    }

    @Test func octaveDoublingsDoNotChangeTheName() {
        #expect(ChordDetector.name(for: [36, 48, 60, 64, 67, 72]) == "C")
    }

    @Test func tooFewOrUnclearNotesGiveNoName() {
        #expect(ChordDetector.name(for: []) == nil)
        #expect(ChordDetector.name(for: [60]) == nil)
        #expect(ChordDetector.name(for: [60, 67]) == nil)
        #expect(ChordDetector.name(for: [48, 60, 72]) == nil)
        #expect(ChordDetector.name(for: [60, 61, 62]) == nil)
    }

    @Test func noteLabelsIncludeOctave() {
        #expect(NoteLabel.text(21) == "A0")
        #expect(NoteLabel.text(60) == "C4")
        #expect(NoteLabel.text(61) == "C#4")
        #expect(NoteLabel.text(108) == "C8")
        #expect(NoteLabel.pitchName(61) == "C#")
    }
}
