# OpenCode + Rails AI Agents Setup

This project now includes a production-ready Rails AI development setup from [ThibautBaissac/rails_ai_agents](https://github.com/ThibautBaissac/rails_ai_agents) (549 ⭐).

## What Was Installed

### 📁 Directory Structure

```
.claude/
├── agents/           # 19 specialized AI agents
├── commands/         # 26 slash commands
├── rules/           # 14 coding rules (11 path-scoped + 3 always-on)
├── skills/          # 18 Rails skills
└── settings.json    # Hooks and configuration

.agents/
└── skills/          # OpenAI Codex compatible skills
```

## Available Agents (`.claude/agents/`)

19 specialist agents for different Rails concerns:

### Core Rails
- **model-agent** - ActiveRecord models, validations, associations, scopes
- **controller-agent** - Thin RESTful controllers, strong params, Pundit
- **service-agent** - Service objects, Result pattern, SOLID
- **migration-agent** - Safe, reversible database migrations
- **policy-agent** - Pundit authorization policies

### Forms & Queries
- **form-agent** - Multi-model forms, wizard forms
- **query-agent** - Complex queries, N+1 prevention
- **presenter-agent** - View logic separation with SimpleDelegator

### Frontend
- **viewcomponent-agent** - Reusable, tested UI components
- **turbo-agent** - Turbo Frames, Streams, Drive
- **stimulus-agent** - Stimulus controllers
- **tailwind-agent** - Tailwind CSS styling

### Background Jobs & Email
- **job-agent** - Background jobs with Solid Queue
- **mailer-agent** - ActionMailer with previews and templates

### Testing & Quality
- **rspec-agent** - RSpec tests
- **implementation-agent** - TDD GREEN phase orchestrator (worktree isolation)
- **tdd-refactoring-agent** - TDD REFACTOR phase
- **lint-agent** - RuboCop linting and auto-correction

### Database
- **database-reviewer** - PostgreSQL query optimization, schema design, performance

## Available Skills (`.claude/skills/`)

20 specialized skills for Rails development:

### Task Skills (User-Invocable)
- **code-review** - SOLID analysis, N+1 detection, anti-patterns (read-only)
- **security-audit** - OWASP Top 10 audit with Brakeman
- **accessibility-review** - WCAG 2.2 AA audit with axe-core/Lighthouse/Pa11y
- **codex-review** - Independent second opinion from OpenAI Codex CLI
- **dependabot-review** - Reviews Dependabot gem upgrade PRs
- **friction-review** - Identifies UX friction points
- **mutation-testing** - Test quality analysis with mutation testing

### Knowledge Skills (Auto-Loaded)
- **behavioral-guidelines** - Guidelines to reduce common LLM coding mistakes
- **rails-architecture** - Layered architecture decisions
- **postgres-patterns** - PostgreSQL query optimization, schema design, indexing
- **authentication-flow** - Rails 8 built-in authentication
- **caching-strategies** - Fragment, Russian doll, low-level caching
- **performance-optimization** - N+1 detection, query optimization
- **extraction-timing** - When and how to extract services, queries, concerns
- **action-cable-patterns** - WebSocket real-time features
- **active-storage-setup** - File uploads and variants
- **api-versioning** - RESTful API design
- **i18n-patterns** - Internationalization
- **solid-queue-setup** - Background job configuration
- **rails-concern** - Shared behavior with concerns

## Slash Commands (`.claude/commands/`)

### Core Development
- `/feature-spec` - Structured interview to write a complete spec with Gherkin scenarios
- `/feature-spec-review` - Scores specs, identifies gaps, generates missing scenarios
- `/feature-plan` - Converts spec into TDD implementation plan
- `/feature-tdd-implementation` - Guides full Red-Green-Refactor TDD workflow
- `/frame-problem` - Reframes vague requests into clear problems
- `/prompt-improver` - Scores and rewrites vague prompts
- `/catchup` - "Welcome back" report on feature branch commits

### Sentry Integration
- `/sentry:monitor` - Check for new production errors
- `/sentry:fix-error` - Launch a background agent to fix a Sentry error
- `/sentry:fix-status` - List all active Sentry fix branches
- `/sentry:report` - Generate markdown summary of Sentry errors
- `/sentry:resolve` - Resolve, ignore, or reopen a Sentry issue

## Rules (`.claude/rules/`)

### Path-Scoped Rules (Auto-Load)
Rules automatically load when working on matching files:

- **models.md** → `app/models/**`, `spec/models/**`, `spec/factories/**`
- **controllers.md** → `app/controllers/**`, `spec/requests/**`
- **services.md** → `app/services/**`, `spec/services/**`
- **queries.md** → `app/queries/**`, `spec/queries/**`
- **policies.md** → `app/policies/**`, `spec/policies/**`
- **jobs.md** → `app/jobs/**`, `spec/jobs/**`
- **mailers.md** → `app/mailers/**`, `spec/mailers/**`
- **migrations.md** → `db/migrate/**`, `db/schema.rb`
- **views.md** → `app/views/**`, `app/components/**`, `app/presenters/**`
- **testing.md** → `spec/**`
- **anti-patterns.md** → `app/**/*.rb`, `spec/**/*.rb`

### Always-On Rules
- **principles.md** - KISS, DRY, YAGNI, SRP, and Rails architecture principles
- **cli.md** - Rails CLI commands reference
- **cli-tools.md** - Preferred CLI tools: `rg` over `grep`, `fd` over `find`

## Hooks (Lifecycle Events)

### SessionStart
Injects project context: branch, Ruby/Rails version, pending migrations

### PostToolUse (After Edit/Write)
- Auto-formats Ruby files with RuboCop
- Auto-formats ERB files with ERB Lint

### PreToolUse (Before Bash)
Blocks destructive commands:
- `rm -rf /` or `rm -rf ~`
- `DROP TABLE` or `DROP DATABASE`
- `git push --force` to main/master/production
- `chmod 777`

### TaskCompleted
Quality gate reminder: run tests and linting before marking complete

### Stop
Desktop notification when Claude finishes responding

## How to Use

### Starting OpenCode
```bash
cd /Users/jo/code/my_warranties
opencode
```

### Using Agents
Agents automatically activate based on the files you're working with. You can also explicitly invoke them:

```
@model-agent help me create a User model with validations
@rspec-agent write tests for the User model
@migration-agent create a migration for adding email to users
```

### Using Skills
Skills can be invoked with the `/skill` command or mentioned by name:

```
/skill code-review
Use the security-audit skill to check my authentication code
```

### Using Commands
Commands are invoked with slash syntax:

```
/feature-spec Create user authentication
/feature-tdd-implementation
/prompt-improver Make my code better
```

### Path-Scoped Rules
Rules automatically activate when you work on specific files. For example:
- Edit `app/models/user.rb` → **models.md** rule loads automatically
- Edit `spec/models/user_spec.rb` → **testing.md** and **models.md** rules load
- Edit `app/controllers/users_controller.rb` → **controllers.md** rule loads

## Configuration

### Model Routing
The setup uses smart model routing:
- **opus** - Architecture decisions, security audits
- **sonnet** - Most coding tasks
- **haiku** - Linting, simple tasks

### Agent Teams
Agent Teams are enabled via `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` in settings.

## Customization

### Adding Your Own Skills
Create `.claude/skills/<skill-name>/SKILL.md`:

```markdown
---
name: my-custom-skill
description: What this skill does and when to use it
---

# My Custom Skill

[Instructions for Claude to follow]

## Examples
- Example 1
- Example 2

## Guidelines
- Guideline 1
- Guideline 2
```

### Adding Custom Rules
Create `.claude/rules/my-rule.md`:

```markdown
---
paths:
  - "app/services/**/*.rb"
  - "spec/services/**/*_spec.rb"
---

# Service Object Rules

[Your conventions here]
```

## Next Steps

1. **Initialize OpenCode in your project**
   ```bash
   opencode
   /init
   ```

2. **Try the TDD workflow**
   ```bash
   /feature-spec Add warranty tracking for items
   /feature-plan
   /feature-tdd-implementation
   ```

3. **Use specialized agents**
   ```
   @model-agent Create the Item model with warranty tracking
   @rspec-agent Write comprehensive tests for Item
   ```

4. **Leverage skills for specific tasks**
   ```
   Use the code-review skill to analyze my authentication code
   Use the performance-optimization skill to check for N+1 queries
   ```

## Compatibility

This setup is compatible with:
- **OpenCode** (primary)
- **Claude Code** (via `.claude/` directory)
- **OpenAI Codex** (via `.agents/` directory)
- **GitHub Copilot** (requires running sync script)

To sync with Copilot:
```bash
scripts/sync_claude_rules_to_copilot.sh
```

## Resources

- [Original Repository](https://github.com/ThibautBaissac/rails_ai_agents)
- [OpenCode Documentation](https://opencode.ai/docs)
- [Skills Documentation](https://opencode.ai/docs/skills)
- [Agents Documentation](https://opencode.ai/docs/agents)

## Project Plan

See `MY_WARRANTIES_PLAN.md` for the full project specification.
