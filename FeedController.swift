import UIKit

struct Post {
    let id = UUID()
    let name: String
    let avatar: String
    let time: String
    let text: String
    var coast = false
    var following = false
    var mine = false
    var likes = 0
    var comments = 0
    var shares = 0
    var liked = false
    var saved = false
    var reposted = false
    var replies: [String] = []
}

final class FeedController: UIViewController, UITableViewDataSource, UISearchBarDelegate {
    private var posts = [
        Post(name: "阿屿", avatar: "🐳", time: "12 分钟", text: "在镰仓等电车的时候，画下了这片海。",
             coast: true, following: true, likes: 328, comments: 26, shares: 18),
        Post(name: "橘子汽水", avatar: "🍊", time: "28 分钟", text: "大家最近单曲循环的歌是什么？\n想给通勤路上换个 BGM 🎧",
             likes: 86, comments: 54, shares: 6),
        Post(name: "小熊不熬夜", avatar: "🐻", time: "1 小时", text: "今天在楼下咖啡店写了一下午代码。隔壁桌的猫睡了四个小时，我修了一个 bug。",
             following: true, likes: 219, comments: 32, shares: 11),
        Post(name: "风间", avatar: "⛰️", time: "2 小时", text: "周末打算去徒步，第一次走十公里，有什么建议吗？",
             likes: 47, comments: 16, shares: 2)
    ]
    private var visible = [Post]()
    private let table = UITableView()
    private let filter = UISegmentedControl(items: ["推荐", "关注"])
    private let search = UISearchBar()
    private let heading = UILabel()
    private let bar = UIStackView()
    private var page = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        filter.selectedSegmentIndex = 0
        filter.addAction(UIAction { [weak self] _ in self?.refresh() }, for: .valueChanged)
        search.placeholder = "搜索用户或动态"
        search.searchBarStyle = .minimal
        search.delegate = self
        heading.font = .boldSystemFont(ofSize: 20)
        heading.textAlignment = .center
        let top = UIView()
        let logo = UIImageView(image: UIImage(systemName: "water.waves"))
        logo.tintColor = .systemBlue
        logo.contentMode = .scaleAspectFit
        logo.accessibilityLabel = "RippleJP"
        let write = UIButton(type: .system)
        write.setImage(UIImage(systemName: "square.and.pencil"), for: .normal)
        write.accessibilityLabel = "发动态"
        write.addAction(UIAction { [weak self] _ in self?.compose() }, for: .touchUpInside)
        for item in [logo, write, heading, filter] as [UIView] {
            top.addSubview(item)
            item.translatesAutoresizingMaskIntoConstraints = false
            item.centerYAnchor.constraint(equalTo: top.centerYAnchor).isActive = true
        }
        table.dataSource = self
        table.register(PostCell.self, forCellReuseIdentifier: "post")
        table.keyboardDismissMode = .onDrag
        table.estimatedRowHeight = 155
        table.rowHeight = UITableView.automaticDimension
        table.separatorInset = .zero
        bar.distribution = .fillEqually
        let titles = ["首页", "搜索", "发动态", "收藏", "我的动态"]
        for (i, symbol) in ["house.fill", "magnifyingglass", "plus.app.fill", "bookmark", "person"].enumerated() {
            let button = UIButton(type: .system)
            button.accessibilityLabel = titles[i]
            button.setImage(UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: i == 2 ? 32 : 20)), for: .normal)
            button.addAction(UIAction { [weak self] _ in
                guard let self = self else { return }
                self.view.endEditing(true)
                if i == 2 { self.compose(); return }
                self.page = i
                self.refresh()
                self.table.setContentOffset(.zero, animated: false)
                if i == 1 { self.search.becomeFirstResponder() }
            }, for: .touchUpInside)
            bar.addArrangedSubview(button)
        }
        let stack = UIStackView(arrangedSubviews: [top, search, table, bar])
        stack.axis = .vertical
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: safe.topAnchor),
            stack.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            top.heightAnchor.constraint(equalToConstant: 56),
            logo.leadingAnchor.constraint(equalTo: top.leadingAnchor, constant: 16),
            logo.widthAnchor.constraint(equalToConstant: 30),
            write.trailingAnchor.constraint(equalTo: top.trailingAnchor, constant: -8),
            write.widthAnchor.constraint(equalToConstant: 44),
            write.heightAnchor.constraint(equalToConstant: 44),
            heading.centerXAnchor.constraint(equalTo: top.centerXAnchor),
            filter.centerXAnchor.constraint(equalTo: top.centerXAnchor),
            filter.widthAnchor.constraint(equalToConstant: 152),
            bar.heightAnchor.constraint(equalToConstant: 54)
        ])
        refresh()
    }

    private func refresh() {
        filter.isHidden = page != 0
        heading.isHidden = page == 0
        heading.text = ["", "搜索", "", "我的收藏", "我的动态"][page]
        search.isHidden = page != 1
        for (i, button) in bar.arrangedSubviews.enumerated() {
            button.tintColor = i == page || i == 2 ? .systemBlue : .secondaryLabel
        }
        let query = search.text ?? ""
        visible = posts.filter { post in
            switch page {
            case 1: return query.isEmpty || post.name.localizedCaseInsensitiveContains(query) || post.text.localizedCaseInsensitiveContains(query)
            case 3: return post.saved
            case 4: return post.mine || post.reposted
            default: return filter.selectedSegmentIndex == 0 || post.following
            }
        }
        let empty = UILabel()
        empty.textAlignment = .center
        empty.textColor = .secondaryLabel
        empty.text = page == 3 ? "点击动态右上角的书签来收藏" : page == 4 ? "你发布和转发的动态会显示在这里" : "没有找到相关动态"
        table.backgroundView = visible.isEmpty ? empty : nil
        table.reloadData()
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { refresh() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { visible.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "post", for: indexPath) as! PostCell
        let post = visible[indexPath.row]
        cell.configure(post) { [weak self] action in
            guard let self = self, let i = self.posts.firstIndex(where: { $0.id == post.id }) else { return }
            switch action {
            case .like: self.posts[i].liked.toggle()
            case .save: self.posts[i].saved.toggle()
            case .repost: self.posts[i].reposted.toggle()
            case .reply: self.compose(reply: post); return
            case .quote: self.compose(quote: post); return
            }
            self.refresh()
        }
        return cell
    }

    private func compose(reply: Post? = nil, quote: Post? = nil) {
        let alert = UIAlertController(title: reply.map { "回复 " + $0.name } ?? "发布动态",
                                      message: (reply ?? quote)?.text, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "说点什么…" }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "发布", style: .default) { [weak self, weak alert] _ in
            guard let self = self else { return }
            let text = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !text.isEmpty || quote != nil else { return }
            if let reply = reply, let i = self.posts.firstIndex(where: { $0.id == reply.id }) {
                self.posts[i].replies.append(text)
            } else {
                let suffix = quote.map { "\n引用 @" + $0.name + "「" + $0.text + "」" } ?? ""
                self.posts.insert(Post(name: "我", avatar: "🌻", time: "刚刚", text: text + suffix, mine: true), at: 0)
                self.page = 0
                self.filter.selectedSegmentIndex = 0
                self.table.setContentOffset(.zero, animated: false)
            }
            self.refresh()
        })
        present(alert, animated: true)
    }
}
