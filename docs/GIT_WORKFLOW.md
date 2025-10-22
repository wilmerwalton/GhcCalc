# 🔄 Git Development Workflow

## 📋 Repository Information

- **Repository**: GhcCalc Advanced Mathematical Calculator
- **Branch Strategy**: Feature branches with main branch protection
- **Commit Convention**: Conventional Commits with emoji prefixes
- **Initial Commit**: `0f667f2` - Complete project foundation

## 🌿 Branch Strategy

### Main Branch
- **`main`** - Production-ready code, protected branch
- Always contains working, tested code
- All features merge here via pull requests

### Feature Branches
```bash
# Create feature branch
git checkout -b feature/calculator-enhancement
git checkout -b fix/sympy-integration-bug  
git checkout -b docs/api-documentation
```

### Branch Naming Convention
- `feature/` - New features and enhancements
- `fix/` - Bug fixes and corrections
- `docs/` - Documentation updates
- `refactor/` - Code refactoring without functional changes
- `test/` - Test improvements and additions

## 📝 Commit Message Convention

### Format
```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Types with Emojis
- `✨ feat:` - New features
- `🐛 fix:` - Bug fixes  
- `📚 docs:` - Documentation changes
- `♻️ refactor:` - Code refactoring
- `✅ test:` - Test additions or modifications
- `🔧 config:` - Configuration changes
- `🎨 style:` - Code style changes (formatting)
- `⚡ perf:` - Performance improvements
- `🔒 security:` - Security improvements

### Examples
```bash
git commit -m "✨ feat(calculator): Add symbolic differentiation support"
git commit -m "🐛 fix(server): Resolve LaTeX rendering timeout issue"  
git commit -m "📚 docs(api): Add SymPy endpoint documentation"
git commit -m "🔧 config(ninja): Update build system for production"
```

## 🔄 Development Workflow

### 1. Start New Feature
```bash
# Update main branch
git checkout main
git pull origin main

# Create feature branch  
git checkout -b feature/new-calculator-mode

# Work on feature...
# Make commits with conventional format
git add .
git commit -m "✨ feat(calc): Add graphing calculator mode"
```

### 2. Development Iteration
```bash
# Regular commits during development
git add .
git commit -m "♻️ refactor(calc): Extract graphing logic to separate module"

# Push to remote branch
git push origin feature/new-calculator-mode
```

### 3. Merge to Main
```bash
# Update with latest main
git checkout main  
git pull origin main
git checkout feature/new-calculator-mode
git rebase main

# Final testing
ninja build && ninja test

# Merge to main (or create PR)
git checkout main
git merge --no-ff feature/new-calculator-mode
git push origin main

# Clean up
git branch -d feature/new-calculator-mode
```

## 🧪 Testing Before Commits

### Pre-Commit Checklist
```bash
# 1. Build verification
ninja build

# 2. Test suite
ninja test

# 3. Documentation check
ninja docs

# 4. Code quality  
ninja clean && ninja build
```

### Automated Pre-Commit Hook
The repository includes a pre-commit hook at `scripts/pre-commit`:
```bash
# Install pre-commit hook
ln -sf ../../scripts/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

## 🏷️ Tagging Strategy

### Semantic Versioning
- `v1.0.0` - Major releases
- `v1.1.0` - Minor releases (new features)  
- `v1.1.1` - Patch releases (bug fixes)

### Creating Tags
```bash
# Create annotated tag
git tag -a v1.0.0 -m "🎉 Release v1.0.0: Initial production release"

# Push tags
git push origin --tags
```

## 🔍 Useful Git Commands

### Repository Status
```bash
git st              # Short status
git lg              # Pretty log graph
git br              # List branches
git remote -v       # Show remotes
```

### History and Differences  
```bash
git log --oneline -10           # Last 10 commits
git diff HEAD~1                 # Changes since last commit
git show 0f667f2                # Show specific commit
git blame filename.hs           # Show line authors
```

### Branch Management
```bash
git branch -a                   # List all branches
git branch -d feature-branch    # Delete local branch
git push origin --delete branch # Delete remote branch
```

## 📊 Repository Metrics

- **Initial Files**: 127 tracked files
- **Total Lines**: 30,384 lines of code
- **Haskell Source**: 48 source files  
- **Documentation**: 36 markdown files
- **Architecture**: Complete with comprehensive documentation

## 🔗 Integration with Build System

### Ninja + Git Integration
```bash
# Build and commit workflow
ninja clean && ninja build && git add . && git commit -m "✨ feat: New feature"

# Test and documentation update
ninja test && ninja docs && git add docs/ && git commit -m "📚 docs: Update documentation"
```

### Git Hooks Integration
- Pre-commit: Run ninja build and basic tests
- Pre-push: Run full test suite
- Post-commit: Update documentation timestamps

---

## 🎯 Repository Status

**Status**: ✅ **Production Ready Git Repository**
- Professional commit history with meaningful messages
- Comprehensive .gitignore for Haskell/Node.js/Python
- Proper branch structure and workflow documentation  
- Integration with Ninja build system
- Complete project foundation committed

**Next Steps**: Ready for collaborative development, feature branches, and production deployment.

*Established: October 22, 2025*