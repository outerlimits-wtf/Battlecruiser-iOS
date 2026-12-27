import UIKit

/// The app's icons, picked in Me → App icon. All are free to choose for now.
enum AppIcon: String, CaseIterable, Identifiable {
    case bowOn
    case broadside
    case sketch
    case bowOnRing
    case broadsideRing
    case sketchRing

    var id: String { rawValue }

    /// The icon set in the app's asset catalog; nil is the default icon.
    var alternateName: String? {
        switch self {
        case .bowOn: nil
        case .broadside: "AppIcon-Broadside"
        case .sketch: "AppIcon-Sketch"
        case .bowOnRing: "AppIcon-BowOnRing"
        case .broadsideRing: "AppIcon-BroadsideRing"
        case .sketchRing: "AppIcon-SketchRing"
        }
    }

    /// A name this version doesn't know (an icon since dropped) reads as the default.
    init(alternateName: String?) {
        self = Self.allCases.first { $0.alternateName == alternateName } ?? .bowOn
    }

    var title: String {
        switch self {
        case .bowOn: "Bow On"
        case .broadside: "Broadside"
        case .sketch: "The Sketch"
        case .bowOnRing: "Bow On + ring"
        case .broadsideRing: "Broadside + ring"
        case .sketchRing: "The Sketch + ring"
        }
    }

    /// What it looks like, for VoiceOver.
    var spokenDescription: String {
        switch self {
        case .bowOn: "A red battlecruiser head on, in a pint glass, on cream"
        case .broadside: "A cream battlecruiser on a pint, on green"
        case .sketch: "A blue gunboat on a pint, on cream"
        case .bowOnRing, .broadsideRing, .sketchRing: "The same icon with a pint glass ring stain"
        }
    }

    /// A small copy of the artwork: icon sets can't be loaded as images.
    var preview: UIImage {
        UIImage(named: "icon-\(rawValue)", in: .module, with: nil) ?? UIImage()
    }
}
