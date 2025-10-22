// Test setup for Vitest
import { expect } from 'vitest'

// Extend Vitest's expect with additional matchers
declare global {
  namespace Vi {
    interface Assertion<T = any> {
      toBeValidMathExpression(): T
      toHaveCalculationResult(expected: number): T
    }
  }
}

// Custom matchers for mathematical testing
expect.extend({
  toBeValidMathExpression(received: string) {
    const isValid = /^[\d+\-*/().\sx^a-zA-Z]+$/.test(received)
    
    if (isValid) {
      return {
        message: () => `expected ${received} not to be a valid math expression`,
        pass: true,
      }
    } else {
      return {
        message: () => `expected ${received} to be a valid math expression`,
        pass: false,
      }
    }
  },

  toHaveCalculationResult(received: any, expected: number) {
    const result = received?.result ?? received
    const pass = Math.abs(result - expected) < 1e-10
    
    if (pass) {
      return {
        message: () => `expected ${result} not to equal ${expected}`,
        pass: true,
      }
    } else {
      return {
        message: () => `expected ${result} to equal ${expected}`,
        pass: false,
      }
    }
  },
})

// Cleanup after each test
// No cleanup needed for mathematical expression tests