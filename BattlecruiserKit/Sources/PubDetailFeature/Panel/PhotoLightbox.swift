import SwiftUI
import UIKit
import DesignSystem
import PubDBModels

/// Full-screen swipeable photo viewer opened when tapping any photo in a pub's
/// gallery strip. Uses a native UIScrollView for Apple Photos-style pinch zoom,
/// double-tap zoom at the tapped point, and full panning while zoomed in.
/// Report is kept here (off the strip thumbnails).
struct PhotoLightbox: View {
    let photos: [Photo]
    let pubName: String
    let emoji: String
    let initialIndex: Int
    var onReport: ((Photo) -> Void)? = nil
    var onRemove: ((Photo) -> Void)? = nil

    @State private var index: Int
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
                    ZoomableImageSlide(photo: photo, pubName: pubName, emoji: emoji)
                        .ignoresSafeArea()
                        .tag(offset)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: photos.count > 1 ? .automatic : .never))
            .ignoresSafeArea()
        }
        .overlay(alignment: .top) { topBar }
        .overlay(alignment: .bottom) { bottomBar }
        .statusBarHidden(true)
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
                PhotoCredit(photo, onPhoto: true, showLicense: true)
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

/// Loads the photo and hands it to a native `UIScrollView` zoom/pan canvas so
/// the user can pinch-zoom, double-tap to zoom at the tapped spot, and pan
/// freely around the enlarged image while still swiping between slides at 1×.
private struct ZoomableImageSlide: View {
    let photo: Photo
    let pubName: String
    let emoji: String

    @State private var uiImage: UIImage?
    @State private var failed = false

    var body: some View {
        ZStack {
            if let uiImage {
                ZoomableScrollImage(image: uiImage)
            } else if failed {
                PubPhoto(photo, name: pubName, emoji: emoji)
                    .aspectRatio(contentMode: .fit)
            } else {
                ProgressView()
                    .tint(.white)
            }
        }
        .task(id: photo.imageURL ?? photo.thumbnailURL) {
            await loadImage()
        }
    }

    private func loadImage() async {
        let urls = [photo.imageURL, photo.thumbnailURL].compactMap { $0 }
        for url in urls {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let decoded = UIImage(data: data) {
                    uiImage = decoded
                    return
                }
            } catch {
                continue
            }
        }
        failed = true
    }
}

private struct ZoomableScrollImage: UIViewRepresentable {
    let image: UIImage

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIScrollView {
        let scroll = LayoutScrollView()
        scroll.onLayout = { [weak coordinator = context.coordinator] in
            coordinator?.layoutImageIfNeeded()
        }
        scroll.backgroundColor = .clear
        scroll.delegate = context.coordinator
        scroll.minimumZoomScale = 1.0
        scroll.maximumZoomScale = 5.0
        scroll.showsHorizontalScrollIndicator = false
        scroll.showsVerticalScrollIndicator = false
        scroll.bouncesZoom = true
        scroll.contentInsetAdjustmentBehavior = .never

        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        scroll.addSubview(imageView)
        context.coordinator.imageView = imageView
        context.coordinator.scrollView = scroll

        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scroll.addGestureRecognizer(doubleTap)

        return scroll
    }

    func updateUIView(_ scroll: UIScrollView, context: Context) {
        guard let imageView = context.coordinator.imageView else { return }
        if imageView.image !== image {
            imageView.image = image
            scroll.zoomScale = 1.0
        }
        context.coordinator.layoutImageIfNeeded()
    }

    final class LayoutScrollView: UIScrollView {
        var onLayout: (() -> Void)?
        override func layoutSubviews() {
            super.layoutSubviews()
            onLayout?()
        }
    }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        weak var scrollView: UIScrollView?
        weak var imageView: UIImageView?
        private var lastBoundsSize: CGSize = .zero

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            imageView
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            centerImage()
        }

        func layoutImageIfNeeded() {
            guard let scrollView, let imageView, let image = imageView.image else { return }
            let boundsSize = scrollView.bounds.size
            guard boundsSize.width > 0, boundsSize.height > 0 else { return }
            guard boundsSize != lastBoundsSize || imageView.frame.size == .zero else { return }
            lastBoundsSize = boundsSize

            let imageSize = image.size
            guard imageSize.width > 0, imageSize.height > 0 else { return }
            let scale = min(boundsSize.width / imageSize.width, boundsSize.height / imageSize.height)
            let fitted = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)

            scrollView.zoomScale = 1.0
            imageView.frame = CGRect(origin: .zero, size: fitted)
            scrollView.contentSize = fitted
            centerImage()
        }

        private func centerImage() {
            guard let scrollView, let imageView else { return }
            let boundsSize = scrollView.bounds.size
            let frameSize = imageView.frame.size
            let horizontalInset = max(0, (boundsSize.width - frameSize.width) / 2)
            let verticalInset = max(0, (boundsSize.height - frameSize.height) / 2)
            scrollView.contentInset = UIEdgeInsets(
                top: verticalInset,
                left: horizontalInset,
                bottom: verticalInset,
                right: horizontalInset
            )
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView, let imageView else { return }
            if scrollView.zoomScale > 1.05 {
                scrollView.setZoomScale(1.0, animated: true)
            } else {
                let point = gesture.location(in: imageView)
                let targetScale: CGFloat = 2.6
                let width = scrollView.bounds.width / targetScale
                let height = scrollView.bounds.height / targetScale
                let zoomRect = CGRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height)
                scrollView.zoom(to: zoomRect, animated: true)
            }
        }
    }
}
