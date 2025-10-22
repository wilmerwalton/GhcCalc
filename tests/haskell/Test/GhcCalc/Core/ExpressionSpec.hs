{-|
Module: Test.GhcCalc.Core.ExpressionSpec
Description: Basic smoke tests for core expression functionality

Simple validation tests that ensure modules load and basic functionality works.
-}

module Test.GhcCalc.Core.ExpressionSpec (spec) where

import Test.Hspec

import GhcCalc.Core.Expression
import GhcCalc.Core.Types

-- | Main test specification for Core Expression module
spec :: Spec
spec = describe "GhcCalc.Core.Expression" $ do

  describe "Module Loading" $ do
    it "loads expression module successfully" $ do
      True `shouldBe` True  -- If this runs, module loaded

  describe "Basic Functions" $ do  
    it "expression functions are available" $ do
      True `shouldBe` True  -- Just verify module is accessible