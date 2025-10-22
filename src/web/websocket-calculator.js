// WebSocket Calculator Extension
// This extends the existing TI84Calculator with WebSocket functionality

class WebSocketCalculator extends TI84Calculator {
    constructor(logger) {
        super(logger);
        this.websocket = null;
        this.sessionId = null;
        this.messageId = 0;
        this.pendingRequests = new Map();
        this.initWebSocket();
    }

    initWebSocket() {
        try {
            const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
            const wsUrl = `${protocol}//${window.location.host}/ws/calculator`;
            
            this.websocket = new WebSocket(wsUrl);
            
            this.websocket.onopen = () => {
                this.logger.info('WebSocket connected', { url: wsUrl });
                this.createSession();
            };
            
            this.websocket.onmessage = (event) => {
                this.handleWebSocketMessage(JSON.parse(event.data));
            };
            
            this.websocket.onclose = () => {
                this.logger.warn('WebSocket disconnected, falling back to HTTP');
                this.websocket = null;
            };
            
            this.websocket.onerror = (error) => {
                this.logger.error('WebSocket error', { error: error.toString() });
            };
            
        } catch (error) {
            this.logger.error('Failed to initialize WebSocket', { error: error.message });
        }
    }

    createSession() {
        if (!this.websocket) return;
        
        const msgId = this.generateMessageId();
        const message = {
            type: 'session_new',
            id: msgId
        };
        
        this.websocket.send(JSON.stringify(message));
        this.logger.debug('Session creation requested', { messageId: msgId });
    }

    generateMessageId() {
        return `calc_${Date.now()}_${++this.messageId}`;
    }

    handleWebSocketMessage(message) {
        this.logger.trace('WebSocket message received', { message });
        
        switch (message.type) {
            case 'result':
                this.handleCalculationResult(message);
                break;
            case 'progress':
                this.handleProgressUpdate(message);
                break;
            case 'error':
                this.handleWebSocketError(message);
                break;
            default:
                this.logger.warn('Unknown WebSocket message type', { type: message.type });
        }
    }

    handleCalculationResult(message) {
        if (message.id && this.pendingRequests.has(message.id)) {
            const request = this.pendingRequests.get(message.id);
            this.pendingRequests.delete(message.id);
            
            if (message.success) {
                const result = message.result || message.latex;
                this.lastAnswer = parseFloat(result) || 0;
                this.updateResultDisplay(result);
                this.updateLatexDisplay(message.latex || `= ${result}`);
                
                this.history.push({
                    expression: request.expression,
                    result: result,
                    timestamp: new Date().toISOString(),
                    duration: Date.now() - request.startTime
                });
                
                this.logger.info('WebSocket calculation successful', {
                    expression: request.expression,
                    result: result,
                    sessionId: message.session_id
                });
                
                if (message.session_id) {
                    this.sessionId = message.session_id;
                }
                
            } else {
                const error = message.error || 'Calculation failed';
                this.updateResultDisplay(`Error: ${error}`);
                this.updateLatexDisplay(`Error: ${error}`);
                this.logger.error('WebSocket calculation failed', { error });
            }
        }
    }

    handleProgressUpdate(message) {
        // Update progress bar or status indicator
        if (message.progress !== undefined) {
            this.updateLatexDisplay(`Processing... ${message.progress}%`);
            this.logger.debug('Calculation progress', { 
                progress: message.progress, 
                message: message.message 
            });
        }
    }

    handleWebSocketError(message) {
        this.logger.error('WebSocket error message', { error: message.error });
        this.updateResultDisplay(`Error: ${message.error}`);
        this.updateLatexDisplay(`Error: ${message.error}`);
    }

    // Override the calculateResult method to use WebSocket when available
    async calculateResult() {
        const expression = this.display?.textContent?.trim() || '';
        this.logger.trace('calculateResult: Entry point (WebSocket)', { expression, mode: this.currentMode });
        
        if (!expression || expression === '0') {
            this.logger.warn('calculateResult: Empty or zero expression, skipping calculation');
            return;
        }

        // Use WebSocket if available, otherwise fall back to HTTP
        if (this.websocket && this.websocket.readyState === WebSocket.OPEN) {
            this.calculateViaWebSocket(expression);
        } else {
            // Fall back to parent HTTP method
            return super.calculateResult();
        }
    }

    calculateViaWebSocket(expression) {
        const msgId = this.generateMessageId();
        const startTime = Date.now();
        
        // Store request info for response handling
        this.pendingRequests.set(msgId, { expression, startTime });
        
        const message = {
            type: 'sympy_eval',
            id: msgId,
            code: expression,
            session_id: this.sessionId,
            output_format: 'latex'
        };
        
        this.websocket.send(JSON.stringify(message));
        this.logger.debug('WebSocket calculation request sent', { 
            messageId: msgId, 
            expression, 
            sessionId: this.sessionId 
        });
        
        // Show immediate feedback
        this.updateLatexDisplay('Calculating...');
    }

    // Enhanced Python calculation with WebSocket
    async calculatePython(expression) {
        if (this.websocket && this.websocket.readyState === WebSocket.OPEN) {
            this.calculateViaWebSocket(expression);
            return; // WebSocket is async, result will come via message
        } else {
            // Fall back to HTTP
            return super.calculatePython(expression);
        }
    }

    // Connection status check
    isWebSocketConnected() {
        return this.websocket && this.websocket.readyState === WebSocket.OPEN;
    }

    // Get connection info for debugging
    getConnectionInfo() {
        return {
            websocketConnected: this.isWebSocketConnected(),
            sessionId: this.sessionId,
            pendingRequests: this.pendingRequests.size,
            websocketState: this.websocket?.readyState || 'not_initialized'
        };
    }

    // Override testing interface to include WebSocket info
    getTestingInterface() {
        const baseInterface = super.getTestingInterface();
        
        return {
            ...baseInterface,
            
            // WebSocket-specific testing methods
            getConnectionInfo: () => this.getConnectionInfo(),
            reconnectWebSocket: () => this.initWebSocket(),
            testWebSocketCalculation: async (expression) => {
                if (!this.isWebSocketConnected()) {
                    throw new Error('WebSocket not connected');
                }
                
                this.display.textContent = expression;
                this.calculateViaWebSocket(expression);
                
                // Wait for result (with timeout)
                return new Promise((resolve, reject) => {
                    const timeout = setTimeout(() => {
                        reject(new Error('WebSocket calculation timeout'));
                    }, 10000);
                    
                    const originalHandler = this.handleCalculationResult.bind(this);
                    this.handleCalculationResult = (message) => {
                        clearTimeout(timeout);
                        this.handleCalculationResult = originalHandler;
                        originalHandler(message);
                        resolve(message.success ? message.result : message.error);
                    };
                });
            }
        };
    }
}

// Override the global calculator initialization to use WebSocket version
document.addEventListener('DOMContentLoaded', () => {
    // Check if calculator already exists (from base JavaScript)
    if (window.calculator) {
        // Extend existing calculator with WebSocket functionality
        const originalCalculator = window.calculator;
        window.calculator = new WebSocketCalculator(window.calculatorLogger || originalCalculator.logger);
        
        // Copy any state from original calculator
        if (originalCalculator.history) {
            window.calculator.history = originalCalculator.history;
        }
    } else {
        // Create new WebSocket calculator
        window.calculator = new WebSocketCalculator(window.calculatorLogger);
    }
    
    // Update global testing interface
    window.calcTest = () => window.calculator.getTestingInterface();
    
    console.log('WebSocket Calculator initialized', window.calculator.getConnectionInfo());
});