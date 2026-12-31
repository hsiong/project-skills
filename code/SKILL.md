---
name: code
description: 'Generate, complete, review, or refactor backend and frontend code (Java, Spring Boot, Feign, Python, HTML/CSS/JavaScript, React) adhering to strict engineering standards and common rules. Trigger when users ask to write or modify Java backend code, Feign clients, Python backend logic, frontend pages and styles, or React components, or to redesign a page or a whole frontend (重新设计整个前端). Do not trigger for ordinary git operations, issue tracking, or developer tooling.'
---

# Code Engineering & Style

Provide disciplined code generation, modification, and review across Java, Python, and frontend code based on repository-established patterns and safety rules.

## Route the request

Identify the language, framework, and scope of the coding request to select the corresponding specification:

| Capability | Matching words and phrases | Instructions |
| --- | --- | --- |
| Java Backend Style | Java, Spring Boot, Java 后端, Controller, Service, Mapper, DTO, Result | [code-backend-java-style/SKILL.md](code-backend-java-style/SKILL.md) |
| Java Feign Integration | Feign, 接一个 Feign 接口, 补 decoder, 补 interceptor, HTTP client | [code-backend-java-feign-style/SKILL.md](code-backend-java-feign-style/SKILL.md) |
| Python Backend Style | Python, Python 后端, Python service, FastAPI, Flask, script | [code-backend-python-style/SKILL.md](code-backend-python-style/SKILL.md) |
| Frontend Common Style | 前端, HTML, CSS, JavaScript, Tailwind, 页面, 样式, 重新设计, 样式重构, 重做界面, 美化, 改版, UI 交互 | [code-front-style/SKILL.md](code-front-style/SKILL.md) |
| React Frontend Style | React, React 组件, JSX, hook, signals, React 页面 | [code-front-react-style/SKILL.md](code-front-react-style/SKILL.md) |
| Common Backend Standards | Implicitly enforced on all backend code generation and refactoring | [code-backend-common/SKILL.md](code-backend-common/SKILL.md) |

Read only the selected capability's instructions and supporting rules needed for the task.

## Shared execution rules

- **Minimal Diffs**: Make only the minimal necessary changes. Never refactor unrelated methods, reformat untouched code, or modify unrequested configurations. When the user asks for a visual redesign, the requested pages' whole look is in scope; follow "重做外观" in [code-front-style/SKILL.md](code-front-style/SKILL.md).
- **Environment Templates**: Use `.env-example` as the filename for version-controlled `.env` templates. Update all active references when renaming a template and keep the ignore rules for runtime `.env` and `.env.*` files.
- **English Comments**: All newly generated and modified code comments must default to English, explaining business intent rather than restating code literally.
- **Common Backend Standards**: All backend generation must satisfy the baseline constraints in [code-backend-common/SKILL.md](code-backend-common/SKILL.md).
- **Common Frontend Standards**: All frontend generation, including React, must satisfy the baseline constraints in [code-front-style/SKILL.md](code-front-style/SKILL.md). For a visual redesign or a new page, design freely first and apply those constraints only as a final check that must not weaken the look or the motion.
