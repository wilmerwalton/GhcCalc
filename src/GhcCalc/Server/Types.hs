{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Server.Types
Description : Shared types for GhcCalc Server components
Copyright   : (c) 2025 GhcCalc Project  
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

Shared data types used across multiple server modules to avoid circular dependencies.
-}

module GhcCalc.Server.Types where

import Data.Text (Text)
import qualified Data.Aeson as Aeson
import Data.Aeson ((.:), (.=))
import Control.Concurrent.STM (TVar)
import qualified Data.Map as Map

-- | Configuration for the embedded web server
data EmbeddedServerConfig = EmbeddedServerConfig
    { serverPort :: Int
    , serverHost :: String
    , serverTitle :: Text
    , serverDebugMode :: Bool
    , serverLogLevel :: String
    , serverStaticPath :: String
    , serverPythonPath :: String
    , serverEnableTracing :: Bool
    , enableSymbolic :: Bool
    , enableDebug :: Bool
    , autoLaunchBrowser :: Bool
    , calculatorWidth :: Int
    , calculatorHeight :: Int
    , sessionStore :: SessionStore
    }

-- | Session management types
type SessionId = Text
type SessionStore = TVar (Map.Map SessionId SessionState)

-- | Session state data (compatible with EmbeddedWeb)
data SessionState = SessionState
    { sessionVariables :: Map.Map Text Text
    , sessionHistory :: [CalculationEntry]
    , sessionMode :: Text
    , sessionCreated :: Text
    } deriving (Show, Eq)

-- | Calculation entry for session history
data CalculationEntry = CalculationEntry
    { calcExpression :: Text
    , calcResult :: Text
    , calcLatex :: Maybe Text
    , calcTimestamp :: Text
    } deriving (Show, Eq)

instance Aeson.ToJSON CalculationEntry where
    toJSON (CalculationEntry expr result latex timestamp) = Aeson.object
        [ "expression" .= expr
        , "result" .= result
        , "latex" .= latex
        , "timestamp" .= timestamp
        ]

-- | SymPy evaluation request structure
data SymPyRequest = SymPyRequest
    { sympyCode :: Text
    , sympySessionId :: Maybe Text
    , sympyOutputFormat :: Text
    } deriving (Show, Eq)

instance Aeson.FromJSON SymPyRequest where
    parseJSON = Aeson.withObject "SymPyRequest" $ \o -> SymPyRequest
        <$> o .: "code"
        <*> o .: "session_id"
        <*> o .: "output_format"

instance Aeson.ToJSON SymPyRequest where
    toJSON req = Aeson.object
        [ "code" .= sympyCode req
        , "session_id" .= sympySessionId req
        , "output_format" .= sympyOutputFormat req
        ]

-- | SymPy evaluation response structure
data SymPyResponse = SymPyResponse
    { sympySuccess :: Bool
    , sympyResult :: Maybe Text
    , sympyError :: Maybe Text
    , sympyLatex :: Maybe Text
    , sympyOutput :: Maybe Text
    , sympySessionInfo :: Maybe Text
    } deriving (Show, Eq)

instance Aeson.FromJSON SymPyResponse where
    parseJSON = Aeson.withObject "SymPyResponse" $ \o -> SymPyResponse
        <$> o .: "success"
        <*> o .: "result"
        <*> o .: "error"
        <*> o .: "latex"
        <*> o .: "output"
        <*> o .: "session_id"

instance Aeson.ToJSON SymPyResponse where
    toJSON resp = Aeson.object
        [ "success" .= sympySuccess resp
        , "result" .= sympyResult resp
        , "error" .= sympyError resp
        , "latex" .= sympyLatex resp
        , "output" .= sympyOutput resp
        , "session_id" .= sympySessionInfo resp
        ]

-- | Session creation request
newtype SessionRequest = SessionRequest
    { sessionRequestId :: Maybe Text
    } deriving (Show, Eq)

instance Aeson.FromJSON SessionRequest where
    parseJSON = Aeson.withObject "SessionRequest" $ \o -> SessionRequest
        <$> o .: "id"

instance Aeson.ToJSON SessionRequest where
    toJSON req = Aeson.object
        [ "id" .= sessionRequestId req
        ]

-- | Session creation response
data SessionResponse = SessionResponse
    { sessionId :: Text
    , sessionResponseCreated :: Text
    , sessionStatus :: Text
    } deriving (Show, Eq)

instance Aeson.FromJSON SessionResponse where
    parseJSON = Aeson.withObject "SessionResponse" $ \o -> SessionResponse
        <$> o .: "session_id"
        <*> o .: "created"
        <*> o .: "status"

instance Aeson.ToJSON SessionResponse where
    toJSON resp = Aeson.object
        [ "session_id" .= sessionId resp
        , "created" .= sessionResponseCreated resp
        , "status" .= sessionStatus resp
        ]