//
//  Haptics.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import UIKit

/// Small, consistent tactile feedback for transport controls — the kind of
/// detail that makes tapping play/pause feel considered rather than inert.
enum Haptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
