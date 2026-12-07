"""Run the actual Swift compatible adapter against a private synthetic HTTP provider."""
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import subprocess, sys, threading
from pathlib import Path

class Handler(BaseHTTPRequestHandler):
    hits=[]
    def log_message(self,*args): pass
    def do_POST(self):
        self.hits.append(self.path)
        assert self.path=="/v1/chat/completions"
        assert self.headers["Authorization"]=="Bearer fixture-only"
        req=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        card=json.loads(req['messages'][1]['content'])[0]
        assert set(card)=={'id','slots','palette','factors','style','occasion'}
        case=req['model']
        if case=='timeout':
            import time;time.sleep(2);return
        if case in ('401','429','503','redirect'):
            self.send_response(307 if case=='redirect' else int(case))
            if case=='redirect':self.send_header('Location','/unexpected')
            self.end_headers();return
        vote={'choice':card['id'],'factor':'Weather'}
        if case=='badID':vote['choice']='00000000-0000-4000-8000-000000000001'
        if case=='badFactor':vote['factor']='Untrusted'
        if case=='extra':vote['instruction']='replace the outfit'
        raw=json.dumps(vote)
        self.send_response(200)
        if req['stream']:
            self.send_header('Content-Type','text/event-stream');self.end_headers()
            for segment in [raw[:9],raw[9:]]:
                self.wfile.write(('data: '+json.dumps({'choices':[{'delta':{'content':segment}}]})+'\n\n').encode());self.wfile.flush()
            self.wfile.write(b'data: {"choices":[],"usage":{"prompt_tokens":25,"completion_tokens":6}}\n\n')
            if case!='truncated':self.wfile.write(b'data: [DONE]\n\n')
        else:
            self.end_headers()
            if case=='large':self.wfile.write(b'x'*140000);return
            if case=='malformed':self.wfile.write(b'bad-json');return
            self.wfile.write(json.dumps({'choices':[{'message':{'content':raw}}],'usage':{'prompt_tokens':25,'completion_tokens':6}}).encode())
if __name__=='__main__':
    binary=str(Path(sys.argv[1]).resolve());srv=ThreadingHTTPServer(('127.0.0.1',0),Handler);thread=threading.Thread(target=srv.serve_forever,daemon=True);thread.start()
    url=f'http://127.0.0.1:{srv.server_port}/v1'
    def run(case,stream='no',base=url):return subprocess.run([binary,base,case,stream],capture_output=True,text=True,timeout=40)
    for stream in ['no','stream']:
        r=run('ok',stream);assert r.returncode==0 and 'Weather 25 6' in r.stdout,r.stderr
    for case in ['401','429','503','redirect','badID','badFactor','extra','large','malformed','truncated','timeout']:
        r=run(case,'stream' if case=='truncated' else 'no');assert r.returncode!=0,case
    assert all(p=='/v1/chat/completions' for p in Handler.hits)
    srv.shutdown();srv.server_close()
    assert run('offline').returncode!=0
    assert run('insecure',base='http://example.invalid/v1').returncode!=0
    print('PASS 15 adapter scenarios: JSON, SSE, usage, credential rejection, rate limit, provider outage, redirects, unknown ID/factor, extra fields, oversized/malformed/truncated input, offline/insecure endpoints.')
