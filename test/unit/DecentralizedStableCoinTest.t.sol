// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {DecentralizedStableCoin} from "src/DecentralizedStableCoin.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract DecentralizedStableCoinTest is Test {
    DecentralizedStableCoin dsc;

    uint256 public constant MINT_AMOUNT = 1000 ether;

    address public OWNER = makeAddr("owner");
    address public USER = makeAddr("user");

    /*//////////////////////////////////////////////////////////////
                                 SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() external {
        dsc = new DecentralizedStableCoin();
        dsc.transferOwnership(OWNER);
    }

    /*//////////////////////////////////////////////////////////////
                                 TESTS
    //////////////////////////////////////////////////////////////*/

    modifier minted() {
        vm.prank(OWNER);
        dsc.mint(OWNER, MINT_AMOUNT);
        _;
    }

    /*//////////////////////////////////////////////////////////////
                                  MINT
    //////////////////////////////////////////////////////////////*/

    function testMintRevertsWhenYouAreNotTheOwner() public {
        vm.prank(USER);
        vm.expectRevert("Ownable: caller is not the owner");
        dsc.mint(USER, MINT_AMOUNT);
    }

    function testMintRevertsWhenYouMintToZeroAddress() public {
        vm.prank(OWNER);
        vm.expectRevert(DecentralizedStableCoin.DecentralizedStableCoin__NotZeroAddress.selector);
        dsc.mint(address(0), MINT_AMOUNT);
    }

    function testMintRevertsWhenYouMintZero() public {
        vm.prank(OWNER);
        vm.expectRevert(DecentralizedStableCoin.DecentralizedStableCoin__AmountMustBeMoreThanZero.selector);
        dsc.mint(OWNER, 0);
    }

    function testMintReturnsTrueWhenParametersAreGood() public {
        vm.prank(OWNER);
        bool success = dsc.mint(OWNER, MINT_AMOUNT);
        assert(success);
    }

    function testMintShouldUpdateYourBalance() public minted {
        vm.prank(OWNER);
        uint256 balance = dsc.balanceOf(OWNER);
        assertEq(balance, MINT_AMOUNT);
    }

    /*//////////////////////////////////////////////////////////////
                                  BURN
    //////////////////////////////////////////////////////////////*/

    function testBurnRevertsWhenYouAreNotTheOwner() public minted {
        vm.prank(USER);
        vm.expectRevert("Ownable: caller is not the owner");
        dsc.burn(MINT_AMOUNT);
    }

    function testBurnRevertsWhenYouBurnZero() public minted {
        vm.prank(OWNER);
        vm.expectRevert(DecentralizedStableCoin.DecentralizedStableCoin__AmountMustBeMoreThanZero.selector);
        dsc.burn(0);
    }

    function testBurnRevertsWhenYouDontHaveEnoughToBurn() public minted {
        uint256 burnAmount = 1 + dsc.balanceOf(OWNER);
        vm.prank(OWNER);
        vm.expectRevert(DecentralizedStableCoin.DecentralizedStableCoin__BurnAmountExceedsBalance.selector);
        dsc.burn(burnAmount);
    }

    function testBurnShouldUpdateYourBalance() public minted {
        uint256 balanceBeforeBurn = dsc.balanceOf(OWNER);

        vm.prank(OWNER);
        dsc.burn(MINT_AMOUNT);

        uint256 balanceAfterBurn = dsc.balanceOf(OWNER);

        assertEq(balanceBeforeBurn, MINT_AMOUNT);
        assertEq(balanceAfterBurn, 0);
    }
}
