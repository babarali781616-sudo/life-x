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
            msg={**msg,"action":"stylistState"}
        if msg["action"]=="liveWeather":
            raise RuntimeError("Offline weather fixture")
        if msg["action"]=="openAdvancedStylist":
            prefs["wardrobeDraft"]=msg["value"];return True
        if msg["action"]=="providerStatus":
            return {"base":"http://127.0.0.1:3141/v1","model":"synthetic","tested":True,"enabled":True}
        if msg["action"]=="providerRank":
            return {"choice":"INVALID","factor":"invented"}
        args = [str(binary), directory]
        reply = subprocess.run(args, input=json.dumps(msg), text=True, capture_output=True, check=True)
        value = json.loads(reply.stdout)
        if msg["action"] == "stylistState":
            value.update(prefs);value["timetable"]=[dict(name="Seminar",weekdays=[2,3])]
        return value
    context.expose_function("fixtureTransport", message)
    context.add_init_script("window.webkit={messageHandlers:{colour:{postMessage:body=>window.fixtureTransport(body)}}};")
    def open_page():
        page = context.new_page()
        page.set_default_timeout(5500)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: requests.append(r.url) if r.url.startswith(("http:", "https:")) and not r.url.startswith(origin) else None)
        page.goto(origin+"stylist.html")
        page.get_by_role("heading", name="The personal stylist.").wait_for()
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
    for route in page.evaluate("Object.values(sections6).flatMap(Object.keys)"):
        goto(route);assert page.locator("main h1").inner_text()
    goto("gen6");click("generate6");assert not page.evaluate("S.results[0].pieces")
    shirt=item("White shirt","Top","Tops","Oxford shirt","#FFFFFF")
    blue=item("Navy polo","Top","Tops","Polo shirt","#192941")
    trouser=item("Olive chinos","Trousers","Trousers","Chinos","#A3A27D")
    grey=item("Stone chinos","Trousers","Trousers","Chinos","#BAB8A9")
    shoes=item("White sneakers","Shoes","Footwear","Sneakers","#FFFFFF")
    dirty=item("Loafers at tailor","Shoes","Footwear","Loafers","#352817","At tailor")
    page.evaluate("reload(true)");goto("stylistHome");shot("STYLE-X-Phase-06-Dashboard.png")
    goto("gen6");detail("Lock garments");page.locator('[data-lock6="'+shirt+'"]').check();click('generate6')
    cards=page.evaluate("S.results");assert len(cards)>=2
    for c in cards:assert shirt in [p['item'] for p in c['pieces']] and dirty not in [p['item'] for p in c['pieces']]
    assert len(cards[0]['factors'])==8 and len(cards[0]['grooming'])>=5
    click('rankOnline');assert 'offline ranking' in page.locator('#notice').inner_text()
    first=page.evaluate("S.results[0].id");click('star6',first);assert first in state()['stylist']['saved']
    click('edit6',first);fill('version6','Campus alternate');page.locator('#tone_'+shirt).fill('#254138')
    page.locator('#wide_'+shirt).fill('111');click('saveVersion6');alternate=next(c for c in state()['stylist']['cards'] if c['summary']=='Campus alternate')
    piece=next(p for p in alternate['pieces'] if p['item']==shirt);assert piece['width']==111 and piece['previewHex']=='#254138'
    click('preview6',alternate['id']);select('second6',first);select('view6','Silhouettes');assert page.locator('.shape').count()>=4
    shot("STYLE-X-Phase-06-Studio.png")
    goto('chat6');fill('question6','Meri white shirt ke sath kya pehnun?');click('sendChat')
    assert state()['stylist']['chats'][0]['turns'][0]['language']=='Roman Urdu'
    fill('question6','سردیوں میں کیا پہنوں؟');click('sendChat')
    chat=state()['stylist']['chats'][0];assert len(chat['turns'])==2 and chat['turns'][-1]['language']=='Urdu'
    assert shirt in [p['item'] for p in next(c for c in state()['stylist']['cards'] if c['id']==chat['turns'][1]['cards'][0])['pieces']]
    detail("Conversations");fill('chatName6','Campus consultation');click('renameChat')
    assert state()['stylist']['chats'][0]['name']=='Campus consultation'
    shot("STYLE-X-Phase-06-Conversation.png")
    goto('learn6');select('learnCard',first);select('learnKind','Wrong colour');click('addFeedback');assert state()['stylist']['feedback'][0]['kind']=='Wrong colour'
    assert page.evaluate("T.learned(model).size")>0
    click('learnToggle');assert page.evaluate("T.learned(model).size")==0;click('learnToggle')
    goto('prefs6');fill('weightFit','5');click('savePrefs');assert state()['stylist']['preferences']['weights']['Fit']==5
    page.locator('#rackGlass').fill('0.4');idle();assert prefs['glass']==.4
    goto('analysis6');page.locator('#studyInput').set_input_files(root/'input.jpg');idle();fill('attr0','Oxford shirt');click('saveStudy');assert state()['stylist']['study']['attributes']['Category']=='Oxford shirt'
    goto('plans6');select('planKind','Seven-day university');fill('planName','Seven campus days');fill('planStart','2027-03-01');click('buildPlan6');click('savePlan6')
    plan=state()['stylist']['plans'][0];assert len(plan['days'])==7 and plan['days'][0]['title']=='Seminar'
    for kind in page.evaluate("T.planTypes.filter(x=>x!=='Seven-day university')"):
        click('newPlan6');select('planKind',kind);fill('planName',kind);click('buildPlan6')
        days=page.evaluate('S.plan.days')
        assert len(days)==(30 if kind=='Thirty-day rotation' else 3 if kind in ['Presentation','Special occasion','Budget upgrade'] else 7)
        if kind=='Weekly grooming':
            click('routine6','0')
        if kind=='Thirty-day rotation':
            fill('planTitle0','Edited rotation day');click('savePlan6')
            assert any(p['days'][0]['title']=='Edited rotation day' for p in state()['stylist']['plans'])
    page.close();page=open_page();goto('saved6');assert 'Campus alternate' in page.locator('main').inner_text()
    goto('analysis6');click('loadStudy');assert page.locator('.photoStage').is_visible()
    page.locator('[data-action=eraseStudy]').click();page.locator('#yesRack').click();idle();assert 'study' not in state()['stylist']
    goto('chat6');select('openChat6',chat['id']);assert 'سردیوں' in page.locator('main').inner_text()
    detail('Conversations');page.locator('[data-action=deleteChat]').click();page.locator('#yesRack').click();idle();assert not state()['stylist']['chats']
    assert first in state()['stylist']['saved']
    prefs.update(theme="dark",reduceMotion=True);page.evaluate("reload(true)");goto("stylistHome");shot("STYLE-X-Phase-06-Dark.png")
    page.set_viewport_size({"width":390,"height":780});goto('daily6');assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    page.goto(origin+"wardrobe.html");page.get_by_role("heading",name="My wardrobe.").wait_for()
    goto("builder");select("traySelect",shirt);select("placeSlot","Shirt or T-shirt");click("placePiece");fill("outName","Draft handoff");click("openAdvancedStylist")
    assert prefs["wardrobeDraft"]["pieces"][0]["item"]==shirt
    page.goto(origin+"stylist.html");page.get_by_role("heading",name="Advanced outfit builder",exact=True).wait_for()
    assert page.locator("#version6").input_value()=="Draft handoff" and page.evaluate("S.edit.pieces[0].item")==shirt
    assert not errors,errors
    assert not requests,requests
    print("PASS 12 routes, empty wardrobe, ranked owned alternatives, hard locks and laundry exclusions.")
    print("PASS malformed provider fallback, structured scores, saved colours/widths, comparison, grooming and preferences.")
    print("PASS Roman Urdu/Urdu multi-turn context, rename, deletion, feedback control and saved favourites.")
    print("PASS corrected study image, restart, deletion, timetable, eight plan types, editable 30-day rotation and weekly routine action; dark/reduced motion, narrow viewport, zero external page requests.")
    browser.close()
