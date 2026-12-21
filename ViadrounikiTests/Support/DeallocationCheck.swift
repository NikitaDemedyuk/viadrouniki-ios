import Testing

@MainActor
func expectDeallocated<T: AnyObject>(
    _ make: () -> T,
    after action: (T) async -> Void
) async {
    var object: T? = make()
    weak let weakObject = object
    if let unwrapped = object {
        await action(unwrapped)
    }
    object = nil
    #expect(weakObject == nil, "\(String(describing: T.self)) не освобождён")
}
