import SwiftUI
import DesignSystem
import PubDBModels

/// Full-screen swipeable photo viewer opened when tapping any photo in a pub's
/// gallery strip. Shows the photo credit, optional caption, and the Report
/// action (kept out of the strip thumbnails so they stay clean).
struct PhotoLightbox: View {
    let photos: [Photo]
    let pubName: String
    let emoji: String
    let initialIndex: Int
    var onReport: ((Photo) -> Void)? = nil
    var onRemove: ((Photo) -> Void)? = nil

    @State private var index: Int
    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    @Environment(\.dismiss) private var dismiss

    init(
        photos: [Photo],
        pubName: String,
        emoji: String,
        initialIndex: Int = 0,
        onReport: ((Photo) -> Void)? = nil,
        onRemove: ((Photo) -> Void)? = nil
    ) {
        self.photos = photos
        self.pubName = pubName
        self.emoji = emoji
        self.initialIndex = initialIndex
        self.onReport = onReport
        self.onRemove = onRemove
        _index = State(initialValue: min(max(0, initialIndex), max(0, photos.count - 1)))
    }

    private var currentPhoto: Photo? {
        guard photos.indices.contains(index) else { return photos.first }
        return photos[index]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            TabView(selection: $index) {
                ForEach(Array(photos.enumerated()), id: \.offset) { offset, photo in
                    zoomablePhoto(photo)
                        .tag(offset)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: photos.count > 1 ? .automatic : .never))
            .onChange(of: index) { _, _ in
                scale = 1
                lastScale = 1
            }
        }
        .overlay(alignment: .top) { topBar }
        .overlay(alignment: .bottom) { bottomBar }
        .statusBarHidden(true)
    }

    private func zoomablePhoto(_ photo: Photo) -> some View {
        GeometryReader { proxy in
            Group {
                if let url = photo.imageURL ?? photo.thumbnailURL {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFit()
                        } else if phase.error != nil {
                            PubPhoto(photo, name: pubName, emoji: emoji)
                                .aspectRatio(contentMode: .fit)
                        } else {
                            ProgressView().tint(.white)
                        }
                    }
                } else {
                    PubPhoto(photo, name: pubName, emoji: emoji)
                        .aspectRatio(contentMode: .fit)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .scaleEffect(scale)
                .gesture(
                    MagnificationGesture()
                        .onChanged { value in
                            scale = min(max(lastScale * value, 1), 4)
                        }
                        .onEnded { _ in
                            if scale < 1.05 {
                                withAnimation(.spring(duration: 0.25)) { scale = 1 }
                                lastScale = 1
                            } else {
                                lastScale = scale
                            }
                        }
                )
                .onTapGesture(count: 2) {
                    withAnimation(.spring(duration: 0.25)) {
                        if scale > 1.1 {
                            scale = 1
                            lastScale = 1
                        } else {
                            scale = 2.2
                            lastScale = 2.2
                        }
                    }
                }
        }
    }

    private var topBar: some View {
        HStack(spacing: Metrics.s) {
            if photos.count > 1 {
                Text("\(index + 1) / \(photos.count)")
                    .font(Typography.secondary.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, Metrics.m)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.5), in: Capsule())
            }
            Spacer()
            if let photo = currentPhoto {
                if let onRemove {
                    Button {
                        Haptics.warning()
                        dismiss()
                        onRemove(photo)
                    } label: {
                        Label("Remove", systemImage: "trash")
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, Metrics.m)
                            .padding(.vertical, 7)
                            .background(.black.opacity(0.55), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                if let onReport, photo.id != nil {
                    Button {
                        Haptics.tap()
                        dismiss()
                        onReport(photo)
                    } label: {
                        Label("Report", systemImage: "flag")
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, Metrics.m)
                            .padding(.vertical, 7)
                            .background(.black.opacity(0.55), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            Button {
                Haptics.tap()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(.black.opacity(0.55), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close photo")
        }
        .padding(.horizontal, Metrics.l)
        .padding(.top, Metrics.m)
    }

    @ViewBuilder
    private var bottomBar: some View {
        if let photo = currentPhoto {
            VStack(alignment: .leading, spacing: Metrics.xs) {
                if let caption = photo.caption, !caption.isEmpty {
                    Text(caption)
                        .font(Typography.body)
                        .foregroundStyle(.white)
                }
                PhotoCredit(photo, onPhoto: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Metrics.l)
            .padding(.bottom, photos.count > 1 ? 44 : Metrics.xl)
            .padding(.top, Metrics.l)
            .background(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.65)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .allowsHitTesting(false)
        }
    }
}
