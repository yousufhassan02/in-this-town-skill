# The story

Everything else in this skill is machinery. The story decides whether the video is watched.

## The eight beats

Label every one as a `#` comment line in `script.txt` before narrating. Comment lines are never spoken.
This structure was taken from the transcripts of the highest-performing shorts in this niche (one channel's
top five, read in December 2026). Copy the structure; never copy anybody's story.

1. **Hook, in the first three seconds.** "In this town, [one rule, with a number or an object]." Nothing before it.
   The measured curves (below) show the first ~12 seconds are where the most viewers leave, so this line must
   also plant the mystery the ending answers — a person or a fact that does not fit the rule — not just state
   the rule calmly. "In this town you only get 100 words a day. So why has Grandpa not spoken in nine years?"
2. **The cost.** "You see, ..." what happens when the rule is broken. One sentence, no slow camera push — the
   first 12 seconds cannot afford a calm wide shot.
3. **Gag montage.** Three or four quick examples of how the whole town adapted. This is the comedy, and it is
   where weak videos get boring instead. Signs are jokes: "NO RUNNING. EMERGENCIES ONLY."
4. **The hero, their flaw, and a personal stake.** A name, an age, and somebody they love: a parent, a sibling,
   a best friend. The stake must be a person, not an achievement.
5. **The loophole, planted in the first 20%.** One extra detail about the rule that sounds like boring
   small print. "Only the laughs you start yourself are counted." Say it once, plainly, and move on.
6. **Escalation with something visible.** A counter on the body, a clock, a midnight deadline. The viewer must
   be able to see the danger getting worse without being told.
7. **The twist: the hero beats the rule by using the planted loophole.** Clever, not strong, not lucky.
   This is the single most important beat. Viewers stay to find out *how* the rule gets beaten.
8. **The button, then the town changes.** A warm or funny last line, and the running joke pays off here.

If beat 5 is missing, the twist is only a surprise, and the measured result was worse retention. Rewrite.

## Pacing arithmetic

- Target 1:45 (105 s), not 2:00. The 2:01 video (laugh-limit) lost viewers steadily through its whole back
  half; the 1:58 video (100 words) held flat to the end. Longer did not help. Median in this niche: about 130 s.
- Keep the climax fast. laugh-limit's slow "Nine... Eight... Seven..." countdown is exactly where its back
  half decayed. Do not linger on a counted sequence; cut between numbers.
- 4.2 to 4.5 words a second. So **write 500 to 580 words**, one sentence or beat per line, 55 to 70 lines.
- Our own videos at 3.1-3.4 words a second felt slow and retention showed it.
- Every line is one shot. A shot longer than three seconds is too long.
- No line may contain a token that is only punctuation, and no stray characters: the word count of `script.txt`
  must equal the number of entries in `timings.json`, or the render refuses to start.

## The hook check

Read only your first line and look only at your first frame. If a stranger cannot tell, in that one second,
*who* this is and *what the rule is*, the video is already lost. Fix the frame, not the sentence:
the rule belongs on the hero's body or in their hands, and they are already moving.

## What the numbers said

Three published videos, retention measured at about 6 hours and 19 hours:

| Video | Length | Stayed to watch | Average view | What was different |
|---|---|---|---|---|
| Age by lies | 1:11 | 63.5% | 48% of length | baseline, too short |
| 100 words | 1:58 | **70.7%** | **59% of length** | one hero, counter on the body, one mechanic |
| Thought bubbles | 1:59 | 65.7% | 45% of length | several characters, abstract idea |

So: copy "100 words". One hero. The rule visible as a live counter on their body. One running mechanic. A
mystery question that is answered at the very end. Avoid several characters and abstract ideas.
Goal for the next video: above 75% stayed, above 60% of length watched.

Test exactly one variable per video (the hook, the length, or the topic) and write down which one.

## Where viewers actually leave (full retention curves, December 2026)

The summary numbers above hide *where* the drop happens. The per-point curves (`audienceWatchRatio` and
`relativeRetentionPerformance` from the Analytics API) are blunt:

- **The hook is the leak, on every video.** Both the best and the newest video keep the fewest viewers,
  relative to peer videos of the same length, in the first 8-15% of playback (the first ~10-12 seconds).
  100 words scores its worst at about 8% in; laugh-limit bottoms at `relativeRetentionPerformance` 0.33
  around 12% in — far below the average same-length video. Everything *after* the hook holds.
- **The back half of 100 words beats peer videos** (relative performance climbs to 0.77 by 80%). The single
  on-body counter plus one unanswered mystery question is what holds them. That is the recipe to copy.
- **laugh-limit decays the whole back half** (down to 35% watching, relative performance back to 0.33 by the
  end). It is the longest video and its climax is slow. Length and a slow climax both cost retention.

What this changes: spend the effort on the first 12 seconds and on a fast climax. The middle is already fine.

## Writing rules

- If the user gives their own script, use it word for word unless they ask for changes.
- Original stories only. Never reuse another channel's rule, hero, lines or look.
- Narrator: first person, present tense for the rule, past tense for the story. Short sentences.
- Numbers are spoken, so write them as words the narrator can say ("one thousand", not "1,000").
- Give the hero a signature look and keep them across videos; a channel needs a face.
