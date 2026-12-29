import UIKit

final class PostCell: UITableViewCell {
    enum Action { case like, reply, repost, quote, save }
    private var handle: ((Action) -> Void)?
    private let avatar = UILabel()
    private let name = UILabel()
    private let time = UILabel()
    private let message = UILabel()
    private let replies = UILabel()
    private let coast = CoastView()
    private let save = UIButton(type: .system)
    private let like = UIButton(type: .system)
    private let reply = UIButton(type: .system)
    private let repost = UIButton(type: .system)
    private let quote = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        avatar.font = .systemFont(ofSize: 25)
        avatar.textAlignment = .center
        avatar.layer.cornerRadius = 21
        avatar.clipsToBounds = true
        name.font = .boldSystemFont(ofSize: 16)
        time.font = .systemFont(ofSize: 13)
        time.textColor = .secondaryLabel
        message.font = .systemFont(ofSize: 16)
        message.numberOfLines = 0
        replies.numberOfLines = 0
        replies.font = .systemFont(ofSize: 14)
        replies.textColor = .secondaryLabel
        coast.layer.cornerRadius = 14
        coast.clipsToBounds = true
        coast.contentMode = .redraw
        coast.backgroundColor = .clear
        coast.isAccessibilityElement = true
        coast.accessibilityLabel = "镰仓海边的电车线与阳光下的海面"
        let actions: [(UIButton, Action, String)] = [
            (like, .like, "点赞"), (reply, .reply, "回复"), (repost, .repost, "转发"),
            (quote, .quote, "引用"), (save, .save, "收藏")
        ]
        for (button, action, title) in actions {
            button.accessibilityLabel = title
            button.addAction(UIAction { [weak self] _ in self?.handle?(action) }, for: .touchUpInside)
        }
        let header = UIStackView(arrangedSubviews: [name, time, UIView(), save])
        header.spacing = 6
        header.alignment = .center
        let tools = UIStackView(arrangedSubviews: [like, reply, repost, quote])
        tools.distribution = .fillEqually
        let column = UIStackView(arrangedSubviews: [header, message, coast, replies, tools])
        column.axis = .vertical
        column.spacing = 7
        column.setCustomSpacing(2, after: header)
        let row = UIStackView(arrangedSubviews: [avatar, column])
        row.alignment = .top
        row.spacing = 11
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        let imageHeight = coast.heightAnchor.constraint(equalToConstant: 170)
        imageHeight.priority = .defaultHigh
        NSLayoutConstraint.activate([
            imageHeight,
            avatar.widthAnchor.constraint(equalToConstant: 42),
            avatar.heightAnchor.constraint(equalToConstant: 42),
            save.widthAnchor.constraint(equalToConstant: 38),
            header.heightAnchor.constraint(equalToConstant: 34),
            tools.heightAnchor.constraint(equalToConstant: 40),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }

    required init?(coder: NSCoder) { fatalError("Use init(style:reuseIdentifier:)") }

    private func set(_ button: UIButton, _ symbol: String, _ count: Int = 0, color: UIColor = .label) {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: symbol)
        config.imagePadding = 4
        config.contentInsets = .zero
        config.baseForegroundColor = color
        if count > 0 {
            config.title = String(count)
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { original in
                var attributes = original
                attributes.font = UIFont.systemFont(ofSize: 13)
                return attributes
            }
        }
        button.configuration = config
        button.contentHorizontalAlignment = button === save || button === quote ? .trailing : .leading
        button.accessibilityValue = count > 0 ? String(count) : nil
    }

    func configure(_ post: Post, onAction: @escaping (Action) -> Void) {
        handle = onAction
        avatar.text = post.avatar
        avatar.backgroundColor = (post.coast ? UIColor.systemCyan : UIColor.systemOrange).withAlphaComponent(0.16)
        name.text = post.name
        time.text = post.time
        message.text = post.text
        coast.isHidden = !post.coast
        replies.isHidden = post.replies.isEmpty
        replies.text = post.replies.map { "我 · " + $0 }.joined(separator: "\n")
        set(like, post.liked ? "heart.fill" : "heart", post.likes + (post.liked ? 1 : 0), color: post.liked ? .systemRed : .label)
        set(reply, "bubble.right", post.comments + post.replies.count)
        set(repost, "arrow.2.squarepath", post.shares + (post.reposted ? 1 : 0), color: post.reposted ? .systemBlue : .label)
        set(quote, "quote.bubble")
        set(save, post.saved ? "bookmark.fill" : "bookmark", color: post.saved ? .systemBlue : .secondaryLabel)
    }
}
