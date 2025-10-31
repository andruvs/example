import UI
import DI

class DeliveryController: Controller {

    // MARK: - Properties

    private let container: DIContainer
    private let actions: DeliveryActions

    // MARK: - Views

    private lazy var rootView: DeliveryView = {
        let viewModel = DeliveryViewModel(
            container: container,
            actions: actions
        )
        return DeliveryView(
            viewModel: viewModel
        )
    }()

    override var header: NavigationBar {
        NavigationBar(style: .modal)
            .title(rootView.viewModel.title)
            .displayClose()
    }

    override var body: AnyView {
        rootView
    }

    // MARK: - Initializer

    init(
        container: DIContainer,
        actions: DeliveryActions
    ) {
        self.container = container
        self.actions = actions
        super.init()
    }

    // MARK: - Lifecycle

    override func viewDidAppearOnce(_ animated: Bool) {
        super.viewDidAppearOnce(animated)
        rootView.viewModel.load()
    }
}
