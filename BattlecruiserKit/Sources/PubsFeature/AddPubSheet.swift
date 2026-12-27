import SwiftUI
import PubDBClient
import PubDBModels

package struct AddPubSheet: View {
    let client: PubDBClient
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var amenity = "pub"
    @State private var address = ""
    @State private var postcode = ""
    @State private var notes = ""
    @State private var latitude: String
    @State private var longitude: String
    @State private var submitting = false
    @State private var confirmation: String?
    @State private var failure: String?

    package init(client: PubDBClient, centre: Coordinate) {
        self.client = client
        _latitude = State(initialValue: String(centre.latitude))
        _longitude = State(initialValue: String(centre.longitude))
    }

    package var body: some View {
        NavigationStack {
            Form {
                Section("Venue") {
                    TextField("Name", text: $name)
                    Picker("Venue kind", selection: $amenity) {
                        Text("Pub").tag("pub")
                        Text("Bar").tag("bar")
                        Text("Microbrewery").tag("microbrewery")
                    }
                    TextField("Address (optional)", text: $address)
                    TextField("Postcode (optional)", text: $postcode)
                        .textInputAutocapitalization(.characters)
                }
                Section {
                    TextField("Latitude", text: $latitude).keyboardType(.numbersAndPunctuation)
                    TextField("Longitude", text: $longitude).keyboardType(.numbersAndPunctuation)
                    if coordinate == nil {
                        Text("Enter a latitude from −90 to 90 and longitude from −180 to 180.")
                    }
                } header: {
                    Text("Location")
                } footer: {
                    Text("These coordinates start at the map centre. Check them before submitting.")
                }
                TextField("Notes (optional)", text: $notes, axis: .vertical)
                if let failure { Text(failure).foregroundStyle(.red) }
                Button(submitting ? "Submitting…" : "Submit", action: submit)
                    .disabled(clean(name) == nil || coordinate == nil)
            }
            .disabled(submitting || confirmation != nil)
            .interactiveDismissDisabled(submitting)
            .navigationTitle("Add a pub")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.disabled(submitting)
                }
            }
            .alert("Suggestion submitted", isPresented: Binding(
                get: { confirmation != nil }, set: { if !$0 { confirmation = nil } }
            )) {
                Button("Done") { dismiss() }
            } message: {
                Text(confirmation ?? "")
            }
        }
    }

    private func clean(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private var coordinate: Coordinate? {
        guard let lat = Double(latitude.replacingOccurrences(of: ",", with: ".")), (-90...90).contains(lat),
              let lon = Double(longitude.replacingOccurrences(of: ",", with: ".")), (-180...180).contains(lon)
        else { return nil }
        return Coordinate(latitude: lat, longitude: lon)
    }

    private func submit() {
        guard !submitting, let coordinate, let name = clean(name) else { return }
        submitting = true
        failure = nil
        Task {
            defer { submitting = false }
            do {
                let result = try await client.proposePub(
                    name: name, amenity: amenity, lat: coordinate.latitude, lon: coordinate.longitude,
                    address: clean(address), postcode: clean(postcode), notes: clean(notes)
                )
                confirmation = result.message ?? "Your suggestion is awaiting review."
            } catch {
                failure = error.localizedDescription
            }
        }
    }
}
