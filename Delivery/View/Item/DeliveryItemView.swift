import UI

class DeliveryItemView: BindableView<DeliveryItemViewModel> {

    // MARK: - Views

    private lazy var radioIcon: View = {
        Icon(
            viewModel.isSelected.map { .radio($0) }
        )
        .size(24)
    }()

    private lazy var addressText: View = {
        Text(viewModel.address)
            .font(.regular(14))
            .color(.Text.main.color)
    }()

    private lazy var editButton: View = {
        Tappable {
            Icon(.edit)
        }
        .alignment(.center)
        .throttle()
        .highlight(.alpha)
        .size(38)
        .on(\.eventTap, handler: viewModel.edit)
    }()

    private lazy var removeButton: View = {
        Tappable {
            Icon(.trash)
        }
        .alignment(.center)
        .throttle()
        .highlight(.alpha)
        .size(38)
        .on(\.eventTap, handler: viewModel.remove)
    }()

    private lazy var containerView: View = {
        Fragment {
            HStack {
                HStack {
                    radioIcon
                    addressText
                }
                .spacing(8)
                .alignment(.center)
                HStack {
                    editButton
                    removeButton
                }
            }
            .spacing(8)
            .alignment(.center)
            .distribution(.equalSpacing)
        }
        .padding([
            .vertical: 8,
            .left: 16,
            .right: 5
        ])
        .backgroundColor(.Background.Default.normal.color)
        .minHeight(55)
    }()

    override var body: AnyView {
        VStack {
            containerView
            Separator()
                .padding([
                    .left: 16
                ])
        }
    }
}

// MARK: - Cell

extension DeliveryItemView: Cell {
    func setHighlighted(_ isHighlighted: Bool) {
        Highlight(containerView, effect: .background(
            normalColor: .Background.Default.normal.color,
            activeColor: .Background.Default.active.color
        ))
        .apply(isHighlighted)
    }
}
