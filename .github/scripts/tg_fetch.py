#!/usr/bin/env python3
"""Fetch recent group messages, print id/date/sender/type/caption/reply_to,
and download any video/document media to out/ for artifact upload."""

import asyncio
import os

LIMIT = 15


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
            print("FETCH=NO (session not authorized)")
            return
        n = int(chat_id.strip())
        try:
            entity = await client.get_input_entity(n)
        except Exception:
            await client.get_dialogs()
            entity = await client.get_input_entity(n)

        me = await client.get_me()
        msgs = await client.get_messages(entity, limit=LIMIT)
        print(f"FETCH=YES ({len(msgs)} messages)")
        os.makedirs("out", exist_ok=True)
        for m in msgs:
            who = "ME" if m.sender_id == me.id else "THEM"
            kind = "text"
            if m.video:
                kind = "video"
            elif m.document:
                kind = "doc"
            elif m.photo:
                kind = "photo"
            elif m.voice:
                kind = "voice"
            dur = ""
            if m.video and m.video.attributes:
                for a in m.video.attributes:
                    if hasattr(a, "duration"):
                        dur = f" dur={a.duration}s"
            cap = (m.message or "").replace("\n", "\\n")[:200]
            print(
                f"id={m.id} {m.date} {who} {kind}{dur} "
                f"reply_to={m.reply_to_msg_id} caption={cap!r}"
            )
            if m.video:
                path = await m.download_media(file=f"out/video_{m.id}.mp4")
                print(f"DOWNLOADED id={m.id} -> {path}")
    finally:
        await client.disconnect()


asyncio.run(main())
