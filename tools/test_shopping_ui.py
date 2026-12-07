"""Exercise the shipped page with real local Swift persistence and a temporary fixture.
Usage: python3 tools/test_shopping_ui.py /path/to/ColourBrowserFixture /tmp/screenshots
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
            msg={**msg,"action":"shopState"}
        if msg["action"]=="liveWeather":
            raise RuntimeError("Offline weather fixture")
        if msg["action"] in ["shopAlerts","shopSchedule"]:return True
        if msg["action"]=="shopRetail":raise RuntimeError("Retailer offline")
        args = [str(binary), directory]
        reply = subprocess.run(args, input=json.dumps(msg), text=True, capture_output=True, check=True)
        value = json.loads(reply.stdout)
        if msg["action"] == "shopState":
            value.update(prefs);value["calendarDay"]="2026-12-07";value["routine8"]=[];value["supplies8"]=[];value["timetable"]=[dict(id="course",name="Design presentation",periods=[dict(id="weekly",weekday=2,time="10:30")])]
        return value
    context.expose_function("fixtureTransport", message)
    context.add_init_script("window.webkit={messageHandlers:{colour:{postMessage:body=>window.fixtureTransport(body)}}};")
    def open_page():
        page = context.new_page()
        page.set_default_timeout(5500)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: requests.append(r.url) if r.url.startswith(("http:", "https:")) and not r.url.startswith(origin) else None)
        page.goto(origin+"shopping.html")
        page.locator("main h1,main .note").first.wait_for()
        assert page.locator('main h1').count(), (page.locator('main').inner_text(),errors)
        return page
    page = open_page()
    def idle():
        deadline=time.monotonic()+8
        while page.evaluate("busy"):
            if time.monotonic()>deadline: raise AssertionError("Colour action still busy")
            page.wait_for_timeout(20)
    def goto(route):
        idle(); page.locator("#navigation").select_option(route)
        idle(); assert page.evaluate("ui.view")==route;assert not errors,(route,errors)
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
    for key in page.evaluate("Object.keys(nav8)"):
        goto(key)
        assert page.locator("main h1").count()==1,key
    goto("budget")
    fill("cap0","10000.50");fill("cap1","45000");click("saveBudget")
    assert state()["shopping"]["budgets"][0]["limits"]["Monthly"]==1000050
    goto("wish");click("new8");fill("iName","Linen Oxford");fill("iTarget","2450");select("iStatus","Planned")
    click("pick8");click("saveItem8")
    ledger=state()["shopping"];assert len(ledger["items"])==1 and not ledger["expenses"]
    key=ledger["items"][0]["id"];assert ledger["items"][0]["photo"]
    click("itemCompare",key);fill("retName","Fixture shop");fill("retTitle","Oxford · medium");fill("retPrice","2500");fill("retShip","100");click("saveQuote")
    assert state()["shopping"]["listings"][0]["history"][0]["shipping"]==10000
    click("observe8");fill("retPrice","2400");fill("retShip","0");click("saveQuote")
    click("lookup8");assert "Lookup unavailable" in page.locator("#notice").inner_text()
    assert len(state()["shopping"]["listings"][0]["history"])==2
    goto("list");click("edit8",key);click("buy8");assert not state()["shopping"]["expenses"]
    fill("paid8","2400.25");click("buy8")
    assert page.evaluate("ui.view")=="history8",page.locator("#notice").inner_text()
    st=state();assert st["shopping"]["expenses"][0]["total"]==240025 and [g["id"] for g in st["notebook"]["wardrobe"]].count(key)==1
    garment=next(g for g in st["notebook"]["wardrobe"] if g["id"]==key)
    img=message(dict(action='wardrobeImage',id=garment['details']['images'][0],size='thumbnail'))
    assert img['mime']=='image/jpeg' and img['data']
    detail("Linen Oxford");fill("cost"+key,"2399.75");click("correct8",key)
    assert state()["shopping"]["expenses"][0]["total"]==239975
    page.close();page=open_page();goto("history8");assert "2,399.75" in page.locator("main").inner_text()
    top=item("Ivory shirt","Top","Tops","Casual shirt","#E3DED1");trousers=item("Olive chinos","Trousers","Trousers","Chinos","#5D6550");shoe=item("Derby shoes","Shoes","Footwear","Dress shoes","#292D2B")
    page.evaluate("reload(true)")
    goto("today8");click("wearLook","0");click("wearLook","0");assert len(state()["ledger"]["wears"])==1
    click("weather8");assert "Offline weather" in page.locator("#notice").inner_text()
    click("assignLook","0");fill("evName","Studio review");click("saveEvent");assert state()["shopping"]["entries"][0]["pieces"]
    click("closeEvent");click("class8");click("saveEvent");eid=state()["shopping"]["entries"][-1]["id"]
    assert state()["shopping"]["entries"][-1]["source"]=="course/weekly"
    fill("evDay","2026-12-08");click("saveEvent");assert state()["shopping"]["entries"][-1]["day"]=="2026-12-08"
    click("closeEvent");shot("STYLE-X-Phase-08-Calendar.png")
    goto("weekly");click("generateRot");assert page.locator("main").get_by_text("Rotation preview").count()==1
    click("saveRot");assert state()["shopping"]["rotations"]
    goto("occasion8");fill("occTitle","Winter gathering");fill("occDay","2026-12-20");click("makeOcc")
    page.locator("[data-checkocc]").first.check();idle();assert state()["shopping"]["occasions"][0]["done"]
    goto("quality");select("qualityItem",key);page.locator("#qc0").check();click("saveChecks")
    assert state()["shopping"]["items"][0]["checks"]
    fill("fabricCost","450");fill("fabricQty","2.5");fill("stitchCost","575");fill("alterCost","0");fill("readyCost","2000");click("tailCost")
    assert "1,700" in page.locator("main").inner_text()
    click("tail8","tailorPreview");assert page.locator("main pre").inner_text().strip()
    goto("sim");click("simulate");assert page.locator("main h1").count()
    goto("seasonal8")
    for season in ["Summer 2028","Winter 2028–2029","Gym","Wedding","Interview","Future season"]:
        select("seasonPlan",season);assert page.locator(".cards7 article").count()>0,season
    goto("groom8");fill("gName","Daily cleanser");fill("gPurchased","2026-12-05");fill("gPrice","900");click("saveGroom")
    fill("gQty","Half");click("saveGroom");assert len(state()["shopping"]["expenses"])==2
    detail("Notifications");select("notifyFreq","Daily");page.locator("#notify9").check();click("notifySet")
    detail("Notifications");select("notifyFreq","Off");click("notifySet");assert state()["shopping"]["settings"]["frequency"]=="Off"
    goto("care8");page.locator('[name="batch8"][value="'+shoe+'"]').check();click("batch8")
    assert next(g for g in state()["notebook"]["wardrobe"] if g["id"]==shoe)["details"]["status"]=="Washing"
    fill("ctTitle","Laundry morning");click("saveTask");assert state()["shopping"]["maintenance"][0]["title"]=="Laundry morning"
    goto("today8");assert not page.locator('[data-action="assignLook"]').count()
    goto("reports8");click("exReport","CSV");assert "3299.75" in (root/"report.txt").read_text()
    goto("shop");shot("STYLE-X-Phase-08-Dashboard.png")
    times=page.evaluate("""()=>Array.from({length:15},()=>{const start=performance.now();render();document.querySelector('main').getBoundingClientRect();return performance.now()-start}).sort((a,b)=>a-b)""")
    print("Warm Chromium dashboard render and layout median (15 repetitions, four garments):",round(times[7],2),"ms")
    detail("Appearance");page.locator("#glass8").fill("0.4");page.locator("#glass8").dispatch_event("change");idle();assert prefs["glass"]==0.4
    digest=page.evaluate("""()=>{const m=clone(model);m.shopping.settings={...m.shopping.settings,alerts:['Laundry'],frequency:'Daily',quietFrom:22,quietUntil:8};m.shopping.maintenance=[{day:'2026-12-07',interval:0,rest:[],time:'23:20',kind:'Laundry',title:'Wash',done:false}];return notices8(m,'2026-12-07')}""")
    assert len(digest)==1 and digest[0]["day"]=="2026-12-08" and digest[0]["hour"]==8
    goto("budget");shot("STYLE-X-Phase-08-Budget.png")
    prefs.update(theme="dark",reduceMotion=True);page.evaluate("reload(true)");goto("shop");shot("STYLE-X-Phase-08-Dark.png")
    assert page.evaluate("document.documentElement.classList.contains('noMotion')")
    page.set_viewport_size(dict(width=410,height=780));goto("calendar8")
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth+1")
    page.close();page=open_page();assert len(state()["shopping"]["entries"])>=3
    page.goto(origin+"stylist.html");page.get_by_role("heading",name="The personal stylist.").wait_for()
    goto("chat6");fill("question6","Mere paas 10,000 PKR hain, kya khareedun?");click("sendChat")
    assert "Kharch ki had" in page.locator(".bubble.answer").last.inner_text()
    assert state()["stylist"]["chats"][0]["turns"][-1]["language"]=="Roman Urdu"
    assert not errors and not requests,(errors,requests)
    print("PASS 16 offline routes, PKR budgets, attached photo, actual purchase and correction, quote history, research failure, Swift process restart, timetable, calendar, rotation, grooming, reminders, laundry, reports, themes, reduced motion and compact layout.")
    browser.close()
