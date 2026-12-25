# Workflow: AI Cartoon Mini-Drama Factory

How the eleven Content Factory agents run an episodic cartoon micro-drama (60 to 90 second vertical episodes in Bahasa Indonesia) from brief to published post, with a human approving at three points.

## The Line

```text
            ┌──────────────── Shared store: series_bible · characters · locations · episodes · shots ────────────────┐
            │                                                                                                         │
 Trend & Insight ─► Drama Scriptwriter ─► [GATE 1: script] ─► Storyboard Artist ─► Character Art Director ⇄ Visual QC
                                                                                                    │
                                                                                     [GATE 2: keyframe grid]
                                                                                                    │
                                                         AI Animator ⇄ Visual QC   +   Voice Director (parallel)
                                                                                                    │
                                              Episode Editor ─► [GATE 3: final cut] ─► Series Publisher ─► Review (Trend & Insight)
```

The **Content Factory Orchestrator** runs the line: it advances each episode's status, dispatches the next agent with inputs read from the store, stops at the gates, and halts if the episode would go over budget.

## Before Episode 1 (once per series)

1. **Series bible**: premise, genre, tone, 3 to 5 recurring characters with speech traits, 3 to 4 recurring locations, visual rules (style, palette, 9:16)
2. **Character Art Director** builds character sheets (turnaround, expressions, outfits) and location sheets, and writes each character's `visual_dna`
3. **Voice Director** casts one voice per character and stores the casting cards
4. **Series Publisher** sets up the packaging kit and the playlist or series collection

## Per Episode

| Step | Agent | Output |
| --- | --- | --- |
| 1 | Trend & Insight Analyst | One-page brief |
| 2 | Drama Scriptwriter | Script with handoff notes |
| 3 | **Gate 1** | Approve or return notes |
| 4 | Storyboard Artist | Shot table |
| 5 | Character Art Director + Visual QC Inspector | QC-passed keyframes |
| 6 | **Gate 2** | Approve the keyframe grid or mark shots to redo |
| 7 | AI Animator + Visual QC Inspector | QC-passed clips |
| 8 | Voice Director (in parallel with step 7) | Dialogue, lip-sync, cue sheet |
| 9 | Episode Editor | Final cut and review package |
| 10 | **Gate 3** | Approve or give timestamped notes |
| 11 | Series Publisher | Package and schedule |
| 12 | Trend & Insight Analyst (48 to 72 hours later) | Review and lessons in the bible |

## Between Episodes

The **Content Creator** runs beside the line, not inside the episode state machine. Each week it turns aired episodes and approved keyframes into companion drafts (teasers, recap carousels, character posts, polls, memes, behind-the-scenes), gets a quick yes on the weekly calendar from the human, and hands the drafts over for posting. Poll results, repeated questions and quoted lines go back to the Trend & Insight Analyst as a weekly signal report. It never invents canon or renders new character art itself: new visuals go through the Character Art Director and the Visual QC Inspector.

## Activation Prompts (Claude Code)

```text
Activate the Content Factory Orchestrator. Series: "Menantu Pilihan". Start episode S01E08 with a budget of 50.
```

```text
Activate the Content Factory Drama Scriptwriter. Read the brief in briefs/S01E08.md and the bible in bible/menantu-pilihan.md, then write the script.
```

```text
Activate the Content Factory Visual QC Inspector. Score the keyframes in keyframes/S01E08/ against the character sheets in assets/characters/.
```

## Build It in Phases

1. **Assistant**: Scriptwriter, Storyboard Artist, and Art Director as agents; you run animation, voice, and editing by hand with their outputs. Move on after 3 to 5 episodes with consistent characters.
2. **Semi-automatic**: Add the Orchestrator, Visual QC, Animator, and Voice Director with the three gates and approval notifications. Move on when an episode runs from brief to final cut with you touching only the gates.
3. **Factory**: Add the Editor's scripted build, the Publisher, and the review loop; run several episodes in parallel and start a second series with its own bible.

The gates never go away; they just get faster.
