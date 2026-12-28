"""Capture the Argo CD UI of the temporary CI cluster."""
import os

from playwright.sync_api import sync_playwright

BASE = "https://localhost:8080"
OUT = "evidence"

with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(ignore_https_errors=True, viewport={"width": 1440, "height": 900})
    page.goto(f"{BASE}/login")
    page.fill("input[name=username]", "admin")
    page.fill("input[name=password]", os.environ["ARGOCD_PASSWORD"])
    page.click("button[type=submit]")
    page.wait_for_url("**/applications**")
    for name, path in [
        ("argocd-applications", "/applications"),
        ("argocd-hello", "/applications/argocd/hello"),
    ]:
        page.goto(BASE + path)
        page.wait_for_timeout(8000)
        page.screenshot(path=f"{OUT}/{name}.png")
    browser.close()
