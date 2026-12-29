---
name: code-front-react-style
description: "当用户要生成、补全、修改或评审 React 前端代码、组件、hooks、signals、样式或交互逻辑时触发。它按现有项目风格产出最小改动的 React 代码，要求重做外观时按设计任务处理；不用于 Vue、后端、运维或不涉及 React 的普通前端任务。常见触发语：React 组件、改 React 页面、React 样式重构、补 hook、修 React 交互、review React 代码。"
---

# React Code Style
按下面规则生成 React 代码；必须满足 skill [`code-front-style`](../code-front-style/SKILL.md) 中的约定，本文件只补充 React 专属规则。
- 用户要求美化、改版、样式重构或新建整套页面时，先按 `code-front-style` 的“设计任务”执行，包括读取其 `references/design.md`。

## 依赖
- 不主动引入新的 React 相关依赖；确实需要依赖时先说明原因。

## 组件与 JSX
- 优先使用函数组件，组件名使用 PascalCase，普通函数和变量使用 camelCase。
- hooks 从 `react` 引入；只有项目已经使用 signals 时，才从 `@preact/signals-react` 或既有封装中继续沿用。
- 使用 React API 和第三方组件前，先确认项目的 React 版本；不使用该版本不支持或已废弃的 API。
- 多处重复且业务含义稳定的逻辑可以抽成 hook；没有复用价值的代码不要抽成单独 hook。

## 动画
- Canvas/WebGL 主角放在路由之外的常驻组件里，切换页面时不重新创建；用 `ref` 保存每帧变化的数值，不逐帧 `setState`。
- 在 `useEffect` 中启动 `requestAnimationFrame`，清理时取消动画帧、移除监听并释放资源；确认严格模式下重复挂载不会出现两个循环。

## 状态与副作用
- 组件本地状态优先使用 `useState`；跨组件状态沿用项目已有 store、context 或 signals。
- `useEffect` 只处理副作用，补齐依赖数组，并在订阅、定时器、请求竞态等场景中做好清理或失效保护。
- 能通过 props、state 或 signal 派生的值，优先直接派生；计算成本明显时再使用 `useMemo`。
- `useCallback` 只在能减少真实重复渲染、稳定依赖或满足子组件引用要求时使用。
- 表单优先使用清晰的受控或非受控模式，不混用导致状态来源不明。
