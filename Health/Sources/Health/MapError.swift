func mapError<T, SourceError: Swift.Error, TargetError: Swift.Error>(
    to mappedError: @autoclosure () -> TargetError,
    _ operation: () async throws(SourceError) -> T
) async throws(TargetError) -> T {
    do {
        return try await operation()
    } catch {
        throw mappedError()
    }
}
