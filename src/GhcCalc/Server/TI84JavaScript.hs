{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Server.TI84JavaScript
Description : JavaScript functionality for TI-84 Plus CE calculator interface
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module provides all JavaScript functionality for the TI-84 Plus CE calculator.
Separated from the main interface module for better maintainability and 
single responsibility principle.

Key Features:
* TI84MultifunctionCalculator class for state management
* Modifier key handling (2nd, ALPHA, A-LOCK states)  
* Button click event handling and mapping
* Mathematical expression evaluation via HTTP API
* Display updates and history management
* Keyboard input support for desktop users
* Engine switching (Haskell/Python backends)

The JavaScript replicates authentic TI-84 behavior including:
* Proper modifier key sequences and state changes
* Visual feedback for button presses
* Mathematical function handling
* Error display and recovery
-}

module GhcCalc.Server.TI84JavaScript 
    ( -- * Main JavaScript Generation
      ti84MultifunctionJS
    , -- * JavaScript Component Sections
      calculatorClassJS
    , eventHandlingJS
    , stateManagementJS
    , displayUpdateJS
    , mathEvaluationJS
    , utilityFunctionsJS
    ) where

import qualified Data.Text as T
import Data.Text (Text)

{-|
Generate complete JavaScript functionality for the TI-84 calculator interface.

Creates a complete JavaScript engine that includes:
* TI84MultifunctionCalculator class for state management
* Modifier key handling (2nd, ALPHA, A-LOCK states)  
* Button click event handling and mapping
* Mathematical expression evaluation via HTTP API
* Display updates and history management
* Keyboard input support for desktop users
* Engine switching (Haskell/Python backends)

Key Features:
* Maintains modifier state across operations
* Supports alpha-lock for text entry mode
* Auto-evaluation for real-time results
* Network-based calculation with error handling

Returns: Complete JavaScript code for calculator functionality
-}
ti84MultifunctionJS :: Text
ti84MultifunctionJS = T.pack $ unlines $
    -- Calculator class definition and constructor
    calculatorClassJS ++
    -- Event handling and button interactions
    eventHandlingJS ++
    -- State management and modifier keys
    stateManagementJS ++
    -- Display updates and visual feedback
    displayUpdateJS ++
    -- Mathematical evaluation and HTTP requests
    mathEvaluationJS ++
    -- Utility functions and initialization
    utilityFunctionsJS

{-|
Generate the main TI84MultifunctionCalculator class definition.

Creates the calculator class including:
* Constructor with DOM element references
* State variables for calculator operation
* Initial setup and event listener binding

Returns: JavaScript class definition
-}
calculatorClassJS :: [String]
calculatorClassJS = [
    "/**",
    " * TI-84 Plus CE Multifunction Calculator Implementation", 
    " * Handles authentic multifunction key behavior and mathematical operations",
    " */",
    "class TI84MultifunctionCalculator {",
    "    constructor() {",
    "        // Core state management - tracks current modifier key state",
    "        this.modifierState = 'normal'; // 'normal', 'second', 'alpha', 'alpha-lock'",
    "        ",
    "        // DOM element references for display components",
    "        this.display = document.getElementById('display-main');",
    "        this.result = document.getElementById('display-result');", 
    "        this.history = document.getElementById('display-history');",
    "        this.error = document.getElementById('error-message');",
    "        this.modeIndicator = document.getElementById('mode-indicator');",
    "        this.modifierIndicator = document.getElementById('modifier-indicator');",
    "        ",
    "        // Calculator state variables",
    "        this.currentInput = '';           // Current mathematical expression",
    "        this.engineMode = 'haskell';      // Backend engine: 'haskell' or 'python'",
    "        this.lastAnswer = null;           // Stores ANS value for reuse",
    "        ",
    "        // Initialize event handlers and display",
    "        this.initializeEventListeners();",
    "        this.updateModifierDisplay();",
    "    }",
    ""
    ]

{-|
Generate event handling JavaScript for button interactions.

Creates event handling code including:
* Button click event listeners
* Keyboard input support
* Modifier key detection and handling
* Action execution and state management

Returns: JavaScript event handling code
-}
eventHandlingJS :: [String]
eventHandlingJS = [
    "    initializeEventListeners() {",
    "        // Add click listeners to all buttons",
    "        document.querySelectorAll('.btn').forEach(button => {",
    "            button.addEventListener('click', (e) => this.handleButtonClick(e));",
    "        });",
    "",
    "        // Keyboard support",
    "        document.addEventListener('keydown', (e) => this.handleKeyPress(e));",
    "    }",
    "",
    "    handleButtonClick(event) {",
    "        const button = event.currentTarget;",
    "        const key = button.dataset.key;",
    "        ",
    "        // Handle modifier keys",
    "        if (key === '2nd') {",
    "            this.toggleModifier('second');",
    "            return;",
    "        }",
    "        ",
    "        if (key === 'alpha') {",
    "            this.toggleModifier('alpha');",
    "            return;",
    "        }",
    "",
    "        // Get the appropriate function based on modifier state",
    "        let action = this.getButtonAction(button);",
    "        ",
    "        // Execute the action",
    "        this.executeAction(action, button);",
    "        ",
    "        // Reset modifier state (except for alpha-lock)",
    "        if (this.modifierState !== 'alpha-lock') {",
    "            this.setModifierState('normal');",
    "        }",
    "    }",
    "",
    "    handleKeyPress(event) {",
    "        // Map keyboard keys to calculator functions",
    "        const keyMap = {",
    "            'Enter': 'enter',",
    "            'Escape': 'clear',",
    "            'Backspace': 'del',",
    "            '=': 'enter'",
    "        };",
    "",
    "        const key = keyMap[event.key] || event.key;",
    "        ",
    "        // Find button with matching data-primary",
    "        const button = document.querySelector(`[data-primary='${key}'], [data-key='${key}']`);",
    "        if (button) {",
    "            button.click();",
    "            event.preventDefault();",
    "        }",
    "    }",
    ""
    ]

{-|
Generate state management JavaScript for modifier keys and modes.

Creates state management code including:
* Modifier key toggling (2nd, ALPHA, A-LOCK)
* Visual state updates and indicators
* Button action selection based on state
* Mode display updates

Returns: JavaScript state management code
-}
stateManagementJS :: [String]
stateManagementJS = [
    "    toggleModifier(type) {",
    "        if (type === 'second') {",
    "            if (this.modifierState === 'second') {",
    "                this.setModifierState('normal');",
    "            } else {",
    "                this.setModifierState('second');",
    "            }",
    "        } else if (type === 'alpha') {",
    "            if (this.modifierState === 'alpha') {",
    "                this.setModifierState('alpha-lock');",
    "            } else if (this.modifierState === 'alpha-lock') {",
    "                this.setModifierState('normal');",
    "            } else {",
    "                this.setModifierState('alpha');",
    "            }",
    "        }",
    "    }",
    "",
    "    setModifierState(state) {",
    "        // Remove active class from all modifier buttons",
    "        document.querySelectorAll('.btn.modifier').forEach(btn => {",
    "            btn.classList.remove('active');",
    "        });",
    "",
    "        this.modifierState = state;",
    "",
    "        // Add active class to appropriate button",
    "        if (state === 'second') {",
    "            document.querySelector('[data-key=\"2nd\"]').classList.add('active');",
    "        } else if (state === 'alpha' || state === 'alpha-lock') {",
    "            document.querySelector('[data-key=\"alpha\"]').classList.add('active');",
    "        }",
    "",
    "        this.updateModifierDisplay();",
    "    }",
    "",
    "    updateModifierDisplay() {",
    "        const indicator = this.modifierIndicator;",
    "        ",
    "        switch (this.modifierState) {",
    "            case 'second':",
    "                indicator.textContent = '2nd';",
    "                indicator.className = '';",
    "                break;",
    "            case 'alpha':",
    "                indicator.textContent = 'ALPHA';",
    "                indicator.className = '';",
    "                break;",
    "            case 'alpha-lock':",
    "                indicator.textContent = 'A-LOCK';",
    "                indicator.className = '';",
    "                break;",
    "            default:",
    "                indicator.className = 'modifier-hidden';",
    "                break;",
    "        }",
    "    }",
    "",
    "    getButtonAction(button) {",
    "        const primary = button.dataset.primary;",
    "        const second = button.dataset.second;",
    "        const alpha = button.dataset.alpha;",
    "",
    "        switch (this.modifierState) {",
    "            case 'second':",
    "                return second || primary;",
    "            case 'alpha':",
    "            case 'alpha-lock':",
    "                return alpha || primary;",
    "            default:",
    "                return primary;",
    "        }",
    "    }",
    ""
    ]

{-|
Generate display update JavaScript for screen management.

Creates display handling code including:
* Main display updates
* Result display management
* History tracking and display
* Error message handling

Returns: JavaScript display update code
-}
displayUpdateJS :: [String]
displayUpdateJS = [
    "    updateDisplay() {",
    "        this.display.textContent = this.currentInput || '0';",
    "    }",
    "",
    "    addToHistory(expr, result) {",
    "        const historyItem = document.createElement('div');",
    "        historyItem.innerHTML = `${expr} = ${result}`;",
    "        this.history.appendChild(historyItem);",
    "        this.history.scrollTop = this.history.scrollHeight;",
    "    }",
    "",
    "    showError(message) {",
    "        this.error.textContent = message;",
    "        this.error.classList.remove('error-hidden');",
    "    }",
    "",
    "    hideError() {",
    "        this.error.classList.add('error-hidden');",
    "    }",
    "",
    "    clearAll() {",
    "        this.currentInput = '';",
    "        this.lastAnswer = null;",
    "        this.display.textContent = '0';",
    "        this.result.textContent = '';",
    "        this.hideError();",
    "    }",
    "",
    "    deleteLast() {",
    "        if (this.currentInput.length > 0) {",
    "            this.currentInput = this.currentInput.slice(0, -1);",
    "            this.updateDisplay();",
    "            this.autoEvaluate();",
    "        }",
    "    }",
    "",
    "    powerOn() {",
    "        this.clearAll();",
    "        this.display.textContent = 'TI-84 Plus CE';",
    "        setTimeout(() => {",
    "            this.display.textContent = '0';",
    "        }, 1000);",
    "    }",
    "",
    "    powerOff() {",
    "        this.display.textContent = '';",
    "        this.result.textContent = '';",
    "        this.history.textContent = '';",
    "        setTimeout(() => {",
    "            this.display.textContent = '0';",
    "        }, 2000);",
    "    }",
    ""
    ]

{-|
Generate mathematical evaluation JavaScript for calculations.

Creates calculation handling code including:
* Auto-evaluation for live results
* Full calculation execution
* HTTP API communication
* Expression parsing and validation

Returns: JavaScript mathematical evaluation code
-}
mathEvaluationJS :: [String]
mathEvaluationJS = [
    "    async autoEvaluate() {",
    "        if (this.currentInput && this.currentInput.length > 0) {",
    "            try {",
    "                const response = await this.evaluateExpression(this.currentInput);",
    "                if (response.success && response.result !== this.currentInput) {",
    "                    this.result.textContent = response.result;",
    "                    this.hideError();",
    "                } else if (!response.success) {",
    "                    this.result.textContent = '';",
    "                }",
    "            } catch (error) {",
    "                this.result.textContent = '';",
    "            }",
    "        } else {",
    "            this.result.textContent = '';",
    "        }",
    "    }",
    "",
    "    async calculate() {",
    "        if (!this.currentInput) return;",
    "",
    "        try {",
    "            const response = await this.evaluateExpression(this.currentInput);",
    "            if (response.success) {",
    "                this.lastAnswer = response.result;",
    "                this.addToHistory(this.currentInput, response.result);",
    "                this.currentInput = '';",
    "                this.display.textContent = response.result;",
    "                this.result.textContent = '';",
    "                this.hideError();",
    "            } else {",
    "                this.showError(response.error || 'Calculation error');",
    "            }",
    "        } catch (error) {",
    "            this.showError('Network error: ' + error.message);",
    "        }",
    "    }",
    "",
    "    async evaluateExpression(expr) {",
    "        const endpoint = this.engineMode === 'haskell' ? '/calculate/haskell' : '/calculate/python';",
    "        ",
    "        const response = await fetch(endpoint, {",
    "            method: 'POST',",
    "            headers: { 'Content-Type': 'application/json' },",
    "            body: JSON.stringify({ expression: expr })",
    "        });",
    "",
    "        if (!response.ok) {",
    "            throw new Error(`HTTP ${response.status}`);",
    "        }",
    "",
    "        return await response.json();",
    "    }",
    ""
    ]

{-|
Generate utility functions and initialization JavaScript.

Creates utility code including:
* Action execution routing
* Input handling functions  
* Engine switching functionality
* Calculator initialization

Returns: JavaScript utility and initialization code
-}
utilityFunctionsJS :: [String]
utilityFunctionsJS = [
    "    executeAction(action, button) {",
    "        // Handle special actions",
    "        switch (action) {",
    "            case 'CLEAR':",
    "                this.clearAll();",
    "                break;",
    "            case 'DEL':",
    "                this.deleteLast();",
    "                break;",
    "            case 'ENTER':",
    "                this.calculate();",
    "                break;",
    "            case 'ANS':",
    "                this.insertAns();",
    "                break;",
    "            case 'ON':",
    "                this.powerOn();",
    "                break;",
    "            case 'OFF':",
    "                this.powerOff();",
    "                break;",
    "            // Mathematical functions",
    "            case 'SIN':",
    "                this.insertFunction('sin');",
    "                break;",
    "            case 'COS':",
    "                this.insertFunction('cos');",
    "                break;",
    "            case 'TAN':",
    "                this.insertFunction('tan');",
    "                break;",
    "            case 'LN':",
    "                this.insertFunction('ln');",
    "                break;",
    "            case 'LOG':",
    "                this.insertFunction('log');",
    "                break;",
    "            case 'x²':",
    "                this.insertOperator('^2');",
    "                break;",
    "            case '√':",
    "                this.insertFunction('sqrt');",
    "                break;",
    "            case 'x⁻¹':",
    "                this.insertOperator('^(-1)');",
    "                break;",
    "            // Variables and constants",
    "            case 'X,T,θ,n':",
    "                this.insertVariable('X');",
    "                break;",
    "            case 'e':",
    "                this.insertConstant('e');",
    "                break;",
    "            case 'π':",
    "                this.insertConstant('π');",
    "                break;",
    "            // Numbers and operators",
    "            case '0': case '1': case '2': case '3': case '4':",
    "            case '5': case '6': case '7': case '8': case '9':",
    "                this.insertNumber(action);",
    "                break;",
    "            case '+':",
    "            case '−':",
    "            case '×':",
    "            case '÷':",
    "            case '.':",
    "            case '(':",
    "            case ')':",
    "                this.insertOperator(action);",
    "                break;",
    "            case '(−)':",
    "                this.insertOperator('(-');",
    "                break;",
    "            // Letters (Alpha mode)",
    "            default:",
    "                if (this.modifierState === 'alpha' || this.modifierState === 'alpha-lock') {",
    "                    this.insertText(action);",
    "                } else {",
    "                    console.log('Unhandled action:', action);",
    "                }",
    "                break;",
    "        }",
    "    }",
    "",
    "    insertNumber(num) {",
    "        this.currentInput += num;",
    "        this.updateDisplay();",
    "        this.autoEvaluate();",
    "    }",
    "",
    "    insertOperator(op) {",
    "        // Convert TI-84 operators to math notation",
    "        const operatorMap = {",
    "            '×': '*',",
    "            '÷': '/',",
    "            '−': '-'",
    "        };",
    "        ",
    "        const mathOp = operatorMap[op] || op;",
    "        this.currentInput += mathOp;",
    "        this.updateDisplay();",
    "    }",
    "",
    "    insertFunction(func) {",
    "        this.currentInput += func + '(';",
    "        this.updateDisplay();",
    "    }",
    "",
    "    insertConstant(constant) {",
    "        const constantMap = {",
    "            'π': 'pi',",
    "            'e': 'e'",
    "        };",
    "        ",
    "        const mathConstant = constantMap[constant] || constant;",
    "        this.currentInput += mathConstant;",
    "        this.updateDisplay();",
    "        this.autoEvaluate();",
    "    }",
    "",
    "    insertVariable(variable) {",
    "        this.currentInput += variable.toLowerCase();",
    "        this.updateDisplay();",
    "    }",
    "",
    "    insertText(text) {",
    "        this.currentInput += text;",
    "        this.updateDisplay();",
    "    }",
    "",
    "    insertAns() {",
    "        // Insert the last answer",
    "        if (this.lastAnswer) {",
    "            this.currentInput += this.lastAnswer;",
    "            this.updateDisplay();",
    "        }",
    "    }",
    "}",
    "",
    "// Engine toggle function",
    "function toggleEngine() {",
    "    const engineMode = document.getElementById('engine-mode');",
    "    const currentMode = engineMode.textContent;",
    "    ",
    "    if (currentMode === 'Haskell') {",
    "        engineMode.textContent = 'Python';",
    "        window.calculator.engineMode = 'python';",
    "    } else {",
    "        engineMode.textContent = 'Haskell';",
    "        window.calculator.engineMode = 'haskell';",
    "    }",
    "}",
    "",
    "// Initialize calculator when DOM is ready",
    "document.addEventListener('DOMContentLoaded', () => {",
    "    window.calculator = new TI84MultifunctionCalculator();",
    "});"
    ]