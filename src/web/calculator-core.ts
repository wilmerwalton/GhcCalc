// GhcCalc Main Calculator Module
// ============================================================================

import { CalculationMode, CalculationHistory, TestingInterface } from './types.js';
import { CalculatorLogger } from './logger.js';
import { MathEvaluator } from './evaluator.js';
import { CalculatorTester } from './testing.js';

export class TI84Calculator {
    private display: HTMLElement | null;
    private resultDisplay: HTMLElement | null;
    private latexDisplay: HTMLElement | null;
    private currentMode: CalculationMode;
    private lastAnswer: number;
    private storedValue: number;
    private history: CalculationHistory[];
    private logger: CalculatorLogger;
    private evaluator: MathEvaluator;
    private tester: CalculatorTester;

    constructor(logger: CalculatorLogger) {
        this.logger = logger;
        this.logger.trace('TI84Calculator: Constructor called');
        
        this.display = document.querySelector('[data-testid="calculator-display"]');
        this.resultDisplay = document.querySelector('[data-testid="calculator-result"]');
        this.latexDisplay = document.querySelector('[data-testid="latex-display"]');
        
        this.logger.trace('TI84Calculator: DOM elements found', {
            display: !!this.display,
            resultDisplay: !!this.resultDisplay,
            latexDisplay: !!this.latexDisplay
        });
        
        this.currentMode = 'javascript';
        this.lastAnswer = 0;
        this.storedValue = 0;
        this.history = [];
        
        this.evaluator = new MathEvaluator(this.logger);
        this.tester = new CalculatorTester(this.logger);
        this.tester.setCalculator(this);
        
        this.logger.trace('TI84Calculator: Initial state set', {
            currentMode: this.currentMode,
            lastAnswer: this.lastAnswer,
            storedValue: this.storedValue
        });
        
        this.setupEventListeners();
        this.updateLatexDisplay('Ready');
        this.updateResultDisplay('');
        
        this.logger.info('TI84Calculator: Initialization complete');
    }

    private setupEventListeners(): void {
        this.logger.trace('setupEventListeners: Entry point called');
        
        // Mode selector listeners
        const modeRadios = document.querySelectorAll('input[name="mode"]') as NodeListOf<HTMLInputElement>;
        this.logger.trace('setupEventListeners: Found mode radios', { count: modeRadios.length });
        
        modeRadios.forEach(radio => {
            radio.addEventListener('change', (e: Event) => {
                const target = e.target as HTMLInputElement;
                const oldMode = this.currentMode;
                this.currentMode = target.value as CalculationMode;
                this.logger.debug('Mode changed', { from: oldMode, to: this.currentMode });
                this.updateLatexDisplay(`Mode: ${this.currentMode}`);
            });
        });

        // Keyboard support
        document.addEventListener('keydown', (e: KeyboardEvent) => {
            this.logger.trace('Keyboard event', { key: e.key, ctrlKey: e.ctrlKey, shiftKey: e.shiftKey });
            this.handleKeyPress(e);
        });
        
        this.logger.info('setupEventListeners: All event listeners configured');
    }

    private handleKeyPress(e: KeyboardEvent): void {
        const key = e.key;
        this.logger.trace('handleKeyPress: Processing key', { key, type: 'keyboard' });
        
        if ('0123456789'.includes(key)) {
            this.logger.debug('handleKeyPress: Number key detected', { key });
            this.insertNumber(key);
        } else if (key === '.') {
            this.logger.debug('handleKeyPress: Decimal point detected');
            this.insertSymbol('.');
        } else if ('+-*/'.includes(key)) {
            this.logger.debug('handleKeyPress: Operator key detected', { key });
            this.insertOperator(key);
        } else if (key === '^') {
            this.logger.debug('handleKeyPress: Power operator detected');
            this.insertOperator('^');
        } else if (key === '(' || key === ')') {
            this.logger.debug('handleKeyPress: Parenthesis detected', { key });
            this.insertSymbol(key);
        } else if (key === 'Enter' || key === '=') {
            this.logger.debug('handleKeyPress: Calculate trigger detected', { key });
            e.preventDefault();
            this.calculateResult();
        } else if (key === 'Escape') {
            this.logger.debug('handleKeyPress: Clear all triggered');
            this.clearAll();
        } else if (key === 'Backspace') {
            this.logger.debug('handleKeyPress: Backspace detected');
            this.backspace();
        } else if (key.toLowerCase() === 'x') {
            this.logger.debug('handleKeyPress: Variable x detected');
            this.insertVariable('x');
        } else if (key.toLowerCase() === 'y') {
            this.logger.debug('handleKeyPress: Variable y detected');
            this.insertVariable('y');
        } else {
            this.logger.trace('handleKeyPress: Unhandled key', { key });
        }
    }

    // Public API methods for testing and external access
    insertNumber(num: string): void {
        this.logger.trace('insertNumber: Entry point', { num, currentDisplay: this.display?.textContent });
        
        if (!this.display) return;
        
        if (this.display.textContent === '0') {
            this.display.textContent = num;
            this.logger.debug('insertNumber: Replaced zero with number', { num });
        } else {
            this.display.textContent += num;
            this.logger.debug('insertNumber: Appended number', { num, newDisplay: this.display.textContent });
        }
        
        this.updateLatexDisplay();
        this.autoEvaluate();
        
        this.logger.trace('insertNumber: Complete', { finalDisplay: this.display.textContent });
    }

    insertOperator(op: string): void {
        this.logger.trace('insertOperator: Entry point', { op, currentDisplay: this.display?.textContent });
        
        if (!this.display) return;
        
        const lastChar = this.display.textContent?.slice(-1) || '';
        this.logger.debug('insertOperator: Checking last character', { lastChar, isOperator: '+-*/^'.includes(lastChar) });
        
        // Prevent consecutive operators
        if (!'+-*/^'.includes(lastChar)) {
            // Convert display symbols
            const displayOp = op === '*' ? '×' : op === '/' ? '÷' : op;
            this.display.textContent += displayOp;
            this.logger.debug('insertOperator: Operator added', { op, displayOp, newDisplay: this.display.textContent });
        } else {
            this.logger.warn('insertOperator: Consecutive operator blocked', { op, lastChar });
        }
        
        this.updateLatexDisplay();
        this.autoEvaluate();
        
        this.logger.trace('insertOperator: Complete', { finalDisplay: this.display?.textContent });
    }

    insertSymbol(symbol: string): void {
        if (!this.display) return;
        this.display.textContent += symbol;
        this.updateLatexDisplay();
        this.autoEvaluate();
    }

    insertFunction(func: string): void {
        if (!this.display) return;
        
        if (this.display.textContent === '0') {
            this.display.textContent = func;
        } else {
            this.display.textContent += func;
        }
        this.updateLatexDisplay();
        this.autoEvaluate();
    }

    insertVariable(variable: string): void {
        if (!this.display) return;
        
        if (this.display.textContent === '0') {
            this.display.textContent = variable;
        } else {
            this.display.textContent += variable;
        }
        this.updateLatexDisplay();
        this.autoEvaluate();
    }

    insertAns(): void {
        if (!this.display) return;
        this.display.textContent += this.lastAnswer.toString();
        this.updateLatexDisplay();
    }

    clearAll(): void {
        if (!this.display) return;
        this.display.textContent = '0';
        this.updateLatexDisplay('Cleared');
        this.updateResultDisplay('');
    }

    clearEntry(): void {
        if (!this.display) return;
        this.display.textContent = '0';
        this.updateLatexDisplay('Entry cleared');
        this.updateResultDisplay('');
    }

    backspace(): void {
        if (!this.display) return;
        
        if (this.display.textContent && this.display.textContent.length > 1) {
            this.display.textContent = this.display.textContent.slice(0, -1);
        } else {
            this.display.textContent = '0';
        }
        this.updateLatexDisplay();
    }

    storeValue(): void {
        if (!this.display) return;
        
        try {
            const result = this.evaluator.evaluateExpression(this.display.textContent || '0');
            this.storedValue = result;
            this.updateLatexDisplay(`Stored: ${result}`);
        } catch (error) {
            this.updateLatexDisplay(`Store Error: ${(error as Error).message}`);
        }
    }

    async calculateResult(): Promise<void> {
        const expression = this.display?.textContent?.trim() || '';
        this.logger.trace('calculateResult: Entry point', { expression, mode: this.currentMode });
        
        if (!expression || expression === '0') {
            this.logger.warn('calculateResult: Empty or zero expression, skipping calculation');
            return;
        }

        const startTime = performance.now();
        
        try {
            this.logger.debug('calculateResult: Starting calculation', { expression, mode: this.currentMode });
            
            const result = await this.evaluator.calculate(expression, this.currentMode);
            
            const duration = performance.now() - startTime;
            
            this.lastAnswer = result;
            this.history.push({ 
                expression, 
                result, 
                timestamp: new Date().toISOString(), 
                duration 
            });
            this.updateResultDisplay(result.toString());
            this.updateLatexDisplay(`= ${result}`);
            
            this.logger.info('calculateResult: Calculation successful', { 
                expression, 
                result, 
                mode: this.currentMode,
                duration: `${duration.toFixed(2)}ms`,
                historyLength: this.history.length
            });
            
        } catch (error) {
            const duration = performance.now() - startTime;
            
            this.logger.error('calculateResult: Calculation failed', { 
                expression, 
                error: (error as Error).message, 
                mode: this.currentMode,
                duration: `${duration.toFixed(2)}ms`,
                stack: (error as Error).stack
            });
            
            this.updateResultDisplay(`Error: ${(error as Error).message}`);
            this.updateLatexDisplay(`Error: ${(error as Error).message}`);
        }
    }

    private updateLatexDisplay(content?: string): void {
        if (!this.latexDisplay) return;
        
        if (content !== undefined) {
            this.latexDisplay.textContent = content;
            return;
        }

        const expression = this.display?.textContent || '';
        let latexExpression = expression;

        // Convert to LaTeX notation
        latexExpression = latexExpression
            .replace(/\*/g, ' \\cdot ')
            .replace(/\//g, ' \\div ')
            .replace(/\^/g, '^')
            .replace(/sqrt\(/g, '\\sqrt{')
            .replace(/sin\(/g, '\\sin(')
            .replace(/cos\(/g, '\\cos(')
            .replace(/tan\(/g, '\\tan(')
            .replace(/log\(/g, '\\log(')
            .replace(/ln\(/g, '\\ln(')
            .replace(/π/g, '\\pi')
            .replace(/\be\b/g, 'e');

        this.latexDisplay.textContent = latexExpression;

        // Trigger MathJax rendering if available
        if (typeof window.MathJax !== 'undefined') {
            window.MathJax.typesetPromise([this.latexDisplay]).catch((err: any) => console.log(err.message));
        }
    }

    private updateResultDisplay(content: string): void {
        if (!this.resultDisplay) return;
        this.resultDisplay.textContent = content;
    }

    private autoEvaluate(): void {
        const expression = this.display?.textContent || '';
        
        // Skip auto-evaluation for short expressions or incomplete expressions
        if (expression.length < 3) {
            this.updateResultDisplay('');
            return;
        }

        // Check for balanced parentheses
        const openParens = (expression.match(/\(/g) || []).length;
        const closeParens = (expression.match(/\)/g) || []).length;
        if (openParens !== closeParens) {
            this.updateResultDisplay('');
            return;
        }

        try {
            const result = this.evaluator.evaluateExpression(expression);
            if (isFinite(result) && !isNaN(result)) {
                // Format result nicely
                const formattedResult = result % 1 === 0 ? result.toString() : result.toFixed(6).replace(/\.?0+$/, '');
                this.updateResultDisplay(formattedResult);
            } else {
                this.updateResultDisplay('');
            }
        } catch (error) {
            // Don't show errors during auto-evaluation
            this.updateResultDisplay('');
        }
    }

    // Getter methods for testing interface
    getDisplay(): string { return this.display?.textContent || ''; }
    getResult(): string { return this.resultDisplay?.textContent || ''; }
    getLatex(): string { return this.latexDisplay?.textContent || ''; }
    getCurrentMode(): CalculationMode { return this.currentMode; }
    getLastAnswer(): number { return this.lastAnswer; }
    getStoredValue(): number { return this.storedValue; }
    getHistory(): CalculationHistory[] { return this.history; }

    // Setter methods for testing interface
    setDisplay(content: string): void { if (this.display) this.display.textContent = content; }
    setMode(mode: CalculationMode): void { this.currentMode = mode; }

    // Testing interface
    getTestingInterface(): TestingInterface {
        return this.tester.getTestingInterface();
    }
}