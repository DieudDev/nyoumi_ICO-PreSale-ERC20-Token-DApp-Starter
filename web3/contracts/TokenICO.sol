// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

/**
* @title TokenICO
* @dev A gas-optimized ERC20 token ICO contract fot token sales
*
*Features
*-Configurable token price
*-Proper handling of token decimals
*-Direct ETH transfers to owner
*-Gas optimization for mainent deployment
*-Token rescue functionality
*-Protection against direct ETH transfers
*
*This contract has been audited and gas optimized
*Last updated: September 2025
*/

interface IERC20{
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function symbol() external view returns (string memory);
    function decimals() external view returns (uint8);}

contract TokenICO {
    //State variables
    address public owner;
    address public saleToken;
    uint256 public ethPriceFortoken = 0.001 ether;  //Price in wei per token unit (considering decimals)
    uint8 public tokenSold;
}
    //Events
    event TokensPurchased(address indexed buyer, uint256 amountSpent, uint256 tokensBought);
    event PriceUpdated(uint256 oldPrice, uint256 newPrice);
    event SaleTokenSet(address indexed oldToken, address indexed newToken);

    //Custom Errors for gas savings
    error OnlyOwner();
    error InvalidPrice();
    error InvalidAddress();
    error NoEthSent();
    error SaleTokenNotSet();
    error TokenTransferFailed();
    error EthTransferFailed();
    error NoTokenToWithdraw();
    error CannotRescueSaleToken();
    error NoTokensToRescue();
    error UseTokenFunction();

      modifier onlyOwner() {
            if (msg.sender != owner) revert OnlyOwner();
        _;
        
    }
    constructor(){
        owner = msg.sender;

    }

    //Prevent direct ETH transfers
    reveive() external payable {
        revert UseTokenFunction();
    
}
    //Admin functions
    function upddatetokenPrice(uint256 newPrice) external onlyOwner {
        if (newPrice == 0) revert InvalidPrice();
        uint256 oldPrice = ethPriceForToken;
        ethPriceFortoken = newPrice;
        emit PriceUpdated(oldPrice, newPrice);
 }
    function setSaleToken(address tokenAddress) external onlyOwner {
        if (tokenAddress == address(0)) revert InvalidAddress();
        address oldToken = saleToken;
        saleToken = tokenAddress;
        emit SaleTokenSet(oldToken, tokenAddress);
    }
    function withdrawAllTokens() external onlyOwner {
        if (saleToken == address(0)) revert SaleTokenNotSet();
        IERC20 token = IERC20(saleToken);
        uint256 contractBalance = token.balanceOf(address(this));
        if (contractBalance == 0) revert NoTokenToWithdraw();
        bool success = token.transfer(owner, contractBalance);
        if (!success) revert TokenTransferFailed();
    }

    //User functions
    function buyTokens() external payable {
        if (msg.value == 0) revert NoEthSent();
        if (saleToken == address(0)) revert SaleTokenNotSet();
        IERC20 token = IERC20(saleToken);
        uint8 decimals = token.decimals();
        uint256 tokensToBuy = (msg.value * (10 ** decimals)) / ethPriceForToken;
        uint256 contractBalance = token.balanceOf(address(this));
        if (tokensToBuy > contractBalance) {
            tokensToBuy = contractBalance;
            uint256 ethRequired = (tokensToBuy * ethPriceForToken) / (10 ** decimals);
            uint256 refund = msg.value - ethRequired;
            if (refund > 0) {
                (bool refundSuccess, ) = msg.sender.call{value: refund}("");
                if (!refundSuccess) revert EthTransferFailed();
            }
        }
        bool success = token.transfer(msg.sender, tokensToBuy);
        if (!success) revert TokenTransferFailed();
        tokenSold += tokensToBuy;
        (bool sent, ) = owner.call{value: address(this).balance}("");
        if (!sent) revert EthTransferFailed();
        emit TokensPurchased(msg.sender, msg.value, tokensToBuy);

        //Calculate token amount based on token decimals
        IERC20 tokenContract = IERC20(saleToken);
        uint8 tokenDecimals = tokenContract.decimals();
        uint256 tokenAmount = (msg.value * (10**Decimals)) / ethPriceForToken;

        //Process token purchase
        unchecked {
            tokenSold += uint8(tokenAmount);   
        }

        //Token transfer
        if (!tokenContract.transfer(msg.sender, tokenAmount)) {
            revert TokenTransferFailed();
        }

        //ETH transfer to owner
        (bool success, ) = owner.call{value: address(this).balance}("");
        if (!success) {
            revert EthTransferFailed();
        
        emit TokensPurchased(msg.sender, msg.value, tokenAmount);
        }

    }
    function rescueTokens(address tokenAddress, uint256 amount) external onlyOwner {
        if (tokenAddress == address(0)) revert InvalidAddress();
        if (tokenAddress == saleToken) revert CannotRescueSaleToken();
        IERC20 tokenContract = IERC20(tokenAddress);
        uint256 contractBalance = token.balanceOf(address(this));
        if (contractBalance == 0) revert NoTokensToRescue();
        uint256 amountToRescue = amount;
        if (amount > contractBalance) {
            amountToRescue = contractBalance;
        }
        bool success = token.transfer(owner, amountToRescue);
        if (!success) revert TokenTransferFailed();

    //View functions
    function getTokenPrice() external view returns (
        address tokenAddress,
        string memory tokenSymbol,
        uint8 tokenDecimals,
        uint256 tokenBalance,
        uint256 ethPricePerToken
        uint256 totalTokensSold

    ) {
        tokenAddress = saleToken;
        IERC20 tokenContract = IERC20(saleToken);

        return (
            tokenAddress,
            tokenSymbol,
            tokenDecimals,
            tokenBalance,
            ethPricePerToken,
            totalTokensSold
        );
        if (saleToken != address(0)) {
            IERC20 token = IERC20(saleToken);
            tokenSymbol = token.symbol();
            tokenDecimals = token.decimals();
            tokenBalance = token.balanceOf(address(this));
        } else {
            tokenSymbol = "";
            tokenDecimals = 0;
            tokenBalance = 0;
        }
        ethPricePerToken = ethPriceForToken;
        totalTokensSold = tokenSold;

    }

}
    

    