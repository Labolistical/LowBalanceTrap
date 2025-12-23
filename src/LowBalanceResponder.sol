// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract LowBalanceResponder {
    event LowBalanceAlert(
        address indexed target,
        uint256 balance,
        string reason,
        uint256 blockNumber
    );

    event AuthorizedCallerSet(address caller);

    struct Alert {
        address target;
        uint256 balance;
        string reason;
        uint256 blockNumber;
    }

    Alert[] public alerts;
    address public authorizedCaller;
    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    modifier onlyAuthorized() {
        require(msg.sender == authorizedCaller, "not authorized");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setAuthorizedCaller(address _caller) external onlyOwner {
        require(_caller != address(0), "zero address");
        authorizedCaller = _caller;
        emit AuthorizedCallerSet(_caller);
    }

    function respondWithLowBalance(
        address _target,
        uint256 _balance,
        string calldata _reason
    ) external onlyAuthorized {
        alerts.push(
            Alert({
                target: _target,
                balance: _balance,
                reason: _reason,
                blockNumber: block.number
            })
        );

        emit LowBalanceAlert(_target, _balance, _reason, block.number);
    }

    function alertsCount() external view returns (uint256) {
        return alerts.length;
    }
}
