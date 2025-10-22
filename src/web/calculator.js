// GhcCalc TI-84 Style Calculator with LaTeX Support

// ============================================================================
// CLIENT-SIDE EXECUTION TRACING SYSTEM
// ============================================================================

class CalculatorLogger {
    constructor() {
        this.logLevel = 'TRACE' // TRACE, DEBUG, INFO, WARN, ERROR
        this.enableConsole = true
        this.enableUI = true
        this.logBuffer = []
        this.maxBufferSize = 1000
        this.setupLogDisplay()
    }

    setupLogDisplay() {
        // Create collapsible log panel for debugging
        if (!document.getElementById('debug-log-panel')) {
            const logPanel = document.createElement('div')
            logPanel.id = 'debug-log-panel'
            logPanel.style.cssText = `
                position: fixed;
                bottom: 10px;
                right: 10px;
                width: 400px;
                height: 200px;
                background: rgba(0,0,0,0.9);
                color: #00ff00;
                font-family: monospace;
                font-size: 10px;
                border: 1px solid #333;
                border-radius: 5px;
                z-index: 10000;
                display: none;
                overflow-y: auto;
                padding: 5px;
            `
            
            const logHeader = document.createElement('div')
            logHeader.innerHTML = '🔍 Debug Log (Click to toggle)'
            logHeader.style.cssText = `
                background: #333;
                padding: 3px;
                margin: -5px -5px 5px -5px;
                cursor: pointer;
                border-bottom: 1px solid #555;
            `
            
            const logContent = document.createElement('pre')
            logContent.id = 'debug-log-content'
            logContent.style.cssText = 'margin: 0; white-space: pre-wrap; font-size: 9px;'
            
            logHeader.onclick = () => {
                logPanel.style.display = logPanel.style.display === 'none' ? 'block' : 'none'
            }
            
            logPanel.appendChild(logHeader)
            logPanel.appendChild(logContent)
            document.body.appendChild(logPanel)
            
            // Toggle with Ctrl+Shift+L
            document.addEventListener('keydown', (e) => {
                if (e.ctrlKey && e.shiftKey && e.key === 'L') {
                    logPanel.style.display = logPanel.style.display === 'none' ? 'block' : 'none'
                }
            })
        }
    }

    getCurrentTimestamp() {
        const now = new Date()
        return now.toTimeString().split(' ')[0] + '.' + now.getMilliseconds().toString().padStart(3, '0')
    }

    log(level, message, data = null) {
        const timestamp = this.getCurrentTimestamp()
        const logEntry = {
            timestamp,
            level,
            message,
            data,
            stack: new Error().stack
        }

        // Add to buffer
        this.logBuffer.push(logEntry)
        if (this.logBuffer.length > this.maxBufferSize) {
            this.logBuffer.shift()
        }

        // Format for display
        const formattedMessage = `[${timestamp}] ${level}: ${message}`
        const fullMessage = data ? `${formattedMessage} ${JSON.stringify(data)}` : formattedMessage

        // Console output
        if (this.enableConsole) {
            switch (level) {
                case 'ERROR': console.error(fullMessage); break
                case 'WARN': console.warn(fullMessage); break
                case 'INFO': console.info(fullMessage); break
                case 'DEBUG': console.debug(fullMessage); break
                case 'TRACE': console.log(fullMessage); break
            }
        }

        // UI output
        if (this.enableUI) {
            const logContent = document.getElementById('debug-log-content')
            if (logContent) {
                logContent.textContent += fullMessage + '\n'
                logContent.scrollTop = logContent.scrollHeight
            }
        }
    }

    trace(message, data = null) { this.log('TRACE', message, data) }
    debug(message, data = null) { this.log('DEBUG', message, data) }
    info(message, data = null) { this.log('INFO', message, data) }
    warn(message, data = null) { this.log('WARN', message, data) }
    error(message, data = null) { this.log('ERROR', message, data) }

    // Testing integration
    getLogBuffer() { return this.logBuffer }
    clearLogBuffer() { this.logBuffer = [] }
    exportLogs() { return JSON.stringify(this.logBuffer, null, 2) }
}

// Global logger instance
const calculatorLogger = new CalculatorLogger()

// ============================================================================
// CALCULATOR CLASS WITH COMPREHENSIVE TRACING
// ============================================================================

class TI84Calculator {
    constructor() {
        calculatorLogger.trace('TI84Calculator: Constructor called')
        
        this.display = document.querySelector('[data-testid="calculator-display"]')
        this.resultDisplay = document.querySelector('[data-testid="calculator-result"]')
        this.latexDisplay = document.querySelector('[data-testid="latex-display"]')
        
        calculatorLogger.trace('TI84Calculator: DOM elements found', {
            display: !!this.display,
            resultDisplay: !!this.resultDisplay,
            latexDisplay: !!this.latexDisplay
        })
        
        this.currentMode = 'javascript'
        this.lastAnswer = 0
        this.storedValue = 0
        this.history = []
        
        calculatorLogger.trace('TI84Calculator: Initial state set', {
            currentMode: this.currentMode,
            lastAnswer: this.lastAnswer,
            storedValue: this.storedValue
        })
        
        this.setupEventListeners()
        this.updateLatexDisplay('Ready')
        this.updateResultDisplay('')
        
        calculatorLogger.info('TI84Calculator: Initialization complete')
    }

    setupEventListeners() {
        calculatorLogger.trace('setupEventListeners: Entry point called')
        
        // Mode selector listeners
        const modeRadios = document.querySelectorAll('input[name="mode"]')
        calculatorLogger.trace('setupEventListeners: Found mode radios', { count: modeRadios.length })
        
        modeRadios.forEach(radio => {
            radio.addEventListener('change', (e) => {
                const oldMode = this.currentMode
                this.currentMode = e.target.value
                calculatorLogger.debug('Mode changed', { from: oldMode, to: this.currentMode })
                this.updateLatexDisplay(`Mode: ${this.currentMode}`)
            })
        })

        // Keyboard support
        document.addEventListener('keydown', (e) => {
            calculatorLogger.trace('Keyboard event', { key: e.key, ctrlKey: e.ctrlKey, shiftKey: e.shiftKey })
            this.handleKeyPress(e)
        })
        
        calculatorLogger.info('setupEventListeners: All event listeners configured')
    }

    handleKeyPress(e) {
        const key = e.key
        calculatorLogger.trace('handleKeyPress: Processing key', { key, type: 'keyboard' })
        
        if ('0123456789'.includes(key)) {
            calculatorLogger.debug('handleKeyPress: Number key detected', { key })
            this.insertNumber(key)
        } else if (key === '.') {
            calculatorLogger.debug('handleKeyPress: Decimal point detected')
            this.insertSymbol('.')
        } else if ('+-*/'.includes(key)) {
            calculatorLogger.debug('handleKeyPress: Operator key detected', { key })
            this.insertOperator(key)
        } else if (key === '^') {
            calculatorLogger.debug('handleKeyPress: Power operator detected')
            this.insertOperator('^')
        } else if (key === '(' || key === ')') {
            calculatorLogger.debug('handleKeyPress: Parenthesis detected', { key })
            this.insertSymbol(key)
        } else if (key === 'Enter' || key === '=') {
            calculatorLogger.debug('handleKeyPress: Calculate trigger detected', { key })
            e.preventDefault()
            this.calculateResult()
        } else if (key === 'Escape') {
            calculatorLogger.debug('handleKeyPress: Clear all triggered')
            this.clearAll()
        } else if (key === 'Backspace') {
            calculatorLogger.debug('handleKeyPress: Backspace detected')
            this.backspace()
        } else if (key.toLowerCase() === 'x') {
            calculatorLogger.debug('handleKeyPress: Variable x detected')
            this.insertVariable('x')
        } else if (key.toLowerCase() === 'y') {
            calculatorLogger.debug('handleKeyPress: Variable y detected')
            this.insertVariable('y')
        } else {
            calculatorLogger.trace('handleKeyPress: Unhandled key', { key })
        }
    }

    insertNumber(num) {
        calculatorLogger.trace('insertNumber: Entry point', { num, currentDisplay: this.display.textContent })
        
        if (this.display.textContent === '0') {
            this.display.textContent = num
            calculatorLogger.debug('insertNumber: Replaced zero with number', { num })
        } else {
            this.display.textContent += num
            calculatorLogger.debug('insertNumber: Appended number', { num, newDisplay: this.display.textContent })
        }
        
        this.updateLatexDisplay()
        this.autoEvaluate()
        
        calculatorLogger.trace('insertNumber: Complete', { finalDisplay: this.display.textContent })
    }

    insertOperator(op) {
        calculatorLogger.trace('insertOperator: Entry point', { op, currentDisplay: this.display.textContent })
        
        const lastChar = this.display.textContent.slice(-1)
        calculatorLogger.debug('insertOperator: Checking last character', { lastChar, isOperator: '+-*/^'.includes(lastChar) })
        
        // Prevent consecutive operators
        if (!'+-*/^'.includes(lastChar)) {
            // Convert display symbols
            const displayOp = op === '*' ? '×' : op === '/' ? '÷' : op
            this.display.textContent += displayOp
            calculatorLogger.debug('insertOperator: Operator added', { op, displayOp, newDisplay: this.display.textContent })
        } else {
            calculatorLogger.warn('insertOperator: Consecutive operator blocked', { op, lastChar })
        }
        
        this.updateLatexDisplay()
        this.autoEvaluate()
        
        calculatorLogger.trace('insertOperator: Complete', { finalDisplay: this.display.textContent })
    }

    insertSymbol(symbol) {
        this.display.textContent += symbol
        this.updateLatexDisplay()
        this.autoEvaluate()
    }

    insertFunction(func) {
        if (this.display.textContent === '0') {
            this.display.textContent = func
        } else {
            this.display.textContent += func
        }
        this.updateLatexDisplay()
        this.autoEvaluate()
    }

    insertVariable(variable) {
        if (this.display.textContent === '0') {
            this.display.textContent = variable
        } else {
            this.display.textContent += variable
        }
        this.updateLatexDisplay()
        this.autoEvaluate()
    }

    insertAns() {
        this.display.textContent += this.lastAnswer.toString()
        this.updateLatexDisplay()
    }

    clearAll() {
        this.display.textContent = '0'
        this.updateLatexDisplay('Cleared')
        this.updateResultDisplay('')
    }

    clearEntry() {
        // Clear current entry (CE function)
        this.display.textContent = '0'
        this.updateLatexDisplay('Entry cleared')
        this.updateResultDisplay('')
    }

    backspace() {
        if (this.display.textContent.length > 1) {
            this.display.textContent = this.display.textContent.slice(0, -1)
        } else {
            this.display.textContent = '0'
        }
        this.updateLatexDisplay()
    }

    storeValue() {
        try {
            const result = this.evaluateExpression(this.display.textContent)
            this.storedValue = result
            this.updateLatexDisplay(`Stored: ${result}`)
        } catch (error) {
            this.updateLatexDisplay(`Store Error: ${error.message}`)
        }
    }

    async calculateResult() {
        const expression = this.display.textContent.trim()
        calculatorLogger.trace('calculateResult: Entry point', { expression, mode: this.currentMode })
        
        if (!expression || expression === '0') {
            calculatorLogger.warn('calculateResult: Empty or zero expression, skipping calculation')
            return
        }

        const startTime = performance.now()
        
        try {
            calculatorLogger.debug('calculateResult: Starting calculation', { expression, mode: this.currentMode })
            
            let result
            switch (this.currentMode) {
                case 'javascript':
                    calculatorLogger.trace('calculateResult: Using JavaScript evaluator')
                    result = this.evaluateExpression(expression)
                    break
                case 'python':
                    calculatorLogger.trace('calculateResult: Using Python backend')
                    result = await this.calculatePython(expression)
                    break
                case 'haskell':
                    calculatorLogger.trace('calculateResult: Using Haskell backend')
                    result = await this.calculateHaskell(expression)
                    break
                default:
                    throw new Error('Unknown calculation mode')
            }
            
            const duration = performance.now() - startTime
            
            this.lastAnswer = result
            this.history.push({ expression, result, timestamp: new Date().toISOString(), duration })
            this.updateResultDisplay(result.toString())
            this.updateLatexDisplay(`= ${result}`)
            
            calculatorLogger.info('calculateResult: Calculation successful', { 
                expression, 
                result, 
                mode: this.currentMode,
                duration: `${duration.toFixed(2)}ms`,
                historyLength: this.history.length
            })
            
        } catch (error) {
            const duration = performance.now() - startTime
            
            calculatorLogger.error('calculateResult: Calculation failed', { 
                expression, 
                error: error.message, 
                mode: this.currentMode,
                duration: `${duration.toFixed(2)}ms`,
                stack: error.stack
            })
            
            this.updateResultDisplay(`Error: ${error.message}`)
            this.updateLatexDisplay(`Error: ${error.message}`)
        }
    }

    evaluateExpression(expression) {
        try {
            let normalized = expression

            // Skip evaluation for expressions with unsupported symbols
            const unsupportedSymbols = /[∫∂∇ΣΠ∮∬]/
            const isEquation = /[=]/
            const isFunctionDef = /f\(/
            
            if (unsupportedSymbols.test(normalized) || isEquation.test(normalized) || isFunctionDef.test(normalized)) {
                throw new Error('Contains unsupported mathematical notation')
            }

            // Handle mathematical constants first
            normalized = normalized
                .replace(/π/g, 'Math.PI')
                .replace(/\be\b/g, 'Math.E')

            // Replace display symbols with JavaScript operators
            normalized = normalized
                .replace(/×/g, '*')
                .replace(/÷/g, '/')
                .replace(/−/g, '-')

            // Handle square roots and cube roots
            normalized = normalized
                .replace(/√\(([^)]+)\)/g, 'Math.sqrt($1)')
                .replace(/∛\(([^)]+)\)/g, 'Math.cbrt($1)')
                .replace(/√([0-9]+)/g, 'Math.sqrt($1)')

            // Handle scientific functions (be more specific with parentheses)
            normalized = normalized
                .replace(/sin\(/g, 'Math.sin(')
                .replace(/cos\(/g, 'Math.cos(')
                .replace(/tan\(/g, 'Math.tan(')
                .replace(/sec\(/g, '(1/Math.cos(')
                .replace(/log\(/g, 'Math.log10(')
                .replace(/ln\(/g, 'Math.log(')

            // Handle exponentiation
            normalized = normalized.replace(/\^/g, '**')

            // Handle factorials (simple cases)
            normalized = normalized.replace(/(\d+)!/g, (match, num) => {
                const n = parseInt(num)
                if (n <= 12) { // Limit to prevent overflow
                    let factorial = 1
                    for (let i = 2; i <= n; i++) factorial *= i
                    return factorial.toString()
                }
                return match
            })

            // Handle variables (set to default values for testing)
            normalized = normalized
                .replace(/\bx\b/g, '2')  // Default x = 2
                .replace(/\by\b/g, '3')  // Default y = 3

            console.log('🧮 Evaluating:', expression, '→', normalized) // Debug log

            // Evaluate using Function constructor (safer than eval)
            const result = Function(`"use strict"; return (${normalized})`)()
            
            console.log('🎯 Raw result:', result, typeof result) // Debug log
            
            // Handle special cases
            if (result === Infinity) {
                console.log('✅ Returning: Infinity')
                return 'Infinity'
            }
            if (result === -Infinity) {
                console.log('✅ Returning: -Infinity')
                return '-Infinity'
            }
            if (isNaN(result)) {
                console.log('⚠️ Returning: Undefined (NaN)')
                return 'Undefined'
            }
            if (!isFinite(result)) {
                throw new Error('Result is not a finite number')
            }
            
            const finalResult = Number(result.toFixed(10)) // Round to prevent floating point issues
            console.log('✅ Final result:', finalResult)
            return finalResult
        } catch (error) {
            console.log('Evaluation error for', expression, ':', error.message) // Debug log
            throw new Error(`Cannot evaluate: ${error.message}`)
        }
    }

    async calculatePython(expression) {
        calculatorLogger.trace('calculatePython: Entry point', { expression })
        
        try {
            const startTime = performance.now()
            
            calculatorLogger.debug('calculatePython: Sending request to Python backend', { expression })
            
            const response = await fetch('/api/calculate/python', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ expression })
            })
            
            const requestDuration = performance.now() - startTime
            calculatorLogger.debug('calculatePython: Response received', { 
                status: response.status, 
                ok: response.ok,
                duration: `${requestDuration.toFixed(2)}ms`
            })
            
            if (!response.ok) {
                const errorData = await response.json()
                calculatorLogger.error('calculatePython: Backend error response', { 
                    status: response.status, 
                    error: errorData 
                })
                throw new Error(errorData.error || 'Python calculation failed')
            }
            
            const data = await response.json()
            calculatorLogger.info('calculatePython: Calculation successful', { 
                expression, 
                result: data.result,
                duration: `${requestDuration.toFixed(2)}ms`
            })
            
            return data.result
        } catch (error) {
            calculatorLogger.warn('calculatePython: Backend unavailable, falling back to JavaScript', { 
                expression, 
                error: error.message 
            })
            
            // Fallback to JavaScript if Python backend is unavailable
            return this.evaluateExpression(expression)
        }
    }

    async calculateHaskell(expression) {
        calculatorLogger.trace('calculateHaskell: Entry point', { expression })
        
        try {
            const startTime = performance.now()
            
            calculatorLogger.debug('calculateHaskell: Sending request to Haskell backend', { expression })
            
            const response = await fetch('/api/calculate/haskell', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ expression })
            })
            
            const requestDuration = performance.now() - startTime
            calculatorLogger.debug('calculateHaskell: Response received', { 
                status: response.status, 
                ok: response.ok,
                duration: `${requestDuration.toFixed(2)}ms`
            })
            
            if (!response.ok) {
                const errorData = await response.json()
                calculatorLogger.error('calculateHaskell: Backend error response', { 
                    status: response.status, 
                    error: errorData 
                })
                throw new Error(errorData.error || 'Haskell calculation failed')
            }
            
            const data = await response.json()
            calculatorLogger.info('calculateHaskell: Calculation successful', { 
                expression, 
                result: data.result,
                duration: `${requestDuration.toFixed(2)}ms`
            })
            
            return data.result
        } catch (error) {
            calculatorLogger.warn('calculateHaskell: Backend unavailable, falling back to JavaScript', { 
                expression, 
                error: error.message 
            })
            
            // Fallback to JavaScript if Haskell backend is unavailable
            return this.evaluateExpression(expression)
        }
    }

    updateLatexDisplay(message) {
        if (message) {
            this.latexDisplay.textContent = message
            return
        }

        // Convert current expression to LaTeX-like display
        const expr = this.display.textContent
        let latex = expr
            .replace(/\*/g, '×')
            .replace(/\//g, '÷')
            .replace(/sqrt\(/g, '√(')
            .replace(/\^([0-9]+)/g, '^$1')  // Superscript numbers
            
        this.latexDisplay.textContent = latex || 'Ready'
    }

    updateResultDisplay(result) {
        if (this.resultDisplay) {
            this.resultDisplay.textContent = result || ''
        }
    }

    autoEvaluate() {
        const expression = this.display.textContent.trim()
        if (!expression || expression === '0' || expression.length === 0) {
            this.updateResultDisplay('')
            return
        }

        // Don't auto-evaluate if expression ends with an operator
        const lastChar = expression.slice(-1)
        if ('+-*/^('.includes(lastChar)) {
            this.updateResultDisplay('')
            return
        }

        // Don't auto-evaluate if expression has unbalanced parentheses
        const openParens = (expression.match(/\(/g) || []).length
        const closeParens = (expression.match(/\)/g) || []).length
        if (openParens !== closeParens) {
            this.updateResultDisplay('')
            return
        }

        try {
            const result = this.evaluateExpression(expression)
            if (isFinite(result) && !isNaN(result)) {
                // Format result nicely
                const formattedResult = result % 1 === 0 ? result.toString() : result.toFixed(6).replace(/\.?0+$/, '')
                this.updateResultDisplay(formattedResult)
            } else {
                this.updateResultDisplay('')
            }
        } catch (error) {
            // Don't show errors during auto-evaluation
            this.updateResultDisplay('')
        }
    }

    getHistory() {
        return this.history
    }

    // ========================================================================
    // TESTING INTEGRATION
    // ========================================================================

    getTestingInterface() {
        calculatorLogger.trace('getTestingInterface: Exposing testing interface')
        
        return {
            // State inspection
            getCurrentState: () => ({
                display: this.display.textContent,
                result: this.resultDisplay.textContent,
                latex: this.latexDisplay.textContent,
                mode: this.currentMode,
                lastAnswer: this.lastAnswer,
                storedValue: this.storedValue,
                historyLength: this.history.length
            }),

            // Logger access
            getLogger: () => calculatorLogger,
            getLogs: () => calculatorLogger.getLogBuffer(),
            clearLogs: () => calculatorLogger.clearLogBuffer(),
            exportLogs: () => calculatorLogger.exportLogs(),

            // Direct calculation testing
            testCalculation: async (expression, expectedResult, mode = 'javascript') => {
                calculatorLogger.info('testCalculation: Starting test', { expression, expectedResult, mode })
                
                const oldMode = this.currentMode
                this.currentMode = mode
                this.display.textContent = expression
                
                try {
                    await this.calculateResult()
                    const actualResult = this.lastAnswer
                    const passed = Math.abs(actualResult - expectedResult) < 0.0001
                    
                    const testResult = {
                        expression,
                        expectedResult,
                        actualResult,
                        mode,
                        passed,
                        timestamp: new Date().toISOString()
                    }
                    
                    calculatorLogger.info('testCalculation: Test complete', testResult)
                    
                    if (passed) {
                        calculatorLogger.info('✅ Test PASSED', testResult)
                    } else {
                        calculatorLogger.error('❌ Test FAILED', testResult)
                    }
                    
                    return testResult
                } finally {
                    this.currentMode = oldMode
                }
            },

            // Batch testing
            runTestSuite: async (tests) => {
                calculatorLogger.info('runTestSuite: Starting batch tests', { testCount: tests.length })
                
                const results = []
                let passed = 0
                let failed = 0
                
                for (const test of tests) {
                    try {
                        const result = await this.getTestingInterface().testCalculation(
                            test.expression, 
                            test.expected, 
                            test.mode || 'javascript'
                        )
                        results.push(result)
                        
                        if (result.passed) {
                            passed++
                        } else {
                            failed++
                        }
                    } catch (error) {
                        const errorResult = {
                            expression: test.expression,
                            error: error.message,
                            passed: false,
                            timestamp: new Date().toISOString()
                        }
                        results.push(errorResult)
                        failed++
                        calculatorLogger.error('runTestSuite: Test error', errorResult)
                    }
                }
                
                const summary = {
                    total: tests.length,
                    passed,
                    failed,
                    passRate: `${(passed / tests.length * 100).toFixed(1)}%`,
                    results,
                    timestamp: new Date().toISOString()
                }
                
                calculatorLogger.info('runTestSuite: Batch testing complete', summary)
                
                return summary
            },

            // Performance testing
            benchmarkCalculation: async (expression, iterations = 100, mode = 'javascript') => {
                calculatorLogger.info('benchmarkCalculation: Starting benchmark', { expression, iterations, mode })
                
                const oldMode = this.currentMode
                this.currentMode = mode
                this.display.textContent = expression
                
                const times = []
                let results = []
                
                try {
                    for (let i = 0; i < iterations; i++) {
                        const startTime = performance.now()
                        await this.calculateResult()
                        const endTime = performance.now()
                        
                        times.push(endTime - startTime)
                        results.push(this.lastAnswer)
                    }
                    
                    const avgTime = times.reduce((a, b) => a + b, 0) / times.length
                    const minTime = Math.min(...times)
                    const maxTime = Math.max(...times)
                    
                    const benchmark = {
                        expression,
                        mode,
                        iterations,
                        avgTime: `${avgTime.toFixed(2)}ms`,
                        minTime: `${minTime.toFixed(2)}ms`,
                        maxTime: `${maxTime.toFixed(2)}ms`,
                        result: results[0], // All should be the same
                        consistent: results.every(r => r === results[0]),
                        timestamp: new Date().toISOString()
                    }
                    
                    calculatorLogger.info('benchmarkCalculation: Benchmark complete', benchmark)
                    
                    return benchmark
                } finally {
                    this.currentMode = oldMode
                }
            },

            // Simulation testing
            simulateUserInput: async (inputs, delay = 100) => {
                calculatorLogger.info('simulateUserInput: Starting simulation', { inputs, delay })
                
                const simulation = {
                    inputs,
                    steps: [],
                    startTime: performance.now(),
                    timestamp: new Date().toISOString()
                }
                
                for (const input of inputs) {
                    const stepStart = performance.now()
                    
                    if (typeof input === 'string') {
                        // Simulate typing
                        for (const char of input) {
                            if ('0123456789'.includes(char)) {
                                this.insertNumber(char)
                            } else if ('+-*/'.includes(char)) {
                                this.insertOperator(char)
                            } else if (char === '.') {
                                this.insertSymbol('.')
                            }
                            await new Promise(resolve => setTimeout(resolve, delay / 2))
                        }
                    } else if (typeof input === 'object') {
                        // Handle special commands
                        if (input.action === 'calculate') {
                            await this.calculateResult()
                        } else if (input.action === 'clear') {
                            this.clearAll()
                        } else if (input.action === 'mode') {
                            this.currentMode = input.value
                        }
                    }
                    
                    const stepEnd = performance.now()
                    
                    simulation.steps.push({
                        input,
                        display: this.display.textContent,
                        result: this.resultDisplay.textContent,
                        duration: `${(stepEnd - stepStart).toFixed(2)}ms`
                    })
                    
                    await new Promise(resolve => setTimeout(resolve, delay))
                }
                
                simulation.totalTime = `${(performance.now() - simulation.startTime).toFixed(2)}ms`
                
                calculatorLogger.info('simulateUserInput: Simulation complete', simulation)
                
                return simulation
            }
        }
    }
}

// Global functions for HTML onclick handlers
window.insertNumber = (num) => calculator.insertNumber(num)
window.insertOperator = (op) => calculator.insertOperator(op)
window.insertSymbol = (symbol) => calculator.insertSymbol(symbol)
window.insertFunction = (func) => calculator.insertFunction(func)
window.insertVariable = (variable) => calculator.insertVariable(variable)
window.insertAns = () => calculator.insertAns()
window.clearAll = () => calculator.clearAll()
window.clearEntry = () => calculator.clearEntry()
window.storeValue = () => calculator.storeValue()
window.calculateResult = () => calculator.calculateResult()

// Initialize calculator when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    window.calculator = new TI84Calculator()
    
    // Expose testing interface globally
    window.calcTest = () => window.calculator.getTestingInterface()
    
    // Expose logger globally for debugging
    window.calcLogger = calculatorLogger
    
    calculatorLogger.info('Calculator initialization complete', {
        version: '1.0.0',
        features: ['tracing', 'testing', 'multi-backend'],
        timestamp: new Date().toISOString()
    })
})

// ============================================================================
// GLOBAL TESTING UTILITIES
// ============================================================================

// Quick test suite for basic functionality
window.runBasicTests = async () => {
    const testInterface = window.calcTest()
    
    const basicTests = [
        { expression: '2+3', expected: 5 },
        { expression: '10-4', expected: 6 },
        { expression: '6*7', expected: 42 },
        { expression: '15÷3', expected: 5 },
        { expression: '2^3', expected: 8 },
        { expression: '(2+3)*4', expected: 20 },
        { expression: 'sqrt(16)', expected: 4 },
        { expression: 'sin(0)', expected: 0 },
        { expression: 'cos(0)', expected: 1 },
        { expression: 'π', expected: Math.PI }
    ]
    
    calculatorLogger.info('Running basic test suite...')
    const results = await testInterface.runTestSuite(basicTests)
    console.table(results.results)
    return results
}

// Performance benchmark
window.runPerformanceTests = async () => {
    const testInterface = window.calcTest()
    
    const expressions = [
        '2+3',
        '(2+3)*4-1',
        'sqrt(16)+sin(π/2)',
        'log(10)+exp(1)'
    ]
    
    const benchmarks = []
    for (const expr of expressions) {
        const benchmark = await testInterface.benchmarkCalculation(expr, 50)
        benchmarks.push(benchmark)
    }
    
    console.table(benchmarks)
    return benchmarks
}

// Simulation test
window.runSimulationTest = async () => {
    const testInterface = window.calcTest()
    
    const simulation = await testInterface.simulateUserInput([
        '2',
        '+',
        '3',
        { action: 'calculate' },
        { action: 'clear' },
        '5',
        '*',
        '6',
        { action: 'calculate' }
    ], 200)
    
    console.log('Simulation complete:', simulation)
    return simulation
}

// Export for testing
export { TI84Calculator, CalculatorLogger }