// Foreign Function Interface Implementation  
// JavaScript side of the PureScript FFI bridge

// ============================================================================
// DOM MANIPULATION FUNCTIONS
// ============================================================================

export const getElementById = (id) => () => {
    const element = document.getElementById(id);
    return element ? { value0: element } : null;
};

export const getElementByTestId = (testId) => () => {
    const element = document.querySelector(`[data-testid="${testId}"]`);
    return element ? { value0: element } : null;
};

export const setTextContent = (element) => (text) => () => {
    if (element && element.textContent !== undefined) {
        element.textContent = text;
    }
};

export const getTextContent = (element) => () => {
    return element ? (element.textContent || '') : '';
};

export const addEventListener = (eventType) => (handler) => (element) => () => {
    if (element && typeof element.addEventListener === 'function') {
        element.addEventListener(eventType, () => handler());
    }
};

// ============================================================================
// HTTP API FUNCTIONS
// ============================================================================

export const httpPost = (url) => (payload) => (callback) => () => {
    fetch(url, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: payload
    })
    .then(response => callback(response)())
    .catch(error => {
        console.error('HTTP Request failed:', error);
        callback({ error: error.message })();
    });
};

export const parseJSONResponse = (response) => () => {
    if (response.error) {
        return JSON.stringify({ error: response.error });
    }
    
    return response.json().then(data => JSON.stringify(data));
};

// ============================================================================
// LOGGING AND DEBUGGING
// ============================================================================

export const consoleLog = (message) => () => {
    console.log('[PureScript]', message);
};

export const consoleError = (message) => () => {
    console.error('[PureScript Error]', message);
};

export const getCurrentTimestamp = () => {
    return new Date().toISOString();
};

// ============================================================================
// MATHEMATICAL EVALUATION
// ============================================================================

export const evaluateMathJS = (expression) => () => {
    try {
        // Simple evaluation using JavaScript's eval (for basic expressions)
        // In production, you'd want a proper math parser like math.js
        const result = eval(expression.replace(/\^/g, '**')); // Convert ^ to **
        return String(result);
    } catch (error) {
        return `Error: ${error.message}`;
    }
};