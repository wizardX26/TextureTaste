//
//  ViewController.swift
//  AsyncDisplayKitDemo
//
//  Created by wizard.os25 on 23/4/26.
//

import UIKit
import AsyncDisplayKit

final class ViewController: ASDKViewController<ASTableNode> {

    private var products: [Product] = []
    private let tableNode: ASTableNode

    override init() {
        tableNode = ASTableNode(style: .plain)
        super.init(node: tableNode)
    }

    required init?(coder aDecoder: NSCoder) {
        tableNode = ASTableNode(style: .plain)
        super.init(coder: aDecoder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Products"
        node.backgroundColor = .systemBackground
        tableNode.backgroundColor = .systemGroupedBackground
        tableNode.view.separatorStyle = .none
        tableNode.dataSource = self
        tableNode.delegate = self
        fetchProducts()
    }
}

private extension ViewController {
    func fetchProducts() {
        guard let url = URL(string: "https://dummyjson.com/products") else { return }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self = self, error == nil, let data = data else { return }

            do {
                let response = try JSONDecoder().decode(ProductResponse.self, from: data)
                DispatchQueue.main.async {
                    self.products = response.products
                    self.tableNode.reloadData()
                }
            } catch {
                print("Decode error: \(error.localizedDescription)")
            }
        }.resume()
    }
}

extension ViewController: ASTableDataSource, ASTableDelegate {
    
//    func tableNode(_ tableNode: ASTableNode, didSelectRowAt indexPath: IndexPath) {
//        <#code#>
//    }
    func tableNode(_ tableNode: ASTableNode, numberOfRowsInSection section: Int) -> Int {
        products.count
    }

    func tableNode(_ tableNode: ASTableNode, nodeBlockForRowAt indexPath: IndexPath) -> ASCellNodeBlock {
        let product = products[indexPath.row]
        return {
            ProductCellNode(product: product)
        }
    }
}

final class ProductCellNode: ASCellNode {
    private let imageNode = ASNetworkImageNode()
    private let titleNode = ASTextNode()
    private let priceNode = ASTextNode()
    private let disclosureNode = ASImageNode()
    private let cardNode = ASDisplayNode()

    init(product: Product) {
        super.init()
        automaticallyManagesSubnodes = true
        selectionStyle = .none
        backgroundColor = .clear

        imageNode.url = URL(string: product.thumbnail)
        imageNode.contentMode = .scaleAspectFill
        imageNode.clipsToBounds = true
        imageNode.cornerRadius = 8
        //self.imageNode.layer.shadowColor = #colorLiteral(red: 0.3333333433, green: 0.3333333433, blue: 0.3333333433, alpha: 1)
        imageNode.placeholderEnabled = true
        imageNode.backgroundColor = .tertiarySystemFill
        imageNode.style.preferredSize = CGSize(width: 64, height: 64)

        titleNode.maximumNumberOfLines = 2
        titleNode.truncationMode = .byTruncatingTail
        titleNode.attributedText = NSAttributedString(
            string: product.title,
            attributes: [
                .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
                .foregroundColor: UIColor.label
            ]
        )

        priceNode.attributedText = NSAttributedString(
            string: String(format: "$%.2f", product.price),
            attributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.secondaryLabel
            ]
        )

        disclosureNode.image = UIImage(systemName: "chevron.right")
        disclosureNode.tintColor = .tertiaryLabel
        disclosureNode.style.preferredSize = CGSize(width: 8, height: 14)

        cardNode.backgroundColor = .secondarySystemBackground
        cardNode.cornerRadius = 12
        cardNode.clipsToBounds = true
    }

    override func layoutSpecThatFits(_ constrainedSize: ASSizeRange) -> ASLayoutSpec {
        let textStack = ASStackLayoutSpec.vertical()
        textStack.spacing = 6
        textStack.justifyContent = .center
        textStack.children = [titleNode, priceNode]
        textStack.style.flexGrow = 1
        textStack.style.flexShrink = 1

        let rowStack = ASStackLayoutSpec.horizontal()
        rowStack.spacing = 12
        rowStack.alignItems = .center
        rowStack.children = [imageNode, textStack, disclosureNode]

        let contentInset = ASInsetLayoutSpec(
            insets: UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16),
            child: rowStack
        )

        let cardInset = ASInsetLayoutSpec(
            insets: UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12),
            child: ASBackgroundLayoutSpec(child: contentInset, background: cardNode)
        )

        return cardInset
    }
}

