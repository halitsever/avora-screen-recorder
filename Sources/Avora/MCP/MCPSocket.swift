import Foundation

/// The local socket between `Avora mcp`, which an assistant starts, and the app, which holds the
/// Screen Recording permission. One connection carries one call: a line of JSON each way.
enum MCPSocket {
    static let maxLine = 1024 * 1024

    static var path: String {
        // Application Support in a sandbox container leaves too little of the 104 bytes a socket path may have.
        if Distribution.isAppStore { return NSHomeDirectory() + "/mcp.sock" }
        return RawRecordings.root.deletingLastPathComponent().appending(path: "mcp.sock").path
    }

    struct Failure: Error {
        let code = errno
    }

    static func connect(to path: String) throws -> Int32 {
        try open(path) { Darwin.connect($0, $1, $2) }
    }

    /// Listens at `path` for this user only.
    static func listen(at path: String) throws -> Int32 {
        try FileManager.default.createDirectory(atPath: (path as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        // A second copy of Avora leaves the first one its socket; one left by a crash is replaced.
        if let other = try? connect(to: path) {
            close(other)
            errno = EADDRINUSE
            throw Failure()
        }
        unlink(path)
        let socket = try open(path) { Darwin.bind($0, $1, $2) }
        guard chmod(path, 0o600) == 0, Darwin.listen(socket, 16) == 0 else {
            let failure = Failure()
            close(socket)
            throw failure
        }
        return socket
    }

    private static func open(_ path: String, _ use: (Int32, UnsafePointer<sockaddr>, socklen_t) -> Int32) throws -> Int32 {
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        let bytes = Array(path.utf8)
        guard bytes.count < MemoryLayout.size(ofValue: address.sun_path) else {
            errno = ENAMETOOLONG
            throw Failure()
        }
        withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: bytes) }
        let socket = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard socket >= 0 else { throw Failure() }
        prepare(socket)
        let result = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { use(socket, $0, socklen_t(MemoryLayout<sockaddr_un>.size)) }
        }
        guard result == 0 else {
            let failure = Failure()
            close(socket)
            throw failure
        }
        return socket
    }

    /// The other side going away is an error to handle, not a signal that ends the app.
    static func prepare(_ socket: Int32) {
        var on: Int32 = 1
        setsockopt(socket, SOL_SOCKET, SO_NOSIGPIPE, &on, socklen_t(MemoryLayout<Int32>.size))
        _ = fcntl(socket, F_SETFD, FD_CLOEXEC)
    }

    static func setTimeout(_ seconds: Int, on socket: Int32) {
        var time = timeval(tv_sec: seconds, tv_usec: 0)
        setsockopt(socket, SOL_SOCKET, SO_RCVTIMEO, &time, socklen_t(MemoryLayout<timeval>.size))
        setsockopt(socket, SOL_SOCKET, SO_SNDTIMEO, &time, socklen_t(MemoryLayout<timeval>.size))
    }

    static func isOwnUser(_ socket: Int32) -> Bool {
        var user = uid_t(), group = gid_t()
        return getpeereid(socket, &user, &group) == 0 && user == getuid()
    }

    static func send(_ object: [String: Any], to socket: Int32) -> Bool {
        guard var data = try? JSONSerialization.data(withJSONObject: object) else { return false }
        data.append(0x0A)
        return data.withUnsafeBytes { bytes in
            var sent = 0
            while sent < bytes.count {
                let count = write(socket, bytes.baseAddress! + sent, bytes.count - sent)
                if count < 0, errno == EINTR { continue }
                guard count > 0 else { return false }
                sent += count
            }
            return true
        }
    }

    /// The next line as JSON; nil when the other side closed, took too long or sent something else.
    static func receive(from socket: Int32, limit: Int = .max) -> [String: Any]? {
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 64 * 1024)
        while data.count <= limit {
            let count = read(socket, &buffer, buffer.count)
            if count < 0, errno == EINTR { continue }
            guard count > 0 else { return nil }
            data.append(contentsOf: buffer[..<count])
            if let end = data.lastIndex(of: 0x0A) { return try? JSONSerialization.jsonObject(with: data[..<end]) as? [String: Any] }
        }
        return nil
    }
}

/// The app's end of the socket, open while the user lets assistants use Avora.
final class MCPServer {
    typealias Handler = @Sendable (String, [String: Any]) async -> MCPResult

    private let path: String
    private let handler: Handler
    private var source: DispatchSourceRead?

    init(path: String = MCPSocket.path, handler: @escaping Handler) {
        self.path = path
        self.handler = handler
    }

    func start() throws {
        guard source == nil else { return }
        let listener = try MCPSocket.listen(at: path)
        let source = DispatchSource.makeReadSource(fileDescriptor: listener, queue: DispatchQueue(label: "avora.mcp"))
        source.setEventHandler { [handler] in
            let connection = accept(listener, nil, nil)
            guard connection >= 0 else { return }
            DispatchQueue.global(qos: .userInitiated).async { Self.serve(connection, handler) }
        }
        source.setCancelHandler { close(listener) }
        source.resume()
        self.source = source
    }

    func stop() {
        guard let source else { return }
        unlink(path)
        source.cancel()
        self.source = nil
    }

    private static func serve(_ connection: Int32, _ handler: @escaping Handler) {
        MCPSocket.prepare(connection)
        MCPSocket.setTimeout(5, on: connection)
        guard MCPSocket.isOwnUser(connection), let request = MCPSocket.receive(from: connection, limit: MCPSocket.maxLine),
              let tool = request["tool"] as? String
        else {
            close(connection)
            return
        }
        nonisolated(unsafe) let input = request["arguments"] as? [String: Any] ?? [:]
        Task.detached {
            let result = await handler(tool, input)
            _ = MCPSocket.send(["text": result.text, "isError": result.isError], to: connection)
            close(connection)
        }
    }
}
