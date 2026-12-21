import Foundation

/// 通用倒计时器，供验证码发送、重发等场景复用；回调与内部状态均在主线程执行。
@MainActor
final class CountdownTimer {
    private var task: Task<Void, Never>?
    private var remainingSeconds = 0

    func start(seconds: Int, onTick: @escaping @MainActor (Int) -> Void) {
        cancel()
        remainingSeconds = max(seconds, 0)
        onTick(remainingSeconds)
        guard remainingSeconds > 0 else { return }

        task = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }
                self.remainingSeconds = max(self.remainingSeconds - 1, 0)
                onTick(self.remainingSeconds)
                if self.remainingSeconds == 0 {
                    self.task = nil
                    return
                }
            }
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
    }
}
