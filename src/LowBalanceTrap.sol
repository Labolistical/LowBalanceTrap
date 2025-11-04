// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "./interfaces/ITrap.sol";

/*
  LowBalanceTrap (no constructor args):
  - setTarget(address)
  - setThreshold(uint256)
  - collect() returns abi.encode(target,balance)
  - shouldRespond(bytes[] calldata) deterministic
*/
contract LowBalanceTrap is ITrap {
    address public target;
    uint256 public threshold;
    address public owner;
    address public responseContract;

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setTarget(address _target) external onlyOwner {
        target = _target;
    }

    function setThreshold(uint256 _threshold) external onlyOwner {
        threshold = _threshold;
    }

    function setResponseContract(address _resp) external onlyOwner {
        responseContract = _resp;
    }

    function collect() external view returns (bytes memory) {
        address t = target;
        uint256 bal = address(t).balance;
        return abi.encode(t, bal);
    }

    function shouldRespond(bytes[] calldata data) external view returns (bool, bytes memory) {
        if (data.length == 0) return (false, bytes(""));

        (address t, uint256 bal) = abi.decode(data[0], (address, uint256));

        if (bal < threshold) {
            string memory reason = "low balance";
            bytes memory payload = abi.encode(t, bal, reason);
            return (true, payload);
        }

        return (false, bytes(""));
    }
}
