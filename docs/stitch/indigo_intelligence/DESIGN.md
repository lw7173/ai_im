# The Design System: Editorial Intelligence & Tonal Depth

## 1. Overview & Creative North Star: "The Digital Architect"
This design system moves beyond the generic "SaaS dashboard" aesthetic to embrace a philosophy we call **The Digital Architect**. In an era of ephemeral AI, we establish trust through structural permanence and editorial precision. 

The system rejects the "boxed-in" layout of traditional enterprise software. Instead of rigid grids separated by heavy lines, we use **Intentional Asymmetry** and **Tonal Layering** to guide the eye. By leveraging high-contrast typography scales and overlapping surfaces, we create a sense of architectural depth—where information isn't just displayed, it is curated. This is a space that feels secure enough for a bank, yet intelligent enough to represent the cutting edge of AI.

---

## 2. Colors: The Science of Atmosphere
Our palette transitions from the authoritative `primary` (#3525CD) to the technologically-forward `secondary` (#00687A). We avoid "flatness" by treating color as a light source.

### The "No-Line" Rule
To achieve a premium, high-end feel, **1px solid borders are strictly prohibited for sectioning.** Physical boundaries must be defined solely through background shifts. For instance, a `surface-container-low` side panel should sit flush against a `surface` main canvas. If you feel the need for a line, you haven't used your surface tiers effectively.

### Surface Hierarchy & Nesting
Treat the UI as a series of stacked, physical sheets. Use the following hierarchy to define depth:
*   **Base Layer:** `surface` (#F8F9FA) - The infinite canvas.
*   **Secondary Content:** `surface-container-low` (#F3F4F5) - Sub-navigation or background cards.
*   **Elevated Focus:** `surface-container-lowest` (#FFFFFF) - Active chat bubbles or primary data modules.
*   **Admin Depth:** Use `surface-dim` (#D9DADB) to anchor the Admin Portal, creating a more grounded, "command center" atmosphere compared to the airy User Client.

### The "Glass & Gradient" Rule
For AI-related elements or floating modals, apply **Glassmorphism**. Use semi-transparent variants of `primary-container` with a `backdrop-filter: blur(12px)`. This prevents the "pasted-on" look and allows the underlying interface to bleed through, maintaining context. 

Main CTAs should utilize a **Signature Gradient**: a subtle linear transition from `primary` (#3525CD) to `primary-container` (#4F46E5) at a 135-degree angle. This provides a tactile "soul" that flat hex codes cannot replicate.

---

## 3. Typography: Editorial Authority
We pair the structural precision of **Manrope** for displays with the hyper-readability of **Inter** for utility.

*   **Display & Headline (Manrope):** These are our "Editorial" voices. Use `display-lg` (3.5rem) with tight letter-spacing (-0.02em) to create impact in hero sections.
*   **Title & Body (Inter):** These are our "Functional" voices. `title-md` (1.125rem) is reserved for card headers to ensure the AI's "thought process" is clear and legible.
*   **The Hierarchy Strategy:** We communicate intelligence through contrast. Pair a `display-sm` headline with a `body-sm` caption immediately below it. This "High-Low" pairing mimics high-end journalism and signals a sophisticated information architecture.

---

## 4. Elevation & Depth: Tonal Layering
Traditional drop shadows often look "dirty." We use light physics to create lift.

*   **The Layering Principle:** Place a `surface-container-lowest` card (Pure White) on a `surface-container` background. The subtle 2-3% difference in value creates a "Soft Lift" that feels more modern than a shadow.
*   **Ambient Shadows:** For floating elements (e.g., Command Palettes), use a multi-layered shadow:
    *   `box-shadow: 0 4px 6px -1px rgba(53, 37, 205, 0.04), 0 10px 15px -3px rgba(53, 37, 205, 0.08);`
    *   Note: The shadow is tinted with the `primary` color, not black, to simulate natural light.
*   **The "Ghost Border":** If accessibility requires a container boundary, use `outline-variant` (#C7C4D8) at **15% opacity**. It should be felt, not seen.

---

## 5. Components: Structural Primitives

### Buttons: The Signature Action
*   **Primary:** Signature Gradient (Deep Indigo), `rounded-md` (0.75rem). No border. High-contrast `on-primary` text.
*   **Secondary:** `surface-container-high` background with `primary` text. This "tonal" button feels integrated into the layout.
*   **Tertiary:** Ghost style. No background; only text in `primary` with a 0.25rem bottom margin that expands on hover.

### Input Fields: Minimalist Rigor
*   **Default:** `surface-container-low` background, no border. The bottom edge is anchored by a 2px `outline-variant` that transforms into `secondary` (Cyan) upon focus.
*   **AI Input:** A specialized glassmorphic container with a `secondary` glow (Cyan) to signify the "Active AI" state.

### Cards & Lists: The Divider-Free Zone
*   **The Rule:** Dividers are forbidden. Use **Vertical White Space** (scale: `xl` / 1.5rem) or a subtle shift from `surface` to `surface-container-low` to separate items.
*   **AI Chat Bubbles:** User bubbles use `primary-container`. AI responses use `surface-container-lowest` with a `secondary` (Cyan) accent stripe on the left to denote machine-generated content.

### Tooltips & Chips
*   **Chips:** Use `rounded-full` (9999px) and `surface-container-highest` for background. For filter states, use `secondary-fixed-dim` to provide a vibrant, "active" AI feel.

---

## 6. Do’s and Don’ts

### Do:
*   **Do** use asymmetrical layouts where the sidebar and main content have different top-paddings to create a "custom-build" look.
*   **Do** use `body-sm` (0.75rem) in `on-surface-variant` for metadata; the contrast between small text and large white space feels premium.
*   **Do** utilize `surface-bright` for the User Client to keep it approachable, and `surface-dim` for the Admin Portal to increase focus.

### Don't:
*   **Don't** use 100% black text. Use `on-surface` (#191C1D) for a softer, high-end optical balance.
*   **Don't** use the `DEFAULT` (0.5rem) rounding for everything. Use `xl` (1.5rem) for large outer containers and `md` (0.75rem) for internal components to create a "nested" aesthetic.
*   **Don't** crowd the interface. If an element doesn't have at least `lg` (1rem) of breathing room, it shouldn't exist.