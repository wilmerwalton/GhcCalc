import { describe, it, expect } from 'vitest'
import { ExpressionParser, type MathExpression } from '../../../src/expression-parser'

describe('ExpressionParser', () => {
  describe('Basic Parsing', () => {
    it('should parse simple numbers correctly', () => {
      const expr = ExpressionParser.parse('42')
      expect(expr).toEqual({
        type: 'number',
        value: 42
      })
    })

    it('should parse decimal numbers correctly', () => {
      const expr = ExpressionParser.parse('3.14159')
      expect(expr).toEqual({
        type: 'number',
        value: 3.14159
      })
    })

    it('should parse negative numbers correctly', () => {
      const expr = ExpressionParser.parse('-5')
      expect(expr).toEqual({
        type: 'number',
        value: -5
      })
    })

    it('should parse variables correctly', () => {
      const expr = ExpressionParser.parse('x')
      expect(expr).toEqual({
        type: 'variable',
        name: 'x'
      })
    })
  })

  describe('Mathematical Operations', () => {
    it('should parse addition correctly', () => {
      const expr = ExpressionParser.parse('2 + 3')
      expect(expr.type).toBe('binary')
      expect(expr.operator).toBe('+')
    })

    it('should parse multiplication correctly', () => {
      const expr = ExpressionParser.parse('4 * 5')
      expect(expr.type).toBe('binary')
      expect(expr.operator).toBe('*')
    })

    it('should handle division correctly', () => {
      const expr = ExpressionParser.parse('8 / 2')
      expect(expr.type).toBe('binary')
      expect(expr.operator).toBe('/')
    })
  })

  describe('Expression Evaluation', () => {
    it('should evaluate simple arithmetic correctly', () => {
      const expr = ExpressionParser.parse('2 + 3')
      const result = ExpressionParser.evaluate(expr)
      expect(result).toHaveCalculationResult(5)
    })

    it('should evaluate multiplication correctly', () => {
      const expr = ExpressionParser.parse('4 * 5')
      const result = ExpressionParser.evaluate(expr)
      expect(result).toHaveCalculationResult(20)
    })

    it('should handle variable substitution', () => {
      const expr = ExpressionParser.parse('x + 1')
      const result = ExpressionParser.evaluate(expr, { x: 5 })
      expect(result).toHaveCalculationResult(6)
    })

    it('should throw error for undefined variables', () => {
      const expr = ExpressionParser.parse('y')
      expect(() => ExpressionParser.evaluate(expr)).toThrow('Undefined variable: y')
    })

    it('should handle division by zero gracefully', () => {
      const expr = ExpressionParser.parse('1 / 0')
      expect(() => ExpressionParser.evaluate(expr)).toThrow('Division by zero')
    })
  })

  describe('Function Calls', () => {
    it('should parse trigonometric functions', () => {
      const expr = ExpressionParser.parse('sin(x)')
      expect(expr.type).toBe('function')
      expect(expr.functionName).toBe('sin')
    })

    it('should evaluate math functions correctly', () => {
      const expr = ExpressionParser.parse('sin(0)')
      const result = ExpressionParser.evaluate(expr)
      expect(result).toHaveCalculationResult(0)
    })

    it('should handle square root function', () => {
      const expr = ExpressionParser.parse('sqrt(9)')
      const result = ExpressionParser.evaluate(expr)
      expect(result).toHaveCalculationResult(3)
    })
  })

  describe('String Representation', () => {
    it('should convert expressions back to strings', () => {
      const expr: MathExpression = {
        type: 'binary',
        operator: '+',
        operands: [
          { type: 'number', value: 2 },
          { type: 'number', value: 3 }
        ]
      }
      const str = ExpressionParser.toString(expr)
      expect(str).toBe('(2 + 3)')
    })

    it('should handle function string representation', () => {
      const expr: MathExpression = {
        type: 'function',
        functionName: 'sin',
        arguments: [{ type: 'variable', name: 'x' }]
      }
      const str = ExpressionParser.toString(expr)
      expect(str).toBe('sin(x)')
    })
  })

  describe('Error Handling', () => {
    it('should throw error for invalid expressions', () => {
      expect(() => ExpressionParser.parse('+ + +')).toThrow('Unable to parse expression')
    })

    it('should throw error for unknown functions', () => {
      const expr = ExpressionParser.parse('unknownFunc(1)')
      expect(() => ExpressionParser.evaluate(expr)).toThrow('Unknown function: unknownFunc')
    })
  })
})