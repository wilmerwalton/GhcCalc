import { ExpressionParser } from '../../../src/expression-parser'

describe('Calculator Workflow Integration', () => {
  it('should handle complete calculation workflows', () => {
    // Test a complete calculator workflow
    const expression1 = ExpressionParser.parse('2 + 3')
    const result1 = ExpressionParser.evaluate(expression1)
    expect(result1).toBe(5)

    // Chain calculations using previous results
    const expression2 = ExpressionParser.parse('x * 4')
    const result2 = ExpressionParser.evaluate(expression2, { x: result1 })
    expect(result2).toBe(20)

    // Complex expression combining multiple operations
    const expression3 = ExpressionParser.parse('sin(x) + cos(y)')
    const result3 = ExpressionParser.evaluate(expression3, { x: 0, y: 0 })
    expect(Math.abs(result3 - 1)).toBeLessThan(0.001) // sin(0) + cos(0) = 0 + 1 = 1
  })

  it('should handle error recovery in workflows', () => {
    // Test error handling in calculator workflows
    expect(() => {
      const expression = ExpressionParser.parse('invalid expression $$')
    }).toThrow()

    // Test undefined variable handling
    const expression = ExpressionParser.parse('x + y')
    expect(() => {
      ExpressionParser.evaluate(expression, { x: 5 }) // y is undefined
    }).toThrow()
  })

  it('should handle mathematical consistency across operations', () => {
    // Test that operations maintain mathematical properties
    const a = 3, b = 4, c = 5

    // Commutativity: a + b = b + a
    const expr1 = ExpressionParser.parse('a + b')
    const expr2 = ExpressionParser.parse('b + a')
    const result1 = ExpressionParser.evaluate(expr1, { a, b, c })
    const result2 = ExpressionParser.evaluate(expr2, { a, b, c })
    expect(result1).toBe(result2)

    // Multiplication: a * b = b * a
    const expr3 = ExpressionParser.parse('a * b')
    const expr4 = ExpressionParser.parse('b * a')
    const result3 = ExpressionParser.evaluate(expr3, { a, b, c })
    const result4 = ExpressionParser.evaluate(expr4, { a, b, c })
    expect(result3).toBe(result4)
  })
})