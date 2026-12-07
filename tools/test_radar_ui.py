"""Exercise the shipped page with real local Swift persistence and a temporary fixture.
Usage: python3 tools/test_stylist_ui.py /path/to/ColourBrowserFixture /tmp/screenshots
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
    # Local illustrated garment fixture. No personal or downloaded photograph is used.
    fixture = Image.new("RGB", (600, 480), "#d8d4c6")
    draw = ImageDraw.Draw(fixture)
    shirt=[(192,98),(265,65),(335,65),(408,98),(481,313),(432,331),(387,204),(396,407),(207,407),(214,204),(168,331),(119,313)]
    draw.polygon([(x+4,y+8) for x,y in shirt], fill="#bbb8ae")
    draw.polygon(shirt,fill="#e9e8dd",outline="#aaa99e",width=3)
    draw.polygon([(265,65),(300,91),(276,128),(252,84)],fill="#fbfaf0",outline="#aaa99e")
    draw.polygon([(335,65),(300,91),(324,128),(348,84)],fill="#fbfaf0",outline="#aaa99e")
    draw.line([(300,92),(300,403)],fill="#c8c7bb",width=4)
    draw.line([(342,157),(374,157),(372,193),(356,203),(342,193),(342,157)],fill="#c2c1b8",width=2)
    for y in range(122,399,37):
        draw.ellipse((296,y-3,302,y+3),fill="#b5b4ad")
    draw.line([(210,396),(295,400),(391,396)], fill="#c4c2b8",width=2)
    fixture.save(root / "input.jpg", quality=94)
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
            msg={**msg,"action":"radarState"}
        if msg["action"]=="liveWeather":
            raise RuntimeError("Offline weather fixture")
        if msg["action"]=="openAdvancedStylist":
            prefs["wardrobeDraft"]=msg["value"];return True
        if msg["action"]=="providerStatus":
            return {"base":"http://127.0.0.1:3141/v1","model":"synthetic","tested":True,"enabled":True}
        if msg["action"]=="providerRank":
            return {"choice":"INVALID","factor":"invented"}
        if msg["action"]=="radarRefresh":
            raise RuntimeError("Offline fixture: publisher unreachable")
        if msg["action"]=="radarAlerts":
            return False
        args = [str(binary), directory]
        reply = subprocess.run(args, input=json.dumps(msg), text=True, capture_output=True, check=True)
        value = json.loads(reply.stdout)
        if msg["action"] == "radarState":
            value.update(prefs);value["timetable"]=[dict(name="Seminar",weekdays=[2,3])]
        return value
    context.expose_function("fixtureTransport", message)
    context.add_init_script("window.webkit={messageHandlers:{colour:{postMessage:body=>window.fixtureTransport(body)}}};")
    def open_page():
        page = context.new_page()
        page.set_default_timeout(5500)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: requests.append(r.url) if r.url.startswith(("http:", "https:")) and not r.url.startswith(origin) else None)
        page.goto(origin+"radar.html")
        page.get_by_role("heading", name="Fashion Radar.").wait_for()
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
    def detail(text):
        page.locator('summary').filter(has_text=text).first.click()
    import uuid
    def uid(): return str(uuid.uuid4()).upper()
    def fill(k,v): page.locator('#'+k).fill(str(v))
    def cmd(v):message({"action":"wardrobeCommand","rev":state()["bookRev"],"value":v,"media":[]})
    def item(name,role,cat,sub,colour,status="Available"):
        d={**state()["itemDefaults"],"category":cat,"subcategory":sub,"status":status,"styles":["Minimalist"],"fit":"Regular","fabric":"Linen","added":"2026-04-13"}
        g=dict(id=uid(),role=role,name=name,hex=colour,details=d);cmd(dict(op="item",item=g));return g["id"]
    routes=page.evaluate("Object.keys(pages7)")
    for name in routes:
        goto(name);assert page.locator("main h1").count()==1, name
    assert len(routes)==17
    goto("radar");shot("STYLE-X-Phase-07-Dashboard.png")
    timings=page.evaluate("""()=>Array.from({length:15},()=>{const t=performance.now();render();document.getElementById('main').getBoundingClientRect();return performance.now()-t}).sort((a,b)=>a-b)""")
    print("Dashboard render + layout median with 12 stored trends, empty wardrobe and warm Chromium process:",round(timings[len(timings)//2],2),"ms")
    assert state()["radar"].get("lastSuccess") is None
    goto("future");assert "Luminous Blue" in page.locator("main").inner_text()
    detail("Filter research");select("rf_year","2030")
    assert "No reviewed records" in page.locator("main").inner_text()
    click("unfilter");click("read7");assert "Published" not in page.title()
    page.locator("main summary").first.click();assert "2025-04-29" in page.locator("main").inner_text()
    click("mark7");goto("saved");assert "Luminous Blue" in page.locator("main").inner_text()
    click("read7");click("boardTrend");fill("itemNote","Campus accent");fill("itemPalette","#2455C3, #FFFFEF");click("pickBoard");click("saveItem")
    assert state()["radar"]["journal"]["boards"][0]["items"][0]["photo"]
    click("exportBoard");assert "data:image/jpeg;base64," in (root/"board.html").read_text()
    click("inspirePlan");assert len(state()["radar"]["journal"]["plans"])==1
    click("editItem");fill("itemNote","Edited accent");click("saveItem")
    fill("itemTitle","Reference two");click("saveItem")
    ids=[i["id"] for i in state()["radar"]["journal"]["boards"][0]["items"]]
    click("compareItem",ids[0]);click("compareItem",ids[1]);assert "Side-by-side comparison" in page.locator("main").inner_text()
    shot("STYLE-X-Phase-07-Moodboard.png");fill("newBoard","My field notes");click("createBoard")
    assert len(state()["radar"]["journal"]["boards"])==11
    g=item("Campus linen shirt","Top","Tops","Shirts","#E8ECE4")
    page.reload();page.get_by_role("heading",name="Fashion Radar.").wait_for()
    goto("summer");click("plan7","summer/0");plans=state()["radar"]["journal"]["plans"]
    assert g in plans[-1]["garments"];shot("STYLE-X-Phase-07-Planner.png")
    goto("winter");click("plan7","winter/3");assert state()["radar"]["journal"]["plans"][-1]["period"].startswith("Winter")
    goto("sources");click("refresh7");page.wait_for_function("!U.refreshing")
    assert state()["radar"].get("lastSuccess") is None
    fill("tTitle","Fixture record");fill("eSource","Fixture publication");fill("eUrl","https://example.org/collection");fill("ePub","2026-01-01");fill("eYear","2027");fill("eSummary","A fixture garment.");fill("eCaveat","Fixture only.");click("review7")
    assert len(state()["radar"]["trends"])==13
    goto("settings");fill("city7","Gujrat");fill("weight0","4");fill("blur7","3");fill("opacity7","76");click("settings7")
    assert state()["radar"]["journal"]["preferences"]["city"]=="Gujrat"
    page.evaluate("document.getElementById('glass7').value='0.3';document.getElementById('glass7').dispatchEvent(new Event('change',{bubbles:true}))");idle()
    assert prefs["glass"]==0.3
    prefs.update(theme="dark",reduceMotion=True);page.reload();page.get_by_role("heading",name="Fashion Radar.").wait_for();shot("STYLE-X-Phase-07-Dark.png")
    assert "noMotion" in page.locator("html").get_attribute("class");assert page.locator("html").get_attribute("data-theme")=="dark"
    page.set_viewport_size(dict(width=550,height=740));goto("summer");assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    goto("boards");assert "Edited accent" in page.locator("main").inner_text()
    # Use the shipped Phase 06 conversation screen and the same persisted notebook.
    page.set_viewport_size(dict(width=1120,height=890));page.goto(origin+"stylist.html")
    page.get_by_role("heading",name="The personal stylist.").wait_for()
    goto("chat6");fill("question6","Which colour forecast should I consider for Summer 2027?");click("sendChat")
    chat=state()["stylist"]["chats"][0]["turns"][-1]["answer"]
    assert "Published forecast" in chat and "wgsn.com/" in chat and "FA070000" in chat,chat
    assert not errors,errors
    assert not requests,requests
    browser.close()
    print("PASS 17 offline routes; year filter, timeline, bookmarks, local photo, HTML export, compare/edit, restart, seasonal and inspiration plans, owned garment, feed failure, manual citation, profile settings, dark theme, reduced motion and narrow layout.")
