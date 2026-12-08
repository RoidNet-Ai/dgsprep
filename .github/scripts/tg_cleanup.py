#!/usr/bin/env python3
"""Conservative group cleanup: delete ONLY session-sent messages whose id and
caption match the expected duplicate/stale list exactly. Prints one line per
candidate: DELETED / SKIPPED(reason).
"""

import asyncio
import os

# id -> expected caption substring (verified from the probe read).
CANDIDATES = {
    27175: "yds v1.2.0-7",
    27176: "ekpssprep v1.2.0-7",
    27177: "series7series63 v1.2.0-6",
    27178: "learnarabic v1.2.0-6",
    27179: "turkishforarabic v1.2.0-8",
    27164: "Build FAILED",
}


async def main() -> None:
    from telethon import TelegramClient
    from telethon.sessions import StringSession

    client = TelegramClient(
        StringSession(os.environ["TELEGRAM_SESSION"]),
        int(os.environ["TELEGRAM_API_ID"]),
        os.environ["TELEGRAM_API_HASH"],
    )
    await client.connect()
    try:
        if not await client.is_user_authorized():
            print("ABORT: session not authorized")
            return
        n = int(os.environ["TELEGRAM_CHAT_ID"].strip())
        try:
            entity = await client.get_input_entity(n)
        except Exception:
            await client.get_dialogs()
            entity = await client.get_input_entity(n)

        for mid, expected in CANDIDATES.items():
            m = await client.get_messages(entity, ids=mid)
            if m is None:
                print(f"{mid}: SKIPPED (already gone)")
                continue
            if not m.out:
                print(f"{mid}: SKIPPED (not session-sent)")
                continue
            if expected not in (m.message or ""):
                print(f"{mid}: SKIPPED (caption mismatch: {(m.message or '')[:60]})")
                continue
            await client.delete_messages(entity, [mid])
            gone = await client.get_messages(entity, ids=mid) is None
            print(f"{mid}: {'DELETED' if gone else 'DELETE FAILED'} ({expected})")
    finally:
        await client.disconnect()


if __name__ == "__main__":
    asyncio.run(main())
