// GhcCalc Testing Framework - TypeScript Edition
// ============================================================================

import { 
    TestResult, 
    TestSuite, 
    TestSummary, 
    BenchmarkResult, 
    SimulationAction, 
    SimulationResult, 
    CalculatorState, 
    TestingInterface,
    CalculationMode
} from './types.js';
import { CalculatorLogger } from './logger.js';

export class CalculatorTester {
    private logger: CalculatorLogger;
    private calculator: any; // Will be set when calculator is passed

    constructor(logger: CalculatorLogger) {
        this.logger = logger;
    }

    setCalculator(calculator: any): void {
        this.calculator = calculator;
    }

    async testCalculation(expression: string, expectedResult: number, mode: CalculationMode = 'javascript'): Promise<TestResult> {
        this.logger.info('testCalculation: Starting test', { expression, expectedResult, mode });
        
        if (!this.calculator) {
            throw new Error('Calculator not set');
        }
        
        const oldMode = this.calculator.getCurrentMode();
        this.calculator.setMode(mode);
        this.calculator.setDisplay(expression);
        
        try {
            await this.calculator.calculateResult();
            const actualResult = this.calculator.getLastAnswer();
            const passed = Math.abs(actualResult - expectedResult) < 0.0001;
            
            const testResult: TestResult = {
                expression,
                expectedResult,
                actualResult,
                mode,
                passed,
                timestamp: new Date().toISOString()
            };
            
            this.logger.info('testCalculation: Test complete', testResult);
            
            if (passed) {
                this.logger.info('✅ Test PASSED', testResult);
            } else {
                this.logger.error('❌ Test FAILED', testResult);
            }
            
            return testResult;
        } finally {
            this.calculator.setMode(oldMode);
        }
    }

    async runTestSuite(tests: TestSuite[]): Promise<TestSummary> {
        this.logger.info('runTestSuite: Starting batch tests', { testCount: tests.length });
        
        const results: TestResult[] = [];
        let passed = 0;
        let failed = 0;
        
        for (const test of tests) {
            try {
                const result = await this.testCalculation(
                    test.expression, 
                    test.expected, 
                    test.mode || 'javascript'
                );
                results.push(result);
                
                if (result.passed) {
                    passed++;
                } else {
                    failed++;
                }
            } catch (error) {
                const errorResult: TestResult = {
                    expression: test.expression,
                    expectedResult: test.expected,
                    actualResult: NaN,
                    mode: test.mode || 'javascript',
                    passed: false,
                    timestamp: new Date().toISOString()
                };
                results.push(errorResult);
                failed++;
                this.logger.error('runTestSuite: Test error', { error: (error as Error).message });
            }
        }
        
        const summary: TestSummary = {
            total: tests.length,
            passed,
            failed,
            passRate: `${(passed / tests.length * 100).toFixed(1)}%`,
            results,
            timestamp: new Date().toISOString()
        };
        
        this.logger.info('runTestSuite: Batch testing complete', summary);
        
        return summary;
    }

    async benchmarkCalculation(expression: string, iterations: number = 100, mode: CalculationMode = 'javascript'): Promise<BenchmarkResult> {
        this.logger.info('benchmarkCalculation: Starting benchmark', { expression, iterations, mode });
        
        if (!this.calculator) {
            throw new Error('Calculator not set');
        }
        
        const oldMode = this.calculator.getCurrentMode();
        this.calculator.setMode(mode);
        this.calculator.setDisplay(expression);
        
        const times: number[] = [];
        const results: number[] = [];
        
        try {
            for (let i = 0; i < iterations; i++) {
                const startTime = performance.now();
                await this.calculator.calculateResult();
                const endTime = performance.now();
                
                times.push(endTime - startTime);
                results.push(this.calculator.getLastAnswer());
            }
            
            const avgTime = times.reduce((a, b) => a + b, 0) / times.length;
            const minTime = Math.min(...times);
            const maxTime = Math.max(...times);
            
            const benchmark: BenchmarkResult = {
                expression,
                mode,
                iterations,
                avgTime: `${avgTime.toFixed(2)}ms`,
                minTime: `${minTime.toFixed(2)}ms`,
                maxTime: `${maxTime.toFixed(2)}ms`,
                result: results[0], // All should be the same
                consistent: results.every(r => r === results[0]),
                timestamp: new Date().toISOString()
            };
            
            this.logger.info('benchmarkCalculation: Benchmark complete', benchmark);
            
            return benchmark;
        } finally {
            this.calculator.setMode(oldMode);
        }
    }

    async simulateUserInput(inputs: (string | SimulationAction)[], delay: number = 100): Promise<SimulationResult> {
        this.logger.info('simulateUserInput: Starting simulation', { inputs, delay });
        
        if (!this.calculator) {
            throw new Error('Calculator not set');
        }
        
        const simulation: SimulationResult = {
            inputs,
            steps: [],
            startTime: performance.now(),
            totalTime: '',
            timestamp: new Date().toISOString()
        };
        
        for (const input of inputs) {
            const stepStart = performance.now();
            
            if (typeof input === 'string') {
                // Simulate typing
                for (const char of input) {
                    if ('0123456789'.includes(char)) {
                        this.calculator.insertNumber(char);
                    } else if ('+-*/'.includes(char)) {
                        this.calculator.insertOperator(char);
                    } else if (char === '.') {
                        this.calculator.insertSymbol('.');
                    }
                    await new Promise(resolve => setTimeout(resolve, delay / 2));
                }
            } else if (typeof input === 'object') {
                // Handle special commands
                if (input.action === 'calculate') {
                    await this.calculator.calculateResult();
                } else if (input.action === 'clear') {
                    this.calculator.clearAll();
                } else if (input.action === 'mode' && input.value) {
                    this.calculator.setMode(input.value as CalculationMode);
                }
            }
            
            const stepEnd = performance.now();
            
            simulation.steps.push({
                input,
                display: this.calculator.getDisplay() || '',
                result: this.calculator.getResult() || '',
                duration: `${(stepEnd - stepStart).toFixed(2)}ms`
            });
            
            await new Promise(resolve => setTimeout(resolve, delay));
        }
        
        simulation.totalTime = `${(performance.now() - simulation.startTime).toFixed(2)}ms`;
        
        this.logger.info('simulateUserInput: Simulation complete', simulation);
        
        return simulation;
    }

    async runBasicTests(): Promise<TestSummary> {
        const basicTests: TestSuite[] = [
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
        ];
        
        this.logger.info('Running basic test suite...');
        const results = await this.runTestSuite(basicTests);
        console.table(results.results);
        return results;
    }

    async runPerformanceTests(): Promise<BenchmarkResult[]> {
        const expressions = [
            '2+3',
            '(2+3)*4-1',
            'sqrt(16)+sin(π/2)',
            'log(10)+exp(1)'
        ];
        
        const benchmarks: BenchmarkResult[] = [];
        for (const expr of expressions) {
            const benchmark = await this.benchmarkCalculation(expr, 50);
            benchmarks.push(benchmark);
        }
        
        console.table(benchmarks);
        return benchmarks;
    }

    getTestingInterface(): TestingInterface {
        this.logger.trace('getTestingInterface: Exposing testing interface');
        
        return {
            // State inspection
            getCurrentState: (): CalculatorState => ({
                display: this.calculator?.getDisplay() || '',
                result: this.calculator?.getResult() || '',
                latex: this.calculator?.getLatex() || '',
                mode: this.calculator?.getCurrentMode() || 'javascript',
                lastAnswer: this.calculator?.getLastAnswer() || 0,
                storedValue: this.calculator?.getStoredValue() || 0,
                historyLength: this.calculator?.getHistory().length || 0
            }),

            // Logger access
            getLogger: () => this.logger,
            getLogs: () => this.logger.getLogBuffer(),
            clearLogs: () => this.logger.clearLogBuffer(),
            exportLogs: () => this.logger.exportLogs(),

            // Testing methods
            testCalculation: this.testCalculation.bind(this),
            runTestSuite: this.runTestSuite.bind(this),
            benchmarkCalculation: this.benchmarkCalculation.bind(this),
            simulateUserInput: this.simulateUserInput.bind(this),

            // Convenience methods
            runBasicTests: this.runBasicTests.bind(this),
            runPerformanceTests: this.runPerformanceTests.bind(this)
        };
    }
}

// Global testing utilities
export const createBasicTestSuite = (): TestSuite[] => [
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
];

export const createPerformanceTestExpressions = (): string[] => [
    '2+3',
    '(2+3)*4-1',
    'sqrt(16)+sin(π/2)',
    'log(10)+exp(1)'
];