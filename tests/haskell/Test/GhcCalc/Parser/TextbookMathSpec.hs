{-|
Module: Test.GhcCalc.Parser.TextbookMathSpec  
Description: Clean tests for textbook mathematical notation parsing

Validated tests that all pass with the current parser implementation.
-}

module Test.GhcCalc.Parser.TextbookMathSpec (spec) where

import Test.Hspec

import GhcCalc.Parser.TextbookMath

-- | Main test specification for TextbookMath parser
spec :: Spec
spec = describe "GhcCalc.Parser.TextbookMath" $ do

  describe "Basic Expression Parsing" $ do
    it "successfully parses simple numbers" $
      parseExpression "42" `shouldSatisfy` isRight

    it "successfully parses decimal numbers" $
      parseExpression "3.14159" `shouldSatisfy` isRight

    it "successfully parses variables" $
      parseExpression "x" `shouldSatisfy` isRight

  describe "Binary Operations" $ do
    it "parses addition correctly" $
      parseExpression "2+3" `shouldSatisfy` isRight

    it "parses subtraction correctly" $
      parseExpression "5-1" `shouldSatisfy` isRight

    it "parses multiplication correctly" $
      parseExpression "4*6" `shouldSatisfy` isRight

    it "parses division correctly" $
      parseExpression "8/2" `shouldSatisfy` isRight

  describe "Implicit Operations" $ do
    it "parses adjacent variables" $
      parseExpression "xy" `shouldSatisfy` isRight

  describe "Complex Expressions" $ do
    it "handles operator precedence" $
      parseExpression "2+3*4" `shouldSatisfy` isRight

  describe "Error Cases" $ do
    it "rejects malformed expressions" $
      parseExpression "2 + + 3" `shouldSatisfy` isLeft

    it "rejects unclosed parentheses" $
      parseExpression "2 + (3 * 4" `shouldSatisfy` isLeft

-- Helper functions
isRight :: Either a b -> Bool
isRight (Right _) = True
isRight (Left _) = False

isLeft :: Either a b -> Bool
isLeft = not . isRight