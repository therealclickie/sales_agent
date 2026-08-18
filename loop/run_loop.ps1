# run_loop.ps1 - sales-copilot agentic review loop (PowerShell 5.1 compatible)
# Cycle: GLM audits repo vs SPEC + latest findings, commits fixes ->
#        Fable 5 reviews diff vs SPEC/checklist, tests workflow, writes findings report ->
#        repeat until VERDICT: APPROVED or MaxIterations reached.
#
# Usage (from repo root, after Unblock-File .\loop\run_loop.ps1):
#   .\loop\run_loop.ps1 -FireworksKey fw_xxxxx [-MaxIterations 4]
#
# Rules baked in from previous loops:
#   - ErrorActionPreference stays Continue (git writes info to stderr)
#   - internal logging only: never launch this with an outer redirect
#   - env isolation per session via Clear-ModelEnv
#   - builder auths to Fireworks via custom header + dummy ANTHROPIC_API_KEY
#   - reviewer pins claude-fable-5 explicitly on the command line

param(
    [Parameter(Mandatory=$true)][string]$FireworksKey,
    [int]$MaxIterations = 4
)

[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()

$ErrorActionPreference = "Continue"
$LoopDir  = $PSScriptRoot
$RepoRoot = Split-Path -Parent $LoopDir
$LogFile  = Join-Path $LoopDir "loop.log"
Set-Location $RepoRoot

function Log {
    param([string]$Msg)
    $line = ("{0}  {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Msg)
    Add-Content -Path $LogFile -Value $line
    Write-Host $line
}

function Git-Safe {
    param([string[]]$GitArgs)
    $tmp = [IO.Path]::GetTempFileName()
    & git @GitArgs 2>$tmp
    if (Test-Path $tmp) {
        Get-Content $tmp | ForEach-Object { if ($_) { Log ("git: " + $_) } }
        Remove-Item $tmp -ErrorAction SilentlyContinue
    }
}

function Clear-ModelEnv {
    $vars = @(
        "ANTHROPIC_API_KEY",
        "ANTHROPIC_BASE_URL",
        "ANTHROPIC_CUSTOM_HEADERS",
        "ANTHROPIC_MODEL",
        "ANTHROPIC_DEFAULT_FABLE_MODEL",
        "ANTHROPIC_DEFAULT_OPUS_MODEL",
        "ANTHROPIC_DEFAULT_SONNET_MODEL",
        "ANTHROPIC_DEFAULT_HAIKU_MODEL",
        "CLAUDE_CODE_SUBAGENT_MODEL",
        "CLAUDE_CODE_MAX_CONTEXT_TOKENS"
    )
    foreach ($v in $vars) { Remove-Item ("Env:" + $v) -ErrorAction SilentlyContinue }
}

function Set-BuilderEnv {
    Clear-ModelEnv
    $env:ANTHROPIC_BASE_URL             = "https://api.fireworks.ai/inference"
    $env:ANTHROPIC_CUSTOM_HEADERS       = ("x-fireworks-api-key: " + $FireworksKey)
    $env:ANTHROPIC_API_KEY              = "FIREWORKS"
    $env:ANTHROPIC_MODEL                = "glm-fast-latest[1m]"
    $env:ANTHROPIC_DEFAULT_FABLE_MODEL  = "glm-fast-latest[1m]"
    $env:ANTHROPIC_DEFAULT_OPUS_MODEL   = "glm-fast-latest[1m]"
    $env:ANTHROPIC_DEFAULT_SONNET_MODEL = "glm-fast-latest[1m]"
    $env:ANTHROPIC_DEFAULT_HAIKU_MODEL  = "deepseek-v4-flash"
    $env:CLAUDE_CODE_SUBAGENT_MODEL     = "deepseek-v4-flash"
}

function Set-ReviewerEnv {
    Clear-ModelEnv
    $env:ANTHROPIC_MODEL = "claude-fable-5"
}

function Invoke-BuilderAgent {
    param([string]$PromptFile, [string]$OutFile, [string]$Extra)
    $prompt = Get-Content -Path $PromptFile -Raw
    if ($Extra) { $prompt = ($prompt + "`n`n" + $Extra) }
    $prompt | claude --dangerously-skip-permissions -p | Out-File -FilePath $OutFile -Encoding utf8
}

function Invoke-ReviewerAgent {
    param([string]$PromptFile, [string]$OutFile, [string]$Extra)
    $prompt = Get-Content -Path $PromptFile -Raw
    if ($Extra) { $prompt = ($prompt + "`n`n" + $Extra) }
    $prompt | claude --dangerously-skip-permissions --model claude-fable-5 -p | Out-File -FilePath $OutFile -Encoding utf8
}

Log "=== Loop start ==="
Log ("MaxIterations: " + $MaxIterations)
Git-Safe @("add","-A")
Git-Safe @("commit","-m","loop: pre-loop snapshot","--allow-empty")

$approved = $false
$lastIteration = 0

for ($i = 1; $i -le $MaxIterations; $i++) {
    if ($approved) { break }
    $lastIteration = $i

    # ---- BUILDER LEG ----
    Log ("--- Iteration " + $i + " : BUILDER (GLM) ---")
    $findings = Get-ChildItem -Path (Join-Path $LoopDir "findings-*.md") -ErrorAction SilentlyContinue |
                Sort-Object Name | Select-Object -Last 1
    if ($findings) {
        $extra = ("A reviewer findings report exists at loop/" + $findings.Name +
                  ". Address EVERY finding in it: fix it, or rebut it in loop/builder-response-" + $i +
                  ".md with concrete reasoning. Then re-audit the repo against SPEC.md as instructed above.")
    }
    else {
        $extra = ("No findings report exists yet. This is the initial audit: review the entire repo " +
                  "against SPEC.md and review/checklist.md and make all required changes.")
    }
    Set-BuilderEnv
    $builderOut = Join-Path $LoopDir ("builder-" + $i + ".out")
    Invoke-BuilderAgent -PromptFile (Join-Path $LoopDir "builder_prompt.md") -OutFile $builderOut -Extra $extra
    Git-Safe @("add","-A")
    Git-Safe @("commit","-m",("loop: builder iteration " + $i))

    # ---- REVIEWER LEG ----
    Log ("--- Iteration " + $i + " : REVIEWER (Fable 5) ---")
    Set-ReviewerEnv
    $rextra = ("Write your report to loop/findings-" + $i + ".md. " +
               "The first line of that file must be exactly VERDICT: APPROVED or VERDICT: CHANGES_REQUIRED.")
    $reviewerOut = Join-Path $LoopDir ("reviewer-" + $i + ".out")
    Invoke-ReviewerAgent -PromptFile (Join-Path $LoopDir "reviewer_prompt.md") -OutFile $reviewerOut -Extra $rextra
    Git-Safe @("add","-A")
    Git-Safe @("commit","-m",("loop: reviewer iteration " + $i))

    # ---- VERDICT ----
    $report = Join-Path $LoopDir ("findings-" + $i + ".md")
    if (Test-Path $report) {
        $verdict = Get-Content -Path $report -TotalCount 1
        Log ("Verdict: " + $verdict)
        if ($verdict -match "APPROVED") { $approved = $true }
    }
    else {
        Log ("WARNING: reviewer produced no findings-" + $i + ".md; continuing.")
    }
}

Clear-ModelEnv
if ($approved) {
    Log ("=== LOOP COMPLETE: APPROVED at iteration " + $lastIteration + " ===")
}
else {
    Log "=== LOOP ENDED: MaxIterations reached without approval. Read the latest findings file. ==="
}
