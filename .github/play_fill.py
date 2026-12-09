import os,sys,glob,json,time
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
c=service_account.Credentials.from_service_account_file('play-sa.json',scopes=['https://www.googleapis.com/auth/androidpublisher'])
s=AuthorizedSession(c)
B0='https://androidpublisher.googleapis.com/androidpublisher/v3/applications'
UP='https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications'
EMAIL='info@roidnet.com'
ONLY=set(os.environ.get('ONLY_PKGS','').split()) if os.environ.get('ONLY_PKGS') else None

def edit(B,tries=4):
    for i in range(tries):
        e=s.post(B+'/edits',json={})
        if e.status_code==200: return e.json()['id']
        time.sleep(5*(i+1))
    print('EDIT_FAIL',e.status_code); return None

for f in sorted(glob.glob('.github/store-icons/*.png')):
    pkg=os.path.basename(f)[:-4]
    if ONLY and pkg not in ONLY: continue
    B=f'{B0}/{pkg}'
    eid=edit(B)
    if not eid: print('ICON',pkg,'SKIP'); continue
    l=s.get(B+f'/edits/{eid}/listings')
    langs=[x['language'] for x in l.json().get('listings',[])] or ['en-US']
    data=open(f,'rb').read()
    for la in langs:
        r=s.post(f'{UP}/{pkg}/edits/{eid}/listings/{la}/icon',data=data,
                 headers={'Content-Type':'image/png'},params={'uploadType':'media'})
        print('ICON',pkg,la,r.status_code)
    d=s.patch(B+f'/edits/{eid}/details',json={'contactEmail':EMAIL})
    print('EMAIL',pkg,d.status_code)
    cm=s.post(B+f'/edits/{eid}:commit')
    print('FILL',pkg,'COMMIT',cm.status_code,cm.text[:150] if cm.status_code!=200 else '')
    if cm.status_code!=200: s.delete(B+f'/edits/{eid}')

if not ONLY or 'com.roidnet.series7series63' in ONLY:
    j=json.load(open('.github/store-fill/series7_tr.json'))
    B=f"{B0}/{j['pkg']}"
    eid=edit(B)
    if eid:
        r=s.put(B+f"/edits/{eid}/listings/{j['language']}",json={
            'language':j['language'],'title':j['title'],
            'shortDescription':j['shortDescription'],'fullDescription':j['fullDescription']})
        print('S7TR PUT',r.status_code,r.text[:200])
        cm=s.post(B+f'/edits/{eid}:commit')
        print('S7TR COMMIT',cm.status_code,cm.text[:150] if cm.status_code!=200 else '')
        if cm.status_code!=200: s.delete(B+f'/edits/{eid}')
