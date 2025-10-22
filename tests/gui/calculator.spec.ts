import { test, expect } from '@playwright/test'

/**
 * GUI Testing Suite for GhcCalc Calculator Interface
 * 
 * Tests the complete calculator user interface including:
 * - Basic calculator operations and button functionality
 * - LaTeX mathematical rendering verification
 * - Cross-browser compatibility testing
 * - Responsive design validation
 * - Accessibility compliance
 */

test.describe('GhcCalc Calculator Interface', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/')
    await expect(page).toHaveTitle(/GhcCalc/)
  })

  test.describe('Calculator Layout', () => {
    test('should display TI-84 style calculator layout', async ({ page }) => {
      // Check for main calculator container
      const calculator = page.locator('[data-testid="calculator-main"]')
      await expect(calculator).toBeVisible()

      // Verify display area exists
      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toBeVisible()

      // Check for keypad
      const keypad = page.locator('[data-testid="calculator-keypad"]')
      await expect(keypad).toBeVisible()
    })

    test('should have all essential calculator buttons', async ({ page }) => {
      // Number buttons (0-9)
      for (let i = 0; i <= 9; i++) {
        const button = page.locator(`[data-testid="key-${i}"]`)
        await expect(button).toBeVisible()
      }

      // Operation buttons
      const operations = ['+', '-', '*', '/', '=', 'C', 'CE']
      for (const op of operations) {
        const button = page.locator(`[data-testid="key-${op}"]`)
        await expect(button).toBeVisible()
      }

      // Function buttons
      const functions = ['sin', 'cos', 'tan', 'log', 'ln', 'sqrt']
      for (const func of functions) {
        const button = page.locator(`[data-testid="key-${func}"]`)
        await expect(button).toBeVisible()
      }
    })

    test('should display proper branding and title', async ({ page }) => {
      const title = page.locator('[data-testid="calculator-title"]')
      await expect(title).toContainText('GhcCalc')
      await expect(title).toContainText('LaTeX TI-84 Calculator')
    })
  })

  test.describe('Basic Calculator Operations', () => {
    test('should perform simple addition', async ({ page }) => {
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-3"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('5')
    })

    test('should perform multiplication', async ({ page }) => {
      await page.click('[data-testid="key-4"]')
      await page.click('[data-testid="key-*"]')
      await page.click('[data-testid="key-5"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('20')
    })

    test('should handle decimal numbers', async ({ page }) => {
      await page.click('[data-testid="key-3"]')
      await page.click('[data-testid="key-."]')
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-4"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('4.14')
    })

    test('should handle division correctly', async ({ page }) => {
      await page.click('[data-testid="key-8"]')
      await page.click('[data-testid="key-/"]')
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('4')
    })

    test('should handle division by zero gracefully', async ({ page }) => {
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-/"]')
      await page.click('[data-testid="key-0"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText(/Error|Infinity|Undefined/)
    })

    test('should clear display with C button', async ({ page }) => {
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-3"]')
      
      let display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('123')
      
      await page.click('[data-testid="key-C"]')
      await expect(display).toContainText('0')
    })
  })

  test.describe('Scientific Functions', () => {
    test('should calculate sine function', async ({ page }) => {
      // Test sin(0) = 0
      await page.click('[data-testid="key-sin"]')
      await page.click('[data-testid="key-("]')
      await page.click('[data-testid="key-0"]')
      await page.click('[data-testid="key-)"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('0')
    })

    test('should calculate square root', async ({ page }) => {
      // Test sqrt(9) = 3
      await page.click('[data-testid="key-sqrt"]')
      await page.click('[data-testid="key-("]')
      await page.click('[data-testid="key-9"]')
      await page.click('[data-testid="key-)"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('3')
    })

    test('should calculate logarithm', async ({ page }) => {
      // Test log(1) = 0
      await page.click('[data-testid="key-log"]')
      await page.click('[data-testid="key-("]')
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-)"]')
      await page.click('[data-testid="key-="]')

      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('0')
    })
  })

  test.describe('LaTeX Rendering', () => {
    test('should display mathematical expressions in LaTeX format', async ({ page }) => {
      // Enter a fraction: 1/2
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-/"]')
      await page.click('[data-testid="key-2"]')

      // Check for LaTeX rendered element
      const latexElement = page.locator('[data-testid="latex-display"]')
      await expect(latexElement).toBeVisible()
      
      // Verify MathJax or KaTeX has rendered the fraction
      const mathML = page.locator('math, .katex, .MathJax')
      await expect(mathML).toBeVisible()
    })

    test('should render square root in LaTeX', async ({ page }) => {
      await page.click('[data-testid="key-sqrt"]')
      await page.click('[data-testid="key-("]')
      await page.click('[data-testid="key-x"]')
      await page.click('[data-testid="key-)"]')

      const mathElement = page.locator('math, .katex, .MathJax')
      await expect(mathElement).toBeVisible()
    })

    test('should render exponents correctly', async ({ page }) => {
      await page.click('[data-testid="key-x"]')
      await page.click('[data-testid="key-^"]')
      await page.click('[data-testid="key-2"]')

      const mathElement = page.locator('math, .katex, .MathJax')
      await expect(mathElement).toBeVisible()
    })
  })

  test.describe('Variable Management', () => {
    test('should allow variable input', async ({ page }) => {
      await page.click('[data-testid="key-x"]')
      
      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('x')
    })

    test('should handle variable substitution', async ({ page }) => {
      // Enter x + 1
      await page.click('[data-testid="key-x"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-1"]')
      
      // Set x = 5
      await page.click('[data-testid="variable-store"]')
      await page.fill('[data-testid="variable-x-input"]', '5')
      await page.click('[data-testid="variable-store-confirm"]')
      
      // Evaluate
      await page.click('[data-testid="key-="]')
      
      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('6')
    })
  })

  test.describe('History and Memory', () => {
    test('should display calculation history', async ({ page }) => {
      // Perform a calculation
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-3"]')
      await page.click('[data-testid="key-="]')
      
      // Open history
      await page.click('[data-testid="history-button"]')
      
      const historyPanel = page.locator('[data-testid="history-panel"]')
      await expect(historyPanel).toBeVisible()
      await expect(historyPanel).toContainText('2 + 3 = 5')
    })

    test('should allow recall of previous calculations', async ({ page }) => {
      // Perform first calculation
      await page.click('[data-testid="key-5"]')
      await page.click('[data-testid="key-*"]')
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-="]')
      
      // Clear and perform second calculation
      await page.click('[data-testid="key-C"]')
      await page.click('[data-testid="key-3"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-7"]')
      await page.click('[data-testid="key-="]')
      
      // Open history and recall first calculation
      await page.click('[data-testid="history-button"]')
      await page.click('[data-testid="history-item-0"]')
      
      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('5 * 2')
    })
  })

  test.describe('Accessibility', () => {
    test('should be keyboard navigable', async ({ page }) => {
      // Focus should start on calculator
      await page.keyboard.press('Tab')
      
      // Should be able to navigate to buttons
      const focused = page.locator(':focus')
      await expect(focused).toBeVisible()
    })

    test('should have proper ARIA labels', async ({ page }) => {
      const calculator = page.locator('[data-testid="calculator-main"]')
      await expect(calculator).toHaveAttribute('role', 'application')
      await expect(calculator).toHaveAttribute('aria-label', /calculator/i)
      
      // Check button accessibility
      const addButton = page.locator('[data-testid="key-+"]')
      await expect(addButton).toHaveAttribute('aria-label', /add|plus/i)
    })

    test('should support screen readers', async ({ page }) => {
      // Check for screen reader announcements
      const srAnnouncements = page.locator('[aria-live="polite"]')
      await expect(srAnnouncements).toBeAttached()
    })
  })

  test.describe('Responsive Design', () => {
    test('should work on mobile viewport', async ({ page }) => {
      await page.setViewportSize({ width: 375, height: 667 })
      
      const calculator = page.locator('[data-testid="calculator-main"]')
      await expect(calculator).toBeVisible()
      
      // Buttons should still be clickable
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-="]')
      
      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('2')
    })

    test('should work on tablet viewport', async ({ page }) => {
      await page.setViewportSize({ width: 768, height: 1024 })
      
      const calculator = page.locator('[data-testid="calculator-main"]')
      await expect(calculator).toBeVisible()
      
      // Layout should adapt appropriately
      const keypad = page.locator('[data-testid="calculator-keypad"]')
      await expect(keypad).toBeVisible()
    })
  })

  test.describe('Error Handling', () => {
    test('should display helpful error messages', async ({ page }) => {
      // Try to calculate sin without parentheses
      await page.click('[data-testid="key-sin"]')
      await page.click('[data-testid="key-="]')
      
      const errorMessage = page.locator('[data-testid="error-message"]')
      await expect(errorMessage).toBeVisible()
      await expect(errorMessage).toContainText(/syntax error|invalid/i)
    })

    test('should recover from errors gracefully', async ({ page }) => {
      // Create an error state
      await page.click('[data-testid="key-1"]')
      await page.click('[data-testid="key-/"]')
      await page.click('[data-testid="key-0"]')
      await page.click('[data-testid="key-="]')
      
      // Should be able to clear and continue
      await page.click('[data-testid="key-C"]')
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-+"]')
      await page.click('[data-testid="key-2"]')
      await page.click('[data-testid="key-="]')
      
      const display = page.locator('[data-testid="calculator-display"]')
      await expect(display).toContainText('4')
    })
  })
})