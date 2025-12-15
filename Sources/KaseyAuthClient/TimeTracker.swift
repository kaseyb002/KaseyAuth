import Foundation

public struct TimeTracker {
    public let operation: String
    public let startTime: CFAbsoluteTime
    public var endTime: CFAbsoluteTime?
    
    public mutating func endTracking() {
        endTime = CFAbsoluteTimeGetCurrent()
    }
    
    public var elapsedMilliseconds: Int? {
        guard let endTime: CFAbsoluteTime else {
            return nil
        }
        let elapsed = endTime - startTime
        return Int(elapsed * 1000)
    }
    
    /// e.g., "500 ms"
    public var elapsedMillisecondsLogValue: String {
        guard let elapsedMilliseconds: Int else {
            return "Not finished"
        }
        
        return "\(elapsedMilliseconds) ms"
    }
    
    /// e.g., "500 ms - Operation Delta"
    public var timeElapsedLogValue: String {
        "\(elapsedMillisecondsLogValue) - \(operation)"
    }
    
    public init(
        operation: String
    ) {
        self.operation = operation
        self.startTime = CFAbsoluteTimeGetCurrent()
    }
}
