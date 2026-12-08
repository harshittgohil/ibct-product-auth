// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ProductAuthenticator
/// @notice Manufacturers register products (identified by a hash of a unique
///         serial/QR payload). Anyone can verify a product. Ownership is tracked
///         as the product moves through the supply chain.
contract ProductAuthenticator {
    // ---------------------------------------------------------------- types
    enum Status { Genuine, Flagged }

    struct Product {
        bytes32 id;
        string name;
        uint256 price;            // in smallest currency unit (e.g. paise)
        address manufacturer;
        address currentOwner;
        uint64 registeredAt;
        Status status;
        bool exists;
    }

    // -------------------------------------------------------------- storage
    address public owner;                                  // platform admin
    mapping(address => bool) public isManufacturer;
    mapping(bytes32 => Product) private products;
    mapping(bytes32 => address[]) private ownershipHistory;

    // --------------------------------------------------------------- events
    event ManufacturerAdded(address indexed manufacturer);
    event ManufacturerRemoved(address indexed manufacturer);
    event ProductRegistered(bytes32 indexed id, address indexed manufacturer, string name);
    event ProductTransferred(bytes32 indexed id, address indexed from, address indexed to);
    event ProductFlagged(bytes32 indexed id, address indexed by);

    // ------------------------------------------------------------ modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only admin");
        _;
    }

    modifier onlyManufacturer() {
        require(isManufacturer[msg.sender], "Not an approved manufacturer");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // ---------------------------------------------------------------- admin
    function addManufacturer(address m) external onlyOwner {
        isManufacturer[m] = true;
        emit ManufacturerAdded(m);
    }

    function removeManufacturer(address m) external onlyOwner {
        isManufacturer[m] = false;
        emit ManufacturerRemoved(m);
    }

    // --------------------------------------------------------- manufacturer
    /// @param id Hash of the unique serial printed in the product's QR code,
    ///           e.g. keccak256(abi.encodePacked("SERIAL-12345")).
    function registerProduct(bytes32 id, string calldata name, uint256 price)
        external
        onlyManufacturer
    {
        require(id != bytes32(0), "Invalid id");
        require(!products[id].exists, "Product already registered");

        products[id] = Product({
            id: id,
            name: name,
            price: price,
            manufacturer: msg.sender,
            currentOwner: msg.sender,
            registeredAt: uint64(block.timestamp),
            status: Status.Genuine,
            exists: true
        });
        ownershipHistory[id].push(msg.sender);

        emit ProductRegistered(id, msg.sender, name);
    }

    // --------------------------------------------------------- supply chain
    /// @notice Current owner (manufacturer, distributor, retailer) hands the
    ///         product to the next party.
    function transferProduct(bytes32 id, address to) external {
        Product storage p = products[id];
        require(p.exists, "Product not found");
        require(p.currentOwner == msg.sender, "Not current owner");
        require(to != address(0) && to != msg.sender, "Invalid recipient");
        require(p.status == Status.Genuine, "Product is flagged");

        address from = p.currentOwner;
        p.currentOwner = to;
        ownershipHistory[id].push(to);

        emit ProductTransferred(id, from, to);
    }

    /// @notice The product's manufacturer or the admin can flag a product
    ///         (e.g. cloned QR codes, stolen stock).
    function flagProduct(bytes32 id) external {
        Product storage p = products[id];
        require(p.exists, "Product not found");
        require(
            msg.sender == p.manufacturer || msg.sender == owner,
            "Not authorised"
        );
        p.status = Status.Flagged;
        emit ProductFlagged(id, msg.sender);
    }

    // --------------------------------------------------------------- public
    /// @notice Free to call (no gas) from a frontend after scanning a QR code.
    function verifyProduct(bytes32 id)
        external
        view
        returns (
            bool exists,
            bool genuine,
            string memory name,
            uint256 price,
            address manufacturer,
            address currentOwner,
            uint64 registeredAt
        )
    {
        Product storage p = products[id];
        return (
            p.exists,
            p.exists && p.status == Status.Genuine,
            p.name,
            p.price,
            p.manufacturer,
            p.currentOwner,
            p.registeredAt
        );
    }

    function getOwnershipHistory(bytes32 id) external view returns (address[] memory) {
        return ownershipHistory[id];
    }
}
