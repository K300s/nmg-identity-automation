# NMG Identity Automation

PowerShell tooling for identity lifecycle management, built for
Northstar Medical Group.

## The Problem

Northstar didn't have a way to tell when someone's account was still active after they left. 
Offboarding depended on one person in HR who emailed IT every time someone quit or got let go. 
When she retired, those emails just stopped, and nobody caught it for 102 days.

When someone finally checked, they compared AD against payroll by hand. 
It took 11 hours over 4 days and found 23 accounts that should've been shut off. 
But that method could only find people payroll knew about. 
It missed anyone whose leaving was never recorded, contractors who were never on payroll, and service accounts that aren't people at all.

## The Approach

Instead of comparing AD against payroll, this tool asks the domain controller when each account last logged in. 
That date doesn't care if HR filed the paperwork or if someone's name is spelled differently in two systems. 
If nobody's used the account, it shows.

## Before you start

- Windows Server with the ActiveDirectory PowerShell module

      Import-Module ActiveDirectory

- Rights to modify user objects in the domain
- An authorising ticket number, in the form NMG-0000
- A Disabled Users OU at the root of the domain
- A writable reports folder. Create it if it does not exist:

      New-Item -Path "C:\Reports\Offboarding" -ItemType Directory -Force

- Run every command from the repository folder. Copy commands starting from `.\`

      cd C:\nmg-identity-automation

## Tools

### Find-StaleAccounts.ps1

Identifies enabled accounts that have not authenticated within a given
number of days, including accounts that have never authenticated.
Exports a timestamped CSV plus a summary recording the exact query used.

    .\Scripts\Find-StaleAccounts.ps1
    .\Scripts\Find-StaleAccounts.ps1 -Days 30
    .\Scripts\Find-StaleAccounts.ps1 -Days 180 -IncludeDisabled

| Parameter | Type | Default | Description |
|---|---|---|---|
| `-Days` | int | 90 | Days without authentication before an account is considered stale |
| `-ReportPath` | string | C:\Reports | Where reports are written |
| `-IncludeDisabled` | switch | off | Include disabled accounts in results |

**Output:** a timestamped CSV of findings, and a summary file recording
the question that produced them so the report can be reproduced.


### Offboard-NMGUser.ps1

Performs all five steps of SOP-IAM-001 against a single account.
Documents the account and its group memberships, verifies that
record on disk, disables the account, stamps the authorising
ticket, removes all group memberships, and moves the account to
the Disabled Users OU.

    .\Scripts\Offboard-NMGUser.ps1 -Username "jdoe" -Ticket "NMG-0214" -WhatIf
    .\Scripts\Offboard-NMGUser.ps1 -Username "jdoe" -Ticket "NMG-0214"

| Parameter | Type | Default | Description |
|---|---|---|---|
| `-Username` | string | required | SamAccountName of the account to offboard |
| `-Ticket` | string | required | Authorising ticket, in the form NMG-0000 |
| `-ReportPath` | string | C:\Reports\Offboarding | Where evidence files are written |
| `-LogPath` | string | C:\nmg-identity-automation\Logs | Where the run transcript is written |
| `-WhatIf` | switch | off | Runs every check and changes nothing |

**Output:** two timestamped CSV files per account recording what
it was and what it could reach, plus a transcript of the run.

### Get-NMGOffboardingStatus.ps1

Reports how many accounts have been offboarded and quarantined,
how many are offboarded but not yet moved, and how many are still
waiting.
