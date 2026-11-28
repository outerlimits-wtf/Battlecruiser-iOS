import DesignSystem

/// What the app sets up once, before its first view: for the `@main` app,
/// which imports only Root.
public enum Launch {
    public static func prepare() {
        PhotoCache.install()
    }
}
