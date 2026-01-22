import XCTest
import AVFoundation
@testable import SwiftWhisper

class WhisperTestBase: XCTestCase {
    let timeout: TimeInterval = 300

    // Shared Whisper instance across all tests
    var whisper: Whisper!

    @available(iOS 13, macOS 10.15, watchOS 6.0, tvOS 13.0, *)
    override func setUpWithError() throws {
        try super.setUpWithError()

        // Load model once for all tests
        if whisper == nil {
            let expectation = XCTestExpectation(description: "Load model")
            Task {
                let modelPath = try await downloadModelIfNeeded()
                print("Initializing Whisper with medium model...")
                self.whisper = withSuppressedOutput {
                    Whisper(fromFileURL: URL(fileURLWithPath: modelPath))
                }
                expectation.fulfill()
            }
            wait(for: [expectation], timeout: 300)
        }
    }

    // MARK: - Suppress verbose whisper.cpp logs

    func withSuppressedOutput<T>(_ block: () throws -> T) rethrows -> T {
        let originalStderr = dup(STDERR_FILENO)
        let originalStdout = dup(STDOUT_FILENO)
        let devNull = open("/dev/null", O_WRONLY)

        dup2(devNull, STDERR_FILENO)
        dup2(devNull, STDOUT_FILENO)

        defer {
            dup2(originalStderr, STDERR_FILENO)
            dup2(originalStdout, STDOUT_FILENO)
            close(devNull)
            close(originalStderr)
            close(originalStdout)
        }

        return try block()
    }

    func withSuppressedOutputAsync<T>(_ block: () async throws -> T) async rethrows -> T {
        let originalStderr = dup(STDERR_FILENO)
        let originalStdout = dup(STDOUT_FILENO)
        let devNull = open("/dev/null", O_WRONLY)

        dup2(devNull, STDERR_FILENO)
        dup2(devNull, STDOUT_FILENO)

        defer {
            dup2(originalStderr, STDERR_FILENO)
            dup2(originalStdout, STDOUT_FILENO)
            close(devNull)
            close(originalStderr)
            close(originalStdout)
        }

        return try await block()
    }

    // MARK: - Text Processing Helpers

    func turkishLower(_ text: String) -> String {
        return text
            .replacingOccurrences(of: "İ", with: "i")
            .replacingOccurrences(of: "I", with: "ı")
            .lowercased()
    }

    func cleanPunctuation(_ text: String) -> String {
        let punctuation = CharacterSet.punctuationCharacters
        return text.components(separatedBy: punctuation).joined(separator: " ")
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    func tokenizeText(_ text: String) -> [Character] {
        return Array(text)
    }

    func editDistance<T: Equatable>(_ seq1: [T], _ seq2: [T]) -> Int {
        let len1 = seq1.count
        let len2 = seq2.count

        var dp = Array(repeating: Array(repeating: 0, count: len2 + 1), count: len1 + 1)

        for i in 0...len1 {
            dp[i][0] = i
        }
        for j in 0...len2 {
            dp[0][j] = j
        }

        for i in 1...len1 {
            for j in 1...len2 {
                if seq1[i-1] == seq2[j-1] {
                    dp[i][j] = dp[i-1][j-1]
                } else {
                    dp[i][j] = 1 + min(
                        dp[i-1][j],
                        dp[i][j-1],
                        dp[i-1][j-1]
                    )
                }
            }
        }

        return dp[len1][len2]
    }

    func compareWithReference(generated: String, expected: String) -> (accuracy: Double, correct: Int, total: Int, editDistance: Int) {
        let expectedClean = turkishLower(cleanPunctuation(expected))
        let generatedClean = turkishLower(cleanPunctuation(generated))

        let expectedTokens = tokenizeText(expectedClean)
        let generatedTokens = tokenizeText(generatedClean)

        let editDist = editDistance(expectedTokens, generatedTokens)
        let maxLen = max(expectedTokens.count, generatedTokens.count)
        let correct = maxLen - editDist

        let accuracy = maxLen > 0 ? (Double(correct) / Double(maxLen) * 100.0) : 0.0

        return (accuracy, correct, maxLen, editDist)
    }

    // MARK: - Audio Processing

    func convertAudioToPCM(audioPath: String) throws -> [Float] {
        let audioURL = URL(fileURLWithPath: audioPath)
        let audioFile = try AVAudioFile(forReading: audioURL)
        let format = audioFile.processingFormat

        guard let targetFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: 16000,
            channels: 1,
            interleaved: false
        ) else {
            throw NSError(domain: "WhisperTestBase", code: -1,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to create target format"])
        }

        guard let converter = AVAudioConverter(from: format, to: targetFormat) else {
            throw NSError(domain: "WhisperTestBase", code: -2,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to create audio converter"])
        }

        let sourceFrameCount = AVAudioFrameCount(audioFile.length)
        let targetFrameCount = AVAudioFrameCount(Double(sourceFrameCount) * targetFormat.sampleRate / format.sampleRate)

        guard let outputBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: targetFrameCount) else {
            throw NSError(domain: "WhisperTestBase", code: -3,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to create output buffer"])
        }

        guard let inputBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(audioFile.length)) else {
            throw NSError(domain: "WhisperTestBase", code: -4,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to create input buffer"])
        }

        try audioFile.read(into: inputBuffer)
        inputBuffer.frameLength = AVAudioFrameCount(audioFile.length)

        var error: NSError?
        let inputBlock: AVAudioConverterInputBlock = { _, outStatus in
            outStatus.pointee = .haveData
            return inputBuffer
        }

        converter.convert(to: outputBuffer, error: &error, withInputFrom: inputBlock)

        if let error = error {
            throw error
        }

        guard let floatChannelData = outputBuffer.floatChannelData else {
            throw NSError(domain: "WhisperTestBase", code: -5,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to get float channel data"])
        }

        let frameCount = Int(outputBuffer.frameLength)
        let frames = Array(UnsafeBufferPointer(start: floatChannelData[0], count: frameCount))

        return frames
    }

    // MARK: - Model Management

    func downloadModelIfNeeded() async throws -> String {
        let fileManager = FileManager.default

        let projectRoot = projectRootURL()
        let modelsDir = projectRoot.appendingPathComponent("Tests").appendingPathComponent("Models")
        let modelURL = modelsDir.appendingPathComponent("ggml-medium.bin")

        try fileManager.createDirectory(
            at: modelsDir,
            withIntermediateDirectories: true
        )

        if fileManager.fileExists(atPath: modelURL.path) {
            let attributes = try fileManager.attributesOfItem(atPath: modelURL.path)
            let fileSize = attributes[.size] as? Int64 ?? 0

            if fileSize > 1_000_000_000 {
                return modelURL.path
            } else {
                print("⚠️ Model file seems too small (\(fileSize / 1024 / 1024) MB), re-downloading...")
                try fileManager.removeItem(at: modelURL)
            }
        }

        print("Downloading Whisper medium model (~1.5GB)...")
        print("This may take several minutes...")

        let remoteURL = URL(
            string: "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-medium.bin"
        )!

        let (tempURL, response) = try await URLSession.shared.download(from: remoteURL)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(
                domain: "WhisperTestBase",
                code: -10,
                userInfo: [NSLocalizedDescriptionKey: "Failed to download model, HTTP status: \((response as? HTTPURLResponse)?.statusCode ?? -1)"]
            )
        }

        let tempAttributes = try fileManager.attributesOfItem(atPath: tempURL.path)
        let downloadedSize = tempAttributes[.size] as? Int64 ?? 0
        print("Downloaded \(downloadedSize / 1024 / 1024) MB")

        guard downloadedSize > 1_000_000_000 else {
            throw NSError(
                domain: "WhisperTestBase",
                code: -11,
                userInfo: [NSLocalizedDescriptionKey: "Downloaded model file is too small: \(downloadedSize) bytes"]
            )
        }

        try fileManager.moveItem(at: tempURL, to: modelURL)

        print("✅ Model downloaded to \(modelURL.path)")
        return modelURL.path
    }

    func projectRootURL() -> URL {
        let testFileURL = URL(fileURLWithPath: #filePath)
        var dir = testFileURL.deletingLastPathComponent()
        let fm = FileManager.default

        for _ in 0..<6 {
            let candidate = dir.appendingPathComponent("Package.swift")
            if fm.fileExists(atPath: candidate.path) {
                return dir
            }
            dir.deleteLastPathComponent()
        }

        fatalError("❌ Could not locate Package.swift")
    }

    func findTestFile(_ filename: String) throws -> String {
        let projectRoot = projectRootURL()
        let filePath = projectRoot.appendingPathComponent("Tests").appendingPathComponent(filename)

        guard FileManager.default.fileExists(atPath: filePath.path) else {
            throw NSError(domain: "WhisperTestBase", code: -13,
                         userInfo: [NSLocalizedDescriptionKey: "Could not find \(filename) in Tests directory"])
        }

        return filePath.path
    }
}
