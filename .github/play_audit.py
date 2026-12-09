import json,sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
pkg=sys.argv[1]
c=service_account.Credentials.from_service_account_file('play-sa.json',scopes=['https://www.googleapis.com/auth/androidpublisher'])
s=AuthorizedSession(c)
B=f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{pkg}'
e=s.post(B+'/edits',json={}); print('EDIT',e.status_code)
if e.status_code!=200:
    print('ERR',e.text[:200]); sys.exit(0)
eid=e.json()['id']
d=s.get(B+f'/edits/{eid}/details'); print('DETAILS',d.status_code)
if d.status_code==200:
    j=d.json(); print('DETAIL defaultLang=%s contact=%s'%(j.get('defaultLanguage'),j.get('contactEmail')))
l=s.get(B+f'/edits/{eid}/listings'); print('LISTINGS',l.status_code)
langs=[]
for x in l.json().get('listings',[]):
    la=x['language']; langs.append(la)
    t=x.get('title',''); sd=x.get('shortDescription',''); fd=x.get('fullDescription','')
    print('LISTING %s title=%d short=%d full=%d | %s'%(la,len(t),len(sd),len(fd),t[:60]))
for la in langs:
    counts=[]
    for it in ('phoneScreenshots','sevenInchScreenshots','tenInchScreenshots','tvScreenshots','wearScreenshots','icon','featureGraphic'):
        r=s.get(B+f'/edits/{eid}/listings/{la}/{it}')
        n=len(r.json().get('images',[])) if r.status_code==200 else -1
        if n: counts.append('%s=%d'%(it,n))
    print('IMAGES %s %s'%(la,' '.join(counts) if counts else 'NONE'))
s.delete(B+f'/edits/{eid}')
