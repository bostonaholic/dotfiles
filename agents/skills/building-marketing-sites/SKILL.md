---
name: building-marketing-sites
description: Builds a complete, browser-verified marketing site from a product's elevator pitch, with truthful copy, a seeded generative hero background, a scroll-driven 3D section, and a final pass for phone performance, reduced motion and responsiveness. Use when the user says "build a marketing site", or gives an elevator pitch and asks for a marketing site or landing page. Not for deploying the site.
argument-hint: "<elevator pitch>"
---

# Building Marketing Sites

Turn an elevator pitch into a finished marketing site in four stages: page,
generative hero, 3D scroll section, final pass. Each stage ends with a browser
check. Work autonomously through all four. A mockup or a partial page is not
done.

## Input

The elevator pitch, passed as the skill's argument:

$ARGUMENTS

Read from it the product's name, what it does, and who it is for. When the
pitch leaves one of these out, take it from the repository. Ask one question
only when the name or what the product does is still unknown. Otherwise state
the assumptions and go.

## Rules

- **Every claim is true.** Take facts from the pitch and from the repository
  when it has any ([readme], [docs], an existing site). Do not invent
  features, numbers, quotes, customers or prices. A section with no true
  content is left out, and the report says so.
- **One set of colour tokens.** Reuse the repository's tokens when it has
  them. Otherwise define at most 6 as CSS custom properties, for a light
  scheme and a dark scheme. Every stage draws only from these tokens.
- **Text is always readable.** Headline and body text keep a contrast of at
  least 4.5:1 over anything drawn behind them, in both schemes.
- **Motion is optional for the visitor.** Under `prefers-reduced-motion`, and
  when WebGL is unavailable, the page shows the same content with no
  animation.
- **No third-party requests.** Libraries are vendored into the site. No font,
  script, image or analytics URL points at another host.
- **Follow the repository.** When a site already exists, edit it in its
  current stack and layout. Otherwise write plain HTML, CSS and JavaScript
  with no build step under `site/`.

## Skills to load

Load each one when it is installed, before its stage. When one is missing,
follow the rules here and name the missing skill in the report.

- Page and final pass: `design-taste-frontend`
- Generative hero: `algorithmic-art`
- 3D scroll section: `threejs`, `gsap`, `gsap-scrolltrigger-storytelling`

## Stage 1: Page

1. Write the brief: who the product is for, the one thing it does, three
   features, and the call to action. The call to action is a real link when
   one exists. Otherwise it is a "Coming soon" badge, not a form that posts
   nowhere.
2. Build these sections, leaving out any with no true content:
   1. Hero: headline, subheadline, call to action.
   2. Three features, each with a short description.
   3. How it works, in three steps.
   4. Proof: real testimonials, or sourced evidence with citations.
   5. Pricing: real prices only.
   6. Footer with links.
3. Check in the browser at mobile, tablet and desktop widths, in both colour
   schemes: no horizontal scroll, no overlapping text, no console error.

## Stage 2: Generative hero

1. Write one sentence that turns what the product does into slow motion on a
   canvas. A product about [subject] becomes [that subject as a moving
   current].
2. Draw thousands of thin lines driven by a flow field, coloured from the
   tokens, bending gently away from the pointer. Use a seeded random
   generator, so the same seed always gives the same artwork.
3. Put it in `hero-lab.html` with live controls for seed, speed, line count
   and colour. The colour control offers the tokens only. No page links to
   this file.
4. Pick the seed: screenshot at least 6 seeds behind the real headline and
   keep the one where the text reads most easily and the lines fill the
   width. Record the seed as a named constant.
5. Embed it as a full-width canvas behind the hero, with no controls.
6. Check in the browser: the headline, subheadline and call to action are
   readable in both schemes, and a reload draws the same artwork.

## Stage 3: 3D scroll section

1. Below the hero, add one softly lit, liquid-looking object built with
   Three.js. It breathes slowly.
2. Give it one shape per feature. Each shape shows that feature literally: a
   feature about [quantity] becomes a shape that visibly holds that quantity.
3. Morph between the shapes as the visitor scrolls, with GSAP ScrollTrigger,
   and animate the matching feature text in step. Reuse the feature copy from
   stage 1 word for word.
4. Under reduced motion or without WebGL, show the three features as a plain
   list, with no canvas and no scroll pinning.
5. Check in the browser at desktop and mobile widths: scrolling down and back
   up shows each shape with its own text, and nothing overlaps the hero.

## Stage 4: Final pass

Verify each item in the browser. Fix what fails and check again.

1. **Phones.** The hero draws fewer lines on small screens. Every render loop
   pauses when its canvas is off-screen or the tab is hidden.
2. **Calm text sections.** Proof, pricing and footer have no 3D, no pinning
   and no scroll-driven motion.
3. **Reduced motion.** With the setting on, the hero is one still frame and
   the 3D section is the plain list.
4. **Every width, both schemes.** Each section at mobile, tablet and desktop
   widths, light and dark.
5. **Network and console.** The request log shows the site's own host only.
   The console shows no error.

## Report

- The path to the site and the command that previews it.
- The hero seed, and that `hero-lab.html` changes it.
- Each section left out, and the fact that was missing.
- One line per final-pass item: what was checked and what was seen.
- Any skill that was not installed.
