/**
 * Mathematical Expression Parser - TypeScript Implementation
 * 
 * Provides client-side mathematical expression parsing and evaluation
 * to complement the Haskell backend implementation.
 */

export interface MathExpression {
  readonly type: 'number' | 'variable' | 'binary' | 'unary' | 'function'
  readonly value?: number
  readonly name?: string
  readonly operator?: string
  readonly operands?: MathExpression[]
  readonly functionName?: string
  readonly arguments?: MathExpression[]
}

export class ExpressionParser {
  /**
   * Parse a mathematical expression string into an AST
   */
  static parse(expression: string): MathExpression {
    const trimmed = expression.trim()
    
    // Handle numbers
    const numberMatch = trimmed.match(/^-?\d+(\.\d+)?$/)
    if (numberMatch) {
      return {
        type: 'number',
        value: parseFloat(numberMatch[0])
      }
    }
    
    // Handle variables
    const variableMatch = trimmed.match(/^[a-zA-Z][a-zA-Z0-9]*$/)
    if (variableMatch) {
      return {
        type: 'variable',
        name: variableMatch[0]
      }
    }
    
    // Handle simple binary operations
    const binaryMatch = trimmed.match(/^(.+)\s*([+\-*/^])\s*(.+)$/)
    if (binaryMatch) {
      return {
        type: 'binary',
        operator: binaryMatch[2],
        operands: [
          ExpressionParser.parse(binaryMatch[1]),
          ExpressionParser.parse(binaryMatch[3])
        ]
      }
    }
    
    // Handle function calls
    const functionMatch = trimmed.match(/^([a-zA-Z]+)\((.+)\)$/)
    if (functionMatch) {
      const args = functionMatch[2].split(',').map(arg => 
        ExpressionParser.parse(arg.trim())
      )
      return {
        type: 'function',
        functionName: functionMatch[1],
        arguments: args
      }
    }
    
    throw new Error(`Unable to parse expression: ${expression}`)
  }

  /**
   * Evaluate a parsed expression with variable substitutions
   */
  static evaluate(
    expr: MathExpression, 
    variables: Record<string, number> = {}
  ): number {
    switch (expr.type) {
      case 'number':
        return expr.value!
      
      case 'variable':
        if (expr.name! in variables) {
          return variables[expr.name!]
        }
        throw new Error(`Undefined variable: ${expr.name}`)
      
      case 'binary':
        const left = ExpressionParser.evaluate(expr.operands![0], variables)
        const right = ExpressionParser.evaluate(expr.operands![1], variables)
        
        switch (expr.operator) {
          case '+': return left + right
          case '-': return left - right
          case '*': return left * right
          case '/': 
            if (right === 0) throw new Error('Division by zero')
            return left / right
          case '^': return Math.pow(left, right)
          default: throw new Error(`Unknown operator: ${expr.operator}`)
        }
      
      case 'function':
        const args = expr.arguments!.map(arg => 
          ExpressionParser.evaluate(arg, variables)
        )
        
        switch (expr.functionName) {
          case 'sin': return Math.sin(args[0])
          case 'cos': return Math.cos(args[0])
          case 'tan': return Math.tan(args[0])
          case 'log': return Math.log(args[0])
          case 'sqrt': return Math.sqrt(args[0])
          case 'abs': return Math.abs(args[0])
          case 'pow': return Math.pow(args[0], args[1])
          default: throw new Error(`Unknown function: ${expr.functionName}`)
        }
      
      default:
        throw new Error(`Unknown expression type: ${(expr as any).type}`)
    }
  }

  /**
   * Convert expression back to string representation
   */
  static toString(expr: MathExpression): string {
    switch (expr.type) {
      case 'number':
        return expr.value!.toString()
      
      case 'variable':
        return expr.name!
      
      case 'binary':
        const left = ExpressionParser.toString(expr.operands![0])
        const right = ExpressionParser.toString(expr.operands![1])
        return `(${left} ${expr.operator} ${right})`
      
      case 'function':
        const args = expr.arguments!
          .map(arg => ExpressionParser.toString(arg))
          .join(', ')
        return `${expr.functionName}(${args})`
      
      default:
        return 'unknown'
    }
  }
}