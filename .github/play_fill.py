import os,sys,glob,json
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
c=service_account.Credentials.from_service_account_file('play-sa.json',scopes=['https://www.googleapis.com/auth/androidpublisher'])
s=AuthorizedSession(c)
B0='https://androidpublisher.googleapis.com/androidpublisher/v3/applications'
UP='https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications'
# 1) icons for every pkg and every locale present
for f in sorted(glob.glob('.github/store-icons/*.png')):
    pkg=os.path.basename(f)[:-4]
    B=f'{B0}/{pkg}'
    e=s.post(B+'/edits',json={})
    if e.status_code!=200: print('ICON',pkg,'EDIT',e.status_code); continue
    eid=e.json()['id']
    l=s.get(B+f'/edits/{eid}/listings')
    langs=[x['language'] for x in l.json().get('listings',[])] or ['en-US']
    data=open(f,'rb').read()
    for la in langs:
        r=s.post(f'{UP}/{pkg}/edits/{eid}/listings/{la}/icon',data=data,
                 headers={'Content-Type':'image/png'},params={'uploadType':'media'})
        print('ICON',pkg,la,r.status_code)
    cm=s.post(B+f'/edits/{eid}:commit'); print('ICON',pkg,'COMMIT',cm.status_code,cm.text[:150] if cm.status_code!=200 else '')
    if cm.status_code!=200: s.delete(B+f'/edits/{eid}')
# 2) series7 tr-TR listing
j=json.load(open('.github/store-fill/series7_tr.json'))
B=f"{B0}/{j['pkg']}"
e=s.post(B+'/edits',json={}); eid=e.json()['id']
r=s.put(B+f"/edits/{eid}/listings/{j['language']}",json={
    'language':j['language'],'title':j['title'],
    'shortDescription':j['shortDescription'],'fullDescription':j['fullDescription']})
print('S7TR PUT',r.status_code,r.text[:200])
cm=s.post(B+f'/edits/{eid}:commit'); print('S7TR COMMIT',cm.status_code,cm.text[:150] if cm.status_code!=200 else '')
if cm.status_code!=200: s.delete(B+f'/edits/{eid}')
