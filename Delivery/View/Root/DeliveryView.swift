import UI
import Action

private typealias Table = UI.Table<DeliveryTableData>
private typealias Strings = LocationStrings.Delivery

class DeliveryView: RootView<DeliveryViewModel> {

    // MARK: - Views

    private lazy var loadingView: Loading = {
        Loading(.large)
            .isLoading(viewModel.isLoading)
    }()

    private lazy var headerView: View = {
        VStack {
            Fragment {
                VStack {
                    Text(Strings.info)
                        .font(.regular(12))
                        .color(.Text.secondary.color)
                    AddButton()
                        .text(Strings.Button.add)
                        .throttle()
                        .on(\.eventTap, handler: viewModel.add)
                }
                .spacing(16)
            }
            .padding(16)
            Separator()
                .padding([
                    .left: 16
                ])
        }
        .isHidden(!viewModel.isLoaded || !viewModel.isDeliveryAvailable)
    }()

    private lazy var unavailableView: View = {
        Fragment {
            Text(Strings.unavailable)
                .font(.regular(12))
                .color(.Text.secondary.color)
        }
        .padding(16)
        .isHidden(!viewModel.isLoaded || viewModel.isDeliveryAvailable)
    }()

    private lazy var footerView: View = {
        Fragment {
            Button(style: .primary, size: .md)
                .text(Strings.Button.submit)
                .isLoading(viewModel.isSubmitLoading)
                .isDisabled(viewModel.isSubmitDisabled)
                .throttle()
                .on(\.eventTap, handler: viewModel.submit)
        }
        .padding(16)
        .backgroundColor(.Background.Default.normal.color)
        .isHidden(viewModel.isSubmitHidden || !viewModel.isDeliveryAvailable)
    }()

    private lazy var tableView: Table = {
        Table { [weak self] data in
            if data.isLoaded && data.isDeliveryAvailable {
                TableSection(data.items) { items in
                    if items.isEmpty {
                        self?.makeEmptyCell()
                    } else {
                        for item in items {
                            self?.makeItemCell(item)
                        }
                    }
                }
            }
        }
        .data(viewModel.tableData)
        .allowsRefresh()
        .on(\.eventRefresh, handler: viewModel.pullToRefresh)
    }()

    override var body: AnyView {
        ZStack {
            VStack {
                headerView
                unavailableView
                tableView
                footerView
            }
            .constraints([
                .horizontal
                    .equal(to: .superview),
                .vertical
                    .equal(to: .safeArea)
            ])
            loadingView
                .fillEdges()
        }
    }

    override var scroll: AnyScroll {
        tableView
    }

    // MARK: - ViewModel

    override func bindViewModel() {
        alert(viewModel.alert)
    }
}

// MARK: - Table

extension DeliveryView {
    func makeEmptyCell() -> TableComponent {
        TableCell("Empty") {
            Text(Strings.empty)
                .font(.regular(12))
                .color(.Text.secondary.color)
        }
        .padding(16)
    }

    func makeItemCell(_ item: DeliveryTableDataItem) -> TableComponent {
        TableCell("Item", data: item) { [weak self] item -> DeliveryItemView? in
            guard let self else {
                return nil
            }
            let viewModel = DeliveryItemViewModel(
                container: container,
                item: item,
                actions: .init(
                    remove: Action { [weak self] location in
                        self?.viewModel.remove(location)
                    },
                    edit: Action { [weak self] location in
                        self?.viewModel.edit(location)
                    }
                )
            )
            return DeliveryItemView(
                viewModel: viewModel
            )
        }
        .configure { view, item in
            view.viewModel.accept(item)
        }
        .allowsSelection()
        .on(\.eventSelect, handler: viewModel.select) { $0.location }
    }
}
