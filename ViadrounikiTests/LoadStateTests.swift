import Testing
@testable import Viadrouniki

struct LoadStateTests {
    @Test func sameCasesAreEqual() {
        let idleState: LoadState<Int> = .idle
        let loadingState: LoadState<Int> = .loading
        let loadedState: LoadState<Int> = .loaded(1)
        let failedState: LoadState<Int> = .failed(LoadError(APIError.unauthorized))
        #expect(idleState == .idle)
        #expect(loadingState == .loading)
        #expect(loadedState == .loaded(1))
        #expect(failedState == .failed(LoadError(APIError.unauthorized)))
    }

    @Test func loadedWithDifferentValuesAreNotEqual() {
        let loadedState: LoadState<Int> = .loaded(1)
        #expect(loadedState != .loaded(2))
    }

    @Test func differentCasesAreNotEqual() {
        let idleState: LoadState<Int> = .idle
        let loadingState: LoadState<Int> = .loading
        let loadedState: LoadState<Int> = .loaded(1)
        #expect(idleState != .loading)
        #expect(loadingState != .loaded(1))
        #expect(loadedState != .failed(LoadError(APIError.unauthorized)))
    }

    @Test func failedComparesByError() {
        let unauthorizedError: LoadState<Int> = .failed(LoadError(APIError.unauthorized))
        let invalidURLError: LoadState<Int> = .failed(LoadError(APIError.invalidURL))
        #expect(unauthorizedError != invalidURLError)
    }
}
