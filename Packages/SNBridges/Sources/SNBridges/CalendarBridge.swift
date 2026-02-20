import Foundation
import SNPermissions

public struct CalendarEvent: Equatable, Sendable {
    public let title: String
    public let startDate: Date
    public let endDate: Date

    public init(title: String, startDate: Date, endDate: Date) {
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
    }
}

public protocol CalendarEventProviding: Sendable {
    func nextEvent(after date: Date) async throws -> CalendarEvent?
}

public protocol CalendarBridge: Sendable {
    func nextEvent(context: BridgeAccessContext) async throws -> CalendarEvent?
}

public actor DefaultCalendarBridge: CalendarBridge {
    private let permissionEngine: PermissionEngine
    private let eventProvider: any CalendarEventProviding
    private let clock: @Sendable () -> Date

    public init(
        permissionEngine: PermissionEngine,
        eventProvider: any CalendarEventProviding,
        clock: @escaping @Sendable () -> Date = Date.init
    ) {
        self.permissionEngine = permissionEngine
        self.eventProvider = eventProvider
        self.clock = clock
    }

    public func nextEvent(context: BridgeAccessContext) async throws -> CalendarEvent? {
        try await permissionEngine.check(
            .calendarRead,
            pluginID: context.pluginID,
            declaredPermissions: context.declaredPermissions
        )
        return try await eventProvider.nextEvent(after: clock())
    }
}

public struct StubCalendarProvider: CalendarEventProviding {
    private let event: CalendarEvent?

    public init(event: CalendarEvent? = nil) {
        self.event = event
    }

    public func nextEvent(after _: Date) async throws -> CalendarEvent? {
        event
    }
}
