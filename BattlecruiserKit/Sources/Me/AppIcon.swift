import UIKit

/// The app's icons, picked in Me → App icon. All are free to choose for now.
enum AppIcon: String, CaseIterable, Identifiable {
    case broadside
    case sketch
    case bowOn
    case broadsideRing
    case sketchRing
    case bowOnRing

    var id: String { rawValue }

    /// The icon set in the app's asset catalog; nil is the default icon.
    var alternateName: String? {
        switch self {
        case .broadside: nil
        case .sketch: "AppIcon-Sketch"
        case .bowOn: "AppIcon-BowOn"
        case .broadsideRing: "AppIcon-BroadsideRing"
        case .sketchRing: "AppIcon-SketchRing"
        case .bowOnRing: "AppIcon-BowOnRing"
        }
    }

    /// A name this version doesn't know (an icon since dropped) reads as the default.
    init(alternateName: String?) {
        self = Self.allCases.first { $0.alternateName == alternateName } ?? .broadside
    }

    var title: String {
        switch self {
        case .broadside: "Broadside"
        case .sketch: "The Sketch"
        case .bowOn: "Bow On"
        case .broadsideRing: "Broadside + ring"
        case .sketchRing: "The Sketch + ring"
        case .bowOnRing: "Bow On + ring"
        }
    }

    /// What it looks like, for VoiceOver.
    var spokenDescription: String {
        switch self {
        case .broadside: "A cream battlecruiser on a pint, on green"
        case .sketch: "A blue gunboat on a pint, on cream"
        case .bowOn: "A red battlecruiser head on, in a pint glass, on cream"
        case .broadsideRing, .sketchRing, .bowOnRing: "The same icon with a pint glass ring stain"
        }
    }

    /// A small copy of the artwork: icon sets can't be loaded as images.
    var preview: UIImage {
        UIImage(named: "icon-\(rawValue)", in: .module, with: nil) ?? UIImage()
    }
}
