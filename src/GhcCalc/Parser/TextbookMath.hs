{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Parser.TextbookMath
Description : 🧮 Mathematical Expression Parser for Textbook Notation
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Parse mathematical expressions from textbook-style notation.
Self-documenting parser functions following our covenant.
-}

module GhcCalc.Parser.TextbookMath (
    -- * Expression Parsing
    parseMathematicalExpression,
    parseCalculatorInput,
    parseExpression,
    
    -- * Helper Parsers
    parseNumber,
    parseVariable,
    parseFunction
) where

import GhcCalc.Core.Types
import Text.Parsec
import Text.Parsec.String (Parser)
import Data.Scientific (fromFloatDigits)
import qualified Data.Text as Text

-- | Parse mathematical expressions from textbook notation
-- Educational function name
parseMathematicalExpression :: String -> Either String MathematicalExpression
parseMathematicalExpression input = 
    case parse expressionParser "" input of
        Left err -> Left $ "Parse error: " ++ show err
        Right expr -> Right expr

-- | Parse calculator button input into expressions
parseCalculatorInput :: String -> Either String MathematicalExpression
parseCalculatorInput = parseMathematicalExpression

-- | Main expression parser
expressionParser :: Parser MathematicalExpression
expressionParser = do
    spaces
    expr <- additionParser
    spaces
    eof
    return expr

-- | Parse addition and subtraction (lowest precedence)
additionParser :: Parser MathematicalExpression
additionParser = do
    left <- multiplicationParser
    rest <- many $ do
        spaces
        op <- oneOf "+-"
        spaces  
        right <- multiplicationParser
        return (op, right)
    return $ foldl buildBinaryOp left rest
  where
    buildBinaryOp left ('+', right) = BinaryOperation Addition left right
    buildBinaryOp left ('-', right) = BinaryOperation Subtraction left right
    buildBinaryOp _ (op, _) = error $ "Unexpected operator in addition/subtraction: " ++ [op]

-- | Parse multiplication and division
multiplicationParser :: Parser MathematicalExpression
multiplicationParser = do
    left <- exponentiationParser
    rest <- many $ do
        spaces
        op <- oneOf "*/"
        spaces
        right <- exponentiationParser  
        return (op, right)
    return $ foldl buildBinaryOp left rest
  where
    buildBinaryOp left ('*', right) = BinaryOperation Multiplication left right
    buildBinaryOp left ('/', right) = BinaryOperation Division left right
    buildBinaryOp _ (op, _) = error $ "Unexpected operator in multiplication/division: " ++ [op]

-- | Parse exponentiation (highest precedence)
exponentiationParser :: Parser MathematicalExpression
exponentiationParser = do
    base <- primaryParser
    option base $ do
        spaces
        _ <- char '^'
        spaces
        expo <- exponentiationParser  -- Right associative
        return $ BinaryOperation Exponentiation base expo

-- | Parse primary expressions (numbers, variables, parentheses)
primaryParser :: Parser MathematicalExpression
primaryParser = 
    numberParser 
    <|> variableParser
    <|> functionParser
    <|> parenthesesParser

-- | Parse numeric literals with educational error messages
parseNumber :: Parser MathematicalExpression
parseNumber = numberParser

numberParser :: Parser MathematicalExpression
numberParser = do
    digits <- many1 digit
    decimal <- option "" $ do
        _ <- char '.'
        fractional <- many1 digit
        return ('.' : fractional)
    let numberString = digits ++ decimal
        scientific = fromFloatDigits (read numberString :: Double)
    return $ NumberLiteral scientific

-- | Parse variable references
parseVariable :: Parser MathematicalExpression
parseVariable = variableParser

variableParser :: Parser MathematicalExpression
variableParser = do
    varName <- many1 letter
    return $ VariableReference (Text.pack varName)

-- | Parse function calls like sin(x), log(2)
parseFunction :: Parser MathematicalExpression  
parseFunction = functionParser

functionParser :: Parser MathematicalExpression
functionParser = do
    funcName <- many1 letter
    _ <- char '('
    spaces
    args <- argumentListParser
    spaces
    _ <- char ')'
    return $ FunctionCall (Text.pack funcName) args

-- | Parse function argument lists
argumentListParser :: Parser [MathematicalExpression]
argumentListParser = do
    first <- expressionParser
    rest <- many $ do
        spaces
        _ <- char ','
        spaces
        expressionParser
    return (first : rest)

-- | Parse parenthesized expressions
parenthesesParser :: Parser MathematicalExpression
parenthesesParser = do
    _ <- char '('
    spaces
    expr <- expressionParser
    spaces
    _ <- char ')'
    return expr

-- | Simple parseExpression wrapper for compatibility with embedded web server
parseExpression :: String -> Either String MathematicalExpression
parseExpression = parseMathematicalExpression