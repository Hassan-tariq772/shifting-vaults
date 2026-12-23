// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    Shifting Vaults Gear - player-owned loot (ERC-721)

    Every item has a type, rarity, ability and power.
    The metadata (name, attributes, picture) is stored fully on-chain,
    so no extra hosting is needed and it shows in MetaMask / OpenSea.
*/

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract ShiftingVaultsGear is ERC721, Ownable {
    using Strings for uint256;

    struct Gear {
        string name;     // e.g. "Ember Blade #1"
        string gearType; // Weapon, Armour, Relic, Key, Boss Shard
        string rarity;   // Common, Rare, Epic, Legendary
        string ability;  // e.g. "Fire Slash"
        uint16 power;
    }

    mapping(uint256 => Gear) public gear;
    mapping(address => bool) public claimedStarter;
    uint256 public nextTokenId; // first token is ID 0

    event GearMinted(address indexed to, uint256 indexed tokenId, string name, string rarity);

    constructor() ERC721("Shifting Vaults Gear", "SVGEAR") Ownable(msg.sender) {}

    /// Admin mint (captain). Example: mintGear(yourAddress, "Ember Blade #1", "Weapon", "Common", "Fire Slash", 12)
    function mintGear(
        address to,
        string calldata name_,
        string calldata gearType,
        string calldata rarity,
        string calldata ability,
        uint16 power
    ) external onlyOwner returns (uint256) {
        return _mintGear(to, Gear(name_, gearType, rarity, ability, power));
    }

    /// Every new player can claim one free Common starter weapon from inside the game.
    function claimStarterGear() external returns (uint256) {
        require(!claimedStarter[msg.sender], "Starter gear already claimed");
        claimedStarter[msg.sender] = true;
        uint256 pick = nextTokenId % 3;
        if (pick == 0) return _mintGear(msg.sender, Gear(_n("Frost Dagger"), "Weapon", "Common", "Ice Spike", 10));
        if (pick == 1) return _mintGear(msg.sender, Gear(_n("Shadow Bow"), "Weapon", "Common", "Wall Phase", 11));
        return _mintGear(msg.sender, Gear(_n("Storm Hammer"), "Weapon", "Common", "Dash", 13));
    }

    function totalMinted() external view returns (uint256) {
        return nextTokenId;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        Gear memory g = gear[tokenId];
        string memory svg = string.concat(
            "<svg xmlns='http://www.w3.org/2000/svg' width='350' height='350'>",
            "<rect width='100%' height='100%' fill='#111'/>",
            "<rect x='15' y='15' width='320' height='320' fill='none' stroke='", _color(g.rarity), "' stroke-width='6'/>",
            "<text x='175' y='150' fill='#fff' font-size='26' font-family='monospace' text-anchor='middle'>", g.name, "</text>",
            "<text x='175' y='195' fill='", _color(g.rarity), "' font-size='20' font-family='monospace' text-anchor='middle'>", g.rarity, " ", g.gearType, "</text>",
            "<text x='175' y='235' fill='#ffeb00' font-size='18' font-family='monospace' text-anchor='middle'>", g.ability, " - Power ", uint256(g.power).toString(), "</text>",
            "</svg>"
        );
        string memory json = string.concat(
            '{"name":"', g.name,
            '","description":"Shifting Vaults gear. Each item has an ability you can use in the maze.",',
            '"image":"data:image/svg+xml;base64,', Base64.encode(bytes(svg)), '",',
            '"attributes":[{"trait_type":"Type","value":"', g.gearType,
            '"},{"trait_type":"Rarity","value":"', g.rarity,
            '"},{"trait_type":"Ability","value":"', g.ability,
            '"},{"trait_type":"Power","value":', uint256(g.power).toString(), "}]}"
        );
        return string.concat("data:application/json;base64,", Base64.encode(bytes(json)));
    }

    function _mintGear(address to, Gear memory g) internal returns (uint256 id) {
        id = nextTokenId++;
        gear[id] = g;
        _safeMint(to, id);
        emit GearMinted(to, id, g.name, g.rarity);
    }

    function _n(string memory base) internal view returns (string memory) {
        return string.concat(base, " #", (nextTokenId + 1).toString());
    }

    function _color(string memory rarity) internal pure returns (string memory) {
        bytes32 r = keccak256(bytes(rarity));
        if (r == keccak256("Legendary")) return "#ff9800";
        if (r == keccak256("Epic")) return "#b06cff";
        if (r == keccak256("Rare")) return "#3d8bff";
        return "#9e9e9e";
    }
}
