import Foundation

nonisolated enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(LoadError)
}

extension LoadState: Equatable where Value: Equatable {}

extension LoadState: Sendable where Value: Sendable {}
