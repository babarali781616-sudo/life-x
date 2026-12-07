"""Exercise the shipped page with real local Swift persistence and a temporary fixture.
Usage: python3 tools/test_seasonal_ui.py /path/to/ColourBrowserFixture /tmp/screenshots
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
        if msg["action"]=="state":
            msg={**msg,"action":"seasonalState"}
        if msg["action"]=="liveWeather":
            raise RuntimeError("Offline weather fixture")
        args = [str(binary), directory]
        reply = subprocess.run(args, input=json.dumps(msg), text=True, capture_output=True, check=True)
        value = json.loads(reply.stdout)
        if msg["action"] == "seasonalState":
            value.update(prefs)
        return value
    context.expose_function("fixtureTransport", message)
    context.add_init_script("window.webkit={messageHandlers:{colour:{postMessage:body=>window.fixtureTransport(body)}}};")
    def open_page():
        page = context.new_page()
        page.set_default_timeout(5500)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: requests.append(r.url) if r.url.startswith(("http:", "https:")) and not r.url.startswith(origin) else None)
        page.goto(origin+"seasonal.html")
        page.get_by_role("heading", name="Seasonal workbench").wait_for()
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
    shot("STYLE-X-Phase-04-Dashboard.png")
    for route in page.evaluate("Object.keys(rooms)"):
        goto(route); assert page.locator("main h1").inner_text()
    print("PASS 13 seasonal screens and the education guide open offline.")
    goto("climate")
    page.locator("#temperature").fill("35"); page.locator("#humidity").fill("82"); select("rain","Showers");select("sSeason","Monsoon")
    click("applyConditions"); assert state()["seasonal"]["humidity"]==82
    assert "Ventilated rain shell" in page.locator("main").inner_text()
    page.locator("summary").click()
    page.locator("#bound3").fill("11"); click("applyConditions")
    assert state()["seasonal"]["thresholds"]==[5,12,20,27,35]
    page.locator("#bound3").fill("27"); click("fetchWeather")
    assert state()["seasonal"]["temperature"]==35
    goto("fabric"); page.locator("#fabricSearch").fill("khaddar"); click("fabricSearch")
    assert page.locator(".fabricbutton").count()==1; click("openFabric","Khaddar")
    assert "180–320" in page.locator("#fabricDetail").inner_text()
    click("allFabrics");shot("STYLE-X-Phase-04-Fabrics.png")
    for route in ["summer","winter","transition"]:
        goto(route)
        for group in page.locator("#garGroup option").all_text_contents():
            select("garGroup",group); select("garItem",page.locator("#garItem option").last.inner_text())
            assert page.locator("main .fact").count()>=2
    goto("eastWear");select("cut","Long kurta");select("neck","Shorter");select("eastEvent","Weddings");select("eastSeason","Winter");select("shoe","Khussa")
    assert "low stand" in page.locator("main").inner_text();click("editEasternWear")
    assert page.locator("#gar3").input_value()=="Khussa"
    print("PASS weather, edits, offline fallback, fabric search, garment ranges and Eastern decisions.")
    goto("collection")
    for c in page.locator("#sCollection option").all_text_contents():
        select("sCollection",c);assert page.locator(".clothOutfit svg").count()==1
    click("editCollection");page.locator("#sName").fill("Campus training")
    page.locator("#gar0").fill("My Henley");click("saveSeasonOut")
    stored=state()["notebook"]["outfits"][0]
    assert stored["garments"]["Top"]=="My Henley" and stored["seasonal"]["template"]=="Athletic Casual"
    select("campusGroup","Winter");click("sPage","1");click("openTemplate")
    page.locator("#sName").fill("Winter seminar")
    page.locator("#gar2").fill("My thick cardigan");page.locator("#fab2").fill("Merino wool");page.locator("#sLow").fill("3")
    click("saveSeasonOut")
    assert state()["notebook"]["outfits"][-1]["seasonal"]["low"]==3
    goto("shapes")
    for item in page.locator("#sShape option").all_text_contents():
        select("sShape",item)
        assert page.locator("svg.shape").count()==4
        left=page.locator("#shape0").inner_html();right=page.locator("#shape1").inner_html()
        page.locator("#width0").focus();page.keyboard.press("ArrowRight")
        assert page.locator("#shape0").inner_html()!=left and page.locator("#shape1").inner_html()==right
    select("sShape","Short / long kameez");shot("STYLE-X-Phase-04-Shapes.png")
    goto("tailoring");select("tailorPurpose","Linen trousers");page.locator("#m0").fill("81");click("sTailorPreview")
    assert "81.00 cm" in page.locator(".tailorcard").inner_text()
    assert "پہن" in page.locator(".tailorcard").inner_text()
    click("sTailorSave");assert state()["cardCount"]==1
    goto("capsule");page.locator("#wardName").fill("Existing campus polo");click("addGarment")
    goto("plan");select("planKind","University wardrobe");page.locator("#planCount").fill("14");page.locator("#laundry").fill("8")
    page.locator("#planBudget").fill("3200");page.locator("#planQuote").fill("1600");click("savePlan")
    assert "Existing campus polo" in page.locator("main").inner_text() and "Defer" in page.locator("main").inner_text()
    assert "3,200" in page.locator("main").inner_text()
    goto("capsule");click("saveCapsule");assert state()["notebook"]["capsule"]["laundryDays"]==8
    print("PASS collections, template editing, profile-store integration, nine shape studies, bilingual tailor cards and budget/laundry.")
    goto("care")
    for t in range(10):
        select("careTopic",str(t));assert page.locator("main .fact").count()>=2
    goto("lessons")
    for i in range(9):
        select("sLesson",str(i));click("lessonAnswer","a"); assert page.locator("[lang=ur]").inner_text()
    goto("atelier");page.locator("#sBlur").focus();page.keyboard.press("ArrowRight");idle();assert state()["seasonal"]["blur"]==6
    page.locator("#glass").focus();page.keyboard.press("ArrowLeft");idle();assert prefs["glass"]<.68
    prefs.update(theme="dark",reduceMotion=True)
    page.close();page=open_page();assert page.locator("html").get_attribute("data-theme")=="dark"
    assert page.locator("html").evaluate("e=>e.classList.contains('noMotion')")
    shot("STYLE-X-Phase-04-Dark.png")
    goto("campus");click("sOpenSaved",state()["notebook"]["outfits"][-1]["id"])
    assert page.locator("#sName").input_value()=="Winter seminar"
    assert page.locator("#fab2").input_value()=="Merino wool"
    page.set_viewport_size({"width":390,"height":780})
    for route in page.evaluate("Object.keys(rooms)"):
        goto(route);assert page.evaluate("document.documentElement.scrollWidth<=innerWidth"),route
    assert not errors,errors
    assert not requests,requests
    print("PASS educational activities, care, glass/blur, dark and reduced motion, restart persistence and 390px layouts. Zero external page requests or uncaught browser errors.")
    browser.close()
