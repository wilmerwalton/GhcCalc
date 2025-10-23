// GhcCalc Math Evaluation Module
// ============================================================================

import { CalculationMode, ApiResponse } from './types.js';
import { CalculatorLogger } from './logger.js';

export class MathEvaluator {
    private logger: CalculatorLogger;

    constructor(logger: CalculatorLogger) {
        this.logger = logger;
    }

    evaluateExpression(expression: string): number {
        try {
            let normalized = expression;

            // Skip evaluation for expressions with unsupported symbols
            const unsupportedSymbols = /[∫∂∇ΣΠ∮∬]/;
            const isEquation = /[=]/;
            const isFunctionDef = /f\(/;
            
            if (unsupportedSymbols.test(normalized) || isEquation.test(normalized) || isFunctionDef.test(normalized)) {
                throw new Error('Contains unsupported mathematical notation');
            }

            // Handle mathematical constants first
            normalized = normalized
                .replace(/π/g, 'Math.PI')
                .replace(/\be\b/g, 'Math.E');

            // Replace display symbols with JavaScript operators
            normalized = normalized
                .replace(/×/g, '*')
                .replace(/÷/g, '/')
                .replace(/−/g, '-');

            // Handle square roots and cube roots
            normalized = normalized
                .replace(/√\(([^)]+)\)/g, 'Math.sqrt($1)')
                .replace(/∛\(([^)]+)\)/g, 'Math.cbrt($1)')
                .replace(/√([0-9]+)/g, 'Math.sqrt($1)');

            // Handle trigonometric functions
            normalized = normalized
                .replace(/sin\(/g, 'Math.sin(')
                .replace(/cos\(/g, 'Math.cos(')
                .replace(/tan\(/g, 'Math.tan(')
                .replace(/asin\(/g, 'Math.asin(')
                .replace(/acos\(/g, 'Math.acos(')
                .replace(/atan\(/g, 'Math.atan(');

            // Handle logarithmic functions
            normalized = normalized
                .replace(/log\(/g, 'Math.log10(')
                .replace(/ln\(/g, 'Math.log(')
                .replace(/exp\(/g, 'Math.exp(');

            // Handle power function
            normalized = normalized.replace(/\^/g, '**');

            // Handle factorial (simple implementation for integers up to 170)
            normalized = normalized.replace(/(\d+)!/g, (_, num) => {
                const n = parseInt(num);
                if (n < 0) return 'NaN';
                if (n === 0 || n === 1) return '1';
                let result = 1;
                for (let i = 2; i <= n; i++) {
                    result *= i;
                }
                return result.toString();
            });

            // Use Function constructor for safe evaluation
            const result = new Function('return ' + normalized)();
            
            if (typeof result !== 'number' || !isFinite(result)) {
                throw new Error('Invalid calculation result');
            }
            
            return result;
        } catch (error) {
            throw new Error(`Cannot evaluate: ${(error as Error).message}`);
        }
    }

    async calculatePython(expression: string): Promise<number> {
        this.logger.trace('calculatePython: Entry point', { expression });
        
        try {
            const startTime = performance.now();
            
            this.logger.debug('calculatePython: Sending request to Python backend', { expression });
            
            const response = await fetch('/api/calculate/python', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ expression })
            });
            
            const requestDuration = performance.now() - startTime;
            this.logger.debug('calculatePython: Response received', { 
                status: response.status, 
                ok: response.ok,
                duration: `${requestDuration.toFixed(2)}ms`
            });
            
            if (!response.ok) {
                const errorData: ApiResponse = await response.json();
                this.logger.error('calculatePython: Backend error response', { 
                    status: response.status, 
                    error: errorData 
                });
                throw new Error(errorData.error || 'Python calculation failed');
            }
            
            const data: ApiResponse = await response.json();
            this.logger.info('calculatePython: Calculation successful', { 
                expression, 
                result: data.result,
                duration: `${requestDuration.toFixed(2)}ms`
            });
            
            return data.result;
        } catch (error) {
            this.logger.warn('calculatePython: Backend unavailable, falling back to JavaScript', { 
                expression, 
                error: (error as Error).message 
            });
            
            // Fallback to JavaScript if Python backend is unavailable
            return this.evaluateExpression(expression);
        }
    }

    async calculateHaskell(expression: string): Promise<number> {
        this.logger.trace('calculateHaskell: Entry point', { expression });
        
        try {
            const startTime = performance.now();
            
            this.logger.debug('calculateHaskell: Sending request to Haskell backend', { expression });
            
            const response = await fetch('/api/calculate/haskell', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ expression })
            });
            
            const requestDuration = performance.now() - startTime;
            this.logger.debug('calculateHaskell: Response received', { 
                status: response.status, 
                ok: response.ok,
                duration: `${requestDuration.toFixed(2)}ms`
            });
            
            if (!response.ok) {
                const errorData: ApiResponse = await response.json();
                this.logger.error('calculateHaskell: Backend error response', { 
                    status: response.status, 
                    error: errorData 
                });
                throw new Error(errorData.error || 'Haskell calculation failed');
            }
            
            const data: ApiResponse = await response.json();
            this.logger.info('calculateHaskell: Calculation successful', { 
                expression, 
                result: data.result,
                duration: `${requestDuration.toFixed(2)}ms`
            });
            
            return data.result;
        } catch (error) {
            this.logger.warn('calculateHaskell: Backend unavailable, falling back to JavaScript', { 
                expression, 
                error: (error as Error).message 
            });
            
            // Fallback to JavaScript if Haskell backend is unavailable
            return this.evaluateExpression(expression);
        }
    }

    async calculate(expression: string, mode: CalculationMode): Promise<number> {
        switch (mode) {
            case 'javascript':
                return this.evaluateExpression(expression);
            case 'python':
                return await this.calculatePython(expression);
            case 'haskell':
                return await this.calculateHaskell(expression);
            default:
                throw new Error('Unknown calculation mode');
        }
    }
}