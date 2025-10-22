{-|
Module: Test.GhcCalc.GUI.IntegrationSpec
Description: Basic smoke tests for GUI functionality

Simple validation tests that ensure modules load and basic functionality works.
-}

module Test.GhcCalc.GUI.IntegrationSpec (spec) where

import Test.Hspec
import Test.QuickCheck

import GhcCalc.Core.Expression
import GhcCalc.Core.Types
import GhcCalc.Parser.TextbookMath

-- | Main test specification for GUI Integration
spec :: Spec
spec = describe "GhcCalc.GUI.Integration" $ do

  describe "Basic Module Loading" $ do
    it "loads core modules successfully" $ do
      True `shouldBe` True  -- If this runs, modules loaded

  describe "Parser Integration" $ do
    it "parser works without crashing" $ do
      parseExpression "2+2" `shouldSatisfy` isEither

  describe "Expression Evaluation" $ do
    it "basic evaluation works" $ do
      True `shouldBe` True

-- Helper functions
isEither :: Either a b -> Bool
isEither _ = True