#!/usr/bin/env python3

import argparse
import json
import shutil
import socket
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).parent
ELEMENT_KEY = "element-6066-11e4-a52e-4f735466cecf"
ARROW_DOWN = "\ue015"
ARROW_UP = "\ue013"
END = "\ue010"
ESCAPE = "\ue00c"
HOME = "\ue011"
NULL = "\ue000"
SHIFT = "\ue008"
TAB = "\ue004"


class Driver:
    def __init__(self, port, chromium_path):
        self.chromium_path = chromium_path
        self.endpoint = f"http://127.0.0.1:{port}"
        self.session = None

    def request(self, method, path, payload=None):
        data = None if payload is None else json.dumps(payload).encode()
        request = urllib.request.Request(
            self.endpoint + path,
            data=data,
            method=method,
            headers={"Content-Type": "application/json"},
        )
        try:
            with urllib.request.urlopen(request, timeout=10) as response:
                result = json.load(response)
        except urllib.error.HTTPError as error:
            body = error.read().decode()
            raise RuntimeError(f"WebDriver {method} {path} failed: {body}") from error
        return result.get("value")

    def start(self):
        value = self.request(
            "POST",
            "/session",
            {
                "capabilities": {
                    "alwaysMatch": {
                        "browserName": "chrome",
                        "goog:chromeOptions": {
                            "binary": self.chromium_path,
                            "args": [
                                "--headless=new",
                                "--no-sandbox",
                                "--disable-dev-shm-usage",
                                "--disable-gpu",
                                "--window-size=1000,700",
                            ]
                        },
                    }
                }
            },
        )
        self.session = value["sessionId"]
        self.request(
            "POST",
            f"/session/{self.session}/window/rect",
            {"width": 1000, "height": 700, "x": 0, "y": 0},
        )

    def stop(self):
        if self.session is not None:
            try:
                self.request("DELETE", f"/session/{self.session}")
            except Exception:
                pass

    def navigate(self, url):
        self.request("POST", f"/session/{self.session}/url", {"url": url})

    def execute(self, script, args=None):
        return self.request(
            "POST",
            f"/session/{self.session}/execute/sync",
            {"script": script, "args": args or []},
        )

    def find(self, selector):
        return self.request(
            "POST",
            f"/session/{self.session}/element",
            {"using": "css selector", "value": selector},
        )[ELEMENT_KEY]

    def click(self, selector):
        element = self.find(selector)
        self.request("POST", f"/session/{self.session}/element/{element}/click", {})

    def keys(self, selector, value):
        element = self.find(selector)
        self.request(
            "POST",
            f"/session/{self.session}/element/{element}/value",
            {"text": value, "value": list(value)},
        )

    def mouse(self, selector, wheel=0):
        """Move the mouse or turn the wheel over an element's center."""
        origin = {ELEMENT_KEY: self.find(selector)}
        if wheel:
            action = {"type": "scroll", "deltaX": 0, "deltaY": wheel}
        else:
            action = {"type": "pointerMove"}
        action.update(origin=origin, x=0, y=0, duration=0)
        source = "wheel" if wheel else "pointer"
        self.request("POST", f"/session/{self.session}/actions", {
            "actions": [{"type": source, "id": source, "actions": [action]}]
        })

    def wait(self, script, timeout=10):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            value = self.execute(script)
            if value:
                return value
            time.sleep(0.02)
        raise AssertionError(f"Timed out waiting for: {script}")


def active(driver):
    return driver.execute("return document.activeElement && document.activeElement.id;")


def wait_active(driver, element_id):
    driver.wait(f"return document.activeElement && document.activeElement.id === {json.dumps(element_id)};")
    return active(driver)


def wait_absent(driver, selector):
    driver.wait(f"return document.querySelector({json.dumps(selector)}) === null;")


def popup_snapshot(driver, content_slot):
    return driver.execute(
        """
        const content = document.querySelector(`[data-slot="${arguments[0]}"]`);
        if (!content) return null;
        const positioner = content.parentElement;
        const rect = content.getBoundingClientRect();
        const number = value => Math.round(value * 100) / 100;
        return {
          align: positioner.dataset.align,
          side: positioner.dataset.side,
          left: number(rect.left),
          top: number(rect.top),
          width: number(rect.width),
          height: number(rect.height),
          availableHeight: positioner.style.getPropertyValue('--available-height'),
          anchorWidth: positioner.style.getPropertyValue('--anchor-width'),
          transformOrigin: positioner.style.getPropertyValue('--transform-origin'),
          visible: getComputedStyle(positioner).visibility !== 'hidden',
          position: getComputedStyle(positioner).position
        };
        """,
        [content_slot],
    )


def set_position(driver, selector, left, top):
    driver.execute(
        "const node = document.querySelector(arguments[0]);"
        "node.style.left = arguments[1] + 'px'; node.style.top = arguments[2] + 'px';",
        [selector, left, top],
    )


def outside_mousedown(driver):
    driver.execute(
        "document.body.dispatchEvent(new MouseEvent('mousedown', { bubbles: true }));"
    )


def result_text(driver):
    return driver.execute("return document.querySelector('#result').textContent;")


def run_menu_tests(driver):
    output = {}
    dropdown_trigger = "#dropdown-test-trigger"
    dropdown_content = '[data-slot="dropdown-menu-content"]'
    select_trigger = "#select-test-trigger"
    select_content = '[data-slot="select-content"]'

    driver.click(dropdown_trigger)
    driver.wait(
        "return document.querySelector('[data-slot=\"dropdown-menu-content\"]')"
        " && getComputedStyle(document.querySelector('[data-slot=\"dropdown-menu-content\"]').parentElement).visibility !== 'hidden';"
    )
    output["dropdown_open_focus"] = wait_active(driver, "dropdown-test-item-0")
    output["dropdown_initial_highlight"] = driver.execute(
        "return document.querySelector('[data-slot=\"dropdown-menu-item\"][data-highlighted]').id;"
    )
    dropdown_focus = [output["dropdown_open_focus"]]
    output["dropdown_initial_placement"] = popup_snapshot(driver, "dropdown-menu-content")
    output["dropdown_item_ids"] = driver.execute(
        "return Array.from(document.querySelectorAll('[data-slot=\"dropdown-menu-item\"]'), node => node.id);"
    )
    driver.keys(":focus", ARROW_DOWN)
    dropdown_focus.append(wait_active(driver, "dropdown-test-item-2"))
    driver.keys(":focus", END)
    dropdown_focus.append(wait_active(driver, "dropdown-test-item-3"))
    driver.keys(":focus", ARROW_DOWN)
    dropdown_focus.append(wait_active(driver, "dropdown-test-item-0"))
    driver.keys(":focus", ARROW_UP)
    dropdown_focus.append(wait_active(driver, "dropdown-test-item-3"))
    driver.keys(":focus", "\ue007")
    wait_absent(driver, dropdown_content)
    driver.wait("return document.querySelector('#result').textContent === 'dropdown:delta';")
    dropdown_focus.append(wait_active(driver, "dropdown-test-trigger"))
    output["dropdown_focus_sequence"] = dropdown_focus
    output["dropdown_selection"] = result_text(driver)

    driver.keys(dropdown_trigger, ARROW_UP)
    driver.wait("return document.querySelector('[data-slot=\"dropdown-menu-item\"][data-highlighted]')?.id === 'dropdown-test-item-3';")
    driver.wait(
        "const node = document.querySelector('[data-slot=\"dropdown-menu-content\"]');"
        "return node && getComputedStyle(node.parentElement).visibility !== 'hidden';"
    )
    output["dropdown_keyboard_open_focus"] = wait_active(driver, "dropdown-test-item-3")
    driver.keys(":focus", ESCAPE)
    wait_absent(driver, dropdown_content)
    output["dropdown_escape_focus"] = wait_active(driver, "dropdown-test-trigger")

    set_position(driver, dropdown_trigger, 120, 450)
    driver.click(dropdown_trigger)
    driver.wait("return document.querySelector('[data-slot=\"dropdown-menu-content\"]')?.parentElement.dataset.side === 'top';")
    output["dropdown_fallback_placement"] = popup_snapshot(driver, "dropdown-menu-content")
    outside_mousedown(driver)
    wait_absent(driver, dropdown_content)

    set_position(driver, dropdown_trigger, 120, 100)
    driver.click(dropdown_trigger)
    driver.wait("const node = document.querySelector('[data-slot=\"dropdown-menu-content\"]'); return node && node.parentElement.style.visibility !== 'hidden';")
    before_left = popup_snapshot(driver, "dropdown-menu-content")["left"]
    set_position(driver, dropdown_trigger, 520, 100)
    driver.wait(
        f"const node = document.querySelector('[data-slot=\"dropdown-menu-content\"]');"
        f"return node && getComputedStyle(node.parentElement).visibility !== 'hidden'"
        f" && Math.abs(node.getBoundingClientRect().left - {before_left}) > 100;"
    )
    output["dropdown_repositioned"] = {
        "beforeLeft": before_left,
        "after": popup_snapshot(driver, "dropdown-menu-content"),
    }
    outside_mousedown(driver)
    wait_absent(driver, dropdown_content)

    driver.click(select_trigger)
    driver.wait(
        "return document.querySelector('[data-slot=\"select-content\"]')"
        " && getComputedStyle(document.querySelector('[data-slot=\"select-content\"]').parentElement).visibility !== 'hidden';"
    )
    output["select_open_focus"] = wait_active(driver, "select-test-item-2")
    output["select_initial_highlight"] = driver.execute(
        "return document.querySelector('[data-slot=\"select-item\"][data-highlighted]').id;"
    )
    select_focus = [output["select_open_focus"]]
    output["select_initial_placement"] = popup_snapshot(driver, "select-content")
    output["select_item_ids"] = driver.execute(
        "return Array.from(document.querySelectorAll('[data-slot=\"select-item\"]'), node => node.id);"
    )
    driver.keys(":focus", ARROW_DOWN)
    select_focus.append(wait_active(driver, "select-test-item-3"))
    driver.keys(":focus", HOME)
    select_focus.append(wait_active(driver, "select-test-item-0"))
    driver.keys(":focus", ARROW_UP)
    select_focus.append(wait_active(driver, "select-test-item-7"))
    driver.keys(":focus", ARROW_DOWN)
    select_focus.append(wait_active(driver, "select-test-item-0"))
    driver.keys(":focus", "\ue007")
    wait_absent(driver, select_content)
    driver.wait("return document.querySelector('#result').textContent === 'select:alpha';")
    select_focus.append(wait_active(driver, "select-test-trigger"))
    output["select_focus_sequence"] = select_focus
    output["select_selection"] = result_text(driver)

    driver.click(select_trigger)
    driver.wait("return document.querySelector('[data-slot=\"select-item\"][data-highlighted]')?.id === 'select-test-item-0';")
    driver.wait(
        "const node = document.querySelector('[data-slot=\"select-content\"]');"
        "return node && getComputedStyle(node.parentElement).visibility !== 'hidden';"
    )
    wait_active(driver, "select-test-item-0")
    driver.wait("return document.querySelector('[data-slot=\"select-scroll-down-button\"]') !== null;")
    driver.execute(
        "document.querySelector('[data-slot=\"select-scroll-down-button\"]').click();"
    )
    driver.wait(
        "const node = document.querySelector('[data-slot=\"select-content\"]');"
        "return node && node.scrollTop > 0;"
    )
    driver.wait("return document.querySelector('[data-slot=\"select-scroll-up-button\"]') !== null;")
    output["select_scroll"] = driver.execute(
        "const content = document.querySelector('[data-slot=\"select-content\"]');"
        "return { scrolled: content.scrollTop > 0, up: !!document.querySelector('[data-slot=\"select-scroll-up-button\"]') };"
    )
    outside_mousedown(driver)
    wait_absent(driver, select_content)

    set_position(driver, select_trigger, 850, 100)
    driver.click(select_trigger)
    driver.wait("return document.querySelector('[data-slot=\"select-content\"]')?.parentElement.dataset.side === 'left';")
    output["select_fallback_placement"] = popup_snapshot(driver, "select-content")
    outside_mousedown(driver)
    wait_absent(driver, select_content)

    return output


def run_popup_tests(driver):
    """Use native focus and CSS sizing across scrolling, resizing and sibling presses."""
    driver.execute("""
        const trigger = document.querySelector('#dropdown-test-trigger');
        trigger.style.position = 'absolute';
        trigger.style.width = '200px';
        document.body.style.height = '200vh';
    """)
    driver.keys('#dropdown-test-trigger', ARROW_DOWN + ESCAPE)
    wait_absent(driver, '[data-slot=dropdown-menu-content]')
    wait_active(driver, 'dropdown-test-trigger')
    driver.keys(':focus', ARROW_DOWN)
    wait_active(driver, 'dropdown-test-item-0')
    driver.keys(':focus', ARROW_DOWN)
    wait_active(driver, 'dropdown-test-item-2')
    driver.execute('window.scrollTo(0, 60);')
    driver.wait("""
        const menu = document.querySelector('[data-slot=dropdown-menu-content]');
        const rect = menu.getBoundingClientRect();
        const style = getComputedStyle(menu);
        return window.scrollY === 60 && rect.top === 73 && rect.width === 200
            && style.transformOrigin === '0px 0px'
            && parseFloat(style.maxHeight) === window.innerHeight - rect.top - 5;
    """)
    driver.execute("document.querySelector('#dropdown-test-trigger').style.width = '220px';")
    driver.wait("return document.querySelector('[data-slot=dropdown-menu-content]').offsetWidth === 220;")
    assert active(driver) == 'dropdown-test-item-2'
    driver.click('#select-test-trigger')
    wait_absent(driver, '[data-slot=dropdown-menu-content]')
    wait_active(driver, 'select-test-item-2')
    driver.keys(':focus', ESCAPE)
    wait_active(driver, 'select-test-trigger')
    driver.keys(':focus', ARROW_DOWN)
    wait_active(driver, 'select-test-item-2')
    driver.keys(':focus', ARROW_DOWN)
    wait_active(driver, 'select-test-item-3')
    driver.click('#dropdown-test-trigger')
    wait_absent(driver, '[data-slot=select-content]')
    wait_active(driver, 'dropdown-test-item-0')
    driver.keys(':focus', TAB)
    wait_absent(driver, '[data-slot=dropdown-menu-content]')
    wait_active(driver, 'select-test-trigger')


def run_theme_tests(driver):
    """Check real utilities from the optimized Elm bundle across live theme changes."""
    def prefer(mode):
        """Change the system preference without reloading the document."""
        driver.request('POST', f'/session/{driver.session}/goog/cdp/execute', {
            'cmd': 'Emulation.setEmulatedMedia',
            'params': {'features': [{'name': 'prefers-color-scheme', 'value': mode}]},
        })

    driver.wait("return document.querySelector('[data-chadcn=system]') !== null;")
    prefer('light')
    driver.wait("""
        const button = getComputedStyle(document.querySelector('#light'));
        return button.borderRadius === '10px' && button.backgroundColor === 'oklch(0.205 0 0)'
            && getComputedStyle(document.querySelector('#light svg')).width === '16px';
    """)
    driver.keys('#dropdown-test-trigger', ARROW_DOWN)
    wait_active(driver, 'dropdown-test-item-0')
    assert driver.execute("""
        const menu = document.querySelector('[role=menu]');
        return getComputedStyle(menu, '::before').backdropFilter.includes('blur(')
            && getComputedStyle(document.querySelector('#dropdown-test-item-1')).opacity === '0.5';
    """)
    driver.keys(':focus', ESCAPE)
    wait_absent(driver, '[role=menu]')

    prefer('dark')
    driver.wait("""
        return getComputedStyle(document.querySelector('#light')).backgroundColor === 'oklch(0.922 0 0)'
            && getComputedStyle(document.querySelector('#select-test-trigger')).backgroundColor !== 'rgba(0, 0, 0, 0)';
    """)
    driver.click('#light')
    driver.wait("""
        const small = getComputedStyle(document.querySelector('#dark'));
        return small.backgroundColor === 'rgb(18, 52, 86)' && small.borderRadius === '6.4px'
            && small.fontFamily === 'monospace'
            && getComputedStyle(document.querySelector('[data-slot=card-title]')).fontFamily === 'serif'
            && getComputedStyle(document.querySelector('#select-test-trigger')).backgroundColor === 'rgba(0, 0, 0, 0)';
    """)
    driver.keys('#dropdown-test-trigger', ARROW_DOWN)
    wait_active(driver, 'dropdown-test-item-0')
    assert driver.execute("""
        const menu = document.querySelector('[role=menu]');
        return getComputedStyle(menu).backgroundColor === 'rgb(17, 34, 51)'
            && getComputedStyle(menu, '::before').backdropFilter === 'none'
            && getComputedStyle(document.activeElement).backgroundColor === 'rgb(170, 187, 204)';
    """)
    driver.keys(':focus', ESCAPE)
    wait_absent(driver, '[role=menu]')
    prefer('light')
    driver.click('#dark')
    driver.wait("""
        const button = getComputedStyle(document.querySelector('#light'));
        return button.backgroundColor === 'rgb(170, 187, 204)' && button.borderRadius === '8px'
            && getComputedStyle(document.querySelector('#select-test-trigger')).backgroundColor !== 'rgba(0, 0, 0, 0)';
    """)


def wait_command(driver, expected):
    """Check focus and the whole selected row, including possible footer overlap."""
    driver.wait(f"""
        const input = document.querySelector('#command-test-input');
        const list = document.querySelector('#command-test-list');
        const selected = list.querySelector('[aria-selected=true]');
        if (input !== document.activeElement || selected?.id !== 'command-test-item-{expected}'
            || input.getAttribute('aria-activedescendant') !== selected.id) return false;
        const row = selected.getBoundingClientRect();
        const bounds = list.getBoundingClientRect();
        const last = list.lastElementChild;
        return row.top >= bounds.top && row.bottom <= bounds.bottom
            && (selected === last || row.bottom <= last.getBoundingClientRect().top);
    """)


def interrupt_command_scroll(driver, interrupt):
    """Interrupt a keyboard reveal after measurement but before the next paint."""
    driver.execute("""
        const input = document.activeElement;
        input.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowUp', bubbles: true }));
        return new Promise(resolve => requestAnimationFrame(() => {
            """ + interrupt + """
            requestAnimationFrame(() => requestAnimationFrame(resolve));
        }));
    """)
    assert driver.execute("return document.querySelector('#command-test-list').scrollTop") == 0


def run_command_tests(driver):
    """Exercise keyboard scrolling with a stationary pointer, then resume manual input."""
    driver.execute("document.body.style.height = '200vh';")
    driver.click('#command-test-input')
    driver.keys(':focus', HOME)
    assert driver.execute('return document.activeElement.selectionStart') == 0
    driver.keys(':focus', END)
    assert driver.execute('return document.activeElement.selectionStart') == 5
    driver.mouse('#command-test-item-alpha')
    wait_command(driver, 'alpha')
    for expected in ['gamma', 'delta', 'epsilon', 'action', 'alpha']:
        driver.keys(':focus', ARROW_DOWN)
        wait_command(driver, expected)
    for expected in ['action', 'epsilon']:
        driver.keys(':focus', ARROW_UP)
        wait_command(driver, expected)
    driver.keys(':focus', '\ue007')
    driver.wait("return document.querySelector('#result').textContent === 'command:epsilon';")
    driver.mouse('#command-test-list', wheel=-200)
    driver.wait("return document.querySelector('#command-test-list').scrollTop === 0;")
    # The same scroll offset must be reachable again after native scrolling.
    driver.keys(':focus', ARROW_DOWN)
    wait_command(driver, 'action')
    driver.keys(':focus', ARROW_UP)
    wait_command(driver, 'epsilon')
    driver.mouse('#command-test-list', wheel=-200)
    driver.wait("return document.querySelector('#command-test-list').scrollTop === 0;")
    driver.mouse('#command-test-item-gamma')
    wait_command(driver, 'gamma')
    driver.click('#command-test-item-gamma')
    driver.wait("return document.querySelector('#result').textContent === 'command:gamma';")

    driver.execute("document.querySelector('#command-test-item-action').style.position = 'static';")
    driver.click('#command-test-input')
    driver.keys(':focus', ARROW_UP)
    wait_command(driver, 'alpha')
    driver.keys(':focus', ARROW_UP)
    wait_command(driver, 'action')
    driver.keys(':focus', ARROW_DOWN)
    wait_command(driver, 'alpha')
    driver.keys(':focus', ARROW_DOWN * 3)
    wait_command(driver, 'epsilon')
    driver.keys(':focus', ' ')
    wait_command(driver, 'alpha')
    assert driver.execute("return document.querySelector('#command-test-list').scrollTop") == 0

    # Supersede an off-screen target before its DOM measurements arrive.
    driver.execute("""
        const input = document.activeElement;
        for (const key of ['ArrowUp', 'ArrowUp', 'ArrowDown', 'ArrowDown']) {
            input.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true }));
        }
        return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    """)
    wait_command(driver, 'alpha')

    interrupt_command_scroll(driver, """
        document.querySelector('#command-test-list').dispatchEvent(new WheelEvent('wheel'));
    """)
    interrupt_command_scroll(driver, """
        input.value = 'group';
        input.dispatchEvent(new InputEvent('input', { bubbles: true }));
    """)
    wait_command(driver, 'alpha')

    driver.keys(':focus', ' g')
    wait_command(driver, 'gamma')
    driver.keys(':focus', ARROW_UP)
    wait_command(driver, 'action')
    driver.keys(':focus', ARROW_DOWN)
    wait_command(driver, 'gamma')
    assert driver.execute("return document.querySelector('#command-test-list').scrollTop") == 0
    assert driver.execute('return window.scrollY') == 0


def run_modal_tests(driver):
    output = {}
    driver.execute("document.querySelector('#open-dialog').click();")
    driver.wait("return document.querySelector('[data-slot=\"dialog-content\"]') !== null;")
    output["dialog_open_focus"] = wait_active(driver, "dialog-test-title")
    dialog_focus = []
    for expected in ["dialog-input", "dialog-secondary", "dialog-test-close", "dialog-test-title"]:
        driver.keys(":focus", TAB)
        dialog_focus.append(wait_active(driver, expected))
    driver.keys(":focus", SHIFT + TAB + NULL)
    dialog_focus.append(wait_active(driver, "dialog-test-close"))
    output["dialog_focus_loop"] = dialog_focus
    driver.keys(":focus", ESCAPE)
    wait_absent(driver, '[data-slot="dialog-content"]')
    output["dialog_escape"] = {
        "focus": wait_active(driver, "open-dialog"),
        "result": driver.wait("return document.querySelector('#result').textContent === 'dialog:closed' && 'dialog:closed';"),
    }

    driver.execute("document.querySelector('#open-dialog').click();")
    driver.wait("return document.querySelector('[data-slot=\"dialog-content\"]') !== null;")
    wait_active(driver, "dialog-test-title")
    driver.execute(
        "document.querySelector('[data-slot=\"dialog-overlay\"]').dispatchEvent(new MouseEvent('mousedown', { bubbles: true }));"
    )
    wait_absent(driver, '[data-slot="dialog-content"]')
    output["dialog_overlay_closes"] = wait_active(driver, "open-dialog")

    driver.execute("document.querySelector('#open-alert').click();")
    driver.wait("return document.querySelector('[data-slot=\"alert-dialog-content\"]') !== null;")
    output["alert_open_focus"] = wait_active(driver, "alert-test-cancel")
    alert_focus = []
    driver.keys(":focus", TAB)
    alert_focus.append(wait_active(driver, "alert-test-action"))
    driver.keys(":focus", TAB)
    alert_focus.append(wait_active(driver, "alert-test-cancel"))
    driver.keys(":focus", SHIFT + TAB + NULL)
    alert_focus.append(wait_active(driver, "alert-test-action"))
    output["alert_focus_loop"] = alert_focus
    driver.execute(
        "document.querySelector('[data-slot=\"alert-dialog-overlay\"]').dispatchEvent(new MouseEvent('mousedown', { bubbles: true }));"
    )
    output["alert_overlay_stays_open"] = bool(
        driver.execute("return document.querySelector('[data-slot=\"alert-dialog-content\"]');")
    )
    driver.keys(":focus", ESCAPE)
    wait_absent(driver, '[data-slot="alert-dialog-content"]')
    output["alert_escape_result"] = driver.wait(
        "return document.querySelector('#result').textContent === 'alert:cancel' && 'alert:cancel';"
    )

    return output


def wait_for_server(url):
    deadline = time.monotonic() + 10
    while time.monotonic() < deadline:
        try:
            with urllib.request.urlopen(url, timeout=0.2):
                return
        except Exception:
            time.sleep(0.05)
    raise RuntimeError(f"Server did not start: {url}")


def free_port():
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        return listener.getsockname()[1]


def start_driver(webdriver_port, chromium_path, test_url):
    driver = Driver(webdriver_port, chromium_path)
    deadline = time.monotonic() + 10
    while time.monotonic() < deadline:
        try:
            driver.start()
            break
        except Exception:
            time.sleep(0.05)
    else:
        raise RuntimeError("ChromeDriver did not start")
    driver.navigate(test_url)
    driver.wait("return document.querySelector('#result')?.textContent === 'ready';")
    return driver


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--baseline", action="store_true")
    args = parser.parse_args()
    chromedriver_path = shutil.which("chromedriver")
    chromium_path = shutil.which("chromium")
    if chromedriver_path is None:
        raise RuntimeError("chromedriver is not on PATH")
    if chromium_path is None:
        raise RuntimeError("chromium is not on PATH")

    server_port = free_port()
    webdriver_port = free_port()
    server = subprocess.Popen(
        [sys.executable, "-m", "http.server", str(server_port), "--bind", "127.0.0.1"],
        cwd=ROOT,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    chromedriver_log_file = tempfile.NamedTemporaryFile(
        prefix="elm-chadcn-chromedriver-", suffix=".log", delete=False
    )
    chromedriver_log = Path(chromedriver_log_file.name)
    chromedriver_log_file.close()
    chromedriver = subprocess.Popen(
        [
            chromedriver_path,
            f"--port={webdriver_port}",
            "--verbose",
            "--enable-chrome-logs",
            f"--log-path={chromedriver_log}",
        ],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    driver = None
    failed = True
    test_url = f"http://127.0.0.1:{server_port}/index.html"
    try:
        wait_for_server(test_url)
        driver = start_driver(webdriver_port, chromium_path, test_url)
        actual = run_menu_tests(driver)
        driver.navigate(test_url)
        driver.wait("return document.querySelector('#result')?.textContent === 'ready';")
        run_popup_tests(driver)
        driver.navigate(test_url)
        driver.wait("return document.querySelector('#result')?.textContent === 'ready';")
        actual.update(run_modal_tests(driver))
        run_command_tests(driver)
        driver.navigate(f"http://127.0.0.1:{server_port}/theme.html")
        run_theme_tests(driver)
        baseline_path = ROOT / "baseline.json"
        if args.baseline:
            baseline_path.write_text(json.dumps(actual, indent=2, sort_keys=True) + "\n")
            print(f"Wrote {baseline_path}")
        else:
            expected = json.loads(baseline_path.read_text())
            if actual != expected:
                print("Expected:")
                print(json.dumps(expected, indent=2, sort_keys=True))
                print("Actual:")
                print(json.dumps(actual, indent=2, sort_keys=True))
                raise SystemExit(1)
            print("Browser behavior matches baseline")
        failed = False
    finally:
        if driver is not None:
            driver.stop()
        chromedriver.terminate()
        server.terminate()
        chromedriver.wait(timeout=5)
        server.wait(timeout=5)
        if failed and chromedriver_log.exists():
            print("ChromeDriver log:", file=sys.stderr)
            print(chromedriver_log.read_text(errors="replace"), file=sys.stderr)
        chromedriver_log.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
