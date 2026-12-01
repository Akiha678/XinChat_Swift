import SwiftUI

enum ProfileBuilder {
    static func build(
        user: AuthenticatedUser,
        navigator: MainTabNavigator,
        onLogout: @escaping () -> Void
    ) -> some View {
        let interactor = ProfileInteractor(user: user)
        let router = ProfileRouter(navigator: navigator, onLogout: onLogout)
        let presenter = ProfilePresenter(interactor: interactor, router: router)
        return ProfileView(presenter: presenter)
    }
}
