// GhcCalc TypeScript Type Definitions
// ============================================================================

export type LogLevel = 'TRACE' | 'DEBUG' | 'INFO' | 'WARN' | 'ERROR';

export type CalculationMode = 'javascript' | 'python' | 'haskell';

export interface LogEntry {
    timestamp: string;
    level: LogLevel;
    message: string;
    data?: any;
    stack?: string | undefined;
}

export interface CalculationHistory {
    expression: string;
    result: number;
    timestamp: string;
    duration: number;
}

export interface TestResult {
    expression: string;
    expectedResult: number;
    actualResult: number;
    mode: CalculationMode;
    passed: boolean;
    timestamp: string;
}

export interface TestSuite {
    expression: string;
    expected: number;
    mode?: CalculationMode;
}

export interface TestSummary {
    total: number;
    passed: number;
    failed: number;
    passRate: string;
    results: TestResult[];
    timestamp: string;
}

export interface BenchmarkResult {
    expression: string;
    mode: CalculationMode;
    iterations: number;
    avgTime: string;
    minTime: string;
    maxTime: string;
    result: number;
    consistent: boolean;
    timestamp: string;
}

export interface SimulationStep {
    input: string | SimulationAction;
    display: string;
    result: string;
    duration: string;
}

export interface SimulationAction {
    action: 'calculate' | 'clear' | 'mode';
    value?: string;
}

export interface SimulationResult {
    inputs: (string | SimulationAction)[];
    steps: SimulationStep[];
    startTime: number;
    totalTime: string;
    timestamp: string;
}

export interface CalculatorState {
    display: string;
    result: string;
    latex: string;
    mode: CalculationMode;
    lastAnswer: number;
    storedValue: number;
    historyLength: number;
}

export interface ApiResponse {
    result: number;
    error?: string;
}

export interface TestingInterface {
    getCurrentState(): CalculatorState;
    getLogger(): any; // Will be properly typed when logger is imported
    getLogs(): LogEntry[];
    clearLogs(): void;
    exportLogs(): string;
    testCalculation(expression: string, expectedResult: number, mode?: CalculationMode): Promise<TestResult>;
    runTestSuite(tests: TestSuite[]): Promise<TestSummary>;
    benchmarkCalculation(expression: string, iterations?: number, mode?: CalculationMode): Promise<BenchmarkResult>;
    simulateUserInput(inputs: (string | SimulationAction)[], delay?: number): Promise<SimulationResult>;
    runBasicTests(): Promise<TestSummary>;
    runPerformanceTests(): Promise<BenchmarkResult[]>;
}

// Global window interface extensions
declare global {
    interface Window {
        insertNumber: (num: string) => void;
        insertOperator: (op: string) => void;
        insertSymbol: (symbol: string) => void;
        insertFunction: (func: string) => void;
        insertVariable: (variable: string) => void;
        insertAns: () => void;
        clearAll: () => void;
        clearEntry: () => void;
        storeValue: () => void;
        calculateResult: () => void;
        calculator: any; // Will be properly typed when calculator is imported
        calcTest: () => TestingInterface;
        calcLogger: any; // Will be properly typed when logger is imported
        runBasicTests: () => Promise<TestSummary>;
        runPerformanceTests: () => Promise<BenchmarkResult[]>;
        runSimulationTest: () => Promise<SimulationResult>;
        MathJax?: any;
    }
}