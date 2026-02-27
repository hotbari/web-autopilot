# Web Autopilot

**Transform Figma designs into production-ready web applications in minutes.**

Web Autopilot is a comprehensive fullstack development pipeline that automates the journey from Figma design to deployed web service. It orchestrates intelligent agents across 6 phases to generate complete Next.js + FastAPI applications with production-grade quality.

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [The 6 Phases](#the-6-phases)
- [Skill Usage Examples](#skill-usage-examples)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## Overview

Web Autopilot bridges the gap between design and code. Starting from a Figma design file, it:

1. Analyzes visual design and extracts design tokens
2. Gathers requirements through intelligent interviews
3. Designs system architecture
4. Generates complete, tested code (frontend + backend)
5. Runs QA cycles with automatic refactoring
6. Prepares production-ready deliverables

**Perfect for:**
- Rapid prototyping and MVP development
- Design-to-code automation
- Fullstack web applications
- Maintaining design-code consistency

**Tech Stack:**
- **Frontend:** Next.js 14+ with TypeScript and Tailwind CSS + shadcn/ui
- **Backend:** FastAPI with Python 3.10+
- **Database:** PostgreSQL 15+
- **Testing:** Jest, pytest, Playwright

## Key Features

### 1. Design Analysis (Phase 1)
- Automatically fetch and analyze Figma designs via MCP
- Extract design tokens (colors, typography, spacing)
- Identify reusable components
- Map Figma components to shadcn/ui
- Preserve all visual and content fidelity

### 2. Requirements Definition (Phase 2)
- Interactive user interview via AskUserQuestion
- Generate comprehensive PRD (Product Requirements Document)
- Create detailed API specifications
- Design database schemas
- Validate technology stack compatibility

### 3. Architecture Design (Phase 3)
- Design fullstack system architecture
- Frontend component hierarchy (ui → common → features)
- Backend Clean Architecture (3-layer: API, Service, Repository)
- Define authentication and authorization strategies
- Document deployment topology

### 4. Implementation (Phase 4)
- Generate complete Backend (FastAPI + SQLAlchemy + Alembic)
- Generate complete Frontend (Next.js + shadcn/ui + Zustand)
- Type-safe code with full TypeScript support
- Proper error handling and validation
- Environment configuration

### 5. QA & Refactoring Loop (Phase 5)
- Unit testing (Jest, pytest)
- End-to-end testing (Playwright)
- Type checking (tsc, mypy)
- Automated code review by Architect agent
- Ralph loop: iterate until quality standards met
- Security review (OWASP Top 10)

### 6. Completion & Documentation (Phase 6)
- Generate project README files
- Create environment setup guides
- Clean up state management
- Verify production readiness

## Prerequisites

Before using Web Autopilot, ensure you have:

### System Requirements
- **Node.js:** 18 or higher
- **Python:** 3.10 or higher (for backend)
- **PostgreSQL:** 15 or higher (for database)
- **Git:** For version control

### Figma Setup
- **Figma MCP Server:** Must be configured and accessible
  - Requires Figma API token with `file:read` scope
  - See: `.claude/plugins/web-autopilot/skills/design-analysis/references/figma-mcp-setup.md`

### Claude Capabilities
- **OMC Framework:** Installed and configured (oh-my-claudecode)
- **Task System:** Ability to spawn sub-agents
- **File Access:** Read/write to project directories and state files

## Installation

### 1. Install Web Autopilot Plugin

The web-autopilot skill is provided as part of the OMC framework:

```bash
# Ensure OMC is installed
# Web-autopilot is available at:
# .claude/plugins/web-autopilot/

# Verify installation
ls .claude/plugins/web-autopilot/
# Should show: COMMON.md, IMPLEMENTATION_PLAN.md, skills/, utils/
```

### 2. Configure Figma MCP (Required)

```bash
# Setup Figma MCP server
/oh-my-claudecode:mcp-setup

# Follow prompts to:
# 1. Enter Figma API token
# 2. Verify file:read scope
# 3. Test connection
```

### 3. Verify Prerequisites

```bash
# Check Node.js
node --version  # Should be 18+

# Check Python
python --version  # Should be 3.10+

# Check PostgreSQL
psql --version  # Should be 15+
```

### 4. Optional: Custom Tech Stack

Create a `tech-stack.md` file for custom dependencies:

```markdown
# Tech Stack (Optional)

## Frontend
- Framework: Next.js 14
- Language: TypeScript 5.0
- Styling: Tailwind CSS 3.4
- UI: shadcn/ui
- State: Zustand

## Backend
- Framework: FastAPI 0.110
- Language: Python 3.11
- ORM: SQLAlchemy 2.0

## Database
- Type: PostgreSQL
- Version: 15
```

Pass this file during the first phase to override defaults.

## Quick Start

### Step 1: Prepare Project Brief

Create a `project-brief.md` file with your service details:

```markdown
# Project Brief

## Service Name
my-awesome-app

## Figma URL
https://www.figma.com/file/ABC123XYZ/My-Design-File

## Description
A task management application for teams with real-time collaboration,
deadline tracking, and progress visualization.
```

### Step 2: Start Design Analysis

```bash
/web-autopilot:design-analysis project-brief.md
```

What happens:
- Fetches Figma design via MCP
- Vision agent analyzes layouts and components
- Designer agent plans component architecture
- Generates `design-analysis.md`

Expected output:
```
✅ Design Analysis complete
Generated:
- .omc/web-projects/my-awesome-app/docs/design-analysis.md
- .omc/web-projects/my-awesome-app/figma-designs/ (5 images)

Next: /web-autopilot:requirements
```

### Step 3: Run Requirements Phase

```bash
/web-autopilot:requirements
```

What happens:
- Analyst reads design-analysis.md
- Asks you questions about features, auth, scale
- Generates PRD, API spec, DB schema

Interactive prompts:
```
Which features are must-haves for MVP?
[ ] All identified features
[ ] Remove specific features
[ ] Add new features

What authentication approach do you need?
[ ] JWT tokens (simple)
[ ] OAuth2 (Google, GitHub)
[ ] Session-based (traditional)
[ ] API Key + JWT
[ ] None
```

### Step 4: Continue Through Remaining Phases

```bash
# Phase 3: Architecture Design
/web-autopilot:architecture

# Phase 4: Code Implementation
/web-autopilot:implementation

# Phase 5: QA & Testing
/web-autopilot:qa

# Phase 6: Finalization
/web-autopilot:completion
```

Each phase asks you to review outputs before proceeding. You can retry any phase if needed.

## The 6 Phases

### Phase 1: Design Analysis

**Input:** Figma URL + project brief
**Output:** Design analysis document + component inventory + design tokens

**Key Activities:**
- Figma MCP integration to fetch designs
- Vision-based visual analysis
- Component identification and mapping
- Design token extraction (colors, typography, spacing)
- Responsive breakpoint planning

**Duration:** 5-10 minutes

### Phase 2: Requirements Definition

**Input:** Design analysis document
**Output:** PRD + API specification + Database schema + Tech stack

**Key Activities:**
- Feature list extraction from designs
- User interview (authentication, scale, integrations)
- API endpoint definition
- Database table design
- Technology stack validation

**Duration:** 10-15 minutes

### Phase 3: Architecture Design

**Input:** Requirements documents
**Output:** System architecture document

**Key Activities:**
- Frontend architecture (component hierarchy, state management)
- Backend architecture (Clean Architecture, 3-layer design)
- Database migration strategy
- Authentication/authorization design
- Deployment topology
- Security considerations

**Duration:** 10-15 minutes

### Phase 4: Implementation

**Input:** Architecture documents
**Output:** Complete Backend + Frontend code

**Substeps:**
- **4A: Backend Implementation**
  - FastAPI project setup
  - SQLAlchemy models
  - API endpoints (CRUD + custom logic)
  - Alembic migrations
  - Input validation (Pydantic)

- **4B: Frontend Implementation**
  - Next.js App Router setup
  - shadcn/ui initialization and customization
  - Component implementation (Bottom-up: UI → Common → Features → Pages)
  - Design token application
  - API integration

**Duration:** 30-60 minutes (depends on complexity)

### Phase 5: QA & Refactoring Loop (Ralph Pattern)

**Input:** Implementation code
**Output:** Tested, reviewed, production-ready code

**Substeps:**
- **5.1:** Unit testing (Jest + pytest)
- **5.2:** End-to-end testing (Playwright)
- **5.3:** Build verification and type checking
- **5.4:** Architect code review
- **5.5:** Refactoring (if review feedback)
- **5.6:** Security review + launch verification

**Duration:** 20-40 minutes

**Ralph Loop:** Automatically repeats test → review → refactor until Architect approves (max 5 iterations)

### Phase 6: Completion & Documentation

**Input:** QA-approved code
**Output:** Production-ready application + documentation

**Key Activities:**
- Generate project README files
- Environment setup guides
- Cleanup and state management
- Verification that everything runs

**Duration:** 5-10 minutes

## Skill Usage Examples

### Run Complete Pipeline

```bash
# Option 1: Start from design-analysis
/web-autopilot:design-analysis my-brief.md

# Then when prompted, continue through phases
continue
continue
...

# Option 2: Use full pipeline directly (if all earlier phases complete)
/web-autopilot
```

### Retry a Failed Phase

```bash
# If requirements phase failed, retry it
/web-autopilot:requirements

# The skill checks state and resumes from checkpoint
# Downstream phases reset to "pending"
```

### Skip a Phase Manually

```bash
# You can manually update state (advanced)
# Not recommended - maintains dependencies
# Contact team if a phase needs bypassing
```

### Check Current Status

The state file tracks progress:
```bash
cat .omc/state/web-autopilot-state.json | jq .phases
# Output:
# {
#   "design-analysis": "completed",
#   "requirements": "in_progress",
#   "architecture": "pending",
#   ...
# }
```

### Review Generated Documents

```bash
# View design analysis
cat .omc/web-projects/{service-name}/docs/design-analysis.md

# View PRD
cat .omc/web-projects/{service-name}/docs/prd.md

# View API spec
cat .omc/web-projects/{service-name}/docs/api-spec.md

# View architecture
cat .omc/web-projects/{service-name}/docs/architecture.md
```

### Run Code Locally

After Phase 4 (or Phase 5):

```bash
# Backend
cd projects/{service-name}-backend
pip install -r requirements.txt
uvicorn app.main:app --reload

# Frontend (in another terminal)
cd projects/{service-name}-frontend
npm install
npm run dev
```

## Troubleshooting

### Figma Connection Issues

**Error:** "MCP tools not found"
```
Solution:
1. Run: /oh-my-claudecode:mcp-setup
2. Verify ~/.claude/mcp.json contains figma config
3. Check Figma API token is valid
4. Retry design-analysis phase
```

**Error:** "Invalid Figma URL"
```
Solution:
1. Verify URL format: https://www.figma.com/file/{fileKey}/...
2. Ensure file is accessible to your Figma token
3. Check token has file:read scope
```

**Error:** "403 Forbidden"
```
Solution:
1. Regenerate Figma API token
2. Re-run /oh-my-claudecode:mcp-setup
3. Ensure token file:read scope is granted
4. Check if token is expired (older than 1 year)
```

### Phase Dependencies Not Met

**Error:** "Cannot start {phase}: {previous-phase} must complete first"
```
Solution:
1. Check previous phase status:
   cat .omc/state/web-autopilot-state.json | jq .phases
2. If previous phase is "pending" or "failed", run it first
3. If previous phase failed, view error:
   cat .omc/web-projects/{service}/logs/{phase}-errors.json
```

### Build Errors

**Error:** "TypeScript compilation failed" (Phase 5)
```
Solution:
1. View detailed error in phase logs
2. Phase 5 automatically delegates to build-fixer agent
3. Review generated error message
4. Manually fix if needed:
   cd projects/{service-name}-frontend
   npm run build
5. Retry Phase 5
```

**Error:** "Python import errors" (Phase 5)
```
Solution:
1. Check Python version: python --version (need 3.10+)
2. Verify venv activated in backend directory
3. Run: pip install -r requirements.txt
4. Check for import conflicts
5. Retry Phase 5
```

### Database Issues

**Error:** "PostgreSQL connection failed"
```
Solution:
1. Verify PostgreSQL is running: psql --version
2. Check connection string in backend .env
3. Ensure database exists:
   psql -U postgres -c "CREATE DATABASE {service-name};"
4. Run migrations:
   cd projects/{service-name}-backend
   alembic upgrade head
```

### Agent Timeouts

**Error:** "Agent timeout - phase incomplete"
```
Solution:
1. Check system resources (RAM, CPU)
2. Try retry: /web-autopilot:{phase-name}
3. Check agent logs in .omc/state/
4. If persistent, check token budget (opus model usage)
```

### State File Corruption

**Error:** "Cannot parse state file"
```
Solution:
1. Backup current state:
   cp .omc/state/web-autopilot-state.json .omc/state/web-autopilot-state.json.backup
2. Start fresh:
   rm .omc/state/web-autopilot-state.json
3. Re-run first phase: /web-autopilot:design-analysis my-brief.md
```

## Contributing

### Development Setup

```bash
# Clone the repository
git clone https://github.com/omc-community/web-autopilot.git
cd web-autopilot

# The project uses:
# - Markdown for all documentation
# - JavaScript for state management (Node.js 18+)
# - Python for backend references (3.10+)
```

### How to Contribute

**We welcome contributions in these areas:**

1. **SKILL Enhancements**
   - Add new phases or sub-phases
   - Improve agent prompts and delegation
   - Enhance verification checklist

2. **Reference Documentation**
   - Add technology-specific guides
   - Improve error handling documentation
   - Create best practices guides

3. **Asset Templates**
   - Enhance boilerplate code
   - Create design system templates
   - Improve example projects

4. **Testing & QA**
   - Test full pipeline with different Figma designs
   - Document edge cases
   - Identify improvement areas

### Contribution Process

1. **Fork and branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make changes**
   - Update relevant SKILL.md files
   - Add/update reference documentation
   - Test with sample project brief

3. **Submit pull request**
   - Clear description of changes
   - Reference relevant issue
   - Include test results

4. **Code review**
   - Maintainers review for consistency
   - Quality and correctness checks
   - Merge once approved

### Reporting Issues

Found a bug? Have a suggestion?

1. Check existing issues
2. Create new issue with:
   - Description of problem/request
   - Steps to reproduce (if bug)
   - Expected vs actual behavior
   - Environment (OS, Node, Python versions)

### Documentation

To contribute documentation:

1. Follow existing markdown style
2. Use clear headers and sections
3. Include examples where helpful
4. Link to related documents
5. Test any code examples

## Project Structure

```
web-autopilot/
├── README.md                          # This file
├── LICENSE                            # MIT License
├── IMPLEMENTATION_PLAN.md             # Detailed implementation specification
├── COMMON.md                          # Shared protocols and conventions
│
├── skills/
│   ├── design-analysis/
│   │   ├── SKILL.md                   # Phase 1 specification
│   │   ├── references/                # Detailed documentation
│   │   ├── scripts/                   # Utility scripts
│   │   └── assets/                    # Templates and examples
│   │
│   ├── requirements/                  # Phase 2
│   ├── architecture/                  # Phase 3
│   ├── implementation/                # Phase 4
│   ├── qa/                            # Phase 5
│   ├── completion/                    # Phase 6
│   └── pipeline/                      # Full pipeline orchestration
│
└── utils/
    └── state-manager.js               # State management utilities
```

## FAQ

**Q: How long does it take to generate a complete application?**
A: Typically 1-2 hours for a medium-complexity application (5-10 screens). Time varies based on Figma design complexity and requirements clarity.

**Q: Can I use my own tech stack instead of Next.js + FastAPI?**
A: Yes! Provide a `tech-stack.md` file specifying your preferred frameworks and versions. The architecture will adapt accordingly.

**Q: What if my Figma design is very complex?**
A: Web Autopilot handles multiple screens and complex component hierarchies. However, very large designs (50+ screens) may benefit from being split into multiple projects.

**Q: Can I review and approve outputs before proceeding?**
A: Yes! Each phase generates artifacts that you review before proceeding to the next phase. You can retry phases as many times as needed.

**Q: What happens if code generation fails?**
A: Phase 5 includes automated debugging and refactoring. If a phase fails, review error logs and retry. Persistent issues can be escalated to manual review.

**Q: Is the generated code production-ready?**
A: The generated code passes all tests, type checks, and architect code review. It follows best practices for security and performance. However, you should always conduct your own testing before deploying to production.

**Q: Can I extend or modify the generated code?**
A: Absolutely! The generated code is standard Next.js and FastAPI, fully extensible and customizable. It's a starting point, not a locked-in solution.

## Support

For issues, questions, or suggestions:

- **GitHub Issues:** Report bugs and feature requests
- **Documentation:** Check `COMMON.md` and phase SKILL.md files
- **References:** View detailed guides in `skills/{phase}/references/`

## License

MIT License - See [LICENSE](./LICENSE) file for details.

Copyright (c) 2026 OMC Community

---

**Built with intelligence. Designed for speed. Ready for production.**
