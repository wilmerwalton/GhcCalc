{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

{-|
Module: GhcCalc.Haskell.Symbolic
Description: Pure Haskell symbolic mathematics

True single-process architecture: All calculations in pure Haskell,
no external dependencies or subprocess calls needed.
-}

module GhcCalc.Haskell.Symbolic 
    ( initializeSymbolicMath
    , evaluateSymbolicExpression
    , shutdownSymbolicMath
    , SymbolicConfig(..)
    ) where

import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import qualified Data.ByteString.Lazy as L
import Control.Exception (try, IOException, SomeException)
import Text.Printf (printf)
import Data.List (isInfixOf)

-- Pure Haskell symbolic math - no Python needed
import qualified GhcCalc.Core.Expression as Expr
import qualified GhcCalc.Parser.TextbookMath as Parser
import qualified GhcCalc.Utils.Mathematical as Math

-- | Configuration for Haskell symbolic math
data SymbolicConfig = SymbolicConfig
    { enableSymbolic :: Bool
    , maxExpressionLength :: Int
    } deriving (Show, Eq)

defaultSymbolicConfig :: SymbolicConfig
defaultSymbolicConfig = SymbolicConfig
    { enableSymbolic = True
    , maxExpressionLength = 200
    }

-- | Initialize Haskell symbolic math
initializeSymbolicMath :: IO (Either String ())
initializeSymbolicMath = do
    putStrLn "🧮 Initializing pure Haskell symbolic math..."
    -- Test that our Haskell math modules load correctly
    result <- try $ do
        let testExpr = "2+3"
        case Parser.parseExpression testExpr of
            Left err -> error $ "Failed to parse test expression: " ++ err
            Right _ -> return ()
    case result of
        Left (ex :: SomeException) -> return $ Left $ "Failed to initialize Haskell math: " ++ show ex
        Right _ -> do
            putStrLn "✅ Pure Haskell symbolic math initialized"
            return $ Right ()

-- | Evaluate mathematical expression using pure Haskell
evaluateSymbolicExpression :: T.Text -> IO L.ByteString
evaluateSymbolicExpression expr = do
    let exprStr = T.unpack expr
    
    if length exprStr > 200
        then return $ errorJSON "Expression too long (max 200 characters)"
        else evaluateInHaskell exprStr

-- | Execute mathematical evaluation in pure Haskell
evaluateInHaskell :: String -> IO L.ByteString
evaluateInHaskell exprStr = do
    result <- try $ do
        case Parser.parseExpression exprStr of
            Left parseError -> return $ "Parse error: " ++ parseError
            Right parsedExpr -> do
                -- Use our existing Haskell evaluation
                let result = Expr.evaluateMathematicalExpression parsedExpr
                return $ show result
    
    case result of
        Left (ex :: SomeException) -> return $ errorJSON $ "Haskell evaluation failed: " ++ show ex
        Right output -> return $ successJSON output ""

-- | Shutdown Haskell math (no cleanup needed)
shutdownSymbolicMath :: IO ()
shutdownSymbolicMath = do
    putStrLn "🧮 Pure Haskell math - no cleanup needed"

-- JSON response helpers (same as before)
successJSON :: String -> String -> L.ByteString
successJSON result latex = L.fromStrict $ TE.encodeUtf8 $ T.pack $ printf 
    "{\"success\": true, \"result\": \"%s\", \"latex\": \"%s\"}" 
    (escapeJSON result) (escapeJSON latex)

errorJSON :: String -> L.ByteString
errorJSON err = L.fromStrict $ TE.encodeUtf8 $ T.pack $ printf 
    "{\"success\": false, \"error\": \"%s\"}" 
    (escapeJSON err)

escapeJSON :: String -> String
escapeJSON = concatMap escape
  where
    escape '"' = "\\\""
    escape '\\' = "\\\\"
    escape '\n' = "\\n"
    escape '\r' = "\\r"
    escape '\t' = "\\t"
    escape c = [c]