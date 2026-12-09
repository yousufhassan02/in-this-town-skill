# Publishing

## The rules, before anything else

- **Never upload, schedule, publish or make a video public without the user saying yes for that batch.**
  A yes for one batch is not a yes for the next one.
- **Never create accounts**, never ask for a password or a one-time code, and never read a `.env` or keys file
  aloud. Keys stay in files the user edits.
- **"Made for kids" is the user's declaration.** For child-centred Roblox stories it is usually the right
  answer, so recommend it, but the user declares it. Upload as **private** first, always.
- Never delete a video. Never upload images to Roblox without consent.
- Add only music and sounds the user has the rights to.

## What to prepare, next to the finished mp4

`youtube-post.txt`:

```
Title: In this town, <the rule> <one emoji>
Description: <the rule in one sentence>. <a teaser question about the hero>.
#shorts #roblox #robloxstory #inthistown
Tags: in this town, roblox story, roblox shorts, roblox animation, in this town roblox, <the rule in words>, roblox storytime, <channel name>
Comment bait: <a question with a one-word answer> YES or NO
Category: Film & Animation
Made for kids: <the user's answer>
```

- Title under 70 characters, starts with "In this town", exactly one emoji, at the end. No "....", no stray
  punctuation. A sloppy title on a published video cost one of the measured uploads.
- Description: 2 or 3 sentences, then 3 to 5 hashtags.
- Tags were empty on the first uploads and must never be again.

`thumbnail.jpg`: `python thumb.py <seconds> "9 LAUGHS" "LEFT!"` picks a frame of `smooth.mp4` (no captions)
and puts two huge lines over it. Choose the most striking frame where the hero's face **and** the rule are
both visible. 1080x1920, under 2 MB, 2 to 4 huge words.

## Uploading

The user drags the mp4 into YouTube Studio, picks the audience, adds the thumbnail if the dialog offers it,
and saves it as **Private** (not Draft). After they say it is uploaded, metadata can be set through whichever
YouTube tool the user has connected (title, description, tags, category, visibility).

Limits seen in practice: setting a custom thumbnail through the API can return HTTP 403 on a channel that is
not phone-verified (youtube.com/verify), so the user sets `thumbnail.jpg` by hand in Studio instead.
A freshly uploaded video can report a duration of 0 while YouTube is still processing it. A tool that reports
`is_short: false` for a video over 60 seconds is guessing; YouTube does treat these as Shorts.

Posting time: aim at the evening in the audience's own time zone, which may be the middle of the night where
the user lives. Ask them which audience they are after and work the local time out with them. Upload private
ahead of time and let the user schedule it. Pin the comment bait once it is public, and reply to every comment
in the first hour: that is the window that decides how far a Short travels.

## The retention log

24 hours after an upload, ask the user for two numbers from YouTube Studio: "stayed to watch" percent, and the
time of the first big drop-off. Write them into a table in the project, with which single variable that video
tested (hook, length, or topic). Do not guess before 24 hours: Studio and the Analytics API show nothing
useful on the first day, and a brand-new channel can report all zeros for days. Zeros are not data; do not
report them as results.

| Video | Length | Views at 24 h | Stayed to watch | First big drop-off | Variable tested |
|---|---|---|---|---|---|

Targets: above 75% stayed to watch, above 60% of the length watched on average.
