import Foundation
import XPC

let command = Array(CommandLine.arguments.dropFirst())
guard !command.isEmpty else {
  FileHandle.standardError.write("usage: usb-trigger <command> [args...]\n".data(using: .utf8)!)
  exit(2)
}

xpc_set_event_stream_handler("com.apple.iokit.matching", DispatchQueue.main) { _ in }

DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
  let process = Process()
  process.executableURL = URL(fileURLWithPath: command[0])
  process.arguments = Array(command.dropFirst())
  do {
    try process.run()
  } catch {
    FileHandle.standardError.write("usb-trigger: \(command[0]) を実行できません: \(error)\n".data(using: .utf8)!)
    exit(2)
  }
  process.waitUntilExit()
  exit(process.terminationStatus)
}

dispatchMain()
