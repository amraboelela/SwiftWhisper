import XCTest
import AVFoundation
@testable import SwiftWhisper

class WhisperTranslationTests: WhisperTestBase {

    // MARK: - Translation Tests (using Whisper's built-in translation)

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    func testTranslateToEnglish() async throws {
        let expectedTurkish = "Kuraklık yüzünden yeterince ot bitmiyor. Biz de boyayı sulandırmak zorunda kaldık. Canlı başla uğraşıyoruz ama anca bu kadar oluyor."
        let expectedEnglish = "We've had enough of the drought. We had to water the plant. We're trying our best but that's all we can do."

        let audioPath = try findTestFile("05-speech.wav")

        guard FileManager.default.fileExists(atPath: audioPath) else {
            XCTFail("Audio file not found at: \(audioPath)")
            return
        }

        print("\n========== TRANSLATION TEST ==========")
        print("Expected English: \(expectedEnglish)")
        print("======================================\n")

        let audioFrames = try convertAudioToPCM(audioPath: audioPath)
        print("Loading audio file: \(audioPath)")
        print("Duration: \(String(format: "%.2f", Double(audioFrames.count) / 16000.0)) seconds")
        print("Original format: 16000.0Hz, 1 channels")
        print("Loaded \(audioFrames.count) PCM samples")

        whisper.params.language = .turkish
        whisper.params.translate = true

        print("Starting translation to English...")
        let segments = try await withSuppressedOutputAsync {
            try await whisper.transcribe(audioFrames: audioFrames)
        }

        let fullText = segments.map { $0.text }.joined()
        let result = compareWithReference(generated: fullText, expected: expectedEnglish)

        print("\n========== ACCURACY ANALYSIS ==========")
        print("Turkish: \(expectedTurkish)")
        print("Expected (English): \(expectedEnglish)")
        print("Generated (Whisper): \(fullText)")
        print("\nMetrics:")
        print("  Correct characters: \(result.correct)/\(result.total)")
        print("  Edit distance: \(result.editDistance)")
        print("  Accuracy: \(String(format: "%.2f", result.accuracy))%")
        print("=======================================\n")

        XCTAssertGreaterThan(segments.count, 0, "Should receive at least one segment")
        XCTAssertGreaterThan(fullText.count, 0, "Should have some translated text")

        XCTAssertGreaterThan(result.accuracy, 50.0,
            "Translation accuracy should be greater than 50%. Got \(String(format: "%.2f", result.accuracy))%")

        if result.accuracy > 50.0 {
            print("✅ SUCCESS: Translation accuracy (\(String(format: "%.2f", result.accuracy))%) is above 50% threshold!")
        } else {
            print("❌ FAILED: Translation accuracy (\(String(format: "%.2f", result.accuracy))%) is below 50% threshold!")
        }
    }

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    func testTranslateSegment06ToEnglish() async throws {
        let expectedTurkish = "Çivi totunu yapraklarıyla köklerini denediniz mi?"
        let expectedEnglish = "Have you tried the roots of the leaves of the pine tree?"

        let audioPath = try findTestFile("06-speech.wav")

        guard FileManager.default.fileExists(atPath: audioPath) else {
            XCTFail("Audio file not found at: \(audioPath)")
            return
        }

        print("\n========== TRANSLATION TEST (Segment 06) ==========")
        print("Expected English: \(expectedEnglish)")
        print("===================================================\n")

        let audioFrames = try convertAudioToPCM(audioPath: audioPath)
        print("Loading audio file: \(audioPath)")
        print("Duration: \(String(format: "%.2f", Double(audioFrames.count) / 16000.0)) seconds")
        print("Original format: 16000.0Hz, 1 channels")
        print("Loaded \(audioFrames.count) PCM samples")

        whisper.params.language = .turkish
        whisper.params.translate = true

        print("Starting translation to English...")
        let segments = try await withSuppressedOutputAsync {
            try await whisper.transcribe(audioFrames: audioFrames)
        }

        let fullText = segments.map { $0.text }.joined()
        let result = compareWithReference(generated: fullText, expected: expectedEnglish)

        print("\n========== ACCURACY ANALYSIS ==========")
        print("Turkish: \(expectedTurkish)")
        print("Expected (English): \(expectedEnglish)")
        print("Generated (Whisper): \(fullText)")
        print("\nMetrics:")
        print("  Correct characters: \(result.correct)/\(result.total)")
        print("  Edit distance: \(result.editDistance)")
        print("  Accuracy: \(String(format: "%.2f", result.accuracy))%")
        print("=======================================\n")

        XCTAssertGreaterThan(segments.count, 0, "Should receive at least one segment")
        XCTAssertGreaterThan(fullText.count, 0, "Should have some translated text")

        XCTAssertGreaterThan(result.accuracy, 50.0,
            "Translation accuracy should be greater than 50%. Got \(String(format: "%.2f", result.accuracy))%")

        if result.accuracy > 50.0 {
            print("✅ SUCCESS: Translation accuracy (\(String(format: "%.2f", result.accuracy))%) is above 50% threshold!")
        } else {
            print("❌ FAILED: Translation accuracy (\(String(format: "%.2f", result.accuracy))%) is below 50% threshold!")
        }
    }

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    func testTranslateSegment12ToEnglish() async throws {
        let expectedTurkish = "Başka bir çare bulmalıyız. Çok arıyorum."
        let expectedEnglish = "We must find another solution. I'm looking very hard."

        let audioPath = try findTestFile("12-speech.wav")

        guard FileManager.default.fileExists(atPath: audioPath) else {
            XCTFail("Audio file not found at: \(audioPath)")
            return
        }

        print("\n========== TRANSLATION TEST (Segment 12) ==========")
        print("Expected English: \(expectedEnglish)")
        print("===================================================\n")

        let audioFrames = try convertAudioToPCM(audioPath: audioPath)
        print("Loading audio file: \(audioPath)")
        print("Duration: \(String(format: "%.2f", Double(audioFrames.count) / 16000.0)) seconds")
        print("Original format: 16000.0Hz, 1 channels")
        print("Loaded \(audioFrames.count) PCM samples")

        whisper.params.language = .turkish
        whisper.params.translate = true

        print("Starting translation to English...")
        let segments = try await withSuppressedOutputAsync {
            try await whisper.transcribe(audioFrames: audioFrames)
        }

        let fullText = segments.map { $0.text }.joined()
        let result = compareWithReference(generated: fullText, expected: expectedEnglish)

        print("\n========== ACCURACY ANALYSIS ==========")
        print("Turkish: \(expectedTurkish)")
        print("Expected (English): \(expectedEnglish)")
        print("Generated (Whisper): \(fullText)")
        print("\nMetrics:")
        print("  Correct characters: \(result.correct)/\(result.total)")
        print("  Edit distance: \(result.editDistance)")
        print("  Accuracy: \(String(format: "%.2f", result.accuracy))%")
        print("=======================================\n")

        XCTAssertGreaterThan(segments.count, 0, "Should receive at least one segment")
        XCTAssertGreaterThan(fullText.count, 0, "Should have some translated text")

        XCTAssertGreaterThan(result.accuracy, 50.0,
            "Translation accuracy should be greater than 50%. Got \(String(format: "%.2f", result.accuracy))%")

        if result.accuracy > 50.0 {
            print("✅ SUCCESS: Translation accuracy (\(String(format: "%.2f", result.accuracy))%) is above 50% threshold!")
        } else {
            print("❌ FAILED: Translation accuracy (\(String(format: "%.2f", result.accuracy))%) is below 50% threshold!")
        }
    }
}
