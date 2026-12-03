import CoreMotion
import Observation
import SwiftUI

/// Device tilt, used to move a soft lamp-light sheen across the paper as the device is turned.
@Observable
final class TiltMotion {
    /// Roughly -1...1 on each axis.
    private(set) var tilt: CGSize = .zero

    @ObservationIgnored private let manager = CMMotionManager()
    @ObservationIgnored private var users = 0

    func start() {
        users += 1
        guard users == 1, manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let roll = max(-1, min(1, motion.attitude.roll / 0.8))
            let pitch = max(-1, min(1, (motion.attitude.pitch - 0.6) / 0.8))
            // Light low-pass filter so the sheen glides.
            self.tilt = CGSize(width: self.tilt.width * 0.8 + roll * 0.2,
                               height: self.tilt.height * 0.8 + pitch * 0.2)
        }
    }

    func stop() {
        users = max(0, users - 1)
        if users == 0 { manager.stopDeviceMotionUpdates() }
    }
}
