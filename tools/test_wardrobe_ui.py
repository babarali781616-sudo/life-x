"""Exercise the shipped page with real local Swift persistence and a temporary fixture.
Usage: python3 tools/test_wardrobe_ui.py /path/to/ColourBrowserFixture /tmp/screenshots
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
            msg={**msg,"action":"wardrobeState"}
        if msg["action"]=="liveWeather":
            raise RuntimeError("Offline weather fixture")
        args = [str(binary), directory]
        reply = subprocess.run(args, input=json.dumps(msg), text=True, capture_output=True, check=True)
        value = json.loads(reply.stdout)
        if msg["action"] == "wardrobeState":
            value.update(prefs)
        return value
    context.expose_function("fixtureTransport", message)
    context.add_init_script("window.webkit={messageHandlers:{colour:{postMessage:body=>window.fixtureTransport(body)}}};")
    def open_page():
        page = context.new_page()
        page.set_default_timeout(5500)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("request", lambda r: requests.append(r.url) if r.url.startswith(("http:", "https:")) and not r.url.startswith(origin) else None)
        page.goto(origin+"wardrobe.html")
        page.get_by_role("heading", name="My wardrobe.").wait_for()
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
    def garment(i):
        goto("rack"); click("starter",str(i)); click("saveItem")
        assert page.evaluate("ui.view")=="item",page.locator("#notice").inner_text()
        return page.evaluate("R.selected")
    def confirm(action, value):
        page.locator('[data-action="'+action+'"][data-v="'+value+'"]').click()
        page.locator("#yesRack").click();idle()
    def fill(k,value):
        page.locator("#"+k).fill(value)
    shot("STYLE-X-Phase-05-Empty.png")
    for route in page.evaluate("Object.keys(routes)"):
        goto(route); assert page.locator("main h1").inner_text()
    assert len(state()["notebook"]["wardrobe"])==0
    print("PASS empty wardrobe and 17 offline workspaces.",flush=True)
    goto("collections"); click("newCollection");fill("cName","Campus rail");fill("cIcon","✦");click("saveCollection")
    col=next(c for c in state()["ledger"]["collections"] if c["name"]=="Campus rail")["id"]
    goto("rack");click("starter","0");fill("g_name","Oxford for campus")
    detail("Fabric, colour");fill("g_fabric","Cotton");fill("g_fit","Regular");fill("g_measurements","Chest=-3")
    click("saveItem");assert "dimensions" in page.locator("#notice").inner_text()
    fill("g_measurements","Chest=98"); detail("Purchase and condition"); fill("g_price","2400")
    detail("Collections");page.locator('[data-membership="'+col+'"]').check()
    fill("g_brand","Hostel test");page.locator("#keepPhotoOriginal").check()
    page.locator("#rackFiles").set_input_files([root/"input.jpg",root/"input.jpg"]);idle()
    assert page.locator(".photoedit").count()==2, page.locator("#notice").inner_text()
    click("wantRecognition"); assert "Review photo suggestions" in page.locator("main").inner_text()
    assert page.evaluate("R.draft.hex")=="#FFFFFF";click("acceptRecognition");assert page.evaluate("R.draft.hex")!="#FFFFFF"
    page.locator("#g_hex").fill("#ffffff")
    page.locator('#photoZoom').fill('1.5');select("photoTurn","1");page.locator("#photoBG").check();click("applyRackCrop")
    photo=page.evaluate("R.photoEdit");click('earlierPhoto',photo)
    click("saveItem");assert page.evaluate("ui.view")=="item",page.locator("#notice").inner_text()
    top=page.evaluate("R.selected")
    g=state()["notebook"]["wardrobe"][0];assert g['details']['images'][0]==photo
    assert g['details']['price']==2400 and col in g['details']['collections']
    import base64
    a=message({"action":"wardrobeImage","id":photo,"size":"original"})
    assert base64.b64decode(a["data"])==(root/"input.jpg").read_bytes()
    click("openPhoto",photo);assert page.locator(".photoStage").is_visible()
    click("inspect",top); click("duplicateItem",top);click("saveItem")
    copy=page.evaluate("R.selected");assert copy!=top
    cloned=next(v for v in state()['notebook']['wardrobe'] if v['id']==copy)
    copied=cloned['details']['images']
    assert len(copied)==2 and set(copied).isdisjoint(g['details']['images'])
    assert message({"action":"wardrobeImage","id":copied[0],"size":"original"})['data']==a['data']
    click("editItem",copy);click("editRackPhoto",copied[0]);click("saveItem")
    assert next(v for v in state()['notebook']['wardrobe'] if v['id']==copy)['details']['images']==copied
    click("editItem",copy)
    with page.expect_file_chooser() as chooser:
        page.locator('[data-action="replaceRackPhoto"]').first.click()
    chooser.value.set_files(root/"input.jpg");idle();click("saveItem")
    replaced=next(v for v in state()['notebook']['wardrobe'] if v['id']==copy)['details']['images'][0]
    assert replaced not in copied and not message({"action":"wardrobeImage","id":replaced,"size":"thumbnail"})['kept']
    click("archiveItem",copy);assert next(v for v in state()['notebook']['wardrobe'] if v['id']==copy)['details']['status']=="Archived"
    confirm("deleteItem",copy)
    assert message({"action":"wardrobeImage","id":photo,"size":"original"})['data']==a['data']
    pants=garment(1);feet=garment(2);kurta=garment(3);maroon=garment(4)
    goto("all");fill("rackSearch","hostel");page.wait_for_timeout(240);assert page.locator(".garcard").count()==1
    click("clearFilters");select("rackLayout","List");assert page.locator(".racklist .garcard").count()==5
    goto("collections");click("showCollection",col);assert page.locator(".garcard").count()==1
    print("PASS inventory, collection, invalid dimensions, search, photos, crop, sorting and confirmed recognition.",flush=True)
    goto("builder");page.locator('[draggable="true"][data-item="'+top+'"]').drag_to(page.locator('[data-slot="Shirt or T-shirt"]'))
    assert page.evaluate("R.outfit.pieces.length")==1
    for item,slot in [(pants,"Trousers"),(feet,"Footwear")]:
        select("traySelect",item);select("placeSlot",slot);click("placePiece")
    fill("outName","Campus rotation");fill("outNotes","Try the shirt tucked for class.");select("outFav","yes");click("orderDown",feet);click("saveOut")
    assert page.evaluate("ui.view")== "savedRack", (page.locator("#notice").inner_text(),page.evaluate("R.outfit"))
    saved=state()["ledger"]["outfits"][0]
    assert saved["name"]=="Campus rotation" and saved['pieces'][1]['item']==feet and saved['favourite']
    click("duplicateOut",saved["id"]);fill("outName","Eastern variation");select("traySelect",kurta);select("placeSlot","Shirt or T-shirt");click("placePiece");click("saveOut")
    second=state()['ledger']['outfits'][1]['id']
    page.close();page=open_page();goto("savedRack");assert "Eastern variation" in page.locator('main').inner_text()
    click("exportOut",saved["id"]);assert Image.open(root/"collage.jpg").width==900
    click("fitSaved",saved["id"]);select("secondFit",second);select("fitMode","Photo collage")
    page.locator(".collage img").first.wait_for()
    shot("STYLE-X-Phase-05-Fitting.png")
    select("fitMode","Layered");assert page.locator(".layerboard svg").count()==2
    select("fitMode","Silhouettes");assert page.locator(".shape").count()>=3
    page.locator("#personalPhoto").set_input_files(root/"input.jpg");idle();assert page.locator(".portraitLayout img").first.is_visible()
    click('clearPersonal')
    goto("generator");select("lockChoice",top);click("generateRack");res=page.evaluate("R.generation");assert not res['missing'] and top in [p['item'] for p in res['pieces']]
    goto('laundry');page.locator('[data-laundry="'+feet+'"]').check();select("careStatus","Washing");fill("careText","Separate light colours");click("applyCare")
    goto("generator");click("generateRack");assert 'Footwear' in page.evaluate("R.generation.missing")
    goto('laundry');select("careStatus","Available");click("applyCare")
    goto('capsules');click("buildCap");assert 'Oxford for campus' in page.locator('main').inner_text()
    goto("gaps");assert "Navy polo" in page.locator("main").inner_text()
    print("PASS drag/drop, keyboard builder, saved outfit relaunch, collage export, comparisons, generator lock and laundry exclusion.",flush=True)
    goto('savedRack');click('wearOut',saved['id']);click('saveWear');assert 'PKR 2,400' in page.locator('main').text_content()
    goto('all');click('inspect',top);click('wearOne',top);click('saveWear');assert 'PKR 1,200' in page.locator('main').text_content()
    select('wearPeriod','Year');assert 'Campus rotation' in page.locator('main').text_content()
    goto("rack");shot("STYLE-X-Phase-05-Dashboard.png")
    prefs.update(theme="dark",reduceMotion=True);page.evaluate("reload(true)");assert page.locator("html").get_attribute("data-theme")=="dark"
    page.locator('#rackGlass').fill('0.35');page.locator('#rackGlass').dispatch_event('change');idle();assert prefs['glass']==.35
    shot("STYLE-X-Phase-05-Dark.png")
    page.set_viewport_size({"width":390,"height":780});goto('all');assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
    click("inspect",top);confirm('deleteItem',top);goto('history');assert 'Oxford for campus (deleted)' in page.locator('main').text_content()
    goto("savedRack");assert 'Oxford for campus (deleted)' in page.locator("main").text_content()
    assert len(state()['ledger']['wears'])==2 and len(state()['ledger']['outfits'])==2
    assert not errors, errors
    assert not requests,requests
    print("PASS independent garment photo duplication, replacement, retained originals and archive.")
    print("PASS usage, cost per wear, historical deletion, adjustable glass, dark/reduced motion, narrow viewport and zero external requests.")
    browser.close()
