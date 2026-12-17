import os, sys
from pathlib import Path
from playwright.sync_api import sync_playwright

mode, url, name = sys.argv[1:4]
out = Path("screenshots")
out.mkdir(exist_ok=True)
email = "practice@example.invalid"
password = "practice-demo-" + os.environ.get("GITHUB_RUN_ID", "local")
task = "Persistent screenshot practice task"

with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width":1600,"height":1000}, device_scale_factor=1)
    page.set_default_timeout(20000)
    if mode == "grafana":
        response = page.request.post(url+"/login", data={"user":"admin","password":"admin"})
        assert response.ok, "Grafana authentication failed"
        page.goto(url+"/d/ssed-taskflow?from=now-5m&to=now&kiosk", wait_until="domcontentloaded")
        page.get_by_text("Request throughput",exact=True).first.wait_for(timeout=30000)
        page.wait_for_timeout(8000)
    else:
        page.goto(url, wait_until="domcontentloaded")
        if mode in ("create","persist"):
            if mode == "create":
                page.get_by_role("button",name="Create an account").click()
                page.get_by_label("Name",exact=True).fill("Practice Demo")
                page.get_by_label("Email").fill(email)
                page.get_by_label("Password").fill(password)
                page.get_by_role("button",name="Create account",exact=True).click()
                page.get_by_text("Account created. Please log in.").wait_for()
            page.get_by_label("Email").fill(email)
            page.get_by_label("Password").fill(password)
            page.get_by_role("button",name="Log in",exact=True).click()
            page.get_by_role("button",name="Log out").wait_for()
            if mode == "create":
                page.get_by_placeholder("What needs to get done?").fill(task)
                page.get_by_placeholder("Short description (optional)").fill("Demo data saved to PostgreSQL")
                page.get_by_role("button",name="Add task").click()
            page.get_by_text(task,exact=True).wait_for()
        elif mode == "login":
            page.get_by_role("heading",name="TaskFlow").wait_for()
        elif mode == "prom":
            page.wait_for_timeout(5000)
    page.screenshot(path=str(out/(name+".png")), full_page=True)
    browser.close()
