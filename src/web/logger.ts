// GhcCalc Logger Module
// ============================================================================

import { LogLevel, LogEntry } from './types.js';

export class CalculatorLogger {
    private readonly enableConsole: boolean = true;
    private readonly enableUI: boolean = true;
    private logBuffer: LogEntry[] = [];
    private readonly maxBufferSize: number = 1000;

    constructor() {
        this.setupLogDisplay();
    }

    private setupLogDisplay(): void {
        // Create collapsible log panel for debugging
        if (!document.getElementById('debug-log-panel')) {
            const logPanel = document.createElement('div');
            logPanel.id = 'debug-log-panel';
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
            `;
            
            const logHeader = document.createElement('div');
            logHeader.innerHTML = '🔍 Debug Log (Click to toggle)';
            logHeader.style.cssText = `
                background: #333;
                padding: 3px;
                margin: -5px -5px 5px -5px;
                cursor: pointer;
                border-bottom: 1px solid #555;
            `;
            
            const logContent = document.createElement('pre');
            logContent.id = 'debug-log-content';
            logContent.style.cssText = 'margin: 0; white-space: pre-wrap; font-size: 9px;';
            
            logHeader.onclick = () => {
                logPanel.style.display = logPanel.style.display === 'none' ? 'block' : 'none';
            };
            
            logPanel.appendChild(logHeader);
            logPanel.appendChild(logContent);
            document.body.appendChild(logPanel);
            
            // Toggle with Ctrl+Shift+L
            document.addEventListener('keydown', (e: KeyboardEvent) => {
                if (e.ctrlKey && e.shiftKey && e.key === 'L') {
                    logPanel.style.display = logPanel.style.display === 'none' ? 'block' : 'none';
                }
            });
        }
    }

    private getCurrentTimestamp(): string {
        const now = new Date();
        return now.toTimeString().split(' ')[0] + '.' + now.getMilliseconds().toString().padStart(3, '0');
    }

    private log(level: LogLevel, message: string, data: any = null): void {
        const timestamp = this.getCurrentTimestamp();
        const logEntry: LogEntry = {
            timestamp,
            level,
            message,
            data,
            stack: new Error().stack
        };

        // Add to buffer
        this.logBuffer.push(logEntry);
        if (this.logBuffer.length > this.maxBufferSize) {
            this.logBuffer.shift();
        }

        // Format for display
        const formattedMessage = `[${timestamp}] ${level}: ${message}`;
        const fullMessage = data ? `${formattedMessage} ${JSON.stringify(data)}` : formattedMessage;

        // Console output
        if (this.enableConsole) {
            switch (level) {
                case 'ERROR': console.error(fullMessage); break;
                case 'WARN': console.warn(fullMessage); break;
                case 'INFO': console.info(fullMessage); break;
                case 'DEBUG': console.debug(fullMessage); break;
                case 'TRACE': console.log(fullMessage); break;
            }
        }

        // UI output
        if (this.enableUI) {
            const logContent = document.getElementById('debug-log-content');
            if (logContent) {
                logContent.textContent += fullMessage + '\n';
                logContent.scrollTop = logContent.scrollHeight;
            }
        }
    }

    trace(message: string, data: any = null): void { this.log('TRACE', message, data); }
    debug(message: string, data: any = null): void { this.log('DEBUG', message, data); }
    info(message: string, data: any = null): void { this.log('INFO', message, data); }
    warn(message: string, data: any = null): void { this.log('WARN', message, data); }
    error(message: string, data: any = null): void { this.log('ERROR', message, data); }

    // Testing integration
    getLogBuffer(): LogEntry[] { return this.logBuffer; }
    clearLogBuffer(): void { this.logBuffer = []; }
    exportLogs(): string { return JSON.stringify(this.logBuffer, null, 2); }
}