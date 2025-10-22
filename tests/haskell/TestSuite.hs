{-|
Module: TestSuite
Description: Comprehensive HSpec-based test suite for GhcCalc

Manual test suite that imports and runs all HSpec tests.
Tests are organized by module and functionality, ensuring comprehensive coverage.
-}

module Main (main) where

import Test.Hspec

import qualified Test.GhcCalc.Core.ExpressionSpec as ExpressionSpec
import qualified Test.GhcCalc.Parser.TextbookMathSpec as ParserSpec
import qualified Test.GhcCalc.Server.EmbeddedWebSpec as EmbeddedWebSpec
import qualified Test.GhcCalc.Server.TI84AuthenticLayoutSpec as TI84AuthenticLayoutSpec
import qualified Test.GhcCalc.GUI.IntegrationSpec as IntegrationSpec
import qualified Test.GhcCalc.Integration.WebInterfaceSpec as WebInterfaceSpec
import qualified Test.GhcCalc.Integration.EndToEndSpec as EndToEndSpec
import qualified Test.GhcCalc.Integration.ComprehensiveSeleniumSpec as ComprehensiveSeleniumSpec
import qualified Test.GhcCalc.Integration.REPLFunctionalitySpec as REPLFunctionalitySpec
-- import qualified Test.GhcCalc.Integration.ServerLifecycleSpec as ServerLifecycleSpec  -- Disabled: needs network deps
import qualified Test.GhcCalc.Integration.ComprehensiveAPISpec as ComprehensiveAPISpec
-- import qualified Test.GhcCalc.Integration.RealServerSpec as RealServerSpec  -- Disabled: needs network deps

main :: IO ()
main = hspec $ do
  -- Infrastructure tests first (would catch server startup issues)
  -- describe "🚀 GhcCalc.Integration.RealServer" RealServerSpec.spec  -- Disabled: needs network deps
  -- describe "🚀 GhcCalc.Integration.ServerLifecycle" ServerLifecycleSpec.spec -- Disabled: needs network deps
  
  -- Core functionality tests
  describe "GhcCalc.Core.Expression" ExpressionSpec.spec
  describe "GhcCalc.Parser.TextbookMath" ParserSpec.spec
  describe "GhcCalc.Server.EmbeddedWeb" EmbeddedWebSpec.spec
  describe "GhcCalc.Server.TI84AuthenticLayout" TI84AuthenticLayoutSpec.spec
  describe "GhcCalc.GUI.Integration" IntegrationSpec.spec
  
  -- Integration tests (require server to be startable)
  describe "🌐 GhcCalc.Integration.ComprehensiveAPI" ComprehensiveAPISpec.spec
  describe "GhcCalc.Integration.WebInterface" WebInterfaceSpec.spec
  describe "GhcCalc.Integration.EndToEnd" EndToEndSpec.spec
  describe "GhcCalc.Integration.ComprehensiveSelenium" ComprehensiveSeleniumSpec.spec
  
  -- REPL Functionality Tests (comprehensive mathematical operations)
  describe "🧮 GhcCalc.Integration.REPLFunctionality" REPLFunctionalitySpec.spec