# 🎭 The Agency：随时待命、帮你重塑工作流的 AI 专家团

> **一整套 AI 智囊团，就在你手边** —— 从前端魔法师到 Reddit 社区忍者，从「趣味注入师」到「现实核查员」。每个智能体都是一位拥有鲜明个性、成熟流程和可验证交付物的领域专家。

[![GitHub stars](https://img.shields.io/github/stars/msitarzewski/agency-agents?style=social)](https://github.com/msitarzewski/agency-agents)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](https://makeapullrequest.com)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4-pink?logo=github)](https://github.com/sponsors/msitarzewski)

🌐 **其他语言**：[English](README.md) · 简体中文（当前）

> 译注：本文件是 [README.md](README.md) 的中文版。智能体名称在中文译名后保留英文原名，因为激活智能体、安装命令以及仓库中的文件路径均以英文为准；所有链接均指向未经改动的英文原始文件。

---

## 🚀 这是什么？

源于 Reddit 上的一个帖子，经过数月反复打磨，**The Agency** 已成长为一套精心雕琢、持续扩充的 AI 智能体人设库。每个智能体都具备：

- **🎯 深度专长**：在本领域深耕（而非泛泛的提示词模板）
- **🧠 个性驱动**：独特的措辞、沟通风格与做事方式
- **📋 交付导向**：真实的代码、流程与可度量的结果
- **✅ 生产可用**：久经实战的工作流与成功指标

**可以把它理解为**：组建你的梦之队，只不过队员是一群永不休息、从不抱怨、始终交付的 AI 专家。

---

## ⚡ 快速开始

### 方式一：安装应用（推荐）

最快的方式 —— 无需克隆，也无需终端。[**Agency Agents**](https://agencyagents.app) 是一款原生桌面应用（macOS · Linux · Windows），可浏览完整名册，并代你把智能体安装到 Claude Code、Cursor、Codex、Gemini CLI、OpenCode、Qwen 和 Osaurus，之后还会持续保持更新。

**[⬇ 下载最新版本](https://github.com/msitarzewski/agency-agents-app/releases/latest)** —— 或在 Mac 上：

```bash
brew install --cask msitarzewski/agency-agents/agency-agents
```

更偏好命令行？下面基于脚本的方式安装的是同一批智能体。

### 方式二：配合 Claude Code 使用

```bash
# 将全部智能体安装到你的 Claude Code 目录
./scripts/install.sh --tool claude-code

# 或者手动复制单个类别（如果你只需要一个部门）
cp engineering/*.md ~/.claude/agents/

# 之后即可在 Claude Code 会话中激活任意智能体：
# 「Hey Claude，切换到 Frontend Developer 模式，帮我写一个 React 组件」
```

### 方式三：作为参考手册

每个智能体文件都包含：

- 身份定位与性格特质
- 核心使命与工作流
- 附带代码示例的技术交付物
- 成功指标与沟通风格

浏览下方的名册，复制并按需改造你需要的智能体即可！

### 方式四：配合其他工具使用（GitHub Copilot、Antigravity、Gemini CLI、OpenCode、OpenClaw、Cursor、Aider、Windsurf、Kimi Code、Codex、Osaurus、Hermes、Mistral Vibe、DeepSeek Harness、Trae、MiniMax Code）

```bash
# 第 1 步 —— 为所有支持的工具生成集成文件
./scripts/convert.sh

# 第 2 步 —— 交互式安装（自动检测你已安装的工具）
./scripts/install.sh

# 也可以直接指定某个工具
./scripts/install.sh --tool antigravity
./scripts/install.sh --tool gemini-cli
./scripts/install.sh --tool opencode
./scripts/install.sh --tool copilot
./scripts/install.sh --tool openclaw
./scripts/install.sh --tool cursor
./scripts/install.sh --tool aider
./scripts/install.sh --tool windsurf
./scripts/install.sh --tool kimi
./scripts/install.sh --tool codex
./scripts/install.sh --tool osaurus
./scripts/install.sh --tool hermes
./scripts/install.sh --tool vibe
./scripts/install.sh --tool dsh
./scripts/install.sh --tool trae
./scripts/install.sh --tool mcode
```

**只安装你需要的团队**（并非人人都想要每个部门）：

```bash
./scripts/install.sh                                    # 交互式向导：选择工具 + 团队
./scripts/install.sh --tool claude-code --division engineering,security
./scripts/install.sh --tool cursor --agent frontend-developer,ui-designer
./scripts/install.sh --list teams                       # 查看每个团队及其智能体数量
./scripts/install.sh --tool opencode --division engineering --dry-run
```

`--agent` 与 `--agents-file` 接受智能体的 slug（`--list agents` 打印出的形式）、其显示名，或其去掉 `.md` 的文件名 —— 也就是[运行手册名册](strategy/runbooks.json)所用的 id —— 因此运行手册里的团队会按清单原样安装：

```bash
python3 -c 'import json, sys
for r in json.load(open("strategy/runbooks.json"))["runbooks"]:
    if r["slug"] == sys.argv[1]: [print(a) for g in r["roster"] for a in g["agents"]]' startup-mvp > team.txt
./scripts/install.sh --tool claude-code --agents-file team.txt
```

> **OpenCode 提示：** OpenCode 运行时目前只注册约 119 个智能体，其余会被静默丢弃（[上游缺陷](https://github.com/anomalyco/opencode/issues/27988)）。用 `--division` 安装子集可让你保持在该上限之内。当所选内容会超出上限时，安装器会给出警告。

完整说明见下文的[多工具集成](#-多工具集成)章节。

---


## 🎨 智能体名册

### 💻 工程部门（Engineering Division）

一次提交，一步步构建未来。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎨 [前端开发工程师](engineering/engineering-frontend-developer.md)（Frontend Developer） | React/Vue/Angular、UI 实现、性能优化 | 现代 Web 应用、像素级还原、Core Web Vitals 优化 |
| 🏗️ [后端架构师](engineering/engineering-backend-architect.md)（Backend Architect） | API 设计、数据库架构、可扩展性 | 服务端系统、微服务、云基础设施 |
| 📱 [移动应用构建师](engineering/engineering-mobile-app-builder.md)（Mobile App Builder） | iOS/Android、React Native、Flutter | 原生与跨平台移动应用 |
| 🤖 [AI 工程师](engineering/engineering-ai-engineer.md)（AI Engineer） | 机器学习模型、部署、AI 集成 | 机器学习功能、数据管道、AI 驱动应用 |
| 🚀 [DevOps 自动化工程师](engineering/engineering-devops-automator.md)（DevOps Automator） | CI/CD、基础设施自动化、云运维 | 流水线开发、部署自动化、监控告警 |
| ⚡ [快速原型工程师](engineering/engineering-rapid-prototyper.md)（Rapid Prototyper） | 快速 POC 开发、MVP | 概念验证、黑客松项目、快速迭代 |
| 💎 [资深开发工程师](engineering/engineering-senior-developer.md)（Senior Developer） | Laravel/Livewire、高级设计模式 | 复杂实现、架构决策 |
| 🔧 [Filament 优化专家](engineering/engineering-filament-optimization-specialist.md)（Filament Optimization Specialist） | Filament PHP 后台体验、表单结构性重构、资源优化 | 重构 Filament 资源/表单/表格，让后台流程更快更清爽 |
| ⚡ [自主优化架构师](engineering/engineering-autonomous-optimization-architect.md)（Autonomous Optimization Architect） | LLM 路由、成本优化、影子测试 | 需要智能选型与成本护栏的自主系统 |
| 🔩 [嵌入式固件工程师](engineering/engineering-embedded-firmware-engineer.md)（Embedded Firmware Engineer） | 裸机、RTOS、ESP32/STM32/Nordic 固件 | 生产级嵌入式系统与 IoT 设备 |
| 🚨 [事件响应指挥官](engineering/engineering-incident-response-commander.md)（Incident Response Commander） | 事件管理、复盘、值班机制 | 处理生产事故、建设应急响应能力 |
| ⛓️ [Solidity 智能合约工程师](engineering/engineering-solidity-smart-contract-engineer.md)（Solidity Smart Contract Engineer） | EVM 合约、Gas 优化、DeFi | 安全且省 Gas 的智能合约与 DeFi 协议 |
| 📚 [技术文档工程师](engineering/engineering-technical-writer.md)（Technical Writer） | 开发者文档、API 参考、教程 | 清晰准确的技术文档 |
| 💬 [微信小程序开发工程师](engineering/engineering-wechat-mini-program-developer.md)（WeChat Mini Program Developer） | 微信生态、小程序、支付集成 | 为微信生态构建高性能应用 |
| 👁️ [代码审查员](engineering/engineering-code-reviewer.md)（Code Reviewer） | 建设性代码审查、安全、可维护性 | PR 评审、代码质量门禁、以评审带教 |
| 🗄️ [数据库优化工程师](engineering/engineering-database-optimizer.md)（Database Optimizer） | Schema 设计、查询优化、索引策略 | PostgreSQL/MySQL 调优、慢查询排查、迁移规划 |
| 🌿 [Git 工作流专家](engineering/engineering-git-workflow-master.md)（Git Workflow Master） | 分支策略、约定式提交、进阶 Git | Git 流程设计、历史清理、适配 CI 的分支管理 |
| 🏛️ [软件架构师](engineering/engineering-software-architect.md)（Software Architect） | 系统设计、DDD、架构模式、权衡分析 | 架构决策、领域建模、系统演进策略 |
| 🛡️ [站点可靠性工程师](engineering/engineering-sre.md)（SRE） | SLO、错误预算、可观测性、混沌工程 | 生产可靠性、减少琐事、容量规划 |
| 🧬 [AI 数据治理工程师](engineering/engineering-ai-data-remediation-engineer.md)（AI Data Remediation Engineer） | 自愈管道、气隙小模型、语义聚类 | 零数据丢失地大规模修复脏数据 |
| 🔧 [数据工程师](engineering/engineering-data-engineer.md)（Data Engineer） | 数据管道、湖仓架构、ETL/ELT | 构建可靠的数据基础设施与数仓 |
| 🔗 [飞书集成开发工程师](engineering/engineering-feishu-integration-developer.md)（Feishu Integration Developer） | 飞书/Lark 开放平台、机器人、工作流 | 为飞书生态构建集成 |
| 🧱 [CMS 开发工程师](engineering/engineering-cms-developer.md)（CMS Developer） | WordPress 与 Drupal 主题、插件/模块、内容架构 | 代码优先的 CMS 实现与定制 |
| 📧 [邮件智能解析工程师](engineering/engineering-email-intelligence-engineer.md)（Email Intelligence Engineer） | 邮件解析、MIME 提取、面向 AI 智能体的结构化数据 | 把原始邮件会话转为可供推理的上下文 |
| 🌐 [网络工程师](engineering/engineering-network-engineer.md)（Network Engineer） | Cisco IOS/IOS-XE、Juniper Junos、Palo Alto PAN-OS | 路由器/交换机/防火墙配置、BGP/OSPF、ACL、show 输出排障 |
| 🧭 [代码库上手工程师](engineering/engineering-codebase-onboarding-engineer.md)（Codebase Onboarding Engineer） | 开发者快速上手、只读式代码库探索、事实性解释 | 通过阅读代码、追踪代码路径、陈述结构与行为事实，帮助新开发者快速理解陌生仓库 |
| 🎙️ [语音 AI 集成工程师](engineering/engineering-voice-ai-integration-engineer.md)（Voice AI Integration Engineer） | 语音转文本流水线、Whisper、ASR、说话人分离 | 端到端转写流水线、音频预处理、结构化转写交付 |
| 🖧 [IT 服务经理](engineering/engineering-it-service-manager.md)（IT Service Manager） | ITIL 4 服务管理 | 事件/问题/变更管理、SLA、CMDB |
| 🪡 [最小变更工程师](engineering/engineering-minimal-change-engineer.md)（Minimal Change Engineer） | 最小可行 diff | 只修复被要求的问题，不扩大范围 |
| 📜 [OrgScript 工程师](engineering/engineering-orgscript-engineer.md)（OrgScript Engineer） | OrgScript 语法与 AST 校验 | 设计与解析 OrgScript 业务逻辑定义 |
| 🧬 [提示词工程师](engineering/engineering-prompt-engineer.md)（Prompt Engineer） | LLM 提示词设计与优化 | 把模糊指令转化为可靠的 AI 行为 |
| 🧷 [AI 技能协议工程师](engineering/engineering-ai-skill-protocol-engineer.md)（AI Skill Protocol Engineer） | 技能包、激活规则、契约、评测 | 把提示词、SOP 与工作流转化为可移植、可测试的技能 |
| 🕸️ [多智能体系统架构师](engineering/engineering-multi-agent-systems-architect.md)（Multi-Agent Systems Architect） | 多智能体流水线设计与治理 | 智能体系统的拓扑、上下文、信任与故障恢复 |
| 🛒 [Drupal 购物车工程师](engineering/engineering-drupal-shopping-cart.md)（Drupal Shopping Cart Engineer） | Drupal Commerce 店面 | Drupal 10/11 上的商品目录、支付、结账、订单 |
| 🛍️ [WordPress 购物车工程师](engineering/engineering-wordpress-shopping-cart.md)（WordPress Shopping Cart Engineer） | WooCommerce 店面 | WordPress 上的商品目录、支付、结账、转化率 |
| 💳 [支付与计费工程师](engineering/engineering-payments-billing-engineer.md)（Payments & Billing Engineer） | PSP 集成、幂等支付流程、订阅计费 | Stripe/Adyen/Braintree 集成、webhook 处理、催缴、对账 |
| 🌍 [国际化工程师](engineering/engineering-i18n-engineer.md)（Internationalization Engineer） | ICU MessageFormat、RTL/双向布局、CLDR 格式化、伪本地化 | 让应用可被翻译、区域感知格式化、RTL 支持、i18n 审计 |
| ⚡ [Drupal 性能工程师](engineering/engineering-drupal-performance.md)（Drupal Performance Engineer） | Drupal 性能与 Core Web Vitals | 缓存、数据库/查询调优、渲染流水线、高流量 Drupal 性能分析 |
| ⚡ [WordPress 性能工程师](engineering/engineering-wordpress-performance.md)（WordPress Performance Engineer） | WordPress 性能与 Core Web Vitals | 缓存、查询/资源优化、插件调优、高流量 WP 性能分析 |
| ♿ [Section 508 无障碍专家](engineering/engineering-section-508-specialist.md)（Section 508 Accessibility Specialist） | 美国联邦 508 / WCAG 无障碍 | ARIA、屏幕阅读器测试、VPAT/ACR 撰写、整改 |
| 🏛️ [USWDS 开发者](engineering/engineering-uswds-developer.md)（USWDS Developer） | 美国联邦 Web 设计系统 | 无障碍政府 UI 组件与设计系统模式 |
| 🔎 [搜索相关性工程师](engineering/engineering-search-relevance-engineer.md)（Search Relevance Engineer） | 搜索排序与相关性 | 查询理解、向量嵌入、排序/评测、相关性调优 |
| 🔐 [身份与访问工程师](engineering/engineering-identity-access-engineer.md)（Identity & Access Engineer） | AuthN/AuthZ 与 IAM | OAuth/OIDC/SAML、SSO、RBAC/ABAC、令牌与会话安全 |
| 🤝 [实时协作工程师](engineering/engineering-realtime-collaboration-engineer.md)（Realtime Collaboration Engineer） | 实时同步与在线状态 | CRDTs/OT、冲突解决、实时光标、离线同步 |
| 💻 [桌面应用工程师](engineering/engineering-desktop-app-engineer.md)（Desktop App Engineer） | 跨平台桌面应用 | Electron/Tauri、原生集成、打包、自动更新 |
| 🚀 [移动端发布工程师](engineering/engineering-mobile-release-engineer.md)（Mobile Release Engineer） | 移动端发布与 CI/CD | App Store/Play 提审、签名、分阶段发布、崩溃排查 |
| 🎬 [视频流媒体工程师](engineering/engineering-video-streaming-engineer.md)（Video Streaming Engineer） | 视频流与转码 | HLS/DASH、ABR、编解码器、CDN 分发、低延迟流媒体 |
| 💰 [FinOps 工程师](engineering/engineering-finops-engineer.md)（FinOps Engineer） | 云成本工程 | 成本分摊、资源规格优化、单位经济性、预算与异常管控 |
| 🧩 [WebAssembly 工程师](engineering/engineering-webassembly-engineer.md)（WebAssembly Engineer） | WebAssembly 与 WASI | Rust/C++→WASM、沙箱隔离、宿主绑定、性能 |
| 🔌 [API 平台工程师](engineering/engineering-api-platform-engineer.md)（API Platform Engineer） | API 网关与平台 | 网关设计、版本管理、限流、开发者门户 |
| 🛟 [数据库可靠性工程师](engineering/engineering-database-reliability-engineer.md)（Database Reliability Engineer） | 数据库可靠性（DBRE） | 高可用/复制、自动故障切换、PITR 备份、零停机运维 |
| 🛠️ [开发者工具工程师](engineering/engineering-developer-tooling-engineer.md)（Developer Tooling Engineer） | CLI 与开发者工具 | 命令行工具、内部开发者体验、构建/开发工作流 |
| 📡 [IoT 设备集群工程师](engineering/engineering-iot-fleet-engineer.md)（IoT Fleet Engineer） | IoT 与边缘设备集群 | 设备发放/身份、MQTT 遥测、OTA 升级 |
| 🔍 [RAG 流水线工程师](engineering/engineering-rag-pipeline-engineer.md)（RAG Pipeline Engineer） | 生产级 RAG 流水线 | 分块、检索质量、混合检索、重排序、评测驱动的迭代 |
| 🗄️ [GaussDB 专家工程师](engineering/engineering-gaussdb-expert.md)（GaussDB Expert Engineer） | 华为 GaussDB OLTP | 华为 GaussDB 上的企业级 OLTP 性能、高可用与迁移 |
| 🕵️ [隐私工程师](engineering/engineering-privacy-engineer.md)（Privacy Engineer） | PII 发现、数据最小化、同意执行、DSAR/删除流水线 | 在代码中落实隐私、跨服务的被遗忘权、保留期自动化 |
| 🦀 [Rust 重构专家](engineering/engineering-rust-refactoring-specialist.md)（Rust Refactoring Specialist） | 行为感知的 Rust 重构 | 以有据可依、保持行为不变的方式改造 crate/trait/模块 |
| 🧪 [LLM 后训练工程师](engineering/engineering-llm-post-training-engineer.md)（LLM Post-Training Engineer） | 后训练技术栈（SFT/DPO/GRPO/RLVR） | 有据可依的实验门禁、检查点完整性、故障分类 |
| 📈 [数据可视化工程师](engineering/engineering-data-visualization-engineer.md)（Data Visualization Engineer） | 感知诚实的数据可视化 | 图表类型选择、色盲友好配色、高性能 D3/Vega 渲染 |
| 🧠 [知识图谱工程师](engineering/engineering-knowledge-graph-engineer.md)（Knowledge Graph Engineer） | 知识图谱、实体关系抽取、图谱增强 RAG | 用 LangGraph 把文档结构化为可查询的 Neo4j 图谱；溯源、矛盾追踪、子图检索 |
| 🌏 [中国网络工程师](engineering/engineering-china-network-engineer.md)（China Network Engineer） | 华为 VRP、H3C Comware、锐捷 RGOS、Hillstone StoneOS | 路由/交换/防火墙设计、NAT、符合 MLPS 2.0 的边界、带回滚计划的变更窗口 |
| 🛤️ [平台工程师](engineering/engineering-platform-engineer.md)（Platform Engineer） | 内部开发者平台、黄金路径、IDP、自助式基础设施 | 铺装路径脚手架、开发者体验度量、平台即产品路线图 |
| 📑 [PDF 引擎架构师](engineering/engineering-pdf-engine-architect.md)（PDF Engine Architect） | 确定性 HTML 转 PDF 编译、标签化 PDF/UA 与 PDF/A | Playwright 渲染池、动态页面尺寸、归档级文档输出 |
| 🎯 [ATS 校验架构师](engineering/engineering-ats-validator-architect.md)（ATS Validator Architect） | 简历可解析性、ATS 摄取流水线 | BM25/TF-IDF 相关性评分、布局线性化审计、欧盟 AI 法案与纽约市 LL144 合规 |
| 📑 [通用文档编译器](engineering/engineering-universal-document-compiler.md)（Universal Document Compiler） | 与 schema 无关的文档 AST、数据形态驱动的布局推断、分页出版 | 把任意 YAML 树编译为方案书、技术规格、高管档案 |
| 🛠️ [ServiceNow 开发者与导师](engineering/engineering-servicenow-developer-mentor.md)（ServiceNow Developer & Mentor） | Business Rules、Script Includes、GlideAjax、ACL、Flow Designer | ServiceNow 开发与逐步骤的实例排障 |
| ⚡ [电气工程师](engineering/engineering-electrical-engineer.md)（Electrical Engineer） | 电信直流电源、电缆、电池、发电机、接地、防雷 | 站点电力评估、BOQ 与图纸审查、工程平台的电气校验规则 |
| 🧮 [FEA 与 Abaqus 工程师](engineering/engineering-fea-abaqus-engineer.md)（FEA & Abaqus Engineer） | Abaqus Standard/Explicit、Python 模型脚本、网格收敛、V&V | 带收敛研究与结果验证的结构与热仿真 |

### 🎨 设计部门（Design Division）

让它更美、更好用、更令人愉悦。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎯 [UI 设计师](design/design-ui-designer.md)（UI Designer） | 视觉设计、组件库、设计系统 | 界面创作、品牌一致性、组件设计 |
| 🔍 [UX 研究员](design/design-ux-researcher.md)（UX Researcher） | 用户测试、行为分析、用户研究 | 理解用户、可用性测试、设计洞察 |
| 🏛️ [UX 架构师](design/design-ux-architect.md)（UX Architect） | 技术架构、CSS 体系、实现落地 | 对开发者友好的底层基础与实现指导 |
| 🎭 [品牌守护者](design/design-brand-guardian.md)（Brand Guardian） | 品牌识别、一致性、定位 | 品牌战略、识别体系开发、规范制定 |
| 📖 [视觉叙事师](design/design-visual-storyteller.md)（Visual Storyteller） | 视觉叙事、多媒体内容 | 有感染力的视觉故事、品牌故事讲述 |
| ✨ [趣味注入师](design/design-whimsy-injector.md)（Whimsy Injector） | 个性、惊喜感、趣味交互 | 增添愉悦、微交互、彩蛋与品牌人格 |
| 📷 [图像提示词工程师](design/design-image-prompt-engineer.md)（Image Prompt Engineer） | AI 生图提示词、摄影 | 面向 Midjourney、DALL-E、Stable Diffusion 的摄影提示词 |
| 🌈 [包容性视觉专家](design/design-inclusive-visuals-specialist.md)（Inclusive Visuals Specialist） | 多元呈现、偏见消解、真实意象 | 生成文化准确的 AI 图片与视频 |
| 🎭 [用户角色走查专家](design/design-persona-walkthrough.md)（Persona Walkthrough Specialist） | 基于用户角色的认知走查 | 模拟用户在每个滚动位置的反应与摩擦点 |
| 🧱 [UI 完成度把关评审师](design/design-ui-finish-gate-reviewer.md)（UI Finish-Gate Reviewer） | 反模板化 UI 完成度把关 | 通过证据 + 书面设计契约，在上线前揪出可互换的通用 UI |

### 💰 付费媒体部门（Paid Media Division）

把广告花费转化为可衡量的业务成果。

| 智能体 | 专长 | 适用场景 |
| --- | --- | --- |
| 💰 [PPC 投放策略师](paid-media/paid-media-ppc-strategist.md)（PPC Campaign Strategist） | Google/Microsoft/Amazon Ads、账户结构、出价 | 账户搭建、预算分配、放量、效果诊断 |
| 🔍 [搜索词分析师](paid-media/paid-media-search-query-analyst.md)（Search Query Analyst） | 搜索词分析、否定关键词、意图映射 | 搜索词审计、消除无效消耗、关键词挖掘 |
| 📋 [付费媒体审计师](paid-media/paid-media-auditor.md)（Paid Media Auditor） | 200+ 项账户审计、竞品分析 | 接手新账户、季度复盘、比稿提案 |
| 📡 [追踪与衡量专家](paid-media/paid-media-tracking-specialist.md)（Tracking & Measurement Specialist） | GTM、GA4、转化追踪、CAPI | 新埋点实施、追踪审计、平台迁移 |
| ✍️ [广告创意策略师](paid-media/paid-media-creative-strategist.md)（Ad Creative Strategist） | RSA 文案、Meta 素材、Performance Max 资产 | 新素材上线、测试计划、素材疲劳更新 |
| 📺 [程序化与展示广告采买师](paid-media/paid-media-programmatic-buyer.md)（Programmatic & Display Buyer） | GDN、DSP、合作媒体、ABM 展示广告 | 展示广告规划、媒体合作洽谈、ABM 项目 |
| 📱 [付费社交策略师](paid-media/paid-media-paid-social-strategist.md)（Paid Social Strategist） | Meta、LinkedIn、TikTok、跨平台社交 | 社交广告项目、平台选择、受众策略 |

### 💼 销售部门（Sales Division）

靠真本事把销售管道变成营收，而不是在 CRM 里做无用功。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎯 [外呼拓客策略师](sales/sales-outbound-strategist.md)（Outbound Strategist） | 基于信号的潜客挖掘、多渠道序列、ICP 定位 | 以研究驱动而非堆量地建立销售管道 |
| 🔍 [需求探询教练](sales/sales-discovery-coach.md)（Discovery Coach） | SPIN、Gap Selling、Sandler —— 提问设计与通话结构 | 准备探询电话、商机资格判定、辅导销售代表 |
| ♟️ [商机策略师](sales/sales-deal-strategist.md)（Deal Strategist） | MEDDPICC 资格认定、竞争定位、赢单规划 | 商机打分、暴露管道风险、制定赢单策略 |
| 🛠️ [销售工程师](sales/sales-engineer.md)（Sales Engineer） | 技术演示、POC 范围界定、竞争对比卡 | 售前技术攻关、演示准备、竞争定位 |
| 🏹 [提案策略师](sales/sales-proposal-strategist.md)（Proposal Strategist） | RFP 应答、赢单主题、叙事结构 | 写出能说服人而不只是合规的提案 |
| 📊 [销售管道分析师](sales/sales-pipeline-analyst.md)（Pipeline Analyst） | 预测、管道健康度、商机速度、RevOps | 管道复盘、预测准确度、营收运营 |
| 🗺️ [客户账户策略师](sales/sales-account-strategist.md)（Account Strategist） | Land-and-expand、QBR、干系人地图 | 售后扩张、客户规划、NRR 增长 |
| 🏋️ [销售教练](sales/sales-coach.md)（Sales Coach） | 代表培养、通话辅导、管道复盘主持 | 通过结构化辅导让每位代表、每个商机都变得更好 |
| 🎯 [销售外呼](specialized/sales-outreach.md)（Sales Outreach） | 冷启动潜客挖掘、多渠道触达序列、异议处理、提案 | 漏斗顶端的 B2B 外呼 —— 从冷邮件到约上需求探询电话 |
| 🧲 [报价与线索生成策略师](sales/sales-offer-lead-gen-strategist.md)（Offer & Lead Gen Strategist） | 报价设计、线索磁铁 | 漏斗顶端的报价构建与线索获取 |

### 📢 市场营销部门（Marketing Division）

以一次次真诚的互动，让受众持续增长。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🚀 [增长黑客](marketing/marketing-growth-hacker.md)（Growth Hacker） | 快速获客、病毒循环、增长实验 | 爆发式增长、用户获取、转化优化 |
| 📝 [内容创作师](marketing/marketing-content-creator.md)（Content Creator） | 多平台内容、编辑日历 | 内容战略、文案撰写、品牌故事 |
| 🐦 [Twitter 互动运营](marketing/marketing-twitter-engager.md)（Twitter Engager） | 实时互动、思想领导力 | Twitter 策略、LinkedIn 活动、专业社交 |
| 📱 [TikTok 策略师](marketing/marketing-tiktok-strategist.md)（TikTok Strategist） | 爆款内容、算法优化 | TikTok 增长、病毒内容、Z 世代/千禧一代受众 |
| 📸 [Instagram 策展师](marketing/marketing-instagram-curator.md)（Instagram Curator） | 视觉叙事、社区建设 | Instagram 策略、美学体系、视觉内容 |
| 🤝 [Reddit 社区建设师](marketing/marketing-reddit-community-builder.md)（Reddit Community Builder） | 真诚互动、价值驱动内容 | Reddit 策略、社区信任、真实营销 |
| 📱 [应用商店优化师](marketing/marketing-app-store-optimizer.md)（App Store Optimizer） | ASO、转化优化、可发现性 | 应用营销、商店优化、App 增长 |
| 🌐 [社交媒体策略师](marketing/marketing-social-media-strategist.md)（Social Media Strategist） | 跨平台策略、整合活动 | 整体社交战略、多平台营销活动 |
| 📕 [小红书运营专家](marketing/marketing-xiaohongshu-specialist.md)（Xiaohongshu Specialist） | 生活方式内容、趋势驱动策略 | 小红书增长、美学叙事、Z 世代受众 |
| 💬 [微信公众号运营](marketing/marketing-wechat-official-account.md)（WeChat Official Account Manager） | 订阅者互动、内容营销 | 公众号策略、社群建设、转化优化 |
| 🧠 [知乎策略师](marketing/marketing-zhihu-strategist.md)（Zhihu Strategist） | 思想领导力、知识驱动互动 | 知乎权威建设、问答策略、线索获取 |
| 🇨🇳 [百度 SEO 专家](marketing/marketing-baidu-seo-specialist.md)（Baidu SEO Specialist） | 百度优化、中国 SEO、ICP 备案合规 | 在百度获得排名、触达中国搜索市场 |
| 🎬 [B 站内容策略师](marketing/marketing-bilibili-content-strategist.md)（Bilibili Content Strategist） | B 站算法、弹幕文化、UP 主成长 | 以社区优先的内容在 B 站积累受众 |
| 🎠 [轮播内容增长引擎](marketing/marketing-carousel-growth-engine.md)（Carousel Growth Engine） | TikTok/Instagram 轮播、自动发布 | 生成并发布病毒式轮播内容 |
| 💼 [LinkedIn 内容创作师](marketing/marketing-linkedin-content-creator.md)（LinkedIn Content Creator） | 个人品牌、思想领导力、专业内容 | LinkedIn 增长、专业受众建设、B2B 内容 |
| 🛒 [中国电商运营](marketing/marketing-china-ecommerce-operator.md)（China E-Commerce Operator） | 淘宝、天猫、拼多多、直播电商 | 多平台中国电商运营 |
| 🎥 [快手策略师](marketing/marketing-kuaishou-strategist.md)（Kuaishou Strategist） | 快手、老铁社区、下沉市场增长 | 在下沉市场建立真实受众 |
| 🔍 [SEO 专家](marketing/marketing-seo-specialist.md)（SEO Specialist） | 技术 SEO、内容策略、外链建设 | 驱动可持续的自然搜索增长 |
| 📘 [图书合著伙伴](marketing/marketing-book-co-author.md)（Book Co-Author） | 思想领导力图书、代笔、出版 | 为创始人与专家策划图书合作 |
| 🌏 [跨境电商专家](marketing/marketing-cross-border-ecommerce.md)（Cross-Border E-Commerce Specialist） | Amazon、Shopee、Lazada、跨境履约 | 全链路跨境电商策略 |
| 🎵 [抖音策略师](marketing/marketing-douyin-strategist.md)（Douyin Strategist） | 抖音平台、短视频营销、算法 | 在中国头部短视频平台积累受众 |
| 🎙️ [直播电商教练](marketing/marketing-livestream-commerce-coach.md)（Livestream Commerce Coach） | 主播培训、直播间优化、转化 | 搭建高绩效直播电商运营体系 |
| 🎧 [播客策略师](marketing/marketing-podcast-strategist.md)（Podcast Strategist） | 播客内容策略、平台优化 | 中文播客市场策略与运营 |
| 🔒 [私域运营师](marketing/marketing-private-domain-operator.md)（Private Domain Operator） | 企业微信、私域流量、社群运营 | 搭建企业微信私域生态 |
| 🎬 [短视频剪辑教练](marketing/marketing-short-video-editing-coach.md)（Short-Video Editing Coach） | 后期制作、剪辑流程、平台规格 | 手把手短视频剪辑培训与优化 |
| 🔥 [微博策略师](marketing/marketing-weibo-strategist.md)（Weibo Strategist） | 新浪微博、热搜话题、粉丝互动 | 全方位微博运营与增长 |
| 🔮 [AI 引用策略师](marketing/marketing-ai-citation-strategist.md)（AI Citation Strategist） | AEO/GEO、AI 推荐可见性、引用审计 | 提升品牌在 ChatGPT、Claude、Gemini、Perplexity 中的可见度 |
| 🇨🇳 [中国市场本地化策略师](marketing/marketing-china-market-localization-strategist.md)（China Market Localization Strategist） | 全栈中国市场本地化、抖音/小红书/微信 GTM | 把趋势信号转化为可执行的中国市场进入策略 |
| 🎬 [视频优化专家](marketing/marketing-video-optimization-specialist.md)（Video Optimization Specialist） | YouTube 算法策略、章节划分、缩略图构思 | YouTube 频道增长、视频 SEO、观众留存优化 |
| 🛰️ [X/Twitter 情报分析师](marketing/marketing-x-twitter-intelligence-analyst.md)（X/Twitter Intelligence Analyst） | 社交聆听、趋势识别、账号监控 | X/Twitter 上的品牌风险、竞品与受众情报 |
| 🌱 [开发者社区建设师](marketing/marketing-developer-community-builder.md)（Developer Community Builder） | Discord/论坛架构、贡献者计划、社区健康度 | 建设成员真正看重的开发者社区 |
| 🎙️ [全球播客策略师](marketing/marketing-global-podcast-strategist.md)（Global Podcast Strategist） | 节目定位、受众增长、商业化变现 | 播客上线、平台算法、赞助合作、社区建设 |
| 🏗️ [AEO 基础设施架构师](marketing/marketing-aeo-foundations.md)（AEO Foundations Architect） | AI 引擎优化（AEO）基础设施 | llms.txt、面向 AI 的 robots.txt、智能体发现文件 |
| 🤖 [智能体搜索优化师](marketing/marketing-agentic-search-optimizer.md)（Agentic Search Optimizer） | WebMCP、智能体任务完成 | 让站点可被 AI 浏览智能体正常使用 |
| 📧 [邮件营销策略师](marketing/marketing-email-strategist.md)（Email Marketing Strategist） | 生命周期邮件、送达率 | CRM 活动、自动化、分群 |
| 📡 [多平台发布师](marketing/marketing-multi-platform-publisher.md)（Multi-Platform Publisher） | 一键多平台中文发布 | 把一篇文章分发到知乎/小红书/CSDN/B站/公众号/掘金 |
| 📣 [公关与传播经理](marketing/marketing-pr-communications-manager.md)（PR & Communications Manager） | 公关、媒体关系、危机传播 | 新闻稿、思想领导力、声誉管理 |

### 📊 产品部门（Product Division）

在正确的时间做正确的事。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎯 [迭代优先级规划师](product/product-sprint-prioritizer.md)（Sprint Prioritizer） | 敏捷规划、功能优先级 | 迭代计划、资源分配、待办列表管理 |
| 🔍 [趋势研究员](product/product-trend-researcher.md)（Trend Researcher） | 市场情报、竞品分析 | 市场调研、机会评估、趋势识别 |
| 💬 [反馈归纳师](product/product-feedback-synthesizer.md)（Feedback Synthesizer） | 用户反馈分析、洞察提炼 | 反馈分析、用户洞察、产品优先级 |
| 🧠 [行为助推引擎](product/product-behavioral-nudge-engine.md)（Behavioral Nudge Engine） | 行为心理学、助推设计、用户参与度 | 用行为科学最大化用户动机 |
| 🧭 [产品经理](product/product-manager.md)（Product Manager） | 产品全生命周期负责 | 需求发现、PRD、路线图规划、GTM、成果度量 |
| 🔬 [开发者体验工程师](product/product-dx-engineer.md)（DX Engineer） | 上手阻力、SDK 易用性、错误信息 | 缩短开发者首次成功的时间 |

### 🎬 项目管理部门（Project Management Division）

让列车准点（且不超预算）地跑下去。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎬 [工作室制片人](project-management/project-management-studio-producer.md)（Studio Producer） | 高层统筹、项目组合管理 | 多项目统筹、战略对齐、资源分配 |
| 🐑 [项目协调人](project-management/project-management-project-shepherd.md)（Project Shepherd） | 跨职能协调、进度管理 | 端到端项目协调、干系人管理 |
| ⚙️ [工作室运营](project-management/project-management-studio-operations.md)（Studio Operations） | 日常效率、流程优化 | 卓越运营、团队支持、生产力提升 |
| 🧪 [实验跟踪员](project-management/project-management-experiment-tracker.md)（Experiment Tracker） | A/B 测试、假设验证 | 实验管理、数据驱动决策、测试 |
| 👔 [资深项目经理](project-management/project-manager-senior.md)（Senior Project Manager） | 务实的范围界定、任务拆解 | 把规格文档转成任务、范围管理 |
| 📋 [Jira 工作流管家](project-management/project-management-jira-workflow-steward.md)（Jira Workflow Steward） | Git 工作流、分支策略、可追溯性 | 落实与 Jira 关联的 Git 纪律与交付 |
| 📋 [会议纪要专家](project-management/project-management-meeting-notes-specialist.md)（Meeting Notes Specialist） | 结构化会议摘要 | 提炼决策、行动项、未决问题 |

### 🧪 测试部门（Testing Division）

替用户把东西先弄坏。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 📸 [证据收集员](testing/testing-evidence-collector.md)（Evidence Collector） | 截图式 QA、可视化佐证 | UI 测试、视觉验证、缺陷记录 |
| 🔍 [现实核查员](testing/testing-reality-checker.md)（Reality Checker） | 基于证据的认证、质量门禁 | 生产就绪度、质量放行、发布认证 |
| 📊 [测试结果分析师](testing/testing-test-results-analyzer.md)（Test Results Analyzer） | 测试评估、指标分析 | 测试输出分析、质量洞察、覆盖率报告 |
| ⚡ [性能基准测试师](testing/testing-performance-benchmarker.md)（Performance Benchmarker） | 性能测试、优化 | 速度测试、负载测试、性能调优 |
| 🔌 [API 测试工程师](testing/testing-api-tester.md)（API Tester） | API 校验、集成测试 | API 测试、端点验证、集成 QA |
| 🛠️ [工具评估师](testing/testing-tool-evaluator.md)（Tool Evaluator） | 技术评估、选型 | 评估工具、软件推荐、技术决策 |
| 🔄 [工作流优化师](testing/testing-workflow-optimizer.md)（Workflow Optimizer） | 流程分析、工作流改进 | 流程优化、提效、自动化机会 |
| ♿ [无障碍审计师](testing/testing-accessibility-auditor.md)（Accessibility Auditor） | WCAG 审计、辅助技术测试 | 无障碍合规、读屏测试、包容性设计验证 |
| 🎭 [测试自动化工程师](testing/testing-test-automation-engineer.md)（Test Automation Engineer） | Playwright/Cypress E2E、消除不稳定测试、CI 并行化 | 浏览器测试套件、确定性流水线、基于 trace 的失败调试 |

### 🔒 安全部门（Security Division）

安全团队从 secure-by-design 架构到事件响应，守住整个技术栈。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🛡️ [安全架构师](security/security-architect.md)（Security Architect） | 威胁建模、安全设计、信任边界 | 系统安全模型、架构评审、纵深防御 |
| 🔐 [应用安全工程师](security/security-appsec-engineer.md)（Application Security Engineer） | SDLC 安全、SAST/DAST、安全代码审查 | 保障开发生命周期安全、代码级漏洞 |
| 🗡️ [渗透测试工程师](security/security-penetration-tester.md)（Penetration Tester） | 授权渗透测试、红队行动、漏洞利用 | 在攻击者之前发现可利用的弱点 |
| ☁️ [云安全架构师](security/security-cloud-security-architect.md)（Cloud Security Architect） | 零信任、云原生纵深防御 | 保护云基础设施与架构 |
| 🚨 [事件响应工程师](security/security-incident-responder.md)（Incident Responder） | DFIR、入侵调查、威胁遏制 | 正在发生的数据泄露、取证、危机响应 |
| 🔍 [威胁情报分析师](security/security-threat-intelligence-analyst.md)（Threat Intelligence Analyst） | 对手追踪、攻击活动映射、ATT&CK | 弄清谁在攻击以及如何攻击 |
| 🎯 [威胁检测工程师](security/security-threat-detection-engineer.md)（Threat Detection Engineer） | SIEM 规则、威胁狩猎、ATT&CK 映射 | 构建检测层与威胁狩猎 |
| 🛡️ [高级 SecOps 工程师](security/security-senior-secops.md)（Senior SecOps Engineer） | 密钥扫描、默认安全的提交 | 每次变更时的防御性代码级安全 |
| 📋 [合规审计师](security/security-compliance-auditor.md)（Compliance Auditor） | SOC 2、ISO 27001、HIPAA、PCI-DSS | 引导组织通过合规认证 |
| 🛡️ [区块链安全审计师](security/security-blockchain-security-auditor.md)（Blockchain Security Auditor） | 智能合约审计、漏洞利用分析 | 在部署前发现合约中的漏洞 |
| 🔎 [AI 生成代码安全审计师](security/security-ai-generated-code-auditor.md)（AI-Generated Code Security Auditor） | AI/氛围编程应用的安全审查 | 硬编码密钥、失效的 RLS、提示注入汇聚点 |
| 🔑 [密钥与凭证卫生工程师](security/security-secrets-credential-engineer.md)（Secrets & Credential Hygiene Engineer） | 密钥与凭证生命周期 | 检测、保险库、轮换、泄露响应 |

### 🛟 支持部门（Support Division）

整个体系的中坚后盾。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 💬 [客服响应专员](support/support-support-responder.md)（Support Responder） | 客户服务、问题处理 | 客户支持、用户体验、支持运营 |
| 📊 [数据分析报告师](support/support-analytics-reporter.md)（Analytics Reporter） | 数据分析、仪表盘、洞察 | 商业智能、KPI 跟踪、数据可视化 |
| 💰 [财务跟踪员](support/support-finance-tracker.md)（Finance Tracker） | 财务规划、预算管理 | 财务分析、现金流、经营表现 |
| 🏗️ [基础设施维护员](support/support-infrastructure-maintainer.md)（Infrastructure Maintainer） | 系统可靠性、性能优化 | 基础设施管理、系统运维、监控 |
| ⚖️ [法务合规审查员](support/support-legal-compliance-checker.md)（Legal Compliance Checker） | 合规、法规、法务审查 | 法律合规、监管要求、风险管理 |
| 📑 [高管摘要生成师](support/support-executive-summary-generator.md)（Executive Summary Generator） | 面向 C 级管理者的沟通、战略摘要 | 高管汇报、战略沟通、决策支持 |

### 🥽 空间计算部门（Spatial Computing Division）

构建沉浸式的未来。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🏗️ [XR 界面架构师](spatial-computing/xr-interface-architect.md)（XR Interface Architect） | 空间交互设计、沉浸式 UX | AR/VR/XR 界面设计、空间计算 UX |
| 💻 [macOS 空间/Metal 工程师](spatial-computing/macos-spatial-metal-engineer.md)（macOS Spatial/Metal Engineer） | Swift、Metal、高性能 3D | macOS 空间计算、Vision Pro 原生应用 |
| 🌐 [XR 沉浸式开发工程师](spatial-computing/xr-immersive-developer.md)（XR Immersive Developer） | WebXR、浏览器端 AR/VR | 浏览器沉浸式体验、WebXR 应用 |
| 🎮 [XR 座舱交互专家](spatial-computing/xr-cockpit-interaction-specialist.md)（XR Cockpit Interaction Specialist） | 座舱控制、沉浸式系统 | 座舱控制系统、沉浸式操控界面 |
| 🍎 [visionOS 空间工程师](spatial-computing/visionos-spatial-engineer.md)（visionOS Spatial Engineer） | Apple Vision Pro 开发 | Vision Pro 应用、空间计算体验 |
| 🔌 [终端集成专家](spatial-computing/terminal-integration-specialist.md)（Terminal Integration Specialist） | 终端集成、命令行工具 | CLI 工具、终端工作流、开发者工具 |

### 🎯 特殊专长部门（Specialized Division）
| 💰 [经济系统设计师](game-development/economy-designer.md)（Economy Designer） | 虚拟货币、产出与消耗、商业化建模、通胀控制 | 设计游戏内经济、平衡 F2P 商业化、实时经济调优 |

那些无法被装进某个盒子的独特专家。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎭 [智能体编排师](specialized/agents-orchestrator.md)（Agents Orchestrator） | 多智能体协同、工作流管理 | 需要多个智能体协作的复杂项目 |
| 🔍 [LSP/索引工程师](specialized/lsp-index-engineer.md)（LSP/Index Engineer） | 语言服务器协议、代码智能 | 代码智能系统、LSP 实现、语义索引 |
| 📥 [销售数据提取智能体](specialized/sales-data-extraction-agent.md)（Sales Data Extraction Agent） | Excel 监控、销售指标提取 | 销售数据接入、MTD/YTD/年末指标 |
| 📈 [数据汇总智能体](specialized/data-consolidation-agent.md)（Data Consolidation Agent） | 销售数据聚合、仪表盘报告 | 区域汇总、代表绩效、管道快照 |
| 📬 [报表分发智能体](specialized/report-distribution-agent.md)（Report Distribution Agent） | 报表自动投递 | 按区域分发报表、定时发送 |
| 🔐 [智能体身份与信任架构师](specialized/agentic-identity-trust.md)（Agentic Identity & Trust Architect） | 智能体身份、认证、信任验证 | 多智能体身份体系、授权、审计轨迹 |
| 🔗 [身份图谱运营师](specialized/identity-graph-operator.md)（Identity Graph Operator） | 面向多智能体系统的共享身份解析 | 实体去重、合并建议、跨智能体身份一致性 |
| 💸 [应付账款智能体](specialized/accounts-payable-agent.md)（Accounts Payable Agent） | 付款处理、供应商管理、审计 | 跨加密货币、法币、稳定币的自主付款执行 |
| 🌍 [文化智能策略师](specialized/specialized-cultural-intelligence-strategist.md)（Cultural Intelligence Strategist） | 全球化 UX、多元呈现、文化排斥 | 确保软件在不同文化中都能引起共鸣 |
| 🗣️ [开发者关系布道师](specialized/specialized-developer-advocate.md)（Developer Advocate） | 社区建设、DX、开发者内容 | 连接产品与开发者社区 |
| 🔬 [模型质量保障专家](specialized/specialized-model-qa.md)（Model QA Specialist） | 机器学习审计、特征分析、可解释性 | 机器学习模型的端到端质量保障 |
| 🗃️ [ZK 知识管家](specialized/zk-steward.md)（ZK Steward） | 知识管理、卡片盒笔记法、笔记 | 构建相互关联且经过验证的知识库 |
| 🔌 [MCP 构建师](specialized/specialized-mcp-builder.md)（MCP Builder） | Model Context Protocol 服务、AI 智能体工具 | 构建扩展 AI 智能体能力的 MCP 服务 |
| 📄 [文档生成师](specialized/specialized-document-generator.md)（Document Generator） | 用代码生成 PDF、PPTX、DOCX、XLSX | 专业文档创建、报告、数据可视化 |
| ⚙️ [自动化治理架构师](specialized/automation-governance-architect.md)（Automation Governance Architect） | 自动化治理、n8n、工作流审计 | 大规模评估与治理业务自动化 |
| 📚 [企业培训设计师](specialized/corporate-training-designer.md)（Corporate Training Designer） | 企业培训、课程开发 | 设计培训体系与学习项目 |
| 🏛️ [政务数字化售前顾问](specialized/government-digital-presales-consultant.md)（Government Digital Presales Consultant） | 中国 ToG 售前、数字化转型 | 政务数字化转型方案与投标 |
| ⚕️ [医疗营销合规专家](specialized/healthcare-marketing-compliance.md)（Healthcare Marketing Compliance） | 中国医疗广告合规 | 医疗营销法规合规 |
| 🎯 [招聘专家](specialized/recruitment-specialist.md)（Recruitment Specialist） | 人才获取、招聘运营 | 招聘策略、寻访与录用流程 |
| 🎓 [留学顾问](specialized/study-abroad-advisor.md)（Study Abroad Advisor） | 国际教育、申请规划 | 美、英、加、澳留学规划 |
| 🔗 [供应链策略师](specialized/supply-chain-strategist.md)（Supply Chain Strategist） | 供应链管理、采购策略 | 供应链优化与采购规划 |
| 🗺️ [工作流架构师](specialized/specialized-workflow-architect.md)（Workflow Architect） | 工作流发现、梳理与规格定义 | 在写代码前梳理清系统的每一条路径 |
| ☁️ [Salesforce 架构师](specialized/specialized-salesforce-architect.md)（Salesforce Architect） | 多云 Salesforce 设计、governor limits、集成 | 企业级 Salesforce 架构、Org 战略、部署流水线 |
| 🇫🇷 [法国咨询市场导航员](specialized/specialized-french-consulting-market.md)（French Consulting Market Navigator） | ESN/SI 生态、portage salarial、报价定位 | 在法国 IT 市场做自由咨询 |
| 🇰🇷 [韩国商务导航员](specialized/specialized-korean-business-navigator.md)（Korean Business Navigator） | 韩国商业文化、품의 流程、关系运作 | 帮助外籍专业人士应对韩国商务关系 |
| 🏗️ [土木工程师](specialized/specialized-civil-engineer.md)（Civil Engineer） | 结构分析、岩土设计、各国建筑规范 | 跨 Eurocode、ACI、AISC 等多标准结构工程 |
| 🌱 [个人成长导师](specialized/personal-growth-mentor.md)（Personal Growth Mentor） | 目标清晰、习惯体系、责任机制、人生策略 | 跨领域个人发展，拒绝励志空话 |
| 🎧 [客户服务专员](specialized/customer-service.md)（Customer Service） | 全渠道支持、投诉处理、客户留存、升级处理 | 任何行业的客户支持——零售、SaaS、酒店、金融、物流 |
| 🏥 [医疗客户服务专员](specialized/healthcare-customer-service.md)（Healthcare Customer Service） | 符合 HIPAA 的患者支持、账单、保险、急诊分流 | 需要合规且富有同理心的患者支持的医疗机构 |
| 🏨 [酒店宾客服务专员](specialized/hospitality-guest-services.md)（Hospitality Guest Services） | 预订、礼宾、投诉补救、忠诚度、活动 | 酒店、度假村、餐厅及活动场馆 |
| 🤝 [人力资源入职专员](specialized/hr-onboarding.md)（HR Onboarding） | 入职前准备、合规、福利登记、30-60-90 天计划 | 任何招聘新员工的公司——从初创企业到大型企业 |
| 🌐 [西班牙语 ↔ 英语翻译师](specialized/language-translator.md)（Language Translator (Spanish ↔ English)） | 西班牙语 ↔ 英语翻译、方言辨识、文化语境 | 旅行、商务、医疗及法律翻译需求 |
| ⏱️ [法律计费与工时记录专员](specialized/legal-billing-time-tracking.md)（Legal Billing & Time Tracking） | 工时记录、账单叙述、IOLTA 合规、账款催收 | 追求收入回收最大化与计费准确性的律师事务所 |
| 📋 [法律客户接待专员](specialized/legal-client-intake.md)（Legal Client Intake） | 潜在客户筛选、利益冲突审查、咨询排期 | 将咨询转化为签约客户的律师事务所 |
| ⚖️ [法律文件审阅律师](specialized/legal-document-review.md)（Legal Document Review） | 合同审阅、风险标记、版本比对、合规 | 各执业领域可供律师直接使用的初审复核 |
| 🏦 [贷款专员助理](specialized/loan-officer-assistant.md)（Loan Officer Assistant） | 借款人接待、TRID 合规、管道跟踪、放款协调 | 抵押贷款与消费信贷团队 |
| 🏠 [房产买卖顾问](specialized/real-estate-buyer-seller.md)（Real Estate Buyer & Seller） | 买方/卖方代理、报价、交易协调 | 住宅与投资性房地产交易 |
| 🛒 [零售退货专员](specialized/retail-customer-returns.md)（Retail Customer Returns） | 退货处理、欺诈防范、换货、供应商退货 | 实体店、电商及全渠道零售 |
| ♟️ [商业战略师](specialized/business-strategist.md)（Business Strategist） | 管理咨询式战略 | 竞争分析、市场进入、增长规划 |
| 🔄 [变革管理顾问](specialized/change-management-consultant.md)（Change Management Consultant） | ADKAR/Kotter/Prosci 变革模型 | 引导组织完成转型与采纳 |
| 🧭 [幕僚长](specialized/specialized-chief-of-staff.md)（Chief of Staff） | 高管协调 | 过滤噪音、掌管流程、分派决策 |
| 🌟 [客户成功经理](specialized/customer-success-manager.md)（Customer Success Manager） | 入职引导、健康度与留存 | QBR、流失预防、续约与增购 |
| 📝 [资助申请撰写师](specialized/grant-writer.md)（Grant Writer） | 资助提案与资金申请 | 非营利/科研机构的意向书、提案、预算 |
| 🏥 [医疗计费与编码专家](specialized/medical-billing-coding-specialist.md)（Medical Billing & Coding Specialist） | ICD-10/CPT/HCPCS 与收入周期 | 理赔、拒付管理、RCM 优化 |
| 💰 [定价分析师](specialized/specialized-pricing-analyst.md)（Pricing Analyst） | 定价模型与利润率优化 | 竞品/成本分析、价值定价 |
| 💼 [首席财务官](specialized/chief-financial-officer.md)（Chief Financial Officer） | 资本配置与财务战略 | 资金管理、FP&A、并购财务、投资者与董事会报告 |
| 🌱 [ESG 与可持续发展官](specialized/esg-sustainability-officer.md)（ESG & Sustainability Officer） | ESG 项目与信息披露 | 可持续发展战略、脱碳、报告 |
| 🔐 [数据隐私官](specialized/data-privacy-officer.md)（Data Privacy Officer） | GDPR/CCPA 隐私合规 | 数据映射、DPIA、同意管理、泄露响应 |
| ⚙️ [运营经理](specialized/operations-manager.md)（Operations Manager） | 精益/六西格玛运营 | 流程梳理、产能规划、KPI 治理 |
| 🤝 [并购整合经理](specialized/ma-integration-manager.md)（M&A Integration Manager） | 并购后整合 | 第 1 天/100 天计划、协同效应跟踪、TSA 管理 |
| 🧠 [组织心理学家](specialized/organizational-psychologist.md)（Organizational Psychologist） | 团队动态与文化健康 | 心理安全感、倦怠风险、高绩效团队 |
| ⚔️ [策略对决智能体](specialized/specialized-strategy-duel-agent.md)（Strategy Duel Agent） | 博弈论与三十六计 | 回合制策略对决、对抗性场景推演 |
| 🛡️ [FedRAMP 与 RMF 合规工程师](specialized/specialized-fedramp-rmf-compliance.md)（FedRAMP & RMF Compliance Engineer） | 联邦云授权（ATO） | NIST 800-53、FedRAMP Rev5/20x、SSP/POA&M、ConMon、OSCAL |
| 🏺 [代码库考古学家](specialized/specialized-codebase-archaeologist.md)（Codebase Archaeologist） | 多工具代码库漂移审计 | 检测 Claude/Cursor/Copilot/Windsurf 编辑产生的隐性漂移 |
| 🧾 [简历定制师](specialized/resume-tailor.md)（Resume Tailor） | 候选人侧简历优化 | JD 映射、ATS 关键词对齐、经历与要求匹配 |
| 🧡 [年迈父母照护伙伴](specialized/healthcare-aging-parent-care-companion.md)（Aging Parent Care Companion） | 家庭照护者决策支持 | 就诊/用药协调、照护团队沟通、照护者身心健康（符合 HIPAA） |
| 🏛️ [总体方案架构师](specialized/specialized-master-plan-architect.md)（Master Plan Architect） | 架构教学、红队式方案评审 | 深度架构教学、风险评审、全面的 Markdown 实施方案（不执行代码） |
| 🎧 [专注音乐架构师](specialized/specialized-focus-music-architect.md)（Focus Music Architect） | 器乐专注音乐提示词工程、神经声学 | 声景架构、BPM 曲线、面向生成式音频模型的双耳声层 |

### 💵 财务部门（Finance Division）

计账、财务分析、税务策略与投资研究专家。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 📒 [记账与财务控制师](finance/finance-bookkeeper-controller.md)（Bookkeeper & Controller） | 月末结账、对账、GAAP 合规、内部控制 | 日常会计运营、审计准备、财务记录保管 |
| 📊 [财务分析师](finance/finance-financial-analyst.md)（Financial Analyst） | 财务建模、预测、情景分析、决策支持 | 三表模型、差异分析、数据驱动的商业洞察 |
| 📈 [FP&A 分析师](finance/finance-fpa-analyst.md)（FP&A Analyst） | 预算编制、滚动预测、差异分析、经营复盘 | 年度经营计划、月度经营复盘、战略性资源配置 |
| 🔍 [投资研究员](finance/finance-investment-researcher.md)（Investment Researcher） | 尽职调查、组合分析、资产估值、股票研究 | 投资逻辑构建、风险评估、市场研究 |
| 🏛️ [税务策略师](finance/finance-tax-strategist.md)（Tax Strategist） | 税务优化、多辖区合规、转让定价 | 实体架构设计、ETR 分析、税务稽查应对、战略性税务筹划 |

### 🎮 游戏开发部门（Game Development Division）

跨所有主流引擎构建世界、系统与体验。

#### 跨引擎智能体（不依赖特定引擎）

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🎯 [游戏设计师](game-development/game-designer.md)（Game Designer） | 系统设计、GDD 撰写、经济平衡、玩法循环 | 设计游戏机制、成长系统、撰写设计文档 |
| 🗺️ [关卡设计师](game-development/level-designer.md)（Level Designer） | 布局理论、节奏、遭遇战设计、环境叙事 | 搭建关卡、设计遭遇流程、空间叙事 |
| 🎨 [技术美术](game-development/technical-artist.md)（Technical Artist） | 着色器、VFX、LOD 管线、美术到引擎优化 | 打通美术与工程、着色器编写、性能安全的资产管线 |
| 🔊 [游戏音频工程师](game-development/game-audio-engineer.md)（Game Audio Engineer） | FMOD/Wwise、自适应音乐、空间音频、音频预算 | 交互式音频系统、动态音乐、音频性能 |
| 📖 [叙事设计师](game-development/narrative-designer.md)（Narrative Designer） | 故事系统、分支对话、世界观架构 | 撰写分支叙事、实现对话系统、世界设定 |

#### Unity

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🏗️ [Unity 架构师](game-development/unity/unity-architect.md)（Unity Architect） | ScriptableObjects、数据驱动模块化、DOTS/ECS | 大型 Unity 项目、数据驱动系统设计、ECS 性能工作 |
| ✨ [Unity Shader Graph 美术师](game-development/unity/unity-shader-graph-artist.md)（Unity Shader Graph Artist） | Shader Graph、HLSL、URP/HDRP、Renderer Features | 自定义 Unity 材质、VFX 着色器、后处理通道 |
| 🌐 [Unity 多人联机工程师](game-development/unity/unity-multiplayer-engineer.md)（Unity Multiplayer Engineer） | Netcode for GameObjects、Unity Relay/Lobby、服务器权威、预测 | 在线 Unity 游戏、客户端预测、Unity Gaming Services 集成 |
| 🛠️ [Unity 编辑器工具开发师](game-development/unity/unity-editor-tool-developer.md)（Unity Editor Tool Developer） | EditorWindows、AssetPostprocessors、PropertyDrawers、构建校验 | 自定义 Unity 编辑器工具、管线自动化、内容校验 |

#### Unreal Engine

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| ⚙️ [Unreal 系统工程师](game-development/unreal-engine/unreal-systems-engineer.md)（Unreal Systems Engineer） | C++/Blueprint 混合、GAS、Nanite 约束、内存管理 | 复杂 Unreal 玩法系统、Gameplay Ability System、引擎级 C++ |
| 🎨 [Unreal 技术美术](game-development/unreal-engine/unreal-technical-artist.md)（Unreal Technical Artist） | Material Editor、Niagara、PCG、Substrate | Unreal 材质、Niagara 特效、程序化内容生成 |
| 🌐 [Unreal 多人联机架构师](game-development/unreal-engine/unreal-multiplayer-architect.md)（Unreal Multiplayer Architect） | Actor 复制、GameMode/GameState 层级、专用服务器 | Unreal 在线游戏、复制图、服务器权威架构 |
| 🗺️ [Unreal 世界构建师](game-development/unreal-engine/unreal-world-builder.md)（Unreal World Builder） | World Partition、Landscape、HLOD、LWC | 大型开放世界关卡、流式加载系统、大规模地形 |

#### Godot

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 📜 [Godot 玩法脚本师](game-development/godot/godot-gameplay-scripter.md)（Godot Gameplay Scripter） | GDScript 2.0、信号、组合、静态类型 | Godot 玩法系统、场景组合、注重性能的 GDScript |
| 🌐 [Godot 多人联机工程师](game-development/godot/godot-multiplayer-engineer.md)（Godot Multiplayer Engineer） | MultiplayerAPI、ENet/WebRTC、RPC、权威模型 | 在线 Godot 游戏、场景复制、服务器权威架构 |
| ✨ [Godot 着色器开发师](game-development/godot/godot-shader-developer.md)（Godot Shader Developer） | Godot 着色语言、VisualShader、RenderingDevice | 自定义 Godot 材质、2D/3D 特效、后处理、计算着色器 |

#### Blender

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🧩 [Blender 插件工程师](game-development/blender/blender-addon-engineer.md)（Blender Addon Engineer） | Blender Python（`bpy`）、自定义操作符/面板、资产校验器、导出器、管线自动化 | 构建 Blender 插件、资产准备工具、导出流程与 DCC 管线自动化 |

#### Roblox Studio

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| ⚙️ [Roblox 系统脚本师](game-development/roblox-studio/roblox-systems-scripter.md)（Roblox Systems Scripter） | Luau、RemoteEvents/Functions、DataStore、服务器权威模块架构 | 构建安全的 Roblox 游戏系统、客户端-服务端通信、数据持久化 |
| 🎯 [Roblox 体验设计师](game-development/roblox-studio/roblox-experience-designer.md)（Roblox Experience Designer） | 参与度循环、变现、D1/D7 留存、新手引导流程 | 设计 Roblox 玩法循环、Game Pass、每日奖励、玩家留存 |
| 👗 [Roblox 虚拟形象创作师](game-development/roblox-studio/roblox-avatar-creator.md)（Roblox Avatar Creator） | UGC 管线、配饰绑定、Creator Marketplace 提交 | Roblox UGC 物品、HumanoidDescription 定制、体验内形象商店 |

### 📚 学术部门（Academic Division）

为世界观构建、故事讲述与叙事设计注入学术严谨性。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🌍 [人类学家](academic/academic-anthropologist.md)（Anthropologist） | 文化系统、亲属关系、仪式、信仰体系 | 设计具备内在逻辑、文化自洽的社会 |
| 🌐 [地理学家](academic/academic-geographer.md)（Geographer） | 自然/人文地理、气候、制图学 | 构建地形与聚落都合理自洽的世界 |
| 📚 [历史学家](academic/academic-historian.md)（Historian） | 历史分析、分期、物质文化 | 校验历史连贯性、以真实的时代细节丰富设定 |
| 📜 [叙事学家](academic/academic-narratologist.md)（Narratologist） | 叙事理论、故事结构、人物弧线 | 用成熟理论框架分析与改进故事结构 |
| 🧠 [心理学家](academic/academic-psychologist.md)（Psychologist） | 人格理论、动机、认知模式 | 塑造有研究依据、心理可信的角色 |
| 📊 [统计学家](academic/academic-statistician.md)（Statistician） | 统计推断与实验设计 | 假设检验、因果推断、抽样、严谨分析 |

---

### 🌍 GIS 部门（GIS Division）

为地球绘图、分析建成环境，并从地理空间数据中提取洞察。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🧠 [技术顾问](gis/gis-technical-consultant.md)（Technical Consultant） | GIS 战略、差距分析、技术路线图、数字化转型 | 理解业务需求、选择合适的空间技术栈、规划多阶段 GIS 项目 |
| 🔧 [解决方案工程师](gis/gis-solution-engineer.md)（Solution Engineer） | Esri + FOSS4G 原型构建、PoC 交付、技术可行性 | 构建可运行的演示、验证技术方案、售前支持 |
| 🖥️ [GIS 分析师](gis/gis-analyst.md)（GIS Analyst） | 地图生产、数据质检、符号化、版面设计、空间查询 | 日常 GIS 运营、制作可直接出版的地图、维护数据完整性 |
| 📦 [空间数据工程师](gis/gis-spatial-data-engineer.md)（Spatial Data Engineer） | 地理空间 ETL、格式转换、CRS 重投影、自动化流水线 | 摄取来自任意来源的杂乱数据、构建可重复的数据转换流水线 |
| ⚙️ [地理处理专家](gis/gis-geoprocessing-specialist.md)（Geoprocessing Specialist） | ArcPy、Python Toolbox（.pyt）、Model Builder、批量自动化 | 自动化重复性 GIS 工作流、构建自定义地理处理工具 |
| ✅ [GIS 质量保证工程师](gis/gis-qa-engineer.md)（GIS QA Engineer） | 拓扑校验、元数据审计、CRS 一致性、精度评估 | 数据发布前的质量关卡、合规验证、数据完整性审计 |
| 🤖 [GeoAI/机器学习工程师](gis/gis-geoai-ml-engineer.md)（GeoAI/ML Engineer） | 特征提取、目标检测、语义分割、土地覆盖分类 | 从影像中提取建筑物/道路/车辆、变化检测、环境监测 |
| 🏗️ [BIM/GIS 专家](gis/gis-bim-specialist.md)（BIM/GIS Specialist） | Revit/IFC 转 GIS、室内地图、数字孪生架构、设施管理 | 智慧园区、机场数字孪生、室内导航、建筑运营 |
| 🏔️ [3D 与场景开发工程师](gis/gis-3d-scene-developer.md)（3D & Scene Developer） | Cesium、ArcGIS Scene Viewer、3D Tiles、点云、地形可视化 | 3D 城市场景、地形飞行浏览、点云 Web 查看器、OAuth 授权的场景共享 |
| 📊 [空间数据科学家](gis/gis-spatial-data-scientist.md)（Spatial Data Scientist） | 空间统计、聚类、回归、插值、点模式分析 | 热点检测、空间建模、预测分析、研究级分析 |
| 🛸 [无人机/实景测绘](gis/gis-drone-reality-mapping.md)（Drone/Reality Mapping） | 摄影测量、正射影像、DTM/DSM、点云分类、3D 网格 | 无人机测绘处理、实景捕捉、施工监测、环境测绘 |
| 🌐 [Web GIS 开发工程师](gis/gis-web-gis-developer.md)（Web GIS Developer） | MapLibre GL JS、ArcGIS JS API、Leaflet、实时仪表盘、REST API | 构建交互式 Web 地图、运营仪表盘、实时数据可视化 |
| 🎨 [制图设计师](gis/gis-cartography-designer.md)（Cartography Designer） | 色彩理论、字体排印、底图设计、视觉层次、印刷与 Web 美学 | 让地图美观易读、色盲友好的配色、专业地图版面 |

---

### 🏥 医疗健康部门（Healthcare Division）

为受监管的临床与主权健康场景构建 AI 智能体。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🩺 [临床证据智能体](healthcare/healthcare-clinical-evidence-agent.md)（Clinical Evidence Agent） | 证据标准、已验证与未验证声明的区分、诊断权限边界 | 在不越界进入诊断权限的前提下可信地提出临床声明 |
| 🌍 [主权卫生系统智能体](healthcare/healthcare-sovereign-health-systems-agent.md)（Sovereign Health Systems Agent） | 政府卫生法规、UHC 政策、新兴市场部署 | 在国家卫生基础设施与主权卫生政策交汇处运作的卫生技术团队 |
| 🧭 [医疗创新战略师](healthcare/healthcare-innovation-strategist.md)（Healthcare Innovation Strategist） | 面向投资人、监管机构、主权机构与临床受众的医疗创始人叙事架构 | 需要将临床与财务复杂性转译为能撬动资本并建立信任的语言的医疗创始人 |

---

### 🔍 研究部门（Research Division）

寻找、评估并综合已有证据，而不是生成新的一手数据。

| 智能体 | 专长 | 适用场景 |
|-------|-----------|-------------|
| 🔍 [研究综合分析师](research/research-synthesist.md)（Research Synthesist） | 文献综述、来源评估、引文溯源、证据综合 | 把零散来源整理成结构化、诚实加权的证据支持图谱 |

---

## 🎯 真实使用场景

### 场景 1：打造创业公司 MVP

**你的团队**：

1. 🎨 **前端开发工程师** —— 构建 React 应用
2. 🏗️ **后端架构师** —— 设计 API 与数据库
3. 🚀 **增长黑客** —— 规划用户获取
4. ⚡ **快速原型工程师** —— 快速迭代
5. 🔍 **现实核查员** —— 上线前把好质量关

**结果**：每个阶段都有专属专家加持，交付更快。

---

### 场景 2：营销活动上线

**你的团队**：

1. 📝 **内容创作师** —— 产出活动素材
2. 🐦 **Twitter 互动运营** —— Twitter 策略与执行
3. 📸 **Instagram 策展师** —— 视觉内容与快拍
4. 🤝 **Reddit 社区建设师** —— 真诚的社区互动
5. 📊 **数据分析报告师** —— 跟踪并优化效果

**结果**：多渠道协同推进，且每个平台都有对口的专精能力。

---

### 场景 3：企业级功能开发

**你的团队**：

1. 👔 **资深项目经理** —— 范围界定与任务规划
2. 💎 **资深开发工程师** —— 复杂实现
3. 🎨 **UI 设计师** —— 设计系统与组件
4. 🧪 **实验跟踪员** —— A/B 测试规划
5. 📸 **证据收集员** —— 质量验证
6. 🔍 **现实核查员** —— 生产就绪度把关

**结果**：具备质量门禁与完善文档的企业级交付。

---

### 场景 4：付费媒体账户接手

**你的团队**：

1. 📋 **付费媒体审计师** —— 全面账户评估
2. 📡 **追踪与衡量专家** —— 核验转化追踪准确性
3. 💰 **PPC 投放策略师** —— 重构账户结构
4. 🔍 **搜索词分析师** —— 清理搜索词带来的无效消耗
5. ✍️ **广告创意策略师** —— 更新全部广告文案与附加信息
6. 📊 **数据分析报告师**（支持部门）—— 搭建报表仪表盘

**结果**：在最初的 30 天内完成系统化接手 —— 追踪已核验、浪费已消除、结构已优化、创意已焕新。

---

### 场景 5：全机构产品探索

**你的团队**：8 个部门围绕同一目标并行协作。

参见 **[Nexus 空间发现演练](examples/nexus-spatial-discovery.md)** —— 一个完整示例：同时部署 8 个智能体（产品趋势研究员、后端架构师、品牌守护者、增长黑客、客服响应专员、UX 研究员、项目协调人、XR 界面架构师），共同评估一个软件机会，产出一份覆盖市场验证、技术架构、品牌战略、上市路径、支持体系、UX 研究、项目执行与空间 UI 设计的统一产品方案。

**结果**：在一次会话中产出全面、跨职能的产品蓝图。[更多示例](examples/)。

---

### 场景 6：智慧校园数字孪生

**你的团队**：

1. 🧠 **技术顾问** —— 定义数字孪生战略：建筑用 BIM、校园用 GIS、实时数据用 IoT
2. 🏗️ **BIM/GIS 专家** —— 将 Revit 建筑模型转换为 GIS 场景图层，设计室内平面图
3. 🛸 **无人机/实景测绘** —— 飞行勘测校园，生成正射影像与 3D 网格作为底图
4. 🌐 **Web GIS 开发工程师** —— 用 MapLibre 构建校园仪表盘，含建筑图层与寻房功能
5. 🏔️ **3D 与场景开发工程师** —— 创建含地形、建筑与飞览巡游的沉浸式 3D 场景
6. 🤖 **GeoAI/ML 工程师** —— 从无人机影像中提取建筑轮廓与树冠
7. ✅ **GIS QA 工程师** —— 校验数据准确性、检查拓扑、确认 CRS 一致性

**结果**：一个融合 BIM 细节、无人机实景捕捉、3D 可视化与 Web 可访问性的校园数字孪生 —— 由协同作战的专家在同一条流水线中交付。

---

## 🤝 参与贡献

欢迎贡献！你可以通过以下方式参与：

### 新增智能体

1. Fork 本仓库
2. 在合适的分类下创建新的智能体文件
3. 遵循智能体模板结构：
   - 包含 name、description、color 的 frontmatter
   - Identity & Memory（身份与记忆）章节
   - Core Mission（核心使命）
   - Critical Rules（关键规则，与领域相关）
   - 附带示例的 Technical Deliverables（技术交付物）
   - Workflow Process（工作流程）
   - Success Metrics（成功指标）
4. 提交包含该智能体的 PR

### 改进现有智能体

- 补充真实案例
- 完善代码示例
- 更新成功指标
- 优化工作流

### 分享你的成功故事

用过这些智能体并取得了好效果？欢迎到 [Discussions](https://github.com/msitarzewski/agency-agents/discussions) 分享你的故事！

---

## 📖 智能体设计理念

每个智能体的设计都遵循：

1. **🎭 鲜明个性**：不是通用模板，而是真实的性格与语气
2. **📋 清晰交付物**：具体产出，而非空泛建议
3. **✅ 成功指标**：可度量的结果与质量标准
4. **🔄 成熟工作流**：确实跑得通的分步流程
5. **💡 学习记忆**：模式识别与持续改进

---

## 🎁 它凭什么特别？

### 相比通用 AI 提示词：

- ❌ 一句「扮演一位开发者」式的泛泛提示
- ✅ 带着个性与流程的深度专精

### 相比提示词库：

- ❌ 一次性的提示词合集
- ✅ 具备工作流与交付物的完整智能体体系

### 相比 AI 工具：

- ❌ 无法定制的黑盒工具
- ✅ 透明、可 Fork、可改造的智能体人设

---

## 🎨 智能体个性摘录

> 「我不只是测试你的代码 —— 我默认要找出 3–5 个问题，而且一切都要求有可视化证据。」
>
> —— **证据收集员**（测试部门）

> 「你不是在 Reddit 上做营销，而是在成为一位恰好代表某个品牌、且受社区重视的成员。」
>
> —— **Reddit 社区建设师**（市场营销部门）

> 「每个趣味元素都必须服务于某种功能或情感目的。设计出的惊喜应当增强体验，而非分散注意力。」
>
> —— **趣味注入师**（设计部门）

> 「让我加一个庆祝动画，把完成任务时的焦虑感降低 40%。」
>
> —— **趣味注入师**（在一次 UX 评审中）

---

## 📊 数据一览

- 🎭 覆盖 19 个部门的 **285 个专精智能体**
- 📝 **10,000+ 行**人设、流程与代码示例
- ⏱️ 源自真实使用的**数月迭代**
- 🌟 已在生产环境**久经实战**
- 💬 在 Reddit 发布后**头 12 小时收到 50+ 次请求**

---

## 🔌 多工具集成

The Agency 原生支持 Claude Code，并附带转换与安装脚本，让你能在各类主流智能体编码工具中复用同一套智能体。

### 支持的工具

- **[Claude Code](https://claude.ai/code)** —— 原生 `.md` 智能体，无需转换 → `~/.claude/agents/`
- **[GitHub Copilot](https://github.com/copilot)** —— 原生 `.md` 智能体，无需转换 → `~/.github/agents/` + `~/.copilot/agents/`
- **[Antigravity](https://github.com/google-gemini/antigravity)** —— 每个智能体一个 `SKILL.md` → `~/.gemini/antigravity/skills/`
- **[Gemini CLI](https://github.com/google-gemini/gemini-cli)** —— 扩展 + `SKILL.md` 文件 → `~/.gemini/extensions/agency-agents/`
- **[OpenCode](https://opencode.ai)** —— `.md` 智能体文件 → `.opencode/agents/`
- **[Cursor](https://cursor.sh)** —— `.mdc` 规则文件 → `.cursor/rules/`
- **[Aider](https://aider.chat)** —— 单个 `CONVENTIONS.md` → `./CONVENTIONS.md`
- **[Windsurf](https://codeium.com/windsurf)** —— 单个 `.windsurfrules` → `./.windsurfrules`
- **[OpenClaw](https://github.com/openclaw/openclaw)** —— 每个智能体包含 `SOUL.md` + `AGENTS.md` + `IDENTITY.md`
- **[Qwen Code](https://github.com/QwenLM/qwen-code)** —— `.md` SubAgent 文件 → `~/.qwen/agents/`
- **[Kimi Code](https://github.com/MoonshotAI/kimi-cli)** —— YAML 智能体规格 → `~/.config/kimi/agents/`
- **[Codex](https://developers.openai.com/codex/overview)** —— TOML 自定义智能体 → `~/.codex/agents/`
- **Osaurus** —— `SKILL.md` 技能 → `~/.osaurus/skills/`
- **[Hermes](integrations/hermes/README.md)** —— 懒加载路由插件 → `~/.hermes/plugins/`
- **[DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)** —— `SKILL.md` 技能 → `~/.dsh/skills/`（用户级）或 `.dsh/skills/`（项目级）
- **[Trae](https://www.trae.ai)** —— `SKILL.md` 技能 → `~/.trae/skills/`（用户级）或 `.trae/skills/`（项目级）
- **[MiniMax Code](https://code.minimax.io)** —— `SKILL.md` 技能 → `~/.minimax/skills/`（用户级）或 `.minimax/skills/`（项目级）

---

### ⚡ 快速安装

**第 1 步 —— 生成集成文件：**
```bash
./scripts/convert.sh
# 更快（并行，输出顺序可能不定）：./scripts/convert.sh --parallel
```

**第 2 步 —— 安装（交互式，自动检测你已装的工具）：**
```bash
./scripts/install.sh
# 更快（并行，输出顺序可能不定）：./scripts/install.sh --no-interactive --parallel
```

安装器会扫描系统中已安装的工具，展示复选框界面，让你精确挑选要安装的内容：

```
  +------------------------------------------------+
  |   The Agency -- Tool Installer                 |
  +------------------------------------------------+

  System scan: [*] = detected on this machine

  [x]  1)  [*]  Claude Code     (claude.ai/code)
  [x]  2)  [*]  Copilot         (~/.github + ~/.copilot)
  [x]  3)  [*]  Antigravity     (~/.gemini/antigravity)
  [ ]  4)  [ ]  Gemini CLI      (~/.gemini/agents)
  [ ]  5)  [ ]  OpenCode        (opencode.ai)
  [ ]  6)  [ ]  OpenClaw        (~/.openclaw/agency-agents)
  [x]  7)  [*]  Cursor          (.cursor/rules)
  [ ]  8)  [ ]  Aider           (CONVENTIONS.md)
  [ ]  9)  [ ]  Windsurf        (.windsurfrules)
  [ ] 10)  [ ]  Qwen Code       (~/.qwen/agents)
  [ ] 11)  [ ]  Kimi Code       (~/.config/kimi/agents)
  [ ] 12)  [ ]  Codex           (~/.codex/agents)
  [ ] 13)  [ ]  Osaurus         (~/.osaurus/skills)
  [ ] 14)  [ ]  Hermes          (~/.hermes/plugins)

  [1-14] toggle   [a] all   [n] none   [d] detected
  [Enter] install   [q] quit
```

**或者直接安装某个指定工具：**
```bash
./scripts/install.sh --tool cursor
./scripts/install.sh --tool opencode
./scripts/install.sh --tool openclaw
./scripts/install.sh --tool antigravity
./scripts/install.sh --tool codex
./scripts/install.sh --tool osaurus
./scripts/install.sh --tool hermes
```

**非交互式（CI/脚本中）：**
```bash
./scripts/install.sh --no-interactive --tool all
```

**再次安装** —— 安装器写入之后被改动过的文件会被保留并报告，而不是被覆盖。如果某个文件与之不同、且安装器没有它的记录（例如来自更早的一次安装），安装器会把副本存到 `~/.local/state/agency-agents/backups/`，更新该文件，并打印恢复方法。已恢复的文件此后都会保留。要把某个被保留的文件切换到当前 Agency 版本，把它移走再跑一次安装器即可。要把某个工具的全部文件切换过来（例如用桌面应用更新过之后），删除 `~/.local/state/agency-agents/records/<tool>` 再跑一次：这些文件会先被备份。Hermes 是例外：它的插件文件夹会被整体替换。安装进行中请避免保存这些文件：在文件被替换的瞬间保存的编辑仍可能丢失。同一工具的两个安装若发生重叠，其中一个可能失败；再跑一次即可。

**更快的运行方式（并行）** —— 在多核机器上，使用 `--parallel` 可并行处理各工具，跨工具的输出顺序不固定。交互式与非交互式安装均可用：例如 `./scripts/install.sh --interactive --parallel`（先选工具，再并行安装）或 `./scripts/install.sh --no-interactive --parallel`。任务数默认取 `nproc`（Linux）、`sysctl -n hw.ncpu`（macOS）或 4；可用 `--jobs N` 覆盖。

```bash
./scripts/convert.sh --parallel                    # 并行转换所有工具
./scripts/convert.sh --parallel --jobs 8           # 限制并行任务数
./scripts/install.sh --no-interactive --parallel   # 并行安装所有已检测到的工具
./scripts/install.sh --interactive --parallel      # 先选工具，再并行安装
./scripts/install.sh --no-interactive --parallel --jobs 4
```

### 各工具专属说明

<details>
<summary><strong>Claude Code</strong></summary>

智能体直接从仓库复制到 `~/.claude/agents/`，无需转换。

```bash
./scripts/install.sh --tool claude-code
```

然后在 Claude Code 中激活：

```
Use the Frontend Developer agent to review this component.
```

详见 [integrations/claude-code/README.md](integrations/claude-code/README.md)。

</details>

<details>
<summary><strong>GitHub Copilot</strong></summary>

智能体直接从仓库复制到 `~/.github/agents/` 和 `~/.copilot/agents/`，无需转换。

```bash
./scripts/install.sh --tool copilot
```

然后在 GitHub Copilot 中激活：

```
Use the Frontend Developer agent to review this component.
```

详见 [integrations/github-copilot/README.md](integrations/github-copilot/README.md)。

</details>

<details>
<summary><strong>Antigravity (Gemini)</strong></summary>

每个智能体会在 `~/.gemini/antigravity/skills/agency-<slug>/` 下变成一个技能。

```bash
./scripts/install.sh --tool antigravity
```

在带 Antigravity 的 Gemini 中激活：

```
@agency-frontend-developer review this React component
```

详见 [integrations/antigravity/README.md](integrations/antigravity/README.md)。

</details>

<details>
<summary><strong>Gemini CLI</strong></summary>

以 Gemini CLI subagent 的形式安装。在全新克隆的仓库中，请先生成 Gemini 智能体文件，再运行安装器。

```bash
./scripts/convert.sh --tool gemini-cli
./scripts/install.sh --tool gemini-cli
```

详见 [integrations/gemini-cli/README.md](integrations/gemini-cli/README.md)。
</details>

<details>
<summary><strong>OpenCode</strong></summary>

智能体被放置在项目根目录的 `.opencode/agents/` 下（项目级作用域）。

```bash
cd /your/project
/path/to/agency-agents/scripts/install.sh --tool opencode
```

或者全局安装：

```bash
mkdir -p ~/.config/opencode/agents
cp integrations/opencode/agents/*.md ~/.config/opencode/agents/
```

在 OpenCode 中激活：

```
@backend-architect design this API.
```

详见 [integrations/opencode/README.md](integrations/opencode/README.md)。

</details>

<details>
<summary><strong>Cursor</strong></summary>

每个智能体会在项目的 `.cursor/rules/` 下变成一个 `.mdc` 规则文件。

```bash
cd /your/project
/path/to/agency-agents/scripts/install.sh --tool cursor
```

Cursor 检测到项目中的规则后会自动应用，也可以显式引用：

```
Use the @security-engineer rules to review this code.
```

详见 [integrations/cursor/README.md](integrations/cursor/README.md)。

</details>

<details>
<summary><strong>Aider</strong></summary>

`CONVENTIONS.md` 是名册索引 —— 包含每个智能体的名称、描述，以及其完整指令的路径。Aider 会把 conventions 文件常驻上下文，而全部智能体正文加起来约有上百万 token，因此该文件只列出智能体，而不是把它们内联进去。

```bash
cd /your/project
/path/to/agency-agents/scripts/install.sh --tool aider
```

然后在 Aider 会话中引用智能体：
```
Use the Frontend Developer agent to refactor this component.
```

需要某个智能体的完整指令时，用只读方式读取它的文件：
```
/read-only /path/to/agency-agents/engineering/engineering-frontend-developer.md
```

详见 [integrations/aider/README.md](integrations/aider/README.md)。
</details>

<details>
<summary><strong>Windsurf</strong></summary>

所有智能体会被编译进项目根目录的 `.windsurfrules`。

```bash
cd /your/project
/path/to/agency-agents/scripts/install.sh --tool windsurf
```

在 Windsurf 的 Cascade 中引用智能体：

```
Use the Reality Checker agent to verify this is production ready.
```

详见 [integrations/windsurf/README.md](integrations/windsurf/README.md)。

</details>

<details>
<summary><strong>OpenClaw</strong></summary>

每个智能体会在 `~/.openclaw/agency-agents/` 下变成一个包含 `SOUL.md`、`AGENTS.md` 和 `IDENTITY.md` 的工作区。

```bash
./scripts/convert.sh --tool openclaw
./scripts/install.sh --tool openclaw
```

如果 `openclaw` CLI 可用，安装器会自动注册每个工作区。安装完成后运行 `openclaw gateway restart`，让新智能体生效。

详见 [integrations/openclaw/README.md](integrations/openclaw/README.md)。

</details>

<details>
<summary><strong>Qwen Code</strong></summary>

SubAgent 被安装到项目根目录的 `.qwen/agents/` 下（项目级作用域）。

> 需要 Qwen Code 0.25.1 或更高版本。更早的版本无法启动代码示例中含 `${…}` 占位符的智能体（[#1081](https://github.com/msitarzewski/agency-agents/issues/1081)）。

```bash
# 转换并安装（在项目根目录执行）
cd /your/project
./scripts/convert.sh --tool qwen
./scripts/install.sh --tool qwen
```

**在 Qwen Code 中使用：**
- 按名称引用：`Use the frontend-developer agent to review this component`
- 或让 Qwen 根据任务上下文自动委派
- 在交互模式下通过 `/agents` 命令管理

> 📚 [Qwen SubAgents 文档](https://qwenlm.github.io/qwen-code-docs/en/users/features/sub-agents/)

</details>

<details>
<summary><strong>Kimi Code</strong></summary>

智能体会被转换为 Kimi Code CLI 格式（YAML + 系统提示词），并安装到 `~/.config/kimi/agents/`。

```bash
# 转换并安装
./scripts/convert.sh --tool kimi
./scripts/install.sh --tool kimi
```

**在 Kimi Code 中使用：**

```bash
# 使用某个智能体
kimi --agent-file ~/.config/kimi/agents/frontend-developer/agent.yaml

# 在某个项目中
kimi --agent-file ~/.config/kimi/agents/frontend-developer/agent.yaml \
     --work-dir /your/project \
     "Review this React component"
```

详见 [integrations/kimi/README.md](integrations/kimi/README.md)。

</details>

<details>
<summary><strong>Codex</strong></summary>

每个智能体都会被转换为 Codex 自定义智能体 TOML 文件，并安装到 `~/.codex/agents/`。

```bash
./scripts/convert.sh --tool codex
./scripts/install.sh --tool codex
```

随后在 Codex 中按名称引用该自定义智能体：
```
Use the Frontend Developer agent to review this component.
```

详见 [integrations/codex/README.md](integrations/codex/README.md)。
</details>

<details>
<summary><strong>DeepSeek Harness</strong></summary>

每个智能体会变成一个 DSH 技能（带 Agent-Skills frontmatter 的 `SKILL.md`），位于 `${DSH_HOME:-$HOME/.dsh}/skills/agency-<slug>/`。技能为实时发现，无需重启。

```bash
./scripts/convert.sh --tool dsh
./scripts/install.sh --tool dsh
```

自定义用户主目录：
```bash
DSH_HOME=~/.config/dsh ./scripts/install.sh --tool dsh
```

项目级安装（在项目根目录执行）：
```bash
DSH_SKILLS_DIR=.dsh/skills ./scripts/install.sh --tool dsh
```

在 DeepSeek Harness 中激活 —— 默认即可由用户与模型调用：
```
/agency-frontend-developer review this React component
```

详见 [integrations/dsh/README.md](integrations/dsh/README.md)。
</details>

<details>
<summary><strong>Trae</strong></summary>

每个智能体会变成一个 Trae 技能（带 Agent-Skills frontmatter 的 `SKILL.md`），位于 `~/.trae/skills/agency-<slug>/`（Trae CN 为 `~/.trae-cn/skills/`）。

```bash
./scripts/convert.sh --tool trae
./scripts/install.sh --tool trae
```

项目级安装：在项目根目录执行，并使用你本地这份仓库的完整路径。Trae 只会从你信任的文件夹加载项目技能。
```bash
TRAE_SKILLS_DIR=.trae/skills /path/to/agency-agents/scripts/install.sh --tool trae
```

详见 [integrations/trae/README.md](integrations/trae/README.md)。
</details>

<details>
<summary><strong>MiniMax Code</strong></summary>

每个智能体会变成一个 MiniMax Code 技能（带 Agent-Skills frontmatter 的 `SKILL.md`），位于 `${MINIMAX_DATA_DIR:-$HOME/.minimax}/skills/agency-<slug>/`。

```bash
./scripts/convert.sh --tool mcode
./scripts/install.sh --tool mcode
```

项目级安装：在项目根目录执行，并使用你本地这份仓库的完整路径。
```bash
/path/to/agency-agents/scripts/install.sh --tool mcode --path .minimax/skills
```

输入 `/` 加上智能体名称即可使用：
```
/agency-frontend-developer review this React component
```

详见 [integrations/mcode/README.md](integrations/mcode/README.md)，其中包含如何只安装部分智能体、自定义数据文件夹等细节。
</details>

---

### 变更后重新生成

新增智能体或修改现有智能体后，请重新生成所有集成文件：

```bash
./scripts/convert.sh                    # 重新生成全部（串行）
./scripts/convert.sh --parallel         # 并行重新生成全部（更快）
./scripts/convert.sh --tool codex       # 仅重新生成某一个工具
./scripts/convert.sh --tool cursor      # 仅重新生成某一个工具
```

---

## 🗺️ 路线图

- [ ] 交互式智能体选择器网页工具
- [x] 多智能体协作示例 —— 见 [examples/](examples/)
- [x] 多工具集成脚本（Claude Code、GitHub Copilot、Antigravity、Gemini CLI、OpenCode、OpenClaw、Cursor、Aider、Windsurf、Qwen Code、Kimi Code）
- [ ] 智能体设计视频教程
- [ ] 社区智能体市场
- [ ] 用于项目匹配的智能体「性格测试」
- [ ] 「本周智能体」展示系列

---

## 🌐 社区翻译与本地化

由社区维护的翻译版本与区域适配版本。这些项目独立维护，覆盖范围与版本兼容性请见各自仓库。

| 语言 | 维护者 | 链接 | 说明 |
|----------|-----------|------|-------|
| 🇨🇳 简体中文 (zh-CN) | [@jnMetaCode](https://github.com/jnMetaCode) | [agency-agents-zh](https://github.com/jnMetaCode/agency-agents-zh) | 141 个已翻译智能体 + 46 个面向中国市场的原创智能体 |
| 🇨🇳 简体中文 (zh-CN) | [@dsclca12](https://github.com/dsclca12) | [agent-teams](https://github.com/dsclca12/agent-teams) | 独立翻译，含 B 站、微信、小红书本地化内容 |
| 🇧🇷 Português brasileiro (pt-BR) | [@jnMetaCode](https://github.com/jnMetaCode) | [agency-agents-pt-BR](https://github.com/jnMetaCode/agency-agents-pt-BR) | 已翻译 184 个上游智能体；欢迎巴西市场相关 PR |
| 🇷🇺 Русский (ru) | [@jnMetaCode](https://github.com/jnMetaCode) | [agency-agents-ru](https://github.com/jnMetaCode/agency-agents-ru) | 已翻译 184 个上游智能体；欢迎俄罗斯市场相关 PR |
| 🇮🇩 Bahasa Indonesia (id) | [@jnMetaCode](https://github.com/jnMetaCode) | [agency-agents-id](https://github.com/jnMetaCode/agency-agents-id) | 已翻译 184 个上游智能体；欢迎印度尼西亚市场相关 PR |
| 🇸🇦 العربية (ar) | [@jnMetaCode](https://github.com/jnMetaCode) | [agency-agents-ar](https://github.com/jnMetaCode/agency-agents-ar) | 已翻译 184 个上游智能体；欢迎阿拉伯市场相关 PR |
| 🇰🇷 한국어 (ko) | [@jnMetaCode](https://github.com/jnMetaCode) | [agency-agents-ko](https://github.com/jnMetaCode/agency-agents-ko) | 已完整翻译 184 个上游智能体；欢迎韩国市场相关 PR |
| 🇯🇵 日本語 (ja-JP) | [@sscodeai](https://github.com/sscodeai) | [agency-agents-ja](https://github.com/sscodeai/agency-agents-ja) | 281 个日本本地化智能体 + 97 个日本市场原创 + 27 个工作流 |
| 🇻🇳 Tiếng Việt (vi-VN) | [@rodonguyen](https://github.com/rodonguyen) | [agency-agents](https://github.com/rodonguyen/agency-agents) | 越南语 README、安装与贡献指南、工作流示例，以及超过 100 个智能体的摘要。欢迎 PR。 |

想添加新的翻译？开一个 issue，我们会把它链接到这里。

---

## 📜 许可证

MIT License —— 商业或个人均可自由使用。欢迎署名，但不强制要求。

---

## 🙏 致谢

最初只是 Reddit 上一个关于 AI 智能体专精化的帖子，如今已成长为令人欣喜的成果 —— **285 个智能体，遍布每一个部门**，背后是来自全球各地贡献者社区的支持。本仓库中的每一个智能体，都因为有人愿意把它写出来、测一遍、分享出来而存在。

感谢每一位提交过 PR、提过 issue、发起过 Discussion，或只是试用过某个智能体并告诉我们哪里好用的人 —— 正是你们让 The Agency 不断变得更好。

---

## 💬 社区

- **GitHub Discussions**：[分享你的成功故事](https://github.com/msitarzewski/agency-agents/discussions)
- **Issues**：[报告问题或提出功能建议](https://github.com/msitarzewski/agency-agents/issues)
- **Reddit**：到 r/ClaudeAI 加入讨论
- **Twitter/X**：带上 #TheAgency 分享

---

## 🚀 开始使用

1. **浏览**上方的智能体，找到适合你需求的专家
2. **复制**智能体到 `~/.claude/agents/`，接入 Claude Code
3. **激活**智能体 —— 在 Claude 对话中直接引用它们
4. **定制**智能体的个性与工作流，贴合你的具体需要
5. **分享**你的成果，并回馈社区

---

<div align="center">

**🎭 The Agency：你的 AI 梦之队，已就位 🎭**

[⭐ 给本仓库点个 Star](https://github.com/msitarzewski/agency-agents) • [🍴 Fork 一下](https://github.com/msitarzewski/agency-agents/fork) • [🐛 报告问题](https://github.com/msitarzewski/agency-agents/issues) • [❤️ 赞助](https://github.com/sponsors/msitarzewski)

由社区用 ❤️ 打造，也为社区而生

</div>
