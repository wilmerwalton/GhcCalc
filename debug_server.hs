#!/usr/bin/env runhaskell
{-# LANGUAGE OverloadedStrings #-}

import Network.Wai
import Network.Wai.Handler.Warp
import Network.HTTP.Types

-- Minimal test server
app :: Application
app req respond = do
    putStrLn $ "Request: " ++ show (requestMethod req) ++ " " ++ show (pathInfo req)
    respond $ responseLBS status200 [("Content-Type", "text/html")] "<h1>Test Server Works!</h1>"

main :: IO ()
main = do
    putStrLn "Starting minimal test server on port 8080..."
    run 8080 app
    putStrLn "Server stopped (this should not print)"