// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract EStore {
    address public owner;
    uint constant REFUND_TIME_LIMIT = 1 days;
    enum State { NotAvailable, Available }
    uint public productCount;

    mapping(uint => Product) public products;
    mapping(address => Purchase[]) public purchaseHistory;

    constructor() {
        owner = msg.sender;
    }

    struct Product {
        uint id;
        string name;
        string category;
        string imageUrl;
        uint price;
        uint stock;
        State state;
    }

    struct Purchase {
        address buyer;
        uint productId;
        uint timestamp;
        uint quantity;
        uint totalPaid;
        bool refunded;
        bool reviewed;
        uint8 rating;
        string comment;
    }

    event ProductAdded(uint id, string name, string category, uint price, uint stock);
    event ProductUpdated(uint id, uint newPrice, uint newStock);
    event ProductPurchased(address indexed buyer, uint productId, uint quantity, uint timestamp);
    event Refunded(address buyer, uint purchaseIndex, uint amountRefunded);
    event ReviewSubmitted(address buyer, uint purchaseIndex, uint8 rating, string comment);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    // --- Add product with image and category ---
    function addProduct(
        string memory name,
        string memory category,
        string memory imageUrl,
        uint price,
        uint stock
    ) public onlyOwner {
        require(price > 0 && stock > 0, "Invalid price or stock");

        products[productCount] = Product({
            id: productCount,
            name: name,
            category: category,
            imageUrl: imageUrl,
            price: price,
            stock: stock,
            state: State.Available
        });

        emit ProductAdded(productCount, name, category, price, stock);
        productCount++;
    }

    // --- Update product price and stock ---
    function updateProduct(uint productId, uint newPrice, uint newStock) public onlyOwner {
        Product storage product = products[productId];
        require(product.state != State.NotAvailable, "Product does not exist");

        product.price = newPrice;
        product.stock = newStock;
        emit ProductUpdated(productId, newPrice, newStock);
    }


    // ✅ Buy one product with quantity
    function purchaseProduct(uint _productId, uint _quantity) public payable {
        Product storage product = products[_productId];
        require(product.state == State.Available, "Product not available");
        require(product.stock >= _quantity, "Not enough stock");
        require(msg.value >= product.price * _quantity, "Insufficient payment");

        product.stock -= _quantity;

        purchaseHistory[msg.sender].push(Purchase({
            buyer: msg.sender,
            productId: _productId,
            timestamp: block.timestamp,
            quantity: _quantity,
            totalPaid: msg.value,
            refunded: false,
            reviewed: false,
            rating: 0,
            comment: ""
        }));

        emit ProductPurchased(msg.sender, _productId, _quantity, block.timestamp);
    }

    // ✅ Batch purchase (multiple products, each with quantity)
    function multiPurchase(uint[] calldata _productIds, uint[] calldata _quantities) external payable {
        require(_productIds.length == _quantities.length, "Mismatched arrays");

        uint totalPrice = 0;

        for (uint i = 0; i < _productIds.length; i++) {
            Product storage product = products[_productIds[i]];
            require(product.state == State.Available, "One product not available");
            require(product.stock >= _quantities[i], "Not enough stock for one item");

            totalPrice += product.price * _quantities[i];
        }

        require(msg.value >= totalPrice, "Insufficient payment");

        for (uint i = 0; i < _productIds.length; i++) {
            Product storage product = products[_productIds[i]];
            product.stock -= _quantities[i];

            purchaseHistory[msg.sender].push(Purchase({
                buyer: msg.sender,
                productId: _productIds[i],
                timestamp: block.timestamp,
                quantity: _quantities[i],
                totalPaid: product.price * _quantities[i],
                refunded: false,
                reviewed: false,
                rating: 0,
                comment: ""
            }));

            emit ProductPurchased(msg.sender, _productIds[i], _quantities[i], block.timestamp);
        }
    }

    // --- Refund (within 1 day) ---
    function requestRefund(uint index) public {
        require(index < purchaseHistory[msg.sender].length, "Invalid index");
        Purchase storage p = purchaseHistory[msg.sender][index];
        require(!p.refunded, "Already refunded");
        require(block.timestamp <= p.timestamp + REFUND_TIME_LIMIT, "Refund window expired");

        p.refunded = true;
        
        require(address(this).balance >= p.totalPaid, "Insufficient ETH balance");
        payable(msg.sender).transfer(p.totalPaid);
        emit Refunded(msg.sender, index, p.totalPaid);
    }

    // --- Leave a review ---
    function submitReview(uint index, uint8 rating, string calldata comment) public {
        require(index < purchaseHistory[msg.sender].length, "Invalid index");
        require(rating >= 1 && rating <= 5, "Rating must be 1-5");

        Purchase storage p = purchaseHistory[msg.sender][index];
        require(!p.reviewed, "Already reviewed");

        p.reviewed = true;
        p.rating = rating;
        p.comment = comment;

        emit ReviewSubmitted(msg.sender, index, rating, comment);
    }

    // --- View helpers ---

    function getPurchaseCount(address user) public view returns (uint) {
        return purchaseHistory[user].length;
    }

    function getPurchase(address user, uint index) public view returns (
        uint productId,
        uint timestamp,
        uint quantity,
        uint totalPaid,
        bool refunded,
        bool reviewed,
        uint8 rating,
        string memory comment
    ) {
        Purchase memory p = purchaseHistory[user][index];
        return (
            p.productId, p.timestamp, p.quantity, p.totalPaid,
            p.refunded, p.reviewed, p.rating, p.comment
        );
    }

    // Get products by category (off-chain filtering is better, but for demo)
    function getProductsByCategory(string memory category) public view returns (Product[] memory) {
        uint count = 0;

        // First pass to count
        for (uint i = 0; i < productCount; i++) {
            if (keccak256(bytes(products[i].category)) == keccak256(bytes(category))) {
                count++;
            }
        }

        // Second pass to collect
        Product[] memory result = new Product[](count);
        uint idx = 0;
        for (uint i = 0; i < productCount; i++) {
            if (keccak256(bytes(products[i].category)) == keccak256(bytes(category))) {
                result[idx++] = products[i];
            }
        }

        return result;
    }
    // Get contract ETH balance
    function getContractBalance() external view returns (uint) {
        return address(this).balance;
    }

    // Owner can withdraw ETH
    function withdrawETH() external {
        require(msg.sender == owner, "Not owner");
        require(address(this).balance > 0, "No ETH to withdraw");
        payable(owner).transfer(address(this).balance);
    }

}
