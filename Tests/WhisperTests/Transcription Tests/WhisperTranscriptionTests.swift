import XCTest
import AVFoundation
@testable import SwiftWhisper

class WhisperTranscriptionTests: WhisperTestBase {

    // MARK: - Transcription Tests

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    func testTranscribeWholeSegment() async throws {
        let expectedTurkish = "Kuraklık yüzünden yeterince ot bitmiyor. Biz de boyayı sulandırmak zorunda kaldık. Canlı başla uğraşıyoruz ama anca bu kadar oluyor."

        let audioPath = try findTestFile("05-speech.wav")

        guard FileManager.default.fileExists(atPath: audioPath) else {
            XCTFail("Audio file not found at: \(audioPath)")
            return
        }

        print("\n========== AUDIO INFO ==========")
        print("Expected Turkish: \(expectedTurkish)")
        print("================================\n")

        let audioFrames = try convertAudioToPCM(audioPath: audioPath)
        print("Loading audio file: \(audioPath)")
        print("Duration: \(String(format: "%.2f", Double(audioFrames.count) / 16000.0)) seconds")
        print("Original format: 16000.0Hz, 1 channels")
        print("Loaded \(audioFrames.count) PCM samples")
        print("Starting transcription...")

        let segments = try await withSuppressedOutputAsync {
            try await whisper.transcribe(audioFrames: audioFrames)
        }

        let fullText = segments.map { $0.text }.joined()
        let result = compareWithReference(generated: fullText, expected: expectedTurkish)

        print("\n========== ACCURACY ANALYSIS ==========")
        print("Expected (Turkish): \(expectedTurkish)")
        print("Generated (Whisper): \(fullText)")
        print("\nMetrics:")
        print("  Correct characters: \(result.correct)/\(result.total)")
        print("  Edit distance: \(result.editDistance)")
        print("  Accuracy: \(String(format: "%.2f", result.accuracy))%")
        print("=======================================\n")

        XCTAssertGreaterThan(segments.count, 0, "Should receive at least one segment")
        XCTAssertGreaterThan(fullText.count, 0, "Should have some transcribed text")

        XCTAssertGreaterThan(result.accuracy, 75.0,
            "Transcription accuracy should be greater than 75%. Got \(String(format: "%.2f", result.accuracy))%")

        if result.accuracy > 75.0 {
            print("✅ SUCCESS: Accuracy (\(String(format: "%.2f", result.accuracy))%) is above 75% threshold!")
        } else {
            print("❌ FAILED: Accuracy (\(String(format: "%.2f", result.accuracy))%) is below 75% threshold!")
        }
    }

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    func testTranscribeSegment06() async throws {
        let expectedTurkish = "Çivi totunu yapraklarıyla köklerini denediniz mi?"

        let audioPath = try findTestFile("06-speech.wav")

        guard FileManager.default.fileExists(atPath: audioPath) else {
            XCTFail("Audio file not found at: \(audioPath)")
            return
        }

        print("\n========== AUDIO INFO ==========")
        print("Duration: 6.97 seconds")
        print("Expected Turkish: \(expectedTurkish)")
        print("================================\n")

        print("Loading audio file: \(audioPath)")

        let audioFrames = try convertAudioToPCM(audioPath: audioPath)
        print("Loaded \(audioFrames.count) PCM samples (~\(String(format: "%.2f", Double(audioFrames.count) / 16000.0)) seconds)")

        print("Starting transcription...")
        let segments = try await withSuppressedOutputAsync {
            try await whisper.transcribe(audioFrames: audioFrames)
        }

        let fullText = segments.map { $0.text }.joined()
        let result = compareWithReference(generated: fullText, expected: expectedTurkish)

        print("\n========== ACCURACY ANALYSIS ==========")
        print("Expected (Turkish): \(expectedTurkish)")
        print("Generated (Whisper): \(fullText)")
        print("\nMetrics:")
        print("  Correct characters: \(result.correct)/\(result.total)")
        print("  Edit distance: \(result.editDistance)")
        print("  Accuracy: \(String(format: "%.2f", result.accuracy))%")
        print("=======================================\n")

        XCTAssertGreaterThan(segments.count, 0, "Should receive at least one segment")
        XCTAssertGreaterThan(fullText.count, 0, "Should have some transcribed text")

        XCTAssertGreaterThan(result.accuracy, 75.0,
            "Transcription accuracy should be greater than 75%. Got \(String(format: "%.2f", result.accuracy))%")

        if result.accuracy > 75.0 {
            print("✅ SUCCESS: Accuracy (\(String(format: "%.2f", result.accuracy))%) is above 75% threshold!")
        } else {
            print("❌ FAILED: Accuracy (\(String(format: "%.2f", result.accuracy))%) is below 75% threshold!")
        }
    }

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    func testTranscribeSegment12() async throws {
        let expectedTurkish = "Başka bir çare bulmalıyız. Çok arıyorum."

        let audioPath = try findTestFile("12-speech.wav")

        guard FileManager.default.fileExists(atPath: audioPath) else {
            XCTFail("Audio file not found at: \(audioPath)")
            return
        }

        print("\n========== AUDIO INFO ==========")
        print("Duration: 4.16 seconds")
        print("Expected Turkish: \(expectedTurkish)")
        print("================================\n")

        print("Loading audio file: \(audioPath)")

        let audioFrames = try convertAudioToPCM(audioPath: audioPath)
        print("Loaded \(audioFrames.count) PCM samples (~\(String(format: "%.2f", Double(audioFrames.count) / 16000.0)) seconds)")

        print("Starting transcription...")
        let segments = try await withSuppressedOutputAsync {
            try await whisper.transcribe(audioFrames: audioFrames)
        }

        let fullText = segments.map { $0.text }.joined()
        let result = compareWithReference(generated: fullText, expected: expectedTurkish)

        print("\n========== ACCURACY ANALYSIS ==========")
        print("Expected (Turkish): \(expectedTurkish)")
        print("Generated (Whisper): \(fullText)")
        print("\nMetrics:")
        print("  Correct characters: \(result.correct)/\(result.total)")
        print("  Edit distance: \(result.editDistance)")
        print("  Accuracy: \(String(format: "%.2f", result.accuracy))%")
        print("=======================================\n")

        XCTAssertGreaterThan(segments.count, 0, "Should receive at least one segment")
        XCTAssertGreaterThan(fullText.count, 0, "Should have some transcribed text")

        XCTAssertGreaterThan(result.accuracy, 75.0,
            "Transcription accuracy should be greater than 75%. Got \(String(format: "%.2f", result.accuracy))%")

        if result.accuracy > 75.0 {
            print("✅ SUCCESS: Accuracy (\(String(format: "%.2f", result.accuracy))%) is above 75% threshold!")
        } else {
            print("❌ FAILED: Accuracy (\(String(format: "%.2f", result.accuracy))%) is below 75% threshold!")
        }
    }
}
