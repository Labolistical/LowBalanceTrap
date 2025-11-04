// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract LowBalanceResponder {
    event LowBalanceAlert(address indexed target, uint256 balance, string reason, uint256 blockNumber);

    struct Alert { address target; uint256 balance; string reason; uint256 blockNumber; }
    Alert[] public alerts;

    function respondWithLowBalance(address _target, uint256 _balance, string calldata _reason) external {
        alerts.push(Alert({ target: _target, balance: _balance, reason: _reason, blockNumber: block.number }));
        emit LowBalanceAlert(_target, _balance, _reason, block.number);
    }

    function alertsCount() external view returns (uint256) {
        return alerts.length;
    }
}
