// GhcCalc Main Entry Point
// ============================================================================
// This module coordinates all calculator components and provides the global interface

import { CalculatorLogger } from './logger.js';
import { TI84Calculator } from './calculator-core.js';

// Main initialization function
function initializeCalculator(): void {
    console.log('GhcCalc: Starting calculator initialization...');
    
    // Initialize logger first
    const logger = new CalculatorLogger();
    logger.info('Calculator initialization starting...');
    
    // Wait for DOM to be ready
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', () => {
            logger.trace('DOM content loaded, proceeding with initialization');
            startCalculator(logger);
        });
    } else {
        logger.trace('DOM already ready, starting calculator immediately');
        startCalculator(logger);
    }
}

function startCalculator(logger: CalculatorLogger): void {
    try {
        logger.trace('startCalculator: Creating TI84Calculator instance');
        
        // Initialize the calculator
        const calculator = new TI84Calculator(logger);
        
        // Make calculator available globally for browser console debugging
        (window as any).calculator = calculator;
        (window as any).logger = logger;
        
        logger.info('Calculator fully initialized and ready for use');
        
        // Setup button event listeners
        setupButtonEventListeners(calculator, logger);
        
        logger.info('All event listeners configured, calculator operational');
        
    } catch (error) {
        logger.error('Failed to initialize calculator', { 
            error: (error as Error).message,
            stack: (error as Error).stack
        });
        console.error('Calculator initialization failed:', error);
    }
}

function setupButtonEventListeners(calculator: TI84Calculator, logger: CalculatorLogger): void {
    logger.trace('setupButtonEventListeners: Starting button configuration');
    
    // Number buttons (0-9)
    for (let i = 0; i <= 9; i++) {
        const button = document.querySelector(`[data-testid="btn-${i}"]`) as HTMLButtonElement;
        if (button) {
            button.addEventListener('click', () => {
                logger.trace(`Button ${i} clicked`);
                calculator.insertNumber(i.toString());
            });
        }
    }
    
    // Operator buttons
    const operators = [
        { id: 'add', symbol: '+' },
        { id: 'subtract', symbol: '-' },
        { id: 'multiply', symbol: '*' },
        { id: 'divide', symbol: '/' },
        { id: 'power', symbol: '^' }
    ];
    
    operators.forEach(op => {
        const button = document.querySelector(`[data-testid="btn-${op.id}"]`) as HTMLButtonElement;
        if (button) {
            button.addEventListener('click', () => {
                logger.trace(`Operator button ${op.id} clicked`);
                calculator.insertOperator(op.symbol);
            });
        }
    });
    
    // Function buttons
    const functions = [
        { id: 'sin', func: 'sin(' },
        { id: 'cos', func: 'cos(' },
        { id: 'tan', func: 'tan(' },
        { id: 'log', func: 'log(' },
        { id: 'ln', func: 'ln(' },
        { id: 'sqrt', func: 'sqrt(' },
        { id: 'pi', func: 'π' },
        { id: 'e', func: 'e' }
    ];
    
    functions.forEach(func => {
        const button = document.querySelector(`[data-testid="btn-${func.id}"]`) as HTMLButtonElement;
        if (button) {
            button.addEventListener('click', () => {
                logger.trace(`Function button ${func.id} clicked`);
                calculator.insertFunction(func.func);
            });
        }
    });
    
    // Special buttons
    const specialButtons = [
        { id: 'decimal', action: () => calculator.insertSymbol('.') },
        { id: 'left-paren', action: () => calculator.insertSymbol('(') },
        { id: 'right-paren', action: () => calculator.insertSymbol(')') },
        { id: 'equals', action: () => calculator.calculateResult() },
        { id: 'clear', action: () => calculator.clearAll() },
        { id: 'clear-entry', action: () => calculator.clearEntry() },
        { id: 'backspace', action: () => calculator.backspace() },
        { id: 'ans', action: () => calculator.insertAns() },
        { id: 'store', action: () => calculator.storeValue() },
        { id: 'x', action: () => calculator.insertVariable('x') },
        { id: 'y', action: () => calculator.insertVariable('y') }
    ];
    
    specialButtons.forEach(btn => {
        const button = document.querySelector(`[data-testid="btn-${btn.id}"]`) as HTMLButtonElement;
        if (button) {
            button.addEventListener('click', () => {
                logger.trace(`Special button ${btn.id} clicked`);
                btn.action();
            });
        }
    });
    
    // Test runner button
    const testButton = document.querySelector('[data-testid="btn-run-tests"]') as HTMLButtonElement;
    if (testButton) {
        testButton.addEventListener('click', () => {
            logger.trace('Test runner button clicked');
            const testingInterface = calculator.getTestingInterface();
            testingInterface.runBasicTests();
        });
    }
    
    // Benchmark button
    const benchmarkButton = document.querySelector('[data-testid="btn-benchmark"]') as HTMLButtonElement;
    if (benchmarkButton) {
        benchmarkButton.addEventListener('click', () => {
            logger.trace('Benchmark button clicked');
            const testingInterface = calculator.getTestingInterface();
            testingInterface.runPerformanceTests();
        });
    }
    
    logger.info('All button event listeners configured', { 
        numbers: '0-9',
        operators: operators.map(op => op.id),
        functions: functions.map(func => func.id),
        special: specialButtons.map(btn => btn.id)
    });
}

// Start the application when this module loads
initializeCalculator();

// Export for potential module usage
export { TI84Calculator, CalculatorLogger };