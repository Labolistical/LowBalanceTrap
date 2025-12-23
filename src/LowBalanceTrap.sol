// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "./interfaces/ITrap.sol";

contract LowBalanceTrap is ITrap {
    address public target;
    uint256 public threshold;
    address public owner;

    event TargetSet(address target);
    event ThresholdSet(uint256 threshold);

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setTarget(address _target) external onlyOwner {
        require(_target != address(0), "zero address");
        target = _target;
        emit TargetSet(_target);
    }

    function setThreshold(uint256 _threshold) external onlyOwner {
        threshold = _threshold;
        emit ThresholdSet(_threshold);
    }

    // Snapshot everything needed for deterministic evaluation
    function collect()
        external
        view
        override
        returns (bytes memory)
    {
        return abi.encode(
            target,
            address(target).balance,
            threshold
        );
    }

    function shouldRespond(
        bytes[] calldata data
    )
        external
        pure
        override
        returns (bool, bytes memory)
    {
        if (data.length < 2) return (false, bytes(""));

        if (data[0].length == 0 || data[1].length == 0) {
            return (false, bytes(""));
        }

        (
            address targetNow,
            uint256 balanceNow,
            uint256 thresholdNow
        ) = abi.decode(data[0], (address, uint256, uint256));

        (
            ,
            uint256 balancePrev,
        ) = abi.decode(data[1], (address, uint256, uint256));

        bool crossedDown =
            balancePrev >= thresholdNow &&
            balanceNow < thresholdNow;

        if (!crossedDown) return (false, bytes(""));

        bytes memory payload = abi.encode(
            targetNow,
            balanceNow,
            "low balance"
        );

        return (true, payload);
    }
}
