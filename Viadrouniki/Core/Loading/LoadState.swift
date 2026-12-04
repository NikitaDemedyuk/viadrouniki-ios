import Foundation

nonisolated enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(LoadError)
}

nonisolated extension LoadState: Equatable where Value: Equatable {}

nonisolated extension LoadState: Sendable where Value: Sendable {}
