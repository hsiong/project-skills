# README Optimizer

Turn a repository's real product experience into a README that helps a new visitor understand it, trust it, and try it quickly. Treat the README as a decision page, not a source-code report or a fixed essay template.

## Workflow

### 1. Establish the facts

- Read the current README, manifests, release metadata, user-facing entry points, CLI help, examples, tests, docs, and runnable demos. Inspect deeper implementation only to verify externally meaningful claims.
- Before writing or editing a README, identify the project's relevant jurisdictions, audience, and deployment or distribution scenarios. Search official legislative, regulatory, or court sources for current laws and regulations relevant to the project and the requested content. Check the effective version, applicable articles, and who or what they cover. For a targeted edit, focus the research on the affected content.
- Include the legal findings readers need to use the project responsibly. Cite official sources and article numbers near the relevant claims. Distinguish project usage guidance from legal duties, and user obligations from operator obligations. If jurisdiction or applicability is uncertain, qualify the claim or say what could not be verified. Base warranty and liability language on the applicable license and law, and preserve statutory rights.
- Decide whether the project could be used to break the law or harm others, such as voice cloning, face swapping, scraping, bulk automation, security testing, or handling personal data. If it could, follow [Legal notice for projects that could be misused](#legal-notice-for-projects-that-could-be-misused) and include that notice whenever you create or rewrite the README; this is mandatory even if the user does not mention it. For a targeted edit of a README without one, leave the rest unchanged and recommend the notice in your reply.
- Check whether the repository already contains a license file (such as `LICENSE`, `LICENSE.md`, or `LICENSE.txt`). If missing, copy `resources/LICENSE` from this skill to the repository root as `LICENSE`. Preserve any existing applicable license, security, attribution, compatibility, and contribution information.
- When the project uses third-party models or substantial third-party projects, follow common GitHub practice: state the project's own license in the README's License section, add a table of each model, its use, and its license with a link to the source, and credit the main projects under Acknowledgements. Take each license from its official page, and say so when a page states none. Add a `THIRD_PARTY_NOTICES` file only when the repository or its releases bundle third-party code or binaries.
- Identify the primary audience, their first desired outcome, the shortest successful path, the project's maturity, and its strongest defensible proof.
- Build a private evidence map from each proposed claim to code, tests, docs, a reproducible run, or measured data. Remove unsupported superlatives and invented use cases.

### 2. Choose the story for this project

- Classify the project as a visual product, CLI/developer tool, library/API, model/research project, infrastructure/platform, agent/skill, or a justified hybrid.
- Read [readme-patterns.md](../scripts/readme-patterns.md), then select only the modules that help this project's audience decide or act.
- Distill one precise promise and three to six differentiators. Lead with user-visible outcomes and proof; explain internals only when they establish trust or clarify a real design advantage.

### 3. Draft with visual proof

- Read [visual-playbook.md](../scripts/visual-playbook.md) and inventory existing visual assets before creating new ones.
- Sketch the README's reading order and mark the claims that need visual proof before capturing anything. Choose each asset for a known placement instead of producing a generic gallery up front.
- For a runnable visual product, launch it with safe demo data and capture the smallest set of real states or interactions that proves the core experience. Use an available browser tool or [scripts/capture_readme.py](../scripts/capture_readme.py).
- Keep a reproducible capture configuration for every committed product screenshot or recording. Include a product-specific ready selector and computed-style checks for the primary surface; never rely on a fixed delay alone.
- Record a short interaction when the value depends on motion, sequence, direct manipulation, live feedback, or a state transition that screenshots would obscure. Use a screenshot for a stable result and pair every recording with a useful static frame.
- For a CLI, library, model, or infrastructure project, prefer the visual evidence that best fits the claim: a terminal transcript, rendered result, benchmark chart, architecture diagram, model table, or workflow trace.
- Never fabricate a product screenshot. Generated artwork may serve as clearly decorative branding, but not as evidence of implemented behavior. If the project cannot be run, reuse verified assets or create a fact-based diagram and report the missing capture rather than disguising it.
- Inspect every captured bitmap at full resolution and compare it with the live product before embedding it. Treat missing styles, fonts, images, data, or partially rendered states as capture failures even when the capture command exits successfully.
- Store durable assets under the repository's existing documentation convention, or `docs/images/readme/` when none exists. Use descriptive names, useful alt text, and captions that state what the image proves.
- Work section by section: draft the claim and its proof slot, acquire the missing asset, then revise the wording to match what the asset actually demonstrates. Do not complete all captures before writing or force final copy around an unverified capture plan.

### 4. Refine the decision order

If the project needs a legal notice, place it first, directly under the title and language links. Then build the opening viewport from the strongest available elements:

1. Recognizable project name or restrained brand asset.
2. A one-sentence promise naming the product, audience or task, and meaningful advantage.
3. A few relevant trust links or badges.
4. A primary action such as Try, Install, View demo, or Read docs.
5. Immediate proof: a real screenshot, focused recording, short terminal session, output example, or benchmark.

After the opening, arrange project-specific modules such as highlights, quick start, examples, performance, architecture, compatibility, configuration, limitations, roadmap/status, support, contributing, citation, and license. Put the first successful run early, move exhaustive reference material into linked docs, and keep each section centered on one reader question. If the project contains an API documentation URL, include it in the README at the beginning of the API Reference section.

Use the repository's audience language. Keep commands copyable, examples concrete, headings scannable, and claims proportional to evidence. Do not turn internal class names, file inventories, or every implemented feature into the story.

### 5. Publish and verify both editions

- Write the root `README.md` in English and a complete Simplified Chinese edition at `docs/zh-CN/README-cn.md`; do not reduce the Chinese edition to a summary.
- Put `English | [简体中文](docs/zh-CN/README-cn.md)` near the top of the English edition and `[English](../../README.md) | 简体中文` in the corresponding position of the Chinese edition.
- Keep their section order, claims, commands, warnings, status labels, and visuals equivalent. Translate reader-facing prose, alt text, and captions naturally; preserve code, identifiers, filenames, environment variables, package names, and URLs.
- Resolve every local link, image, recording, and anchor from each file's location. Update both editions whenever the narrative or evidence changes.
- Check that each legal citation supports the claim and that the editions state the same jurisdiction, obligations, and limits. If the project could be misused, confirm that the legal notice is the first section of both editions and contains every required part.
- Run the documented quick start or the smallest safe validation that verifies it. Render both files and check their paths, code fences, dark/light presentation where relevant, and GitHub-compatible markup.
- Play every recording from the committed or hosted target, verify that it shows only the intended flow, and confirm that its poster or static fallback communicates the same outcome without motion.
- Review the rendered reading order and `git diff`. Remove duplicated claims, decorative clutter, stale instructions, and sections that delay the first useful action, but never move or shorten a required legal notice for that reason.
- Finish with a concise summary of both editions, created or reused visuals, license status (detected or added), whether a legal notice was needed and why, checks run, and any claim or visual that could not be verified.

## Legal notice for projects that could be misused

Required when a project could plausibly be used to break the law or harm others.

### When it applies

Judge by what the project can do, not by what its author intends. Typical cases:

- Voice cloning, face swapping, digital humans, and other realistic synthetic media.
- Scraping, bulk collection, account automation, bulk messaging, or bypassing verification or access limits.
- Security testing, exploitation, reverse engineering, credential, proxy, or traffic interception tools.
- Processing personal, biometric, location, health, or financial data; monitoring or tracking people.
- Downloading, converting, or redistributing copyrighted content.
- Trading, payment, medical, or legal output that people may rely on.

If unsure, include a short notice. If the project's main purpose is itself unlawful, do not write a notice to cover it: stop and tell the user.

### Placement

Make the notice the first section, directly under the title and language links and before the introduction, badges, and screenshots. This overrides the usual opening order. Put it in both editions, and remove older warnings that it replaces.

### Content

Use these parts in this order. Write them for the actual project; never paste another project's risks.

1. **Lead sentence**: read before use; do not use the project if you cannot meet the requirements.
2. **What this project is for** (本项目只用来做什么): the concrete permitted uses and their conditions, such as consent or authorization. Do not exclude lawful commercial use unless the user wants that.
3. **What you must not use it for** (禁止用本项目做什么): the realistic abuses of this project, one per bullet, ending with any other unlawful purpose.
4. **Safety risks** (安全风险): what the project can do, what it does not check, prevent, or label, and where its output may be wrong. Verify each statement in the code. State unfavorable facts plainly: open disclosure is what supports the author's position.
5. **Relevant law** (相关法律规定): a table of situation and rule, with article numbers linked to official sources. Name the jurisdiction and tell users elsewhere to follow local law.
6. **Disclaimer** (免责声明):
   - Users obtain permission and are responsible for their input, use, and sharing.
   - The author's real role, stating only what is true: for example free and open source, no hosted service, no data collection, no support for unlawful purposes.
   - Consequences of use in breach of the notice fall on the person responsible, to the extent permitted by law.
   - Provided as is, citing the warranty and liability sections of the project's own license.
   - Limits: liability that law does not allow to be excluded remains, and the notice is not legal advice.

### Rules

- Never promise that the author bears no liability in any case. Such wording is unreliable and can be void.
- Do not present the prohibited uses as license terms when the license forbids further restrictions, as GPL-3.0 does in sections 7 and 10. Say that the notice states usage requirements and does not change the rights granted by the license.
- Separate legal duties from project requirements and recommendations.
- If the software has a user interface, suggest a matching confirmation at the risky step, such as confirming consent before saving a voice. Do not add it without the user's agreement.
- Tell the user which statements commit them to something, and when they should consult a lawyer: charging for the project, running it as a service, or handling sensitive data.

### Starting points for mainland China

Open each source again before citing it, confirm that it is in force and that the article supports the claim, and add the laws specific to the project.

| Topic | Source |
| --- | --- |
| Free open-source AI developers may be exempted when functions and safety risks are disclosed; the court decides case by case | [Supreme People's Court Opinions on AI disputes, Article 13](https://www.court.gov.cn/zixun/xiangqing/511101.html) |
| Likeness and voice; inciting or helping infringement; void exemption clauses | [Civil Code, Articles 1019, 1023, 1169, 506](https://www.court.gov.cn/zixun/xiangqing/233181.html) |
| Fraud; knowingly assisting information network crimes | [Criminal Law, Articles 266 and 287-2](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_890f1333b6284c3cbb225c3cd2647c4b.html) |
| Labeling AI-generated content when publishing | [Labeling Measures, Article 10](https://www.cac.gov.cn/2025-03/14/c_1743654684782215.htm) |
| Offering synthetic media as an internet service | [Deep Synthesis Provisions, Articles 2 and 14](https://www.cac.gov.cn/2022-12/11/c_1672221949354811.htm) |
