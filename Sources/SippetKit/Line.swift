/// Runs jobs strictly one after another. Without it, an older update could finish last and win.
public actor Line {
    private var last: Task<Void, Never>?

    public init() {}

    public func run(_ job: @escaping @Sendable () async -> Void) async {
        let before = last
        let mine = Task {
            await before?.value
            await job()
        }
        last = mine
        await mine.value
    }
}
