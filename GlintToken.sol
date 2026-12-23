// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    GLINT - the in-game gold coin of Shifting Vaults (ERC-20)

    Faucets (earn):  chests, floor clears and boss kills -> claimReward()
    Sinks (spend):   ability upgrades burn GLINT          -> upgradeAbility()
    Anti-inflation:  every wallet can earn at most DAILY_CAP GLINT per day
*/

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract GlintToken is ERC20, ERC20Burnable, Ownable {
    uint256 public constant CHEST_REWARD = 10 * 1e18;
    uint256 public constant FLOOR_REWARD = 50 * 1e18;
    uint256 public constant BOSS_REWARD  = 100 * 1e18;
    uint256 public constant DAILY_CAP    = 300 * 1e18;
    uint256 public constant UPGRADE_COST = 50 * 1e18;

    mapping(address => uint256) public lastClaimDay;   // day number of last claim
    mapping(address => uint256) public claimedToday;   // GLINT claimed on that day
    mapping(address => uint256) public abilityLevel;   // 1-5, raised by burning GLINT
    uint256 public totalBurned;

    event RewardClaimed(address indexed player, uint256 chests, bool bossKilled, uint256 amount);
    event AbilityUpgraded(address indexed player, uint256 newLevel, uint256 burned);

    constructor() ERC20("Glint", "GLINT") Ownable(msg.sender) {
        _mint(msg.sender, 10_000 * 1e18); // starting treasury for the team / marketplace tests
    }

    /// Called by the game after a floor is cleared.
    function claimReward(uint256 chests, bool bossKilled) external returns (uint256 amount) {
        require(chests <= 10, "Too many chests");
        uint256 today = block.timestamp / 1 days;
        if (lastClaimDay[msg.sender] != today) {
            lastClaimDay[msg.sender] = today;
            claimedToday[msg.sender] = 0;
        }

        amount = chests * CHEST_REWARD + FLOOR_REWARD + (bossKilled ? BOSS_REWARD : 0);
        uint256 left = DAILY_CAP - claimedToday[msg.sender];
        require(left > 0, "Daily cap reached, come back tomorrow");
        if (amount > left) amount = left;

        claimedToday[msg.sender] += amount;
        _mint(msg.sender, amount);
        emit RewardClaimed(msg.sender, chests, bossKilled, amount);
    }

    /// Sink: burn GLINT to raise your ability level (max 5).
    function upgradeAbility() external {
        uint256 level = abilityLevel[msg.sender];
        if (level == 0) level = 1;
        require(level < 5, "Ability already at max level");
        _burn(msg.sender, UPGRADE_COST);
        totalBurned += UPGRADE_COST;
        abilityLevel[msg.sender] = level + 1;
        emit AbilityUpgraded(msg.sender, level + 1, UPGRADE_COST);
    }

    /// Admin mint, e.g. for the weekly leaderboard prize.
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}
