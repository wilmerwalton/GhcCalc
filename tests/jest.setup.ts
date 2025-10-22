// Jest setup for integration tests
import 'jest-extended'

// Global test configuration
beforeAll(async () => {
  // Setup test environment
  console.log('🚀 Setting up Jest integration test environment...')
})

afterAll(async () => {
  // Cleanup after tests
  console.log('🧹 Cleaning up Jest integration test environment...')
})

// Custom matchers for mathematical testing
expect.extend({
  toBeCloseTo(received: number, expected: number, precision = 5) {
    const pass = Math.abs(received - expected) < Math.pow(10, -precision)
    
    if (pass) {
      return {
        message: () => `expected ${received} not to be close to ${expected}`,
        pass: true,
      }
    } else {
      return {
        message: () => `expected ${received} to be close to ${expected}`,
        pass: false,
      }
    }
  },
})

// Mock console methods in tests
global.console = {
  ...console,
  log: jest.fn(),
  debug: jest.fn(),
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
}