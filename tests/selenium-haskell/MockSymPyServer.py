#!/usr/bin/env python3
"""
🔬 Mock SymPy Server for Mathematical Test Validation
Provides HTTP API compatible with GhcCalc's expected endpoints
"""

import json
import logging
from http.server import HTTPServer, BaseHTTPRequestHandler
import sympy as sp
from urllib.parse import urlparse, parse_qs
import threading
import time
import sys

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class MockSymPyHandler(BaseHTTPRequestHandler):
    """HTTP handler that provides SymPy evaluation endpoints"""
    
    def do_OPTIONS(self):
        """Handle CORS preflight requests"""
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type, Accept')
        self.end_headers()
    
    def do_GET(self):
        """Handle GET requests"""
        parsed_path = urlparse(self.path)
        
        if parsed_path.path == '/':
            self.serve_status_page()
        elif parsed_path.path == '/status':
            self.serve_json_response({'status': 'ok', 'server': 'Mock SymPy Server'})
        else:
            self.send_error(404, 'Not Found')
    
    def do_POST(self):
        """Handle POST requests for mathematical evaluation"""
        parsed_path = urlparse(self.path)
        
        try:
            # Read request body
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            request_json = json.loads(post_data.decode('utf-8'))
            
            logger.info(f"POST {parsed_path.path} - Request: {request_json}")
            
            if parsed_path.path == '/api/sympy/eval':
                self.handle_sympy_eval(request_json)
            elif parsed_path.path == '/api/sympy/calculate':
                self.handle_sympy_calculate(request_json)
            elif parsed_path.path.startswith('/api/sympy/session'):
                self.handle_session_request(request_json)
            else:
                self.send_error(404, 'Endpoint not found')
                
        except Exception as e:
            logger.error(f"Error processing POST request: {e}")
            self.serve_error_response(str(e))
    
    def handle_sympy_eval(self, request_json):
        """Handle SymPy evaluation requests"""
        try:
            code = request_json.get('code', '')
            expression = request_json.get('expression', code)  # Support both field names
            
            if not expression:
                raise ValueError("No expression provided")
            
            # Evaluate using SymPy
            logger.info(f"Evaluating: {expression}")
            
            # Parse and evaluate the mathematical expression
            try:
                # Handle common calculator input formats
                expr_str = expression.replace('^', '**')  # Convert ^ to **
                
                # Evaluate the expression with SymPy
                result = sp.sympify(expr_str)
                evaluated = result.evalf()
                
                # Convert to string format
                result_str = str(evaluated)
                latex_str = sp.latex(result)
                
                response = {
                    'success': True,
                    'result': result_str,
                    'latex': latex_str,
                    'output': f"Calculated: {expression} = {result_str}",
                    'error': None,
                    'session_id': request_json.get('session_id', 'mock-session-123')
                }
                
                logger.info(f"Success: {expression} = {result_str}")
                self.serve_json_response(response)
                
            except Exception as eval_error:
                logger.error(f"SymPy evaluation error: {eval_error}")
                response = {
                    'success': False,
                    'result': None,
                    'latex': None,
                    'output': None,
                    'error': str(eval_error),
                    'session_id': request_json.get('session_id', 'mock-session-123')
                }
                self.serve_json_response(response)
                
        except Exception as e:
            logger.error(f"Error in handle_sympy_eval: {e}")
            self.serve_error_response(str(e))
    
    def handle_sympy_calculate(self, request_json):
        """Handle alternative calculate endpoint"""
        # Redirect to the main eval handler
        self.handle_sympy_eval(request_json)
    
    def handle_session_request(self, request_json):
        """Handle session management requests"""
        response = {
            'session_id': 'mock-session-123',
            'status': 'ok',
            'message': 'Mock session created'
        }
        self.serve_json_response(response)
    
    def serve_status_page(self):
        """Serve a simple status HTML page"""
        html_content = """
        <!DOCTYPE html>
        <html>
        <head><title>Mock SymPy Server</title></head>
        <body>
            <h1>🔬 Mock SymPy Server for Mathematical Testing</h1>
            <p>Status: <strong>Running</strong></p>
            <p>Endpoints:</p>
            <ul>
                <li>POST /api/sympy/eval - SymPy evaluation</li>
                <li>POST /api/sympy/calculate - Alternative calculate endpoint</li>
                <li>GET /status - Server status</li>
            </ul>
        </body>
        </html>
        """
        
        self.send_response(200)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(html_content.encode('utf-8'))
    
    def serve_json_response(self, data):
        """Send JSON response with proper headers"""
        json_data = json.dumps(data, indent=2)
        
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(json_data.encode('utf-8'))
    
    def serve_error_response(self, error_message):
        """Send error response"""
        response = {
            'success': False,
            'error': error_message,
            'result': None
        }
        
        self.send_response(500)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(json.dumps(response).encode('utf-8'))
    
    def log_message(self, format, *args):
        """Override to use proper logging"""
        logger.info(f"{self.address_string()} - {format % args}")

def run_mock_server(port=8080):
    """Start the mock server"""
    server_address = ('', port)
    httpd = HTTPServer(server_address, MockSymPyHandler)
    
    logger.info(f"🚀 Mock SymPy Server starting on port {port}")
    logger.info(f"📡 Server URL: http://localhost:{port}")
    logger.info(f"🔬 API Endpoint: http://localhost:{port}/api/sympy/eval")
    
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        logger.info("🛑 Server shutting down...")
        httpd.shutdown()

if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
    run_mock_server(port)