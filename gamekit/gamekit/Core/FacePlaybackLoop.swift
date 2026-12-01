//
//  FacePlaybackLoop.swift
//  gamekit
//
//  The only tick source for drawer faces (Phase 19.2, D-05). One
//  `.task(id:)` keyed on `FacePlaybackKey`: motion allowed (Settings
//  animations on and Reduce Motion off, the same two reads as `MotionGate`),
//  the scene active, and the grid visible. The key carries everything that
//  should stop the loop, so cancellation is automatic: a key change or the
//  view going away cancels the only loop (20-RESEARCH pitfall 11). No
//  `Timer`, no second task. With motion off the loop never starts and every
//  face holds its opening. Nothing here plays a sound or a haptic (D-11).
//

import SwiftUI

private struct FacePlaybackLoopModifier: ViewModifier {
    let isVisible: Bool
    let onTick: @MainActor () -> Void
    let onStop: @MainActor () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsStore) private var settingsStore
    @Environment(\.scenePhase) private var scenePhase

    private var key: FacePlaybackKey {
        FacePlaybackKey(
            animationsEnabled: settingsStore.animationsEnabled,
            reduceMotion: reduceMotion,
            sceneActive: scenePhase == .active,
            visible: isVisible
        )
    }

    func body(content: Content) -> some View {
        let key = key
        return content.task(id: key) {
            guard key.allowsPlayback else {
                onStop()
                return
            }
            while !Task.isCancelled {
                try? await Task.sleep(for: FacePlaybackTiming.tick)
                guard !Task.isCancelled else { return }
                onTick()
            }
        }
    }
}

extension View {
    /// Ticks `onTick` every `FacePlaybackTiming.tick` while motion is
    /// allowed, the scene is active and `isVisible`; calls `onStop` once
    /// whenever that stops holding.
    func facePlaybackLoop(
        isVisible: Bool,
        onTick: @escaping @MainActor () -> Void,
        onStop: @escaping @MainActor () -> Void
    ) -> some View {
        modifier(FacePlaybackLoopModifier(isVisible: isVisible, onTick: onTick, onStop: onStop))
    }
}
