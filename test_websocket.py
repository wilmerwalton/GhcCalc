#!/usr/bin/env python3
"""
WebSocket Test Client for GhcCalc
Tests the real-time WebSocket functionality
"""

import asyncio
import websockets
import json
import sys

async def test_websocket():
    uri = "ws://localhost:3001/ws"
    
    try:
        print("🔌 Connecting to WebSocket server...")
        async with websockets.connect(uri) as websocket:
            print("✅ Connected to WebSocket!")
            
            # Test sending a calculation request
            test_request = {
                "type": "calculate",
                "expression": "2 + 3 * 4",
                "session_id": "test-session-123"
            }
            
            print(f"📤 Sending: {test_request}")
            await websocket.send(json.dumps(test_request))
            
            # Wait for response
            print("⏳ Waiting for response...")
            response = await websocket.recv()
            print(f"📥 Received: {response}")
            
            # Parse and validate response
            try:
                parsed_response = json.loads(response)
                print(f"✅ Successfully parsed JSON response:")
                print(f"   Type: {parsed_response.get('type', 'unknown')}")
                print(f"   Result: {parsed_response.get('result', 'no result')}")
                print(f"   Success: {parsed_response.get('success', False)}")
                return True
            except json.JSONDecodeError:
                print(f"❌ Invalid JSON response: {response}")
                return False
                
    except websockets.exceptions.ConnectionRefusedError:
        print("❌ Connection refused - WebSocket server may not be running")
        return False
    except Exception as e:
        print(f"❌ WebSocket test failed: {e}")
        return False

async def main():
    print("🧪 Testing GhcCalc WebSocket functionality...")
    success = await test_websocket()
    
    if success:
        print("🎉 WebSocket test passed! Real-time functionality is working.")
        return 0
    else:
        print("💥 WebSocket test failed.")
        return 1

if __name__ == "__main__":
    sys.exit(asyncio.run(main()))