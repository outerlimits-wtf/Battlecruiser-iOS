/// What each score on the 1–10 scale means, shown while picking one so people rate
/// alike. Asked for by the user on 2026-11-27. A score outside 1–10 has no word.
enum ScoreWord {
    static func word(for score: Int) -> String? {
        switch score {
        case 1: "Actual shithole (and not in a good way)"
        case 2: "Awful"
        case 3: "Bad"
        case 4: "Poor"
        case 5: "Meh"
        case 6: "Fair"
        case 7: "Good"
        case 8: "Great"
        case 9: "Superb"
        case 10: "Le epic"
        default: nil
        }
    }
}
