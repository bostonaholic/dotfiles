# Global skills and commands on January 2, 2027

Before the reset, 36 directories held 830 installations of 92 distinct
skills. Each installation had a `SKILL.md`. Several tools shared copies.
Plugin skills, built-ins and backups are counted separately.

## Commands and prompts

The global commands directories for Claude Code, Cursor and Copilot and
the Codex prompts directory contained no custom commands or prompts.
Cursor had no global agent definitions. Enabled Claude plugins supplied
the following command files.

- Stripe included `explain-error.md`, `test-cards.md`.
- Vercel included `_conventions.md`, `bootstrap.md`, `deploy.md`, `env.md`, `status.md`.

Vercel also included four templates. The file count includes supporting
Markdown such as `_conventions.md`.

## Global skills by source

The table records the ten skills declared in [Skillfile](../Skillfile)
at the time of the scan. The repository also linked
`building-marketing-sites` into two global directories.

| Source | Skills |
| --- | --- |
| [akshat10/skills](https://github.com/akshat10/skills) | `first-principles-thinking` |
| [anthropics/skills](https://github.com/anthropics/skills) | `frontend-design`, `skill-creator` |
| [blader/humanizer](https://github.com/blader/humanizer) | `humanizer` |
| [github/awesome-copilot](https://github.com/github/awesome-copilot) | `create-agentsmd` |
| [mattpocock/skills](https://github.com/mattpocock/skills) | `grill-me`, `grilling` |
| [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) | `playwright-cli` |
| [vercel-labs/skills](https://github.com/vercel-labs/skills) | `find-skills` |
| [virgiliojr94/book-to-skill](https://github.com/virgiliojr94/book-to-skill) | `book-to-skill` |

### [bostonaholic/skills](https://github.com/bostonaholic/skills) (36)

`addressing-pr-comments`, `attaching-pr-screenshots`, `auditing-agent-token-usage`,
`auditing-rails-tech-debt`, `auditing-repo-security`, `being-extremely-fucking-brief`,
`capturing-screenshots`, `composing-agent-prompts`, `conducting-deep-research`,
`configuring-zsh`, `cutting-skills`, `diagnosing-react-code`, `drawing-mermaid-diagrams`,
`explaining-architecture`, `explaining-code`, `freeing-disk-space`, `grooming-backlogs`,
`improving-prompts`, `investigating-design-rationale`, `landing-prs`, `learning-from-mistakes`,
`merging-dependabot-prs`, `mining-ideas`, `proving-claims`, `removing-comments`,
`reviewing-code`, `reviewing-design-docs`, `simplifying-ruby-code`, `summarizing-friction-logs`,
`summarizing-shipped-work`, `verifying-production-changes`, `watching-authored-prs`,
`watching-reviewed-prs`, `writing-prose`, `writing-system-prompts`,
`writing-technical-design-docs`

### [cloudflare/skills](https://github.com/cloudflare/skills) (25)

`agents-sdk`, `artifacts`, `basin`, `cf-cli`, `cloudflare`, `cloudflare-app-bootstrap`,
`cloudflare-email-service`, `cloudflare-one`, `cloudflare-one-migrations`, `durable-objects`,
`flagship`, `frameworks-on-cloudflare`, `gateway-workers`, `k2`, `nextjs-on-cloudflare`,
`programmable-flow-protection`, `sandbox-migrate-to-next`, `sandbox-next`, `sandbox-stable`,
`turnstile-spin`, `web-perf`, `workers-best-practices`, `workers-development`,
`workers-profiling`, `wrangler`

### Other skills in the global lockfile (2)

`neon`, `neon-postgres`

### Other local copies (18)

`agent-browser`, `algorithmic-art`, `animation-systems`, `audit-ai-design-slop`,
`design-taste-frontend`, `ghost`, `gsap`, `gsap-scrolltrigger-storytelling`, `hf-cli`,
`i-have-adhd`, `no-ai-design-slop`, `pricing-creativity`, `react-doctor`, `running-retros`,
`security-audit`, `tailwindcss`, `threejs`, `uniscope`

The lockfile also listed `keep-markdown`, which was absent from disk.

## Plugin skills

Claude Code had 17 installed plugins and 11 enabled. The enabled plugins
provided 164 top-level skills. The public list below omits one private
provider and its skill. Three enabled plugins provided no skills.

### `bostonaholic@skills` (69)

`adding-game-feel`, `addressing-pr-comments`, `attaching-pr-screenshots`,
`auditing-agent-token-usage`, `auditing-code-comments`, `auditing-rails-tech-debt`,
`auditing-repo-security`, `being-extremely-fucking-brief`, `capturing-screenshots`,
`choosing-determinism`, `cleaning-up-sessions`, `composing-agent-prompts`,
`conducting-deep-research`, `configuring-zsh`, `cr`, `cutting-skills`, `defining-problems`,
`diagnosing-react-code`, `drawing-mermaid-diagrams`, `explaining-architecture`,
`explaining-code`, `fixing-failing-ci`, `fixing-root-causes`, `freeing-disk-space`,
`grooming-backlogs`, `hillclimbing`, `improving-codebases`, `improving-prompts`,
`investigating-design-rationale`, `landing-prs`, `learning-from-mistakes`,
`making-code-agent-friendly`, `mechanizing-instruction-rules`, `merging-dependabot-prs`,
`mining-ideas`, `modernizing-prs`, `naming-concepts`, `opening-prs`, `prototyping-ui`,
`proving-claims`, `reconciling-documentation`, `redesigning-code`, `reflecting`,
`removing-comments`, `reviewing-code`, `reviewing-design-docs`, `reviewing-security`,
`scripting-the-work`, `simplifying-ruby-code`, `stacking-prs`, `summarizing-friction-logs`,
`summarizing-shipped-work`, `testing-behavior-not-implementation`, `testing-the-premise`,
`updating-bostonaholic-skills`, `updating-changelogs`, `verifying-production-changes`,
`visualizing-codebases`, `watching-authored-prs`, `watching-reviewed-prs`,
`writing-acceptance-criteria`, `writing-commit-messages`, `writing-documentation`,
`writing-no-comments`, `writing-no-tests`, `writing-playbooks`, `writing-prose`,
`writing-system-prompts`, `writing-technical-design-docs`

### `cloudflare@cloudflare` (22)

`agents-sdk`, `basin`, `cf-cli`, `cloudflare`, `cloudflare-app-bootstrap`,
`cloudflare-email-service`, `cloudflare-one`, `cloudflare-one-migrations`, `durable-objects`,
`frameworks-on-cloudflare`, `gateway-workers`, `k2`, `nextjs-on-cloudflare`,
`sandbox-migrate-to-next`, `sandbox-next`, `sandbox-stable`, `turnstile-spin`, `web-perf`,
`workers-best-practices`, `workers-development`, `workers-profiling`, `wrangler`

### `egm@egm` (8)

`egm-bootstrap`, `egm-brainstorm`, `egm-draft`, `egm-drift-report`, `egm-lite`, `egm-resolve`,
`egm-review`, `egm-review-loop`

### `i-have-adhd@i-have-adhd` (1)

`i-have-adhd`

### `stripe@claude-plugins-official` (10)

`connect-recommend`, `connect-required-verification-information`, `metronome`, `stripe-apps`,
`stripe-best-practices`, `stripe-directory`, `stripe-docs`, `stripe-pay`, `stripe-projects`,
`upgrade-stripe`

### `team@team-dev` (13)

`team`, `team-code-review`, `team-design`, `team-fix`, `team-implement`, `team-plan`, `team-pr`,
`team-question`, `team-research`, `team-security-review`, `team-structure`, `team-update`,
`team-worktree`

### `vercel@claude-plugins-official` (40)

`access-protected-vercel-deployment`, `ai-gateway`, `ai-sdk`, `auth`, `bootstrap`, `botid`,
`build-agents`, `cdn-caching`, `chat-sdk`, `client-side-security`, `create-a-backend`,
`custom-metrics`, `daemons`, `deployments-cicd`, `domains`, `env-vars`, `eve`, `flags-sdk`,
`is-agentic`, `knowledge-update`, `marketplace`, `microfrontends`, `offload-to-sandbox`,
`queues`, `react-best-practices`, `routing-middleware`, `runtime-cache`, `vercel-agent`,
`vercel-cli`, `vercel-connect`, `vercel-firewall`, `vercel-flags`, `vercel-functions`,
`vercel-sandbox`, `vercel-schedules`, `vercel-services`, `vercel-storage`, `vercel-tracing`,
`verification`, `workflow`

### Other tools

Codex had 17 enabled plugins and 31 cached plugins. Its enabled external
plugins overlapped with the Claude list and included one private provider.
The additional Loops plugin supplied these skills.

`loops-api`, `loops-cli`, `loops-email-sending-best-practices`, `loops-lmx`, `loops-migrate`,
`loops-setup`

Gemini and Antigravity had `i-have-adhd` and `team`. Cursor had two
local plugins, `bostonaholic` and `team`, and 33 cached plugins.
OpenCode had two plugins. Claude Desktop had one Cowork management plugin.

## Archives and backups

The global archive held 202 skills and two metadata files. The Cursor
backup held 38 skills. Claude trash contained `artifact-emulator`.
Kimchi had 23 broken skill links, including one retired link.
The EmDash directory was empty.

## Separate collections

The Obsidian vault linked `capture`, `distill`, `express` and `organize`.
Claude Desktop supplied 20 skills, of which 16 synced to Claude Code.

`android-widget-builder`, `built-in-browser`, `chrome-browser`, `computer-use`,
`consolidate-memory`, `deep-research`, `docs`, `docx`, `explain-usage`, `google-workspace`,
`import-memory`, `iphone-widget-builder`, `learn`, `morning`, `pdf`, `pptx`, `setup-claude`,
`setup-cowork`, `skill-creator`, `xlsx`

### Codex system skills (7)

`create-statusline`, `imagegen`, `match-settings-to-the-task`, `openai-docs`, `review-agent`,
`skill-creator`, `skill-installer`

### Antigravity CLI (21)

`agy-customizations`, `antigravity_guide`, `automation`, `conversations`,
`document_deliverables`, `generative_ui`, `mcp-app-development`, `memory`,
`migrate-agent-settings`, `migrate-workflows`, `native_swarm`, `native_swarm_coordination`,
`native_swarm_sizing`, `permissioned-github`, `plugin`, `run-workflow`, `swarm_monitor`,
`swarm_narrator`, `swarm_pane`, `theme`, `ui-plugin-navigation`

### Antigravity app (20)

`agy-customizations`, `antigravity_guide`, `automation`, `conversations`,
`document_deliverables`, `generative_ui`, `mcp-app-development`, `migrate-agent-settings`,
`migrate-workflows`, `native_swarm`, `native_swarm_coordination`, `native_swarm_sizing`,
`permissioned-github`, `plugin`, `run-workflow`, `swarm_monitor`, `swarm_narrator`,
`swarm_pane`, `theme`, `ui-plugin-navigation`

### Cursor (28)

`agent-sdk-create-agent`, `automate`, `autopilot`, `canvas`, `create-hook`, `create-rule`,
`create-skill`, `create-subagent`, `deploy-with-vercel`, `goal`, `loop`, `migrate-to-skills`,
`new-repo`, `onboard`, `origin`, `origin-ci`, `rename-chat`, `review`, `review-bugbot`,
`review-security`, `sdk`, `share`, `shell`, `split-to-prs`, `statusline`, `update-cli-config`,
`update-cursor-settings`, `visualize`
