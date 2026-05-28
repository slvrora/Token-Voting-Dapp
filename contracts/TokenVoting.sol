// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract TokenVoting {

    address public owner;
    IERC20  public voteToken;
    bool    public votingOpen;

    struct Candidate {
        string  name;
        string  description;
        uint256 totalVotes;
    }

    Candidate[] private candidates;
    mapping(address => bool) private _hasVoted;

    event CandidateAdded(uint256 indexed candidateId, string name, string description);
    event VoteCast(address indexed voter, uint256 indexed candidateId, uint256 weight);
    event VotingClosed(uint256 indexed winnerId, string winnerName, uint256 winnerVotes);

    modifier onlyOwner() {
        require(msg.sender == owner, "Caller is not the owner");
        _;
    }

    modifier whileOpen() {
        require(votingOpen, "Voting is not open");
        _;
    }

    constructor(address tokenAddress) {
        require(tokenAddress != address(0), "Invalid token address");
        owner      = msg.sender;
        voteToken  = IERC20(tokenAddress);
        votingOpen = true;
    }

    function addCandidate(string memory name, string memory description) public onlyOwner whileOpen
    {
        uint256 id = candidates.length;
        candidates.push(Candidate({ name: name, description: description, totalVotes: 0 }));
        emit CandidateAdded(id, name, description);
    }

    function closeVoting() public onlyOwner whileOpen {
        votingOpen = false;
        uint256 winnerId = _getWinnerId();
        Candidate storage w = candidates[winnerId];
        emit VotingClosed(winnerId, w.name, w.totalVotes);
    }

    function vote(uint256 candidateId, uint256 amount) public whileOpen {
        require(!_hasVoted[msg.sender],       "Address has already voted");
        require(candidateId < candidates.length, "Invalid candidate id");
        require(amount > 0,                   "Amount must be greater than zero");

        _hasVoted[msg.sender] = true;
        candidates[candidateId].totalVotes += amount;

        bool ok = voteToken.transferFrom(msg.sender, address(this), amount);
        require(ok, "Token transfer failed");

        emit VoteCast(msg.sender, candidateId, amount);
    }

    function getCandidateCount() public view returns (uint256) {
        return candidates.length;
    }

    function getCandidate(uint256 id) public view returns (string memory name, string memory description, uint256 totalVotes)
    {
        require(id < candidates.length, "Invalid candidate id");
        Candidate storage c = candidates[id];
        return (c.name, c.description, c.totalVotes);
    }

    function getWinnerId() public view returns (uint256) {
        require(!votingOpen, "Voting is still open");
        return _getWinnerId();
    }

    function hasVoted(address voter) public view returns (bool) {
        return _hasVoted[voter];
    }

    function _getWinnerId() internal view returns (uint256 winnerId) {
        require(candidates.length > 0, "No candidates");
        uint256 highest = 0;
        for (uint256 i = 0; i < candidates.length; i++) {
            if (candidates[i].totalVotes > highest) {
                highest  = candidates[i].totalVotes;
                winnerId = i;
            }
        }
    }
}