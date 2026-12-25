import base64, io, sys, time, wave
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent/'packages'))
from playwright.sync_api import sync_playwright

def page(browser):
    t=browser.new_page(accept_downloads=True)
    t.route("**/*",lambda route: route.abort() if route.request.resource_type in ("image","font") else route.continue_())
    t.set_default_timeout(10000)
    t.goto("https://www.text-to-speech.online/ru",wait_until="domcontentloaded")
    t.get_by_text("Dmitry - RU",exact=True).first.click()
    t.get_by_text("WAV",exact=True).first.click()
    t.locator('input[type=checkbox]').first.check(force=True)
    rate=t.locator('input[type=number]').first
    rate.fill("10")
    rate.press("Tab")
    if rate.input_value()!="10": raise RuntimeError("Speed unavailable")
    return t

def render(t,text):
    t.locator("textarea").fill(text)
    link=t.get_by_text("Download WAV",exact=True)
    if link.count(): raise RuntimeError("Old audio")
    t.get_by_text("Сгенерировать аудио",exact=True).first.click()
    for _ in range(75):
        if link.count()==1 and link.is_visible(): break
        if t.get_by_text("Синтез не удался",exact=False).count(): raise RuntimeError("TTS unavailable")
        t.wait_for_timeout(55)
    else: raise TimeoutError()
    with t.expect_download() as d:
        link.click()
    data=d.value.path().read_bytes()
    d.value.delete()
    with wave.open(io.BytesIO(data)) as w:
        if not 0<w.getnframes()<=90*w.getframerate(): raise ValueError("Invalid duration")
    return data

with sync_playwright() as p:
    browser=p.chromium.launch(channel="msedge",args=["--mute-audio","--disable-extensions","--disable-gpu","--renderer-process-limit=2"])
    t=None
    try:
        try: t=page(browser)
        except Exception: t=None
        for line in sys.stdin.buffer:
            started=time.monotonic()

            text=base64.b64decode(line.strip().split(b":")[-1]).decode("utf8")
            for attempt in range(2):
                try:
                    if t is None: t=page(browser)
                    data=render(t,text)
                    break
                except Exception as exc:
                    print(str(exc) if isinstance(exc,RuntimeError) else type(exc).__name__,file=sys.stderr,flush=True)
                    if t is not None:t.context.close()
                    if attempt<2: time.sleep(0.5)
                    t=None
            else:
                print("ERR",flush=True)
                continue
            print(base64.b64encode(data).decode('ascii'),flush=True)
            print(round(time.monotonic()-started,2),file=sys.stderr,flush=True)
            try:
                t.get_by_text("Удалить",exact=True).first.click(timeout=1200)
                t.get_by_text("Download WAV",exact=True).first.wait_for(state='detached',timeout=800)
            except Exception:
                t.context.close()
                t=None
    finally:
        browser.close()
