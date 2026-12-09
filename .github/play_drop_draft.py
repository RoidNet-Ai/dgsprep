"""Remove one DRAFT release from a Play track.

Only a release whose status is 'draft' and whose active artifacts are exactly
the given version code is touched. Anything else is left alone and reported.
The uploaded bundle stays in the app's artifact library, so the release can be
recreated from it; this only removes the draft that could be published by
mistake.
"""
import json
import sys

from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession

pkg, track, code = sys.argv[1], sys.argv[2], int(sys.argv[3])
c = service_account.Credentials.from_service_account_file(
    'play-sa.json', scopes=['https://www.googleapis.com/auth/androidpublisher'])
s = AuthorizedSession(c)
B = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{pkg}'

e = s.post(B + '/edits', json={})
print('EDIT', e.status_code)
eid = e.json()['id']

def codes_of(r):
    """Version codes of a release. Inside an edit the track read may carry them
    in versionCodes; the plain release read carries them on activeArtifacts."""
    codes = [str(c) for c in r.get('versionCodes', [])]
    codes += [str(a.get('versionCode')) for a in r.get('activeArtifacts', [])]
    return sorted(set(codes))


def is_target(r):
    return r.get('status') == 'draft' and codes_of(r) == [str(code)]


t = s.get(B + f'/edits/{eid}/tracks/{track}')
print('BEFORE', t.status_code)
releases = t.json().get('releases', [])
for r in releases:
    print('BEFORE', r.get('status'), codes_of(r), r.get('name'))

targets = [r for r in releases if is_target(r)]
if len(targets) != 1:
    print('REFUSED', 'expected exactly one draft release for', code, 'found', len(targets))
    s.delete(B + f'/edits/{eid}')
    sys.exit(1)

kept = [r for r in releases if not is_target(r)]
body = {'track': track, 'releases': kept}
u = s.put(B + f'/edits/{eid}/tracks/{track}', json=body)
print('UPDATE', u.status_code)
# Play returns 204 No Content on a successful track update.
if u.status_code not in (200, 204):
    print('REFUSED', u.text[:400])
    s.delete(B + f'/edits/{eid}')
    sys.exit(1)

cm = s.post(B + f'/edits/{eid}:commit')
print('COMMIT', cm.status_code)
if cm.status_code not in (200, 204):
    print('COMMIT FAILED', cm.text[:400])
    sys.exit(1)

e2 = s.post(B + '/edits', json={})
eid2 = e2.json()['id']
t2 = s.get(B + f'/edits/{eid2}/tracks/{track}')
print('AFTER', t2.status_code)
for r in t2.json().get('releases', []):
    print('AFTER', r.get('status'), codes_of(r), r.get('name'))
s.delete(B + f'/edits/{eid2}')
