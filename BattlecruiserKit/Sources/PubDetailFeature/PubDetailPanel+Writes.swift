import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

/// Writing from the panel: facts, taking them back, and what follows a write.
extension PubDetailPanel {
    func factWriter(_ pubID: String) -> FactWriter? {
        guard context.session.isSignedIn else { return nil }
        return FactWriter(context: context, pubID: pubID, onChanged: changed) { toast = ToastMessage($0, tone: .bad) }
    }

    /// The Guinness price field, from `/meta`.
    var priceField: ContributableField? {
        context.meta?.contributableFields.first { $0.key == "guinness_price" }
    }

    /// The Guinness price field's bounds, from `/meta`.
    var priceBounds: ClosedRange<Int> {
        (priceField?.min ?? 200)...(priceField?.max ?? 1500)
    }

    func removeFact(_ contribution: Contribution, from pubID: String) {
        Task {
            do {
                changed(try await context.writer.deleteFact(contribution.id, from: pubID))
            } catch {
                if let message = PubDBError.wrapping(error)?.userMessage { toast = ToastMessage(message, tone: .bad) }
            }
        }
    }

    func removePhoto(_ photo: Photo, from pubID: String) {
        Task {
            do {
                if let id = photo.id {
                    _ = try await context.writer.deletePhoto(id, from: pubID)
                } else {
                    _ = try await context.writer.hidePhoto(url: photo.url, from: pubID)
                }
                toast = ToastMessage("Photo removed.")
                Haptics.warning()
                model.refresh()
            } catch {
                if let message = PubDBError.wrapping(error)?.userMessage { toast = ToastMessage(message, tone: .bad) }
            }
        }
    }

    /// After a write: say so, and show what the server now has, from the
    /// write's own response when it carries the pub (S12), else by fetching.
    /// A change held for an admin shows the server's message and changes nothing yet.
    func changed(_ result: WriteResult) {
        changed(result, marksVisited: false)
    }

    func changed(_ result: WriteResult, marksVisited: Bool) {
        if result.queued {
            toast = ToastMessage(result.message ?? "Thanks — sent to an admin to check.")
            return
        }
        let previousXP = context.session.user?.level?.xpLabel.flatMap { Int($0.filter(\.isNumber)) }
        let messageText = result.message ?? "Thanks — saved for the next drinker."
        toast = ToastMessage(messageText)
        Haptics.success()
        if marksVisited, let id = model.selectedID { context.marks.noteVisited(id) }
        if let pub = result.pub { model.apply(pub) } else { model.refresh() }
        Task {
            await context.session.load()
            let currentXP = context.session.user?.level?.xpLabel.flatMap { Int($0.filter(\.isNumber)) }
            if let previousXP, let currentXP, currentXP > previousXP {
                let delta = currentXP - previousXP
                if toast?.text == messageText {
                    toast = ToastMessage(messageText, badge: "+\(delta) XP")
                }
            }
        }
    }
}
