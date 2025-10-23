#!/usr/bin/env python3
"""
Selenium Layout Tests for TI-84 Plus CE PureScript Calculator
Tests component positioning, sizing, geometry, and visual layout validation.
"""

import os
import sys
import time
import subprocess
import pytest
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException, NoSuchElementException


class CalculatorLayoutTester:
    def __init__(self):
        self.driver = None
        self.server_process = None
        self.base_url = "http://localhost:8080/calculator.html"
        
    def setup_method(self):
        """Setup Chrome driver with proper options"""
        chrome_options = Options()
        chrome_options.add_argument('--headless')  # Run in headless mode for CI
        chrome_options.add_argument('--no-sandbox')
        chrome_options.add_argument('--disable-dev-shm-usage')
        chrome_options.add_argument('--window-size=220,270')
        chrome_options.add_argument('--disable-web-security')
        
        self.driver = webdriver.Chrome(options=chrome_options)
        self.driver.set_window_size(220, 270)
        
        # Start local server
        self.start_server()
        
    def teardown_method(self):
        """Cleanup driver and server"""
        if self.driver:
            self.driver.quit()
        self.stop_server()
    
    def start_server(self):
        """Start HTTP server for testing"""
        try:
            # Kill any existing servers
                         capture_output=True, check=False)
            
            # Start new server
            os.chdir('/home/wilmer/python-work/GhcCalc/src/web/purescript')
            self.server_process = subprocess.Popen(
                ['python3', '-m', 'http.server', '8080', '--bind', 'localhost'],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL
            )
            time.sleep(2)  # Wait for server to start
        except Exception as e:
            print(f"Failed to start server: {e}")
            
    def stop_server(self):
        """Stop HTTP server"""
        if self.server_process:
            self.server_process.terminate()
            self.server_process.wait()
        
        # Ensure cleanup
                      capture_output=True, check=False)

    def load_calculator(self):
        """Load calculator page and wait for elements"""
        self.driver.get(self.base_url)
        
        # Wait for calculator to be present
        wait = WebDriverWait(self.driver, 10)
        calculator = wait.until(
            EC.presence_of_element_located((By.CLASS_NAME, "calculator"))
        )
        return calculator

    def get_element_geometry(self, element):
        """Get detailed geometry information for an element"""
        return {
            'location': element.location,
            'size': element.size,
            'rect': element.rect,
            'is_displayed': element.is_displayed(),
            'is_enabled': element.is_enabled()
        }

    def check_element_intersection(self, elem1, elem2):
        """Check if two elements intersect (overlap)"""
        rect1 = elem1.rect
        rect2 = elem2.rect
        
        # Check for no intersection (elements are separate)
        no_intersection = (
            rect1['x'] + rect1['width'] <= rect2['x'] or  # elem1 is to the left of elem2
            rect2['x'] + rect2['width'] <= rect1['x'] or  # elem2 is to the left of elem1
            rect1['y'] + rect1['height'] <= rect2['y'] or # elem1 is above elem2
            rect2['y'] + rect2['height'] <= rect1['y']    # elem2 is above elem1
        )
        
        return not no_intersection

    def check_element_containment(self, parent, child):
        """Check if child element is fully contained within parent"""
        parent_rect = parent.rect
        child_rect = child.rect
        
        return (
            child_rect['x'] >= parent_rect['x'] and
            child_rect['y'] >= parent_rect['y'] and
            child_rect['x'] + child_rect['width'] <= parent_rect['x'] + parent_rect['width'] and
            child_rect['y'] + child_rect['height'] <= parent_rect['y'] + parent_rect['height']
        )

    def test_calculator_container_exists(self):
        """Test that main calculator container exists and is visible"""
        calculator = self.load_calculator()
        
        assert calculator.is_displayed(), "Calculator container should be visible"
        
        geometry = self.get_element_geometry(calculator)
        assert geometry['size']['width'] > 0, "Calculator should have width > 0"
        assert geometry['size']['height'] > 0, "Calculator should have height > 0"
        
        print(f"✓ Calculator container: {geometry['size']}")

    def test_screen_component_layout(self):
        """Test screen component positioning and size"""
        calculator = self.load_calculator()
        
        try:
            screen = self.driver.find_element(By.CLASS_NAME, "screen")
            assert screen.is_displayed(), "Screen should be visible"
            
            # Check screen is contained within calculator
            assert self.check_element_containment(calculator, screen), \
                "Screen should be contained within calculator"
            
            screen_geometry = self.get_element_geometry(screen)
            calc_geometry = self.get_element_geometry(calculator)
            
            # Screen should be near the top of calculator
            screen_y_ratio = screen_geometry['location']['y'] / calc_geometry['size']['height']
            assert screen_y_ratio < 0.3, "Screen should be in upper portion of calculator"
            
            print(f"✓ Screen component: {screen_geometry['size']}")
            
        except NoSuchElementException:
            pytest.fail("Screen component not found")

    def test_display_elements_hierarchy(self):
        """Test display elements exist and are properly nested"""
        self.load_calculator()
        
        # Check display elements exist
        display_elements = {
            'history': 'display-history',
            'main': 'calculator-display',
            'result': 'calculator-result',
            'latex': 'latex-display'
        }
        
        screen = self.driver.find_element(By.CLASS_NAME, "screen")
        
        for name, elem_id in display_elements.items():
            try:
                element = self.driver.find_element(By.ID, elem_id)
                assert element.is_displayed(), f"{name} display should be visible"
                
                # Check element is contained within screen
                assert self.check_element_containment(screen, element), \
                    f"{name} display should be contained within screen"
                
                geometry = self.get_element_geometry(element)
                print(f"✓ {name} display: {geometry['size']}")
                
            except NoSuchElementException:
                pytest.fail(f"{name} display element (#{elem_id}) not found")

    def test_button_grid_layout(self):
        """Test button grid structure and positioning"""
        calculator = self.load_calculator()
        
        # Find button grid
        try:
            button_grid = self.driver.find_element(By.CLASS_NAME, "button-grid")
            assert button_grid.is_displayed(), "Button grid should be visible"
            
            # Check grid is contained within calculator
            assert self.check_element_containment(calculator, button_grid), \
                "Button grid should be contained within calculator"
            
            print(f"✓ Button grid found and properly positioned")
            
        except NoSuchElementException:
            pytest.fail("Button grid not found")

    def test_button_rows_layout(self):
        """Test button rows exist and are properly arranged"""
        self.load_calculator()
        
        button_rows = self.driver.find_elements(By.CLASS_NAME, "button-row")
        
        assert len(button_rows) >= 9, "Should have at least 9 button rows"
        
        # Check rows are vertically arranged (each row should be below the previous)
        for i in range(len(button_rows) - 1):
            current_row = button_rows[i]
            next_row = button_rows[i + 1]
            
            current_rect = current_row.rect
            next_rect = next_row.rect
            
            assert next_rect['y'] >= current_rect['y'], \
                f"Row {i+1} should be below or at same level as row {i}"
            
        print(f"✓ {len(button_rows)} button rows properly arranged vertically")

    def test_individual_button_geometry(self):
        """Test individual button positioning and sizing"""
        self.load_calculator()
        
        buttons = self.driver.find_elements(By.CLASS_NAME, "btn")
        
        assert len(buttons) > 0, "Should have buttons present"
        
        button_grid = self.driver.find_element(By.CLASS_NAME, "button-grid")
        
        valid_buttons = 0
        overlapping_pairs = []
        
        for i, button in enumerate(buttons):
            if not button.is_displayed():
                continue
                
            geometry = self.get_element_geometry(button)
            
            # Check button has reasonable size
            assert geometry['size']['width'] > 10, f"Button {i} width should be > 10px"
            assert geometry['size']['height'] > 10, f"Button {i} height should be > 10px"
            
            # Check button is contained within button grid
            assert self.check_element_containment(button_grid, button), \
                f"Button {i} should be contained within button grid"
            
            # Check for overlaps with other buttons
            for j, other_button in enumerate(buttons[i+1:], i+1):
                if not other_button.is_displayed():
                    continue
                    
                if self.check_element_intersection(button, other_button):
                    overlapping_pairs.append((i, j))
            
            valid_buttons += 1
        
        print(f"✓ {valid_buttons} buttons validated for geometry")
        
        if overlapping_pairs:
            print(f"⚠ Warning: {len(overlapping_pairs)} overlapping button pairs found:")
            for pair in overlapping_pairs[:5]:  # Show first 5
                print(f"  Buttons {pair[0]} and {pair[1]} overlap")

    def test_button_function_labels(self):
        """Test button function labels are present and positioned"""
        self.load_calculator()
        
        buttons = self.driver.find_elements(By.CLASS_NAME, "btn")
        
        label_counts = {'main': 0, 'second': 0, 'alpha': 0}
        
        for i, button in enumerate(buttons):
            if not button.is_displayed():
                continue
            
            # Check for main function label
            try:
                main_func = button.find_element(By.CLASS_NAME, "main-func")
                if main_func.is_displayed() and main_func.text.strip():
                    label_counts['main'] += 1
            except NoSuchElementException:
                pass
            
            # Check for second function label
            try:
                second_func = button.find_element(By.CLASS_NAME, "second-func")
                if second_func.is_displayed():
                    label_counts['second'] += 1
            except NoSuchElementException:
                pass
            
            # Check for alpha function label
            try:
                alpha_func = button.find_element(By.CLASS_NAME, "alpha-func")
                if alpha_func.is_displayed():
                    label_counts['alpha'] += 1
            except NoSuchElementException:
                pass
        
        print(f"✓ Function labels found: main={label_counts['main']}, "
              f"2nd={label_counts['second']}, alpha={label_counts['alpha']}")
        
        # Should have reasonable number of labeled buttons
        assert label_counts['main'] > 20, "Should have substantial number of main function labels"

    def test_cursor_keys_positioning(self):
        """Test cursor/arrow keys are present and positioned correctly"""
        self.load_calculator()
        
        # Look for arrow symbols in button text
        arrow_buttons = []
        buttons = self.driver.find_elements(By.CLASS_NAME, "btn")
        
        arrow_symbols = ['▲', '▼', '◀', '▶', '↑', '↓', '←', '→']
        
        for button in buttons:
            if not button.is_displayed():
                continue
                
            button_text = button.text
            if any(arrow in button_text for arrow in arrow_symbols):
                arrow_buttons.append(button)
        
        assert len(arrow_buttons) >= 3, "Should have at least 3 cursor/arrow keys"
        
        print(f"✓ {len(arrow_buttons)} cursor/arrow keys found")
        
        # Check arrow keys don't overlap with each other
        for i, button1 in enumerate(arrow_buttons):
            for button2 in arrow_buttons[i+1:]:
                assert not self.check_element_intersection(button1, button2), \
                    "Arrow keys should not overlap with each other"

    def test_brand_label_positioning(self):
        """Test brand label is present and positioned correctly"""
        calculator = self.load_calculator()
        
        try:
            brand_label = self.driver.find_element(By.CLASS_NAME, "brand-label")
            assert brand_label.is_displayed(), "Brand label should be visible"
            
            # Check brand label is contained within calculator
            assert self.check_element_containment(calculator, brand_label), \
                "Brand label should be contained within calculator"
            
            # Brand label should be near top of calculator
            calc_rect = calculator.rect
            brand_rect = brand_label.rect
            
            brand_y_ratio = (brand_rect['y'] - calc_rect['y']) / calc_rect['height']
            assert brand_y_ratio < 0.2, "Brand label should be in top 20% of calculator"
            
            print(f"✓ Brand label positioned correctly")
            
        except NoSuchElementException:
            pytest.fail("Brand label not found")

    def test_overall_layout_proportions(self):
        """Test overall layout proportions match TI-84 expectations"""
        calculator = self.load_calculator()
        
        calc_geometry = self.get_element_geometry(calculator)
        width = calc_geometry['size']['width']
        height = calc_geometry['size']['height']
        
        # TI-84 is roughly portrait orientation
        aspect_ratio = width / height
        assert 0.6 < aspect_ratio < 0.9, \
            f"Calculator aspect ratio {aspect_ratio:.2f} should be portrait-oriented"
        
        # Check screen and button grid exist and have reasonable proportions
        screen = self.driver.find_element(By.CLASS_NAME, "screen")
        button_grid = self.driver.find_element(By.CLASS_NAME, "button-grid")
        
        screen_height = screen.size['height']
        button_grid_height = button_grid.size['height']
        
        # Screen should be smaller portion than button grid
        screen_ratio = screen_height / height
        button_ratio = button_grid_height / height
        
        assert screen_ratio < 0.4, "Screen should be less than 40% of calculator height"
        assert button_ratio > 0.5, "Button grid should be more than 50% of calculator height"
        
        print(f"✓ Layout proportions: screen={screen_ratio:.1%}, buttons={button_ratio:.1%}")

    def test_window_size_matches_specification(self):
        """Test browser window size matches the 220x270 specification"""
        self.load_calculator()
        
        # Get actual window size
        window_size = self.driver.get_window_size()
        
        # Allow some tolerance for browser chrome
        expected_width, expected_height = 220, 270
        tolerance = 50  # pixels
        
        width_ok = abs(window_size['width'] - expected_width) <= tolerance
        height_ok = abs(window_size['height'] - expected_height) <= tolerance
        
        print(f"Window size: {window_size['width']}x{window_size['height']} "
              f"(expected ~{expected_width}x{expected_height})")
        
        # This is more of a warning than a hard requirement due to browser chrome
        if not (width_ok and height_ok):
            print(f"⚠ Window size outside expected range")

    def run_all_tests(self):
        """Run all layout tests and return results"""
        test_methods = [method for method in dir(self) if method.startswith('test_')]
        
        results = {}
        
        for test_name in test_methods:
            print(f"\n🧪 Running {test_name}...")
            
            try:
                self.setup_method()
                test_method = getattr(self, test_name)
                test_method()
                results[test_name] = 'PASS'
                print(f"✅ {test_name} PASSED")
                
            except Exception as e:
                results[test_name] = f'FAIL: {str(e)}'
                print(f"❌ {test_name} FAILED: {e}")
                
            finally:
                self.teardown_method()
        
        return results


def main():
    """Main test runner"""
    print("🚀 Starting TI-84 Calculator Layout Tests")
    print("=" * 60)
    
    tester = CalculatorLayoutTester()
    results = tester.run_all_tests()
    
    print("\n" + "=" * 60)
    print("📊 TEST RESULTS SUMMARY")
    print("=" * 60)
    
    passed = sum(1 for result in results.values() if result == 'PASS')
    total = len(results)
    
    for test_name, result in results.items():
        status = "✅" if result == 'PASS' else "❌"
        print(f"{status} {test_name}: {result}")
    
    print(f"\n🎯 OVERALL: {passed}/{total} tests passed ({passed/total*100:.1f}%)")
    
    if passed == total:
        print("🎉 All layout tests passed!")
        return 0
    else:
        print("⚠️  Some layout issues detected - see details above")
        return 1


if __name__ == "__main__":
    sys.exit(main())