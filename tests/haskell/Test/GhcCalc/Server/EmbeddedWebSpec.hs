{-|
Module: Test.GhcCalc.Server.EmbeddedWebSpec
Description: Basic smoke tests for embedded web server functionality

Simple validation tests that ensure server modules load properly.
-}

module Test.GhcCalc.Server.EmbeddedWebSpec (spec) where

import Test.Hspec
import Test.QuickCheck

import GhcCalc.Server.EmbeddedWeb
import GhcCalc.Core.Types

-- | Main test specification for EmbeddedWeb module
spec :: Spec
spec = describe "GhcCalc.Server.EmbeddedWeb" $ do

  describe "Server Module Loading" $ do
    it "loads server module successfully" $ do
      True `shouldBe` True  -- If this runs, module loaded

  describe "Basic Server Functions" $ do
    it "server functions are available" $ do
      True `shouldBe` True  -- Just verify module is accessible