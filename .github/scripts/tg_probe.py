#!/usr/bin/env python3
"""Probe: can the send_apk user session READ the group and DELETE its own
messages? Read-only except for one conservative delete: the session's own
superseded dgsprep v1.2.0-10 APK message, and only when the v1.2.0-test-911
message is already present in the group.

Prints PROBE_READ=YES/NO and PROBE_DELETE=YES/NO/SKIPPED for the log.
"""

import asyncio
import os

LIMIT = 25


async def main() -> None:
    from telethon import TelegramClient
    from telethon.sessions import StringSession

    api_id = int(os.environ["TELEGRAM_API_ID"])
    api_hash = os.environ["TELEGRAM_API_HASH"]
    session = os.environ["TELEGRAM_SESSION"]
    chat_id = os.environ["TELEGRAM_CHAT_ID"]

    client = TelegramClient(StringSession(session), api_id, api_hash)
    await client.connect()
    try:
        if not await client.is_user_authorized():
            print("PROBE_READ=NO (session not authorized)")
            return

        raw = chat_id.strip()
        n = int(raw)
        try:
            entity = await client.get_input_entity(n)
        except Exception:
            await client.get_dialogs()
            entity = await client.get_input_entity(n)

        me = await client.get_me()
        print(f"session user id={me.id} phone={me.phone}")

        msgs = await client.get_messages(entity, limit=LIMIT)
        if msgs is None:
            print("PROBE_READ=NO (get_messages returned None)")
            return
        print(f"PROBE_READ=YES ({len(msgs)} messages fetched)")
        own_apk_10 = None
        have_911 = False
        for m in msgs:
            who = "ME " if m.out else "THEM"
            text = (m.message or "").replace("\n", " ")[:80]
            kind = "doc" if m.document else ("media" if m.media else "text")
            print(f"  id={m.id} {m.date} {who} {kind} {text}")
            if m.out and m.document and "v1.2.0-10" in (m.message or ""):
                own_apk_10 = m
            if "test-911" in (m.message or ""):
                have_911 = True

        if own_apk_10 is None:
            print("PROBE_DELETE=SKIPPED (no own +10 APK message found)")
        elif not have_911:
            print("PROBE_DELETE=SKIPPED (+911 message not in group yet)")
        else:
            try:
                await client.delete_messages(entity, [own_apk_10.id])
                check = await client.get_messages(entity, ids=own_apk_10.id)
                if check is None:
                    print(f"PROBE_DELETE=YES (message {own_apk_10.id} deleted)")
                else:
                    print("PROBE_DELETE=NO (delete call returned but message still there)")
            except Exception as exc:  # noqa: BLE001
                print(f"PROBE_DELETE=NO ({exc})")
    finally:
        await client.disconnect()


if __name__ == "__main__":
    asyncio.run(main())
