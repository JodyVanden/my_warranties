# Quick Reference: My Warranties + OpenCode

## Project Setup Complete ✓

Your Rails warranty tracker now has:
- ✅ Rails AI Agents (19 agents, 18 skills, 14 rules)
- ✅ OpenCode-compatible structure
- ✅ TDD workflow automation
- ✅ Smart code review and security auditing

## Quick Start Commands

### Initialize OpenCode
```bash
cd /Users/jo/code/my_warranties
opencode
/init
```

### Common Workflows

#### 1. Create a New Feature (TDD)
```
/feature-spec Add receipt upload for warranty items
/feature-plan
/feature-tdd-implementation
```

#### 2. Generate a Model
```
@model-agent Create an Item model with:
- name (string, required)
- category (string)
- manufacturer (string)
- purchase_date (date, required)
- warranty_expires_on (date)
- belongs to Household
```

#### 3. Write Tests First
```
@rspec-agent Write comprehensive tests for the Item model including:
- validations
- associations with Household
- factory
- edge cases
```

#### 4. Create a Migration
```
@migration-agent Create a migration to add receipt attachment to items
using Active Storage
```

#### 5. Add Background Job
```
@job-agent Create a WarrantyReminderJob that:
- Runs daily
- Finds items expiring in 30, 7, and 1 days
- Sends email reminders to household users
- Uses Solid Queue
```

#### 6. Review Your Code
```
Use the code-review skill to analyze my Item model for:
- SOLID principles
- N+1 queries
- potential bugs
- anti-patterns
```

#### 7. Security Audit
```
Use the security-audit skill to check my authentication setup
```

## Agents Quick Reference

| Need to... | Use Agent | Example |
|------------|-----------|---------|
| Create model | `@model-agent` | `@model-agent Create User model` |
| Write controller | `@controller-agent` | `@controller-agent ItemsController` |
| Add background job | `@job-agent` | `@job-agent Create reminder job` |
| Create migration | `@migration-agent` | `@migration-agent Add email to users` |
| Write tests | `@rspec-agent` | `@rspec-agent Test Item model` |
| Extract service | `@service-agent` | `@service-agent Extract signup logic` |
| Add authorization | `@policy-agent` | `@policy-agent ItemPolicy` |
| Frontend component | `@viewcomponent-agent` | `@viewcomponent-agent ItemCard` |
| Add Turbo feature | `@turbo-agent` | `@turbo-agent Dynamic search` |
| Style with Tailwind | `@tailwind-agent` | `@tailwind-agent Style login form` |

## Skills Quick Reference

| Need to... | Use Skill | Example |
|------------|-----------|---------|
| Code review | `code-review` | `Use code-review skill on Item model` |
| Security check | `security-audit` | `Security audit my auth code` |
| Accessibility | `accessibility-review` | `Check accessibility of forms` |
| Performance | `performance-optimization` | `Find N+1 queries in ItemsController` |

## File Structure Created

```
my_warranties/
├── .claude/                    # OpenCode configuration
│   ├── agents/                # 19 specialized agents
│   ├── commands/              # 26 slash commands
│   ├── rules/                 # 14 coding rules
│   ├── skills/                # 18 Rails skills
│   └── settings.json          # Hooks and lifecycle events
│
├── .agents/                   # OpenAI Codex compatibility
│   └── skills/               # Mirrored skills
│
├── MY_WARRANTIES_PLAN.md     # Project specification
├── OPENCODE_SETUP.md         # Full setup documentation
└── QUICK_REFERENCE.md        # This file
```

## Auto-Loading Features

### Path-Scoped Rules (Automatic)
When you edit files, rules automatically load:

- `app/models/**` → models.md rules
- `app/controllers/**` → controllers.md rules
- `spec/**` → testing.md rules
- `db/migrate/**` → migrations.md rules
- `app/services/**` → services.md rules

### Lifecycle Hooks (Automatic)

✓ **SessionStart** - Shows project context (branch, Ruby/Rails version, migrations)  
✓ **PostToolUse** - Auto-formats Ruby files with RuboCop  
✓ **PreToolUse** - Blocks destructive commands (rm -rf, DROP TABLE, force push)  
✓ **TaskCompleted** - Reminds you to run tests  
✓ **Stop** - Desktop notification when done

## TDD Workflow (Full Feature)

```
1. /feature-spec <description>
   ↓ Writes complete specification
   
2. /feature-spec-review
   ↓ Validates spec quality
   
3. /feature-plan
   ↓ Creates implementation plan
   
4. /feature-tdd-implementation
   ↓ Guides Red-Green-Refactor
   
5. Code complete!
```

## Your Project (My Warranties)

### Next Steps

1. **Start OpenCode**
   ```bash
   opencode
   ```

2. **Initialize for your project**
   ```
   /init
   ```

3. **Begin with models** (following your plan)
   ```
   @model-agent Create the Household model with:
   - name (string, required)
   - invite_token (string, indexed, unique)
   - invite_token_expires_at (datetime)
   - reminder_thresholds (jsonb, default: [30, 7, 1])
   - has many users
   - has many items
   ```

4. **Add authentication** (Rails 8)
   ```
   Use the authentication-flow skill to guide me through
   setting up Rails 8 authentication with:
   - User model
   - Session management
   - Household membership
   ```

5. **Create Items CRUD**
   ```
   @controller-agent Create ItemsController with:
   - Standard CRUD actions
   - Scoped to current_user.household
   - Strong params for item attributes
   - Active Storage attachment for receipts
   ```

## Pro Tips

### Combine Agents
```
@model-agent Create User model
@migration-agent Generate migration for User
@rspec-agent Write tests for User
@policy-agent Create UserPolicy for authorization
```

### Review Before Commit
```
Use code-review skill on the entire feature
Use security-audit skill on authentication changes
```

### Fix Performance Issues
```
Use performance-optimization skill to analyze ItemsController
@query-agent Help me optimize the warranty expiration query
```

### Get Second Opinion
```
Use codex-review skill to get OpenAI's perspective on my implementation
```

## Troubleshooting

### Skills Not Loading
```bash
# Check if skills are present
ls -la .claude/skills/

# Restart OpenCode
exit
opencode
```

### Agents Not Responding
```
# Explicitly invoke the agent
@model-agent <your request>

# Or use /init to refresh
/init
```

### Rules Not Applying
```
# Check file path matches rule pattern
# Rules auto-load based on file paths
# Edit files in expected directories:
# - app/models/ for models
# - app/controllers/ for controllers
# - spec/ for tests
```

## Resources

- **Full Setup**: `OPENCODE_SETUP.md`
- **Project Plan**: `MY_WARRANTIES_PLAN.md`
- **OpenCode Docs**: https://opencode.ai/docs
- **Original Repo**: https://github.com/ThibautBaissac/rails_ai_agents

---

**Ready to build!** 🚀

Start with: `opencode` → `/init` → Begin implementing your warranty tracker!
