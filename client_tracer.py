#!/usr/bin/env python3
"""
🔍 Client-Side TypeScript Execution Tracer

This script simulates the Selenium tests by making HTTP requests to the GhcCalc server
and analyzing the TypeScript module loading and execution patterns.
"""

import requests
import json
import time
from typing import Dict, Any, List

class ClientExecutionTracer:
    def __init__(self, base_url: str = "http://localhost:8080"):
        self.base_url = base_url
        self.session = requests.Session()
        
    def trace_page_load(self) -> Dict[str, Any]:
        """Trace the initial page load to analyze TypeScript module loading"""
        print("🚀 Tracing initial page load and TypeScript module loading...")
        
        try:
            response = self.session.get(self.base_url)
            response.raise_for_status()
            
            html_content = response.text
            
            # Analyze TypeScript modules in the HTML
            print(f"📄 HTML Response Size: {len(html_content)} characters")
            
            # Look for TypeScript modules
            ts_modules = []
            if "calculator-core.js" in html_content:
                ts_modules.append("calculator-core.js")
            if "types.js" in html_content:
                ts_modules.append("types.js") 
            if "logger.js" in html_content:
                ts_modules.append("logger.js")
            if "evaluator.js" in html_content:
                ts_modules.append("evaluator.js")
            if "testing.js" in html_content:
                ts_modules.append("testing.js")
            if "calculator.js" in html_content:
                ts_modules.append("calculator.js")
                
            print(f"🎯 TypeScript Modules Found: {ts_modules}")
            
            # Look for TI-84 buttons
            button_count = html_content.count('data-key=')
            print(f"🔢 TI-84 Buttons Found: {button_count}")
            
            # Look for MathJax
            has_mathjax = "MathJax" in html_content
            print(f"📐 MathJax Integration: {'✅' if has_mathjax else '❌'}")
            
            return {
                "status": "success",
                "html_size": len(html_content),
                "typescript_modules": ts_modules,
                "button_count": button_count,
                "has_mathjax": has_mathjax,
                "content_preview": html_content[:500] + "..." if len(html_content) > 500 else html_content
            }
            
        except requests.RequestException as e:
            print(f"❌ Error tracing page load: {e}")
            return {"status": "error", "error": str(e)}
    
    def trace_calculation(self, expression: str) -> Dict[str, Any]:
        """Trace a calculation request to analyze client-server interaction"""
        print(f"🧮 Tracing calculation: '{expression}'")
        
        try:
            # Try different potential endpoints
            endpoints = [
                f"{self.base_url}/calculate",
                f"{self.base_url}/api/calculate", 
                f"{self.base_url}/eval"
            ]
            
            for endpoint in endpoints:
                try:
                    payload = {"expression": expression}
                    response = self.session.post(endpoint, json=payload)
                    
                    if response.status_code == 200:
                        result = response.json()
                        print(f"✅ Calculation successful via {endpoint}")
                        print(f"📊 Response: {result}")
                        return {
                            "status": "success",
                            "endpoint": endpoint,
                            "expression": expression,
                            "result": result,
                            "response_time": response.elapsed.total_seconds()
                        }
                        
                except requests.RequestException:
                    continue
                    
            print("❌ No working calculation endpoint found")
            return {"status": "error", "error": "No working calculation endpoint"}
            
        except Exception as e:
            print(f"❌ Error tracing calculation: {e}")
            return {"status": "error", "error": str(e)}
    
    def trace_button_interaction(self, button_key: str) -> Dict[str, Any]:
        """Trace a button interaction to understand client-side event handling"""
        print(f"🔘 Tracing button interaction: '{button_key}'")
        
        try:
            # Try button endpoint
            endpoint = f"{self.base_url}/button"
            payload = {"key": button_key}
            
            response = self.session.post(endpoint, json=payload)
            
            if response.status_code == 200:
                result = response.json()
                print(f"✅ Button interaction successful")
                print(f"📊 Response: {result}")
                return {
                    "status": "success",
                    "button_key": button_key,
                    "result": result,
                    "response_time": response.elapsed.total_seconds()
                }
            else:
                print(f"❌ Button endpoint returned {response.status_code}")
                return {"status": "error", "error": f"HTTP {response.status_code}"}
                
        except requests.RequestException as e:
            print(f"❌ Error tracing button interaction: {e}")
            return {"status": "error", "error": str(e)}

def main():
    print("🔍 GhcCalc Client-Side TypeScript Execution Tracer")
    print("=" * 60)
    
    tracer = ClientExecutionTracer()
    
    # Test 1: Trace page load and TypeScript module loading
    print("\n📋 Test 1: Page Load and Module Analysis")
    print("-" * 40)
    page_result = tracer.trace_page_load()
    
    if page_result["status"] == "success":
        print(f"✅ Page load successful")
        print(f"📦 Content preview:\n{page_result['content_preview']}")
    else:
        print(f"❌ Page load failed: {page_result.get('error', 'Unknown error')}")
        return
    
    # Test 2: Trace mathematical calculations
    print("\n📋 Test 2: Mathematical Calculation Tracing")
    print("-" * 40)
    
    test_expressions = [
        "2+3",
        "sin(0.5)",
        "log(10)",
        "sqrt(16)",
        "(2+3)*4"
    ]
    
    for expr in test_expressions:
        calc_result = tracer.trace_calculation(expr)
        time.sleep(0.1)  # Small delay between requests
    
    # Test 3: Trace button interactions  
    print("\n📋 Test 3: Button Interaction Tracing")
    print("-" * 40)
    
    test_buttons = ["2", "+", "3", "=", "clear", "sin", "log"]
    
    for button in test_buttons:
        button_result = tracer.trace_button_interaction(button)
        time.sleep(0.1)  # Small delay between requests
    
    print("\n🎯 Client-side TypeScript execution tracing completed!")
    print("📊 Check the traces above to understand module loading and execution patterns")

if __name__ == "__main__":
    main()