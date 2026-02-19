# .NET 10.0 Upgrade Plan

## Table of Contents

- [Executive Summary](#executive-summary)
- [Migration Strategy](#migration-strategy)
- [Detailed Dependency Analysis](#detailed-dependency-analysis)
- [Project-by-Project Migration Plans](#project-by-project-migration-plans)
- [Package Update Reference](#package-update-reference)
- [Breaking Changes Catalog](#breaking-changes-catalog)
- [Testing & Validation Strategy](#testing--validation-strategy)
- [Complexity & Effort Assessment](#complexity--effort-assessment)
- [Risk Management](#risk-management)
- [Source Control Strategy](#source-control-strategy)
- [Success Criteria](#success-criteria)

---

## Executive Summary

### Scenario Description
Upgrade LiveResultsUploader solution from **.NET 9.0** to **.NET 10.0 (Long Term Support)**.

### Scope
- **Projects**: 1 project (LiveResultsUploader.csproj)
- **Current State**: Console application targeting net9.0 with 4 NuGet packages
- **Target State**: Console application targeting net10.0 with same packages (already compatible)
- **Total Codebase**: 490 lines of code across 4 files

### Complexity Assessment

**Discovered Metrics**:
- Project Count: 1
- Dependency Depth: 0 (standalone project)
- Total LOC: 490
- Package Count: 4 (all compatible with .NET 10)
- API Issues: 0 binary, 0 source, 0 behavioral incompatibilities
- Security Vulnerabilities: None

**Classification**: **Simple Solution**

This is a straightforward upgrade with minimal complexity:
- Single project with no inter-project dependencies
- Small codebase (under 500 LOC)
- All NuGet packages already compatible with target framework
- No breaking API changes detected
- No security vulnerabilities to address

### Selected Strategy
**All-At-Once Strategy** - Single atomic upgrade operation.

**Rationale**: 
- Single project (minimal coordination required)
- All packages compatible (no version conflicts to resolve)
- No API breaking changes (minimal code modifications expected)
- Small codebase (low risk surface)
- Fast completion with minimal downtime

### Critical Issues
✅ **No blocking issues identified**

All packages are confirmed compatible with .NET 10.0, and no API compatibility issues were detected during assessment.

### Recommended Approach
Execute as single coordinated operation:
1. Update TargetFramework to net10.0
2. Restore dependencies
3. Build and verify
4. Test functionality

### Iteration Strategy
**Fast Batch Approach** - Complete plan in 2-3 detail iterations due to minimal complexity.

---

## Migration Strategy

### Approach Selection

**Selected Strategy: All-At-Once**

Upgrade the entire solution (single project) simultaneously in one atomic operation.

### Justification

**Why All-At-Once is Optimal**:

1. **Single Project** - No coordination complexity between multiple projects
2. **Small Codebase** - 490 LOC across 4 files is manageable in one pass
3. **Package Compatibility** - All 4 packages already support .NET 10.0, no version conflicts
4. **No Breaking Changes** - Zero API incompatibilities detected in assessment
5. **Low Risk** - No security vulnerabilities, no complex dependencies, straightforward upgrade path
6. **Fast Completion** - Atomic operation minimizes total upgrade time

**Why Incremental is Not Needed**:
- No multi-project dependency ordering requirements
- No intermediate testing checkpoints needed
- No team coordination challenges
- No need to maintain working solution during phased migration

### All-At-Once Strategy Rationale

This upgrade perfectly fits the All-At-Once pattern:
- **Homogeneous codebase**: Single project type (console app)
- **Unified framework target**: All code moves to net10.0 simultaneously
- **No intermediate states**: No multi-targeting required
- **Clean dependency resolution**: Package graph already compatible

### Dependency-Based Ordering

**Order**: LiveResultsUploader.csproj (only project)

**Ordering Principle**: N/A - single project has no ordering constraints.

### Execution Approach

**Atomic Operation** - All changes applied together:

1. Update `<TargetFramework>` from net9.0 to net10.0 in LiveResultsUploader.csproj
2. Restore NuGet packages (verify compatibility)
3. Build solution
4. Run application to verify functionality

**No Parallel vs Sequential Decision Needed** - single project executes serially by nature.

### Phase Definition

**Phase 1: Atomic Framework Update**
- **Scope**: LiveResultsUploader.csproj
- **Operations**: 
  - Update TargetFramework property
  - Restore dependencies
  - Build and verify
- **Duration**: Single coordinated operation
- **Deliverable**: Solution builds successfully on .NET 10.0

**Phase 2: Validation**
- **Scope**: Functional testing
- **Operations**: Execute application, verify Supabase connectivity, validate JSON processing
- **Deliverable**: Application runs correctly on .NET 10.0

---

## Detailed Dependency Analysis

### Dependency Graph Summary

**LiveResultsUploader.csproj** is a standalone console application with no project dependencies.

```mermaid
flowchart LR
    P1["📦 LiveResultsUploader.csproj<br/><small>net9.0 → net10.0</small>"]
```

**Dependency Characteristics**:
- **Projects**: 1
- **Inter-Project Dependencies**: None
- **External NuGet Dependencies**: 4 packages
- **Circular Dependencies**: None
- **Dependency Depth**: 0 (leaf node - no downstream dependencies)

### Project Groupings by Migration Phase

**Phase 1: Atomic Upgrade** (All projects simultaneously)
- LiveResultsUploader.csproj

**Rationale**: Single project requires no coordination or phasing. All operations execute as one atomic unit.

### Critical Path Identification

**Critical Path**: Direct upgrade of LiveResultsUploader.csproj

No critical path dependencies exist since this is a single-project solution. The upgrade can proceed immediately without waiting for dependent projects.

### NuGet Package Dependencies

All 4 NuGet packages are already compatible with .NET 10.0:

| Package | Current Version | Status |
|---------|----------------|---------|
| Microsoft.Extensions.Configuration | 10.0.3 | ✅ Compatible |
| Microsoft.Extensions.Configuration.Json | 10.0.3 | ✅ Compatible |
| Newtonsoft.Json | 13.0.4 | ✅ Compatible |
| Supabase | 1.1.1 | ✅ Compatible |

**No package updates required** - all packages support .NET 10.0 with their current versions.

---

## Project-by-Project Migration Plans

### LiveResultsUploader.csproj

#### Current State
- **Target Framework**: net9.0
- **Project Type**: Console Application (DotNetCoreApp)
- **SDK Style**: True
- **Lines of Code**: 490
- **Code Files**: 4
- **NuGet Packages**: 4
- **Project Dependencies**: None
- **Dependants**: None
- **Risk Level**: 🟢 Low

**Current Packages**:
- Microsoft.Extensions.Configuration 10.0.3
- Microsoft.Extensions.Configuration.Json 10.0.3
- Newtonsoft.Json 13.0.4
- Supabase 1.1.1

#### Target State
- **Target Framework**: net10.0
- **NuGet Packages**: 4 (no version changes required)
- **Expected Code Changes**: None (no breaking API changes detected)

#### Migration Steps

**1. Prerequisites**
- ✅ Verify .NET 10.0 SDK is installed
  - Run: `dotnet --list-sdks` and confirm 10.0.x is present
  - If missing, download from [https://dotnet.microsoft.com/download/dotnet/10.0](https://dotnet.microsoft.com/download/dotnet/10.0)

**2. Update Project File**
- Edit `LiveResultsUploader.csproj`
- Change `<TargetFramework>net9.0</TargetFramework>` to `<TargetFramework>net10.0</TargetFramework>`
- No other project file changes needed

**Before**:
```xml
<PropertyGroup>
  <OutputType>Exe</OutputType>
  <TargetFramework>net9.0</TargetFramework>
  <RootNamespace>OBergen.LiveResults</RootNamespace>
  <Nullable>enable</Nullable>
</PropertyGroup>
```

**After**:
```xml
<PropertyGroup>
  <OutputType>Exe</OutputType>
  <TargetFramework>net10.0</TargetFramework>
  <RootNamespace>OBergen.LiveResults</RootNamespace>
  <Nullable>enable</Nullable>
</PropertyGroup>
```

**3. Package Updates**

**No package updates required** - all packages are confirmed compatible with .NET 10.0:

| Package | Current Version | Target Version | Reason |
|---------|----------------|----------------|---------|
| Microsoft.Extensions.Configuration | 10.0.3 | 10.0.3 (unchanged) | Already compatible with .NET 10.0 |
| Microsoft.Extensions.Configuration.Json | 10.0.3 | 10.0.3 (unchanged) | Already compatible with .NET 10.0 |
| Newtonsoft.Json | 13.0.4 | 13.0.4 (unchanged) | Multi-framework package, supports .NET 10.0 |
| Supabase | 1.1.1 | 1.1.1 (unchanged) | .NET Standard 2.0 library, compatible with .NET 10.0 |

**4. Restore Dependencies**
- Run: `dotnet restore`
- Verify all packages restore successfully
- Expected: No errors, all 4 packages restored

**5. Expected Breaking Changes**

**✅ None anticipated**

The assessment detected:
- 0 binary incompatible APIs
- 0 source incompatible APIs
- 0 behavioral changes
- 689 compatible APIs analyzed

**General .NET 9 → .NET 10 Considerations**:
- Monitor for runtime behavioral differences (unlikely but possible)
- No known breaking changes specific to this codebase
- All used APIs are stable across versions

**6. Code Modifications**

**Expected Changes**: None

**Areas to Review** (post-build, if errors occur):
- Configuration loading (Microsoft.Extensions.Configuration)
- JSON serialization/deserialization (Newtonsoft.Json)
- Supabase client initialization and API calls
- File system operations (FileSystemWatcher, File I/O)

**If Build Errors Occur**:
- Check compiler warnings for obsolete API usage
- Review error messages for specific API changes
- Consult [.NET 10.0 breaking changes](https://learn.microsoft.com/dotnet/core/compatibility/10.0) documentation

**7. Build Solution**
- Run: `dotnet build`
- Expected: Build succeeds with 0 errors
- Target: 0 warnings (current build should be clean)

**8. Testing Strategy**

**Unit Tests**: None present in solution (no test project detected)

**Manual Validation Required**:

✅ **Smoke Test Checklist**:
- [ ] Application starts without exceptions
- [ ] Configuration loads from appsettings.json
- [ ] Supabase client initializes successfully
- [ ] JSON file reading/parsing works (results.json)
- [ ] File watcher initializes correctly
- [ ] Data mapping functions operate correctly
- [ ] Console output displays as expected

**Integration Test** (if Supabase environment available):
- [ ] Connect to Supabase database
- [ ] Perform upsert operation
- [ ] Verify data persisted correctly
- [ ] Test batch upload functionality
- [ ] Validate file watching triggers correctly

**Performance Validation**:
- Monitor application startup time (should be similar to .NET 9.0)
- Check memory usage during file watching
- Verify no performance degradation in JSON processing

**9. Validation Checklist**

Project-Level Success Criteria:
- [x] TargetFramework updated to net10.0
- [ ] `dotnet restore` completes without errors
- [ ] `dotnet build` completes with 0 errors
- [ ] `dotnet build` completes with 0 warnings (stretch goal)
- [ ] Application runs without runtime exceptions
- [ ] Supabase connectivity works
- [ ] JSON file processing works
- [ ] File monitoring functionality works
- [ ] No performance degradation observed
- [ ] No new warnings introduced

#### Notes

**Advantages of .NET 10.0 LTS**:
- Long-term support (3 years from release)
- Performance improvements over .NET 9.0
- Latest security patches and runtime optimizations
- Foundation for future feature development

**Post-Upgrade Opportunities** (optional enhancements, not required):
- Consider migrating from Newtonsoft.Json to System.Text.Json for better performance
- Evaluate newer Supabase client versions if available
- Leverage new .NET 10 language features (C# 13) if beneficial

---

## Package Update Reference

### Summary

**Total Packages**: 4  
**Packages Requiring Updates**: 0  
**Packages Remaining Unchanged**: 4

All packages are already compatible with .NET 10.0 with their current versions. No package updates are required for this migration.

### Package Compatibility Matrix

| Package | Current Version | Target Version | Status | Reason |
|---------|----------------|----------------|---------|---------|
| Microsoft.Extensions.Configuration | 10.0.3 | 10.0.3 | ✅ No change | Version 10.x explicitly supports .NET 10.0 |
| Microsoft.Extensions.Configuration.Json | 10.0.3 | 10.0.3 | ✅ No change | Version 10.x explicitly supports .NET 10.0 |
| Newtonsoft.Json | 13.0.4 | 13.0.4 | ✅ No change | Multi-framework package, netstandard2.0 compatible with .NET 10.0 |
| Supabase | 1.1.1 | 1.1.1 | ✅ No change | .NET Standard 2.0 library, forward compatible with .NET 10.0 |

### Package Update Details

**Microsoft.Extensions.Configuration (10.0.3)**
- **Projects**: LiveResultsUploader.csproj
- **Current**: 10.0.3
- **Target**: 10.0.3 (unchanged)
- **Update Reason**: Already version-aligned with .NET 10.0
- **Breaking Changes**: None
- **Notes**: Part of Microsoft.Extensions 10.0 suite, explicitly targets .NET 10.0

**Microsoft.Extensions.Configuration.Json (10.0.3)**
- **Projects**: LiveResultsUploader.csproj
- **Current**: 10.0.3
- **Target**: 10.0.3 (unchanged)
- **Update Reason**: Already version-aligned with .NET 10.0
- **Breaking Changes**: None
- **Notes**: Companion package to Microsoft.Extensions.Configuration

**Newtonsoft.Json (13.0.4)**
- **Projects**: LiveResultsUploader.csproj
- **Current**: 13.0.4
- **Target**: 13.0.4 (unchanged)
- **Update Reason**: Multi-targeting package supports .NET 10.0
- **Breaking Changes**: None
- **Notes**: Targets netstandard2.0 which is compatible with .NET 10.0
- **Optional Future Enhancement**: Consider System.Text.Json for better performance (not required for this upgrade)

**Supabase (1.1.1)**
- **Projects**: LiveResultsUploader.csproj
- **Current**: 1.1.1
- **Target**: 1.1.1 (unchanged)
- **Update Reason**: .NET Standard 2.0 library, compatible with .NET 10.0
- **Breaking Changes**: None
- **Notes**: Community package for Supabase integration, forward compatible

---

## Breaking Changes Catalog

### Overview

**Total Breaking Changes Detected**: 0

The assessment analyzed 689 APIs used in the codebase and found:
- 🔴 **Binary Incompatible**: 0
- 🟡 **Source Incompatible**: 0
- 🔵 **Behavioral Changes**: 0
- ✅ **Compatible**: 689

### Framework Breaking Changes (.NET 9 → .NET 10)

**Status**: ✅ **No breaking changes detected in used APIs**

The LiveResultsUploader codebase uses stable APIs that have no known breaking changes between .NET 9.0 and .NET 10.0.

**APIs Analyzed**:
- System.IO namespace (File, FileSystemWatcher, Directory)
- System.Threading namespace (Task, CancellationToken, Timer)
- System.Collections.Generic
- System.Linq
- Microsoft.Extensions.Configuration
- Newtonsoft.Json

**General .NET 10 Breaking Changes to Be Aware Of**:

While none affect this codebase, be aware that .NET 10 includes changes in:
- ASP.NET Core (not used in this console app)
- Serialization behaviors (using Newtonsoft.Json, not System.Text.Json)
- Cryptography APIs (not used)
- Networking stack (not directly used)

For comprehensive list: [.NET 10 Breaking Changes](https://learn.microsoft.com/dotnet/core/compatibility/10.0)

### Package Breaking Changes

#### Microsoft.Extensions.Configuration 10.0.3
**Status**: ✅ No breaking changes

Version 10.0.3 is explicitly designed for .NET 10.0. No API changes affecting this usage:
```csharp
_config = new ConfigurationBuilder()
    .SetBasePath(Directory.GetCurrentDirectory())
    .AddJsonFile("appsettings.json", optional: false)
    .Build();
```

#### Microsoft.Extensions.Configuration.Json 10.0.3
**Status**: ✅ No breaking changes

Companion package to Configuration, no breaking changes in JSON provider functionality.

#### Newtonsoft.Json 13.0.4
**Status**: ✅ No breaking changes

Usage in codebase:
```csharp
var emitResults = JsonConvert.DeserializeObject<List<EmitResult>>(json);
```

Newtonsoft.Json 13.0.4 is a mature, stable library with no breaking changes for .NET 10.0 compatibility.

#### Supabase 1.1.1
**Status**: ⚠️ Monitor (no known issues)

Community package, no breaking changes reported for .NET 10.0. The package targets .NET Standard 2.0 which is compatible.

**Usage patterns to validate**:
```csharp
_supabase = new Client(url, serviceRoleKey, options);
await _supabase.InitializeAsync();
var response = await _supabase.From<LiveResult>().Upsert(liveResult);
```

**Recommendation**: Test Supabase connectivity after upgrade to ensure runtime compatibility.

### Expected Code Modifications

**Required Changes**: None

**Recommended Verifications** (post-build):
1. ✅ Configuration loading behavior unchanged
2. ✅ JSON deserialization produces same results  
3. ✅ Supabase client initialization succeeds
4. ✅ File watching triggers correctly
5. ✅ Timer-based polling works as expected

### Behavioral Changes to Monitor

Even though no breaking changes were detected, monitor these areas for subtle behavioral differences:

**File I/O**:
- FileSystemWatcher reliability (implementation may vary)
- File.GetLastWriteTime precision
- Path handling edge cases

**Async/Await**:
- Task scheduling behavior (minor runtime differences possible)
- Exception propagation (should be identical)

**JSON Serialization**:
- Newtonsoft.Json behavior should be identical
- Date/time format handling unchanged

**Configuration**:
- JSON file loading and parsing unchanged
- Configuration binding behavior identical

### Obsolete API Usage

**Status**: ✅ No obsolete APIs detected

The assessment found no usage of APIs marked as obsolete in .NET 10.0.

### Migration Action Items

✅ **No migration actions required**

All APIs are forward-compatible. The upgrade can proceed without code changes.

---

## Testing & Validation Strategy

### Overview

Since the solution contains no automated test projects, testing will rely on manual validation and smoke testing of core functionality.

### Testing Levels

#### 1. Build Validation (Automated)

**Objective**: Verify solution compiles successfully on .NET 10.0

**Steps**:
1. Run `dotnet restore` - verify no package errors
2. Run `dotnet build` - verify 0 errors
3. Check for warnings - target 0 warnings

**Success Criteria**:
- ✅ All packages restore without errors
- ✅ Build completes with 0 errors
- ✅ No new warnings introduced

#### 2. Application Startup Test (Manual)

**Objective**: Verify application initializes without runtime errors

**Steps**:
1. Run `dotnet run` from project directory
2. Observe console output for initialization messages
3. Verify no unhandled exceptions

**Success Criteria**:
- ✅ Application starts successfully
- ✅ Configuration loads from appsettings.json
- ✅ No runtime exceptions during initialization

#### 3. Supabase Integration Test (Manual)

**Objective**: Verify database connectivity and operations

**Prerequisites**: 
- Valid Supabase URL and Service Role Key in appsettings.json
- Network connectivity to Supabase

**Steps**:
1. Initialize LiveResultsService
2. Call `InitializeAsync()` method
3. Verify "✅ Tilkoblet Supabase" message appears
4. Test upsert operation with sample data

**Success Criteria**:
- ✅ Supabase client initializes successfully
- ✅ Connection established to database
- ✅ Upsert operation completes without errors
- ✅ Data persisted correctly (verify in Supabase dashboard)

**Sample Test Code**:
```csharp
var service = new LiveResultsService();
await service.InitializeAsync();

var testResult = new EmitResult 
{
    Ecard = "TEST123",
    FirstName = "Test",
    LastName = "User",
    Class = "TestClass",
    TimeSeconds = 600,
    Status = "OK"
};

var uploaded = await service.UpsertResultAsync(testResult);
// Verify uploaded != null
```

#### 4. JSON Processing Test (Manual)

**Objective**: Verify JSON file reading and deserialization

**Prerequisites**: Create test results.json file

**Steps**:
1. Create sample results.json with test data
2. Call `UploadAllResultsAsync()`
3. Verify JSON parsing succeeds
4. Check console output for processing messages

**Success Criteria**:
- ✅ JSON file reads successfully
- ✅ Deserialization to `List<EmitResult>` succeeds
- ✅ Record count matches file content
- ✅ No parsing errors

#### 5. File Watching Test (Manual)

**Objective**: Verify FileSystemWatcher functionality

**Prerequisites**: results.json file exists

**Steps**:
1. Start file watching: `await service.StartWatchingResultsFileAsync()`
2. Observe initial upload message
3. Modify results.json file
4. Wait for watch interval (default 5 seconds)
5. Verify file change detected and upload triggered

**Success Criteria**:
- ✅ Initial upload executes
- ✅ Timer starts successfully
- ✅ File modifications detected
- ✅ Automatic re-upload triggered
- ✅ "🔔 Fil oppdatert" message appears

#### 6. Smoke Test Checklist

**Core Functionality Validation**:

- [ ] **Configuration**
  - [ ] appsettings.json loads successfully
  - [ ] Configuration values accessible
  - [ ] Missing config throws appropriate error

- [ ] **Supabase Operations**
  - [ ] Client initialization succeeds
  - [ ] Single upsert works
  - [ ] Batch upsert works
  - [ ] Error messages display correctly

- [ ] **JSON Operations**
  - [ ] File reading works
  - [ ] Deserialization succeeds
  - [ ] Empty file handled gracefully
  - [ ] Missing file handled gracefully

- [ ] **File Monitoring**
  - [ ] FileSystemWatcher initializes
  - [ ] Timer-based polling works
  - [ ] File modification detection works
  - [ ] Last processed time tracking works

- [ ] **Console Output**
  - [ ] Success messages (✅) display correctly
  - [ ] Error messages (❌) display correctly
  - [ ] Warning messages (⚠️) display correctly
  - [ ] Status information readable

#### 7. Performance Validation

**Objective**: Ensure no performance regression

**Comparison Points** (informal, if .NET 9.0 baseline available):
- Application startup time
- JSON parsing speed for large files
- Supabase operation latency
- Memory usage during file watching

**Expected Result**: Performance should be equal or better on .NET 10.0 due to runtime optimizations.

**No formal benchmarks required** - subjective observation sufficient for this console application.

#### 8. Regression Testing

**Areas to Monitor**:

**Configuration System**:
- Verify all appsettings.json keys read correctly
- Check default value fallbacks work
- Ensure nested configuration sections parse correctly

**Error Handling**:
- Invalid JSON handling
- Missing configuration handling
- Supabase connection failures
- File not found scenarios

**Data Mapping**:
- EmitResult → LiveResult conversion accuracy
- SplitTime collection mapping
- Nullable field handling
- DateTime UTC conversion

### Testing Timeline

**Phase 1: Build Validation** (immediate)
- Execute after framework update
- Blocks all subsequent testing

**Phase 2: Core Functionality** (after successful build)
- Application startup
- Configuration loading
- Basic initialization

**Phase 3: Integration Testing** (after core functionality)
- Supabase connectivity
- Database operations
- File operations

**Phase 4: End-to-End Validation** (final)
- Complete workflow test
- File watching to database upload
- Error scenarios

### Test Data Requirements

**Minimal Test Data**:
```json
[
  {
    "Ecard": "12345",
    "Ecard2": null,
    "FirstName": "Test",
    "LastName": "Runner",
    "Class": "H21",
    "Course": "Course A",
    "TimeSeconds": 1200,
    "Status": "OK",
    "StatusMessage": "Finished",
    "Points": 100,
    "TeamId": null,
    "TeamName": null,
    "SplitTimes": [
      {
        "ControlCode": "101",
        "PunchTime": "2024-01-15T10:30:00",
        "SplitSeconds": 300,
        "CumulativeSeconds": 300,
        "Position": 1,
        "Behind": 0
      }
    ]
  }
]
```

Save as `results.json` for testing.

### Validation Success Criteria

**Upgrade Validation Complete When**:
- ✅ Build succeeds with 0 errors
- ✅ Application runs without crashes
- ✅ All smoke test checklist items pass
- ✅ Supabase integration confirmed working
- ✅ File watching functionality validated
- ✅ No performance degradation observed
- ✅ Error handling behaves as expected

---

## Complexity & Effort Assessment

### Per-Project Complexity

| Project | Complexity | Dependencies | Risk | Estimated Effort |
|---------|-----------|--------------|------|------------------|
| LiveResultsUploader.csproj | 🟢 Low | 0 project deps, 4 packages | 🟢 Low | Minimal |

**Complexity Rating Justification**:
- **Low Complexity**: 
  - Small codebase (490 LOC)
  - No inter-project dependencies
  - All packages compatible
  - No breaking API changes
  - Straightforward console application

### Phase Complexity Assessment

**Phase 1: Atomic Framework Update**
- **Complexity**: 🟢 Low
- **Dependencies**: None (single project)
- **Effort**: Minimal - single file edit, restore, build

**Phase 2: Validation**
- **Complexity**: 🟢 Low  
- **Dependencies**: Phase 1 completion
- **Effort**: Minimal - smoke test key functionality

### Resource Requirements

**Skills Needed**:
- Basic .NET project file editing knowledge
- Understanding of NuGet package restoration
- Ability to run console applications for testing

**Parallel Capacity**: N/A - single project executes serially

**Tools Required**:
- .NET 10.0 SDK (must be installed)
- Text editor or IDE (Visual Studio, VS Code, Rider, etc.)
- Command line or terminal access

**Time Characteristics**:
- **Relative Complexity**: Very Low
- Project file edit, restore, and build should complete quickly
- Validation testing depends on Supabase setup and test data availability

**Note**: No specific time estimates provided - actual duration depends on environment, network speed for package restore, and testing thoroughness.

---

## Risk Management

### Risk Assessment

**Overall Risk Level**: 🟢 **Low**

This upgrade presents minimal risk due to:
- Single project (no coordination failures possible)
- Small codebase (490 LOC - easy to troubleshoot)
- All packages compatible (no dependency conflicts)
- No API breaking changes (code modifications unlikely)
- No security vulnerabilities (no urgent fixes required)

### High-Risk Changes

**None identified**

No high-risk changes are present in this upgrade. The assessment detected zero API incompatibilities and all packages are confirmed compatible.

### Risk Catalog

| Component | Risk Level | Description | Mitigation |
|-----------|-----------|-------------|------------|
| LiveResultsUploader.csproj | 🟢 Low | Framework update only, no package changes | Test Supabase connectivity after upgrade |
| NuGet Packages | 🟢 Low | All packages already compatible | Verify during restore step |
| API Usage | 🟢 Low | No breaking changes detected | Build will catch any missed incompatibilities |
| Functionality | 🟢 Low | Simple console app, well-defined behavior | Manual smoke test of key features |

### Security Vulnerabilities

**Status**: ✅ None detected

The assessment found no security vulnerabilities in the current package versions.

### Contingency Plans

**If Build Fails**:
- Review build errors for unexpected API changes
- Check .NET 10.0 SDK is installed correctly
- Verify package restore completed successfully
- Consult .NET 10.0 breaking changes documentation

**If Supabase Connection Fails**:
- Verify Supabase package (1.1.1) is compatible with .NET 10.0 runtime
- Check configuration loading (Microsoft.Extensions.Configuration packages)
- Test with minimal reproduction case

**If JSON Processing Issues Occur**:
- Verify Newtonsoft.Json (13.0.4) behavior on .NET 10.0
- Consider migration to System.Text.Json if needed (optional enhancement)

**Rollback Plan**:
- Revert `<TargetFramework>net10.0</TargetFramework>` back to `net9.0`
- Rebuild solution
- No package downgrades needed (versions unchanged)

---

## Source Control Strategy

### Overview

**Repository Status**: No Git repository detected

This upgrade will be performed directly on the local file system without version control integration.

### Recommended Approach (if Git is initialized)

If you decide to initialize Git for this upgrade, the following strategy is recommended:

#### Branching Strategy

**Branch Structure**:
- **Main Branch**: `main` or `master` (current stable code)
- **Upgrade Branch**: `upgrade/dotnet-10` (all upgrade changes)

**Workflow**:
1. Ensure main branch is clean (no pending changes)
2. Create upgrade branch: `git checkout -b upgrade/dotnet-10`
3. Perform all upgrade changes on upgrade branch
4. Test and validate thoroughly
5. Merge to main after validation complete

#### Commit Strategy

**Recommended Commits**:

Given the simplicity of this upgrade (single file change), use a **single commit approach**:

```bash
git add LiveResultsUploader.csproj
git commit -m "Upgrade to .NET 10.0 LTS

- Updated TargetFramework from net9.0 to net10.0
- All packages confirmed compatible (no version changes)
- Build and validation tests passed
- No breaking changes detected"
```

**Alternative: Granular Commits** (if preferred):
1. `chore: update target framework to .NET 10.0`
2. `test: validate build and functionality on .NET 10.0`
3. `docs: update readme with .NET 10.0 requirement` (if documentation needs updating)

**Commit Message Format**:
```
<type>: <short description>

<optional detailed description>
<optional breaking change notes>
```

Types: `feat`, `fix`, `chore`, `docs`, `test`, `refactor`

#### Review and Merge Process

**Pre-Merge Checklist**:
- [ ] Build succeeds on upgrade branch
- [ ] All manual tests pass
- [ ] No new warnings introduced
- [ ] Supabase integration validated
- [ ] File watching functionality verified
- [ ] README updated with .NET 10.0 requirement (if applicable)

**Merge Strategy**:
```bash
# Option 1: Merge commit (preserves upgrade branch history)
git checkout main
git merge upgrade/dotnet-10 --no-ff -m "Merge .NET 10.0 upgrade"

# Option 2: Squash merge (single clean commit on main)
git checkout main
git merge --squash upgrade/dotnet-10
git commit -m "Upgrade to .NET 10.0 LTS"

# Option 3: Rebase (linear history)
git checkout upgrade/dotnet-10
git rebase main
git checkout main
git merge upgrade/dotnet-10 --ff-only
```

**Recommended**: Merge commit (Option 1) to preserve upgrade history for future reference.

#### Backup Strategy (Without Git)

**Manual Backup Approach**:

Since no Git repository exists, create manual backups:

1. **Before Starting Upgrade**:
   ```powershell
   # Create backup directory
   $backupPath = "C:\Diverse\csharp-integration-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
   Copy-Item -Path "C:\Diverse\csharp-integration" -Destination $backupPath -Recurse
   ```

2. **Backup Critical Files**:
   - LiveResultsUploader.csproj (only file being modified)
   - appsettings.json (configuration, unchanged but critical)

3. **Backup Location**: 
   - `C:\Diverse\csharp-integration-backup-[timestamp]\`

4. **Rollback Procedure**:
   - Copy backed-up `LiveResultsUploader.csproj` back to project directory
   - Run `dotnet restore` and `dotnet build`

#### Change Tracking

**Changes to Track**:

| File | Change Type | Description |
|------|-------------|-------------|
| LiveResultsUploader.csproj | Modified | TargetFramework property updated |
| bin/ | Generated | New build artifacts for .NET 10.0 |
| obj/ | Generated | New intermediate files for .NET 10.0 |

**Files NOT Changed**:
- All .cs source files
- appsettings.json
- Package versions in .csproj
- Solution file (if exists)

#### Post-Upgrade Documentation

**Update Documentation** (if applicable):

**README.md updates**:
```markdown
## Requirements

- .NET 10.0 SDK or later
- Supabase account (for live results upload)

## Installation

1. Install .NET 10.0 SDK from https://dotnet.microsoft.com/download/dotnet/10.0
2. Clone repository
3. Run `dotnet restore`
4. Configure appsettings.json with your Supabase credentials
5. Run `dotnet build`
```

**CHANGELOG.md entry** (if maintained):
```markdown
## [Unreleased]

### Changed
- Upgraded to .NET 10.0 LTS (from .NET 9.0)
- Verified all package compatibility with .NET 10.0
```

#### Continuous Integration Considerations

**If using CI/CD** (GitHub Actions, Azure DevOps, etc.), update:

**Build Pipeline**:
```yaml
# Example GitHub Actions
- name: Setup .NET
  uses: actions/setup-dotnet@v4
  with:
    dotnet-version: '10.0.x'  # Update from 9.0.x
```

**Docker Images** (if applicable):
```dockerfile
FROM mcr.microsoft.com/dotnet/runtime:10.0  # Update from 9.0
FROM mcr.microsoft.com/dotnet/sdk:10.0     # Update from 9.0
```

### All-At-Once Strategy Source Control Guidance

**Single Atomic Commit Approach**:

Since this is an All-At-Once upgrade with one project and one file change, the entire upgrade fits naturally into a single atomic commit:

**Advantages**:
- Simple rollback (one commit to revert)
- Clear upgrade boundary
- Easy to understand in history
- Matches atomic nature of upgrade

**Commit Example**:
```bash
git add .
git commit -m "refactor: upgrade to .NET 10.0 LTS

All-At-Once upgrade strategy:
- Updated LiveResultsUploader.csproj TargetFramework to net10.0
- Verified all 4 packages compatible (no updates needed)
- Validated build and core functionality
- No breaking changes detected (689 APIs analyzed)

Risk: Low
Testing: Manual smoke tests passed
Rollback: Revert this commit"
```

**No Branch Protection Needed**: Low-risk single-file change doesn't require PR approval workflow, but recommended if working in team environment.

---

## Success Criteria

### Overall Success Criteria

The .NET 10.0 upgrade is considered successful when all technical, quality, and process criteria are met.

### Technical Criteria

#### Build Success
- ✅ All projects build without errors
  - `dotnet restore` completes successfully
  - `dotnet build` exits with code 0
  - No dependency resolution errors
- ✅ All projects build without warnings
  - Stretch goal: 0 warnings (same as pre-upgrade)
  - No new compiler warnings introduced
- ✅ All packages restore successfully
  - All 4 packages download and restore
  - No package compatibility errors
  - No dependency conflicts

#### Framework Migration
- ✅ All projects target net10.0
  - LiveResultsUploader.csproj TargetFramework updated
  - No projects remaining on net9.0
- ✅ All packages compatible with .NET 10.0
  - Microsoft.Extensions.Configuration 10.0.3 ✅
  - Microsoft.Extensions.Configuration.Json 10.0.3 ✅
  - Newtonsoft.Json 13.0.4 ✅
  - Supabase 1.1.1 ✅

#### Runtime Success
- ✅ Application runs without exceptions
  - Starts successfully
  - No unhandled exceptions during initialization
  - No runtime errors in core functionality
- ✅ All core features functional
  - Configuration loading works
  - Supabase connectivity works
  - JSON processing works
  - File watching works
- ✅ No security vulnerabilities
  - No new vulnerabilities introduced (none existed pre-upgrade)
  - All packages free from known CVEs

### Quality Criteria

#### Code Quality
- ✅ Code quality maintained or improved
  - No degradation in code organization
  - No introduction of code smells
  - Maintain existing nullable reference type usage
- ✅ No functionality regression
  - All existing features work as before
  - Error handling unchanged
  - Console output formatting unchanged
- ✅ Documentation updated (if applicable)
  - README reflects .NET 10.0 requirement
  - Setup instructions accurate
  - Deployment documentation current

#### Testing Quality
- ✅ Manual smoke tests pass
  - All smoke test checklist items validated ✅
  - Supabase integration confirmed ✅
  - File operations verified ✅
- ✅ No performance degradation
  - Startup time acceptable
  - JSON processing speed maintained
  - Memory usage normal
  - File watching responsive

#### Configuration Quality
- ✅ Configuration loading works
  - appsettings.json reads correctly
  - All configuration keys accessible
  - Default values work correctly
  - Missing config errors appropriately

### Process Criteria

#### Migration Strategy Followed
- ✅ All-At-Once strategy executed correctly
  - Single atomic upgrade operation performed ✅
  - TargetFramework updated in one pass ✅
  - Build validation performed ✅
  - Testing completed after upgrade ✅

#### All-At-Once Strategy Principles Applied
- ✅ Atomic operation maintained
  - No intermediate framework states
  - Single coordinated update
  - All changes applied together
- ✅ No multi-targeting complexity
  - Clean net10.0 target
  - No conditional compilation needed
- ✅ Unified upgrade approach
  - All components migrated simultaneously
  - No staggered rollout

#### Validation Process
- ✅ Assessment completed
  - Solution analyzed ✅
  - Compatibility verified ✅
  - Risks identified ✅
- ✅ Plan created and followed
  - Migration plan documented ✅
  - Steps executed in order
  - Validation checkpoints met
- ✅ Testing performed
  - Build validation ✅
  - Functional testing ✅
  - Integration testing ✅

### Rollback Criteria

**Upgrade should be rolled back if**:

❌ **Build Failures**:
- Project fails to build on .NET 10.0
- Unresolvable dependency conflicts
- Critical compilation errors

❌ **Runtime Failures**:
- Application crashes on startup
- Supabase integration broken
- Data corruption or loss
- Unhandled exceptions in core features

❌ **Performance Issues**:
- Significant performance degradation (>20% slower)
- Memory leaks introduced
- Unacceptable latency increases

❌ **Functionality Loss**:
- Critical features stop working
- Configuration loading fails
- File watching broken
- Data mapping errors

**Rollback Procedure**:
1. Revert `LiveResultsUploader.csproj` to net9.0
2. Run `dotnet restore`
3. Run `dotnet build`
4. Verify application works on .NET 9.0
5. Investigate and plan remediation

### Completion Checklist

**Before declaring upgrade complete, verify**:

- [ ] ✅ .NET 10.0 SDK installed and verified
- [ ] ✅ LiveResultsUploader.csproj TargetFramework set to net10.0
- [ ] ✅ `dotnet restore` succeeds
- [ ] ✅ `dotnet build` succeeds with 0 errors
- [ ] ✅ No new warnings introduced
- [ ] ✅ Application starts without exceptions
- [ ] ✅ Configuration loads from appsettings.json
- [ ] ✅ Supabase client initializes successfully
- [ ] ✅ Supabase upsert operation works
- [ ] ✅ JSON file reading and parsing works
- [ ] ✅ File watching functionality works
- [ ] ✅ Timer-based polling works
- [ ] ✅ Console output displays correctly
- [ ] ✅ No performance degradation observed
- [ ] ✅ Error handling works as expected
- [ ] ✅ All smoke tests passed
- [ ] ✅ Documentation updated (if applicable)
- [ ] ✅ Backup created (if no Git)
- [ ] ✅ Changes committed (if using Git)

### Sign-Off

**Upgrade Complete When**:
- All technical criteria met ✅
- All quality criteria met ✅
- All process criteria met ✅
- All checklist items completed ✅
- No rollback criteria triggered ✅

**Next Steps After Upgrade**:
1. Monitor application in production (if deployed)
2. Watch for any unexpected behavior
3. Consider optional enhancements (System.Text.Json migration, etc.)
4. Leverage .NET 10 features for future development
5. Plan for future .NET 11 upgrade (when released)

**LTS Benefits Realized**:
- ✅ 3 years of support from Microsoft
- ✅ Latest performance optimizations
- ✅ Security patches and updates
- ✅ Foundation for modern C# features
- ✅ Compatibility with latest tooling
