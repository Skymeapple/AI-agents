# Great Works of Humanity · 人类最重要的500部作品

Concise summaries of 500 significant works in human history, each with an
illustrated 5-slide PowerPoint deck in English and in Chinese (1,000 decks).

This folder is independent of the `sciscout` code in the rest of the repository.

## What is here

| Path | Contents |
| --- | --- |
| `SUMMARIES.en.md`, `SUMMARIES.zh.md` | All 500 summaries, grouped by field |
| `ANALYSIS.zh.md` | Chinese analysis of all 500 works: the value of each as a source, and what it suggests for the reader |
| `INSIGHTS.zh.md` | The 500 takeaways from `ANALYSIS.zh.md`, regrouped by theme and analysed, in Chinese |
| `decks/en/`, `decks/zh/` | One `.pptx` per work per language, named `W###_Title.pptx` |
| `data/master_list.txt` | The selection: 10 fields x 50 works |
| `data/works.json` | Bilingual content for every deck |
| `data/image_credits.json` | Source file, author and licence of each illustration |
| `images/` | Illustrations (`images/generated/` holds generated cover graphics) |
| `build_decks.py`, `tools/` | Generator and helper scripts |

## The selection

Fifty works in each of ten fields: literature to 1800; literature since 1800;
religion and philosophy; politics, society and history; mathematics, physics
and astronomy; life sciences, medicine and computing; visual art; architecture
and monuments; music; theatre, dance, photography and film. Any such list is a
judgement call. It aims for breadth across eras and civilizations rather than
a ranking, and the numbering is by field and date, not by importance.

## Each deck

1. Title, with illustration
2. Overview: the summary, key facts, the full image with its credit
3. Origins and context, with the work's place on a timeline
4. What it contains: four key points
5. Legacy and influence, with a "did you know"

## Illustrations and credits

Where the work's English Wikipedia article has a lead image hosted on
Wikimedia Commons (free content only), that image is used and credited on
slide 2 with its author and licence. Works whose only available image is
non-free (most 20th-century art, films and book covers) get a generated cover
graphic instead. Some illustrations show the creator or a related object
rather than the work itself.

## Accuracy

The text was written by an AI model from general knowledge, without checking
each statement against a source. Dates and attributions follow common
scholarly convention; treat specific figures as approximate and verify before
relying on them.

## Rebuilding

```bash
python tools/merge_parts.py      # data/parts/*.json -> data/works.json
python tools/fetch_images.py     # needs en.wikipedia.org and upload.wikimedia.org
python build_decks.py            # writes decks/ and SUMMARIES.*.md
```

Requires `python-pptx` and `Pillow`.
