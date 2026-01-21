# SwiftWhisper Project Instructions

## Project Overview
SwiftWhisper is a Swift wrapper around whisper.cpp for easy audio transcription. It supports iOS, macOS, tvOS, and watchOS.

## Project Structure
- `Sources/SwiftWhisper/` - Main Swift library code
- `Sources/whisper_cpp/` - C/C++ wrapper target with symbolic links to whisper.cpp
- `whisper.cpp/` - Git submodule containing the actual whisper.cpp implementation
- `Tests/WhisperTests/` - Unit tests

## Build Setup
This project requires the whisper.cpp submodule to be initialized:
```bash
git submodule update --init --recursive
```

The `whisper_cpp` target contains symbolic links that point to:
- `../../whisper.cpp/ggml.c`
- `../../whisper.cpp/ggml.h`
- `../../whisper.cpp/whisper.cpp`
- `../../whisper.cpp/whisper.h`

If these files are missing, the build will fail with "No such module 'whisper_cpp'" error.

## Platform Support
- macOS, iOS, macCatalyst: Full support including CoreML acceleration
- tvOS: Recently added support
- watchOS: Available with platform checks
- Linux: Supported but excludes CoreML

## Key Configuration
- Swift Tools Version: 5.5
- C++ Standard: C++11
- Accelerate Framework: Used on Apple platforms for performance
- CoreML: Optional encoder acceleration on Apple platforms

## Development Notes
- The project uses `.unsafeFlags(["-O3"])` on the `fast` branch for better Debug build performance
- CoreML models require `-encoder.mlmodelc` files alongside model files
- Audio input must be 16kHz PCM float arrays
- Progress callbacks run on main thread
- Transcription happens on background queue (QoS: userInitiated)

## Common Tasks

### Building
```bash
swift build
```

### Running Tests
```bash
swift test
```

### Updating whisper.cpp
```bash
cd whisper.cpp
git pull origin master
cd ..
git add whisper.cpp
```

## Code Style
- Use SwiftLint for code style enforcement
- Follow existing patterns for async/await and completion handler APIs
- Maintain platform availability annotations for newer Swift features
