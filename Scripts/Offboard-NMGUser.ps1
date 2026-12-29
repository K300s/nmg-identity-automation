<#
.SYNOPSIS
    Performs a complete offboarding of a single Active Directory
    account, per SOP-IAM-001.

.DESCRIPTION
    Runs all five steps. Documents the account and its group
    memberships, verifies that record on disk, disables the
    account, stamps the authorising ticket, removes all group
    memberships, and moves the account to the Disabled Users OU.

.PARAMETER Username
    The SamAccountName of the account to offboard. Mandatory.

.PARAMETER Ticket
    The authorising ticket, in the form NMG-0000. Mandatory.

.EXAMPLE
    .\Scripts\Offboard-NMGUser.ps1 -Username "jdoe" -Ticket "NMG-0214" -WhatIf
    Runs every check and reports what it would do, changing
    nothing. Do this first, every time.

.NOTES
    Author  : Kevin Cajero
    Created : 12/25/2026
    Implements all five steps of SOP-IAM-001.
#>