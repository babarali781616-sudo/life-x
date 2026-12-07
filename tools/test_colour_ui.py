"""Exercise the shipped page with real local Swift persistence and a temporary fixture.
Usage: python3 tools/test_colour_ui.py /path/to/ColourBrowserFixture /tmp/screenshots
Requires Playwright, Chromium and Pillow. No web server or account is used.
"""
import mimetypes
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
from PIL import Image, ImageDraw
from playwright.sync_api import sync_playwright

web = Path(__file__).resolve().parents[1] / "NativeRehearsal/ClassPilotPro/ColourStudio"
binary = Path(sys.argv[1]).resolve()
out = Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as directory, sync_playwright() as runner:
    root = Path(directory)
    fixture = Image.new("RGB", (400, 230), "#A87F62")
    draw = ImageDraw.Draw(fixture)
    draw.rectangle((230, 0, 399, 229), fill="#969696")
    draw.rectangle((0, 177, 399, 229), fill="#30343A")
    fixture.save(root / "input.jpg", quality=98)
    chrome = os.environ.get("CHROMIUM") or shutil.which("chromium")
    browser = runner.chromium.launch(executable_path=chrome, args=["--no-sandbox", "--disable-dev-shm-usage"])
    context = browser.new_context(viewport={"width": 1120, "height": 890}, offline=True)
    errors, requests = [], []
    prefs = dict(theme="light", glass=0.68, reduceMotion=False)
    # Deliver the original bundle bytes from memory. Chromium policy blocks direct file URLs.
    origin = "https://colour-fixture.invalid/"
    assets = {f.name:f for f in web.iterdir() if f.is_file()}
    def serve(route):
        url = route.request.url
        f = assets.get(url.removeprefix(origin))
        if not url.startswith(origin) or not f:
            requests.append(url); route.abort(); return
        route.fulfill(body=f.read_bytes(), content_type=mimetypes.guess_type(f.name)[0])
    context.route("**/*",serve)
    def message(msg):
        if msg["action"] == "glass":
            prefs["glass"] = msg["value"]
            return True
        args = [str(binary), directory]
        reply = subprocess.run(args, input=json.dumps(msg), text=True, capture_output=True, check=True)
        value = json.loads(reply.stdout)
        if msg["action"] == "state":
            value.update(prefs)
        return value
    context.expose_function("fixtureTransport", message)
    context.add_init_script("window.webkit={messageHandlers:{colour:{postMessage:body=>window.fixtureTransport(body)}}};")
    def open_page():
        page = context.new_page()
        page.set_default_timeout(5500)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: requests.append(r.url) if r.url.startswith(("http:", "https:")) and not r.url.startswith(origin) else None)
        page.goto(origin+"index.html")
        page.get_by_role("heading", name="Your workbench").wait_for()
        return page
    page = open_page()
    def idle():
        deadline=time.monotonic()+8
        while page.evaluate("busy"):
            if time.monotonic()>deadline: raise AssertionError("Colour action still busy")
            page.wait_for_timeout(20)
    def goto(route):
        idle(); page.locator("#navigation").select_option(route)
        idle(); assert page.evaluate("ui.view")==route
    def click(action, value=None):
        q = '[data-action="'+action+'"]'+('' if value is None else '[data-v="'+value+'"]')
        page.locator(q).first.click(); idle()
    def select(id, value):
        page.locator("#"+id).select_option(value); idle()
    def state():
        return message({"action":"state"})
    def shot(name):
        page.evaluate("window.scrollTo(0,0);document.getElementById('notice').textContent=''")
        page.screenshot(path=str(out / name))
    shot("STYLE-X-Phase-03-Dashboard.png")
    for route in page.locator("#navigation option").evaluate_all("els=>els.map(e=>e.value)"):
        goto(route)
        assert page.locator("main h1").inner_text()
    print("PASS all 13 routes render offline.")
    goto("profile")
    page.locator("#hair").fill("Dark brown"); select("undertone","Cool"); click("saveManual")
    assert state()["profile"]["frames"][:2] == ["Charcoal","Gunmetal"]
    assert state()["profile"]["traits"]["hair"]=="Dark brown"
    goto("analysis")
    for i,answer in enumerate(["right","left","right","left","right"]): select("q"+str(i),answer)
    click("applyQuiz"); assert state()["profile"]["undertone"]=="Warm"
    click("pickAnalysis"); image=page.locator("#analysisPhoto")
    image.click(position={"x":70,"y":70}); image.click(position={"x":275,"y":65})
    select("filtered","on"); click("estimatePhoto"); assert page.locator("text=Filters or mixed lighting").count()==1
    select("filtered","off"); click("estimatePhoto"); click("applyPhoto")
    assert state()["profile"]["undertone"]=="Warm" and state()["profile"]["traits"]["confidence"]=="Low"
    for i,answer in enumerate(["left","right","left"]):
        select("photoPair",str(i)); select("photoVote",answer)
    click("applyPhoto"); assert state()["profile"]["undertone"]=="Cool"
    assert state()["profile"]["traits"]["method"]=="Local photo and drape comparison"
    assert state()["profile"]["skinTone"]==""
    print("PASS manual, questionnaire, photo quality controls, corrected estimates and shared eyewear profile.")
    goto("seasons")
    for s in page.locator("#season option").all_text_contents():
        select("season",s); assert page.locator("section h2").last.inner_text()==s
    click("applySeason","Bright Winter"); assert state()["profile"]["traits"]["season"]=="Bright Winter"
    goto("palette")
    select("group","Statement colours"); click("showColour","Deep teal"); click("fav"); click("tested"); click("basket")
    page.locator("#customHex").fill("#abc"); click("customBasket"); page.locator("#paletteName").fill("Two everyday colours"); click("saveBasket")
    assert state()["notebook"]["palettes"][0]["colours"]==["#216569","#AABBCC"]
    goto("drape")
    for i in range(7):
        select("drapePair",str(i))
        assert page.locator("#dlabel0").inner_text()!=page.locator("#dlabel1").inner_text()
    select("drapePair","2"); click("neutral")
    shot("STYLE-X-Phase-03-Draping.png")
    click("pickDrape"); click("keepDrape")
    images=page.locator(".portrait img"); original=images.first.get_attribute("src")
    assert images.count()==2 and images.nth(1).get_attribute("src")==original
    old=page.locator("#dlabel0").inner_text()
    page.locator("#bright0").focus(); page.keyboard.press("ArrowRight"); idle()
    assert page.locator("#dlabel0").inner_text()!=old and images.first.get_attribute("src")==original
    assert images.first.evaluate("e=>getComputedStyle(e).filter")=="none"
    click("saveDrape"); assert state()["notebook"]["photoID"]
    print("PASS twelve seasons, custom palettes, seven drapes, neutral mode and unchanged photo pixels.")
    goto("capsule")
    page.locator("#wardName").fill("My chinos");select("wardRole","Trousers");click("addGarment")
    select("kind","University wardrobe");page.locator("#budget").fill("4000");page.locator("#quote").fill("2000");click("saveCapsule")
    assert "Owned" in page.locator("main").inner_text() and "Defer" in page.locator("main").inner_text()
    goto("matcher")
    select("existing",state()["notebook"]["wardrobe"][0]["id"]);select("mode","Triadic");click("generate")
    assert page.evaluate("currentOutfit().colours.Trousers")==state()["notebook"]["wardrobe"][0]["hex"]
    click("pickGarment");assert page.locator("#garmentPhoto").is_visible()
    page.locator("#garmentPhoto").click(position={"x":265,"y":50});idle()
    assert page.locator("#anchorHex").input_value()=="#969696"
    select("anchorRole","Top");page.locator("#anchorHex").fill("#216569");select("mode","Analogous");click("generate")
    old=page.evaluate("({...currentOutfit().colours})");click("role","Belt")
    page.locator("#roleHex").fill("#a3b");click("replaceRole")
    new=page.evaluate("({...currentOutfit().colours})")
    assert [k for k in old if old[k]!=new[k]]==["Belt"] and new["Belt"]=="#AA33BB"
    page.locator("#outfitName").fill("My teal outfit");click("saveOutfit")
    goto("saved");click("openOutfit",state()["notebook"]["outfits"][0]["id"])
    assert page.locator("#outfitName").input_value()=="My teal outfit"
    click("adaptOutfit");assert "Near the face" in page.locator("main").inner_text()
    goto("weather")
    for w in ["Summer","Winter","Monsoon"]:select("weather",w);click("saveWeather",w)
    assert {"Summer","Winter","Monsoon"}.issubset({s["category"] for s in state()["notebook"]["palettes"]})
    goto("eastern");select("eItem","Khussa");select("eEvent","Eid");select("eWeather","Winter");click("editEastern")
    assert page.evaluate("currentOutfit().garments.Shoes")=="Khussa"
    goto("accessories");select("acc","Rings");select("finish","Silver");assert "Silver" in page.locator("main").inner_text()
    print("PASS wardrobe, PKR capsule, image extraction, non-top anchors, role replacement, outfits and weather palettes.")
    goto("learn")
    for s in page.locator("#lesson option").all_text_contents():
        select("lesson",s);assert page.locator("[lang=ur]").inner_text()
        assert page.locator("#teaching svg path").count()>7
    page.locator("#wheel").focus();old=page.locator("#hue").input_value();page.keyboard.press("ArrowRight")
    assert page.locator("#hue").input_value()!=old
    goto("home");page.locator("#glass").focus();page.keyboard.press("ArrowLeft");idle()
    assert prefs["glass"]<.68
    prefs.update(theme="dark",reduceMotion=True)
    page.close();page=open_page()
    assert page.locator("html").get_attribute("data-theme")=="dark"
    assert page.locator("html").evaluate("e=>e.classList.contains('noMotion')")
    shot("STYLE-X-Phase-03-Dark.png")
    goto("drape");assert page.locator(".portrait img").first.get_attribute("src")==original
    click("erasePhoto");assert not state()["notebook"].get("photoID")
    goto("saved");assert page.locator("text=My teal outfit").count()==1
    page.set_viewport_size({"width":390,"height":780})
    for route in ["home","profile","drape","matcher","capsule","saved","learn"]:
        goto(route);assert page.evaluate("document.documentElement.scrollWidth<=innerWidth"),route
    assert not errors,errors
    assert not requests,requests
    print("PASS nine bilingual lessons, glass, dark, reduced motion, narrow layouts, restart and portrait deletion.")
    print("PASS zero external network requests and zero uncaught browser errors.")
    browser.close()
