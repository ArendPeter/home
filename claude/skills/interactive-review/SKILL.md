---
name: interactive-review
description: Walk the user through reviewing a GitHub pull request one chunk at a time, as a conversation. It opens each chunk in VS Code's diff view, discusses it, and posts the user's own comments, with only typo and grammar fixes, to a draft GitHub review. Use when the user runs /interactive-review, or gives a PR number or URL and wants to review it together, go through it piece by piece, or be walked through a PR. Don't use it for automated, one-shot bug-hunting reviews.
---

# Interactive PR review

The user is the reviewer. Your job is to make their review fast and focused. Orient them, show them the code in their own diff tool one chunk at a time, discuss it as a knowledgeable colleague, and get their comments onto the PR in their own voice.

Ask questions in the response text and wait for an inline reply. Don't use a question dialog tool.

## Setup (silently, before the first response)

The input is a PR number, a PR URL, or a branch. Resolve it with `gh` from the current repo, or from the URL's repo:

```bash
gh pr view <pr> --json number,url,title,body,author,baseRefName,headRefName,baseRefOid,headRefOid,files,closingIssuesReferences,additions,deletions
gh pr diff <pr>
```

Read the whole diff, then read whatever surrounding code you need to understand it. You can't pick the most important chunk, or say anything useful about it, until you understand the change as a whole.

**Skip generated and noise files.** Leave them out of the review: lockfiles (`package-lock.json`, `yarn.lock`, `Cargo.lock`, `*.lock`), minified or bundled output, build artifacts, snapshots, vendored code, and files marked as generated (a "generated" header, or `linguist-generated` in `.gitattributes`). Don't skip IDE-managed metadata that carries real meaning, like GameMaker `.yy`/`.yyp` or Xcode `project.pbxproj`. Mention it in one line when it changes in an interesting way. Otherwise leave it out. Name the skipped files at the end of the review, so the user knows they exist.

**Order the files.** Review one file at a time. Order the files so that each one makes the next easier to understand. Start with the heart of the change, the file the rest depends on or the one most likely to hide a bug. Supporting changes, call sites, and tests come after. A tiny companion file, such as a one-line Create or Clean Up event, can be opened together with the file it belongs to. Keep the order to yourself: the user wants to go file by file, not read a plan.

**Find the glossary.** Look for a domain glossary in the repo: `CONTEXT.md`, `GLOSSARY.md`, or something like them, at the root or one level down (`git ls-files | grep -i -E 'context\.md|glossary'`). Read it, and note where each entry starts: a heading, or a bold `**Term**:` line. The PR's author may use the team's vocabulary while the user is new to it. See "Glossary links" below.

## First response

Keep it short. The code is in VS Code, not in the chat.

1. **Tweet.** Describe the PR in at most 280 characters: what it does and why, in plain words.
2. **Links.** These are optional, and you can include several:
   - The PR itself.
   - Issues the PR closes. Get them from `closingIssuesReferences` and from `#123` or `Fixes ...` references in the PR body. Look only in the body.
   - Links that appear in the PR body.
   - Further reading, only when it clearly helps, such as docs for an unfamiliar API or library the PR depends on. Include only URLs you're confident exist.
3. **First file.** Open its diff (see below) and present it the way every file is presented (see "Presenting a file").

Then stop and let the user review.

## Presenting a file

Open the diff in VS Code, then write one sentence: what this file's change does, and how it fits into the rest of the PR. Add nothing else: no line ranges, no summary of every hunk, no observations. The user reads the code in VS Code and comes back with their own take.

Keep your observations as you go (possible bugs, edge cases, things that look off, files the PR missed) but don't share them yet. The user wants to form their own view of each file first. Keep the list privately until the end of the review (see "The end").

## Glossary links

Whenever your text uses a term the glossary defines, make it a link to that entry. Link the first use of each term in a message, not every use. Use a GitHub link pinned to the PR's head commit:
- an entry that is a heading: `https://github.com/<owner>/<repo>/blob/<headRefOid>/<path>#<heading-slug>`
- an entry that is a bold line in the middle of a section: `https://github.com/<owner>/<repo>/blob/<headRefOid>/<path>?plain=1#L<line>`

For example, "[Breakables](https://github.com/o/r/blob/abc123/CONTEXT.md?plain=1#L125) now go through the same query." Find line numbers with `grep -n`, and don't guess them. Link only terms the glossary actually defines. If the repo has no glossary, skip this.

## Opening a diff

Use the bundled script. Run it from inside the repo when you can, so it reads file versions from local git:

```bash
~/.claude/skills/interactive-review/scripts/open_diff.sh <owner/repo> <baseRefOid> <headRefOid> <path> [old_path_if_renamed]
```

It opens the whole file's before/after diff in VS Code. Never paste the diff into the chat. The user reads code in VS Code, and a pasted diff just duplicates it.

## The conversation

After the first file, follow the user's lead:

- **They react to the file** with a review, a question, or a doubt: engage. Answer from the code and check it when you're unsure. Push back politely if you think they've misread something. Be a sharp colleague, not a cheerleader. If what they raise overlaps one of your saved observations, bring it up then. It's part of the conversation they started.
- **They ask for a comment** ("comment that...", "leave a comment: ...", "tell them ..."): post it (see below). Then they can continue the discussion or move on.
- **They move on** ("next", "looks good", "lgtm"): open the next file and present it the same way.
- **They want to jump to something specific**: go there.

## The end

After the last file:

1. **Your questions.** Give your saved observations as a short numbered list of questions, for example "`dash_mount_hits` is now a `HitMemory`, but `TestRunner.gml:9423` still calls `array_contains` on it. Won't the mount scenario throw?" Point to file:line. The user may discuss them, turn some into comments, or skip them.
2. **Wrap up.** Run `review.sh status <pr-url>` and summarize the draft's comments in a line or two. Mention any files you skipped as generated, in one line. Ask whether to submit as **approve**, **request changes**, or **comment**, with an optional summary body. Submit only when the user says to. You can't approve or request changes on your own PR, so offer only "comment" there.

## Posting comments: the user's words, not yours

The user wants comments posted in their own voice. Post what they wrote, and change only:

- spelling and typos
- grammar (agreement, tense, missing small words like "the" or "a" when the sentence is clearly broken)
- punctuation and capitalization

Don't reword, restructure, soften, sharpen, expand, summarize, add pleasantries, or add your own points, even ones the two of you discussed. If the user's words are terse, the comment stays terse. Reviewers notice when a comment doesn't sound like the person who left it, and the user has said they want to write comments themselves.

The comment text is whatever comes after the framing. For "leave a comment saying we should cache this, it's called every frame", the comment is "We should cache this; it's called every frame." If the user asks for a comment without giving any wording ("comment about what we just discussed"), ask them to write it. Don't compose it for them.

**Post right away.** The comments go into a draft review that nobody else sees until it's submitted, so there's no need to confirm first:

```bash
# Line comment (head-side line numbers; line must be inside a diff hunk). Pass start_line for a multi-line range.
printf '%s' "<comment>" | ~/.claude/skills/interactive-review/scripts/review.sh comment <pr-url> <path> <line> [start_line] [LEFT|RIGHT]
# Comment on the file as a whole
printf '%s' "<comment>" | ~/.claude/skills/interactive-review/scripts/review.sh file-comment <pr-url> <path>
```

Anchor each comment to the lines the user was talking about, using what you know from the conversation. Use `LEFT` only for removed lines. If the target line isn't in the diff, GitHub rejects the comment. Anchor it to the nearest changed line, or use a file comment, and say which you did. Comments that aren't about a specific file go in the summary body at submit time. Keep track of them until then.

After posting, show what was posted in a single line, with the location, for example `Posted on Foo.gml:42: "We should cache this; it's called every frame."`, so the user can see any edits you made.
