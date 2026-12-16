<#
.SYNOPSIS
  Read-only authenticated smoke for the Vyracare Finance API in Dev.

.DESCRIPTION
  Prompts for one to three authorized Dev test accounts and issues only login
  plus GET requests. Passwords, tokens, claims, and finance response bodies
  are kept in memory and are never printed or written to files.

  Environment URLs are fixed to Dev. This does not validate CORS, Android
  WebView, write operations, or isolation against known marker records.
#>
$ErrorActionPreference = 'Stop'
$authBaseUrl = 'https://axswteu0u1.execute-api.us-east-1.amazonaws.com/api/auth'
$financeBaseUrl = 'https://mspd7uj8ne.execute-api.us-east-1.amazonaws.com/api/finance'
$readPaths = @('/entries', '/invoices', '/dashboard/summary')

if ($PSVersionTable.PSVersion.Major -lt 5) {
    throw 'Windows PowerShell 5.1 or PowerShell 7+ is required.'
}
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch { }

function Invoke-DevRequest {
    param(
        [Parameter(Mandatory = $true)][string] $Uri,
        [Parameter(Mandatory = $true)][ValidateSet('GET', 'POST')][string] $Method,
        [hashtable] $Headers,
        [string] $Body
    )
    $request = @{
        Uri = $Uri
        Method = $Method
        UseBasicParsing = $true
        ErrorAction = 'Stop'
    }
    if ($null -ne $Headers) { $request.Headers = $Headers }
    if ($Method -eq 'POST') {
        $request.ContentType = 'application/json'
        $request.Body = $Body
    }
    try {
        $response = Invoke-WebRequest @request
        return [pscustomobject]@{
            StatusCode = [int]$response.StatusCode
            Content = [string]$response.Content
        }
    } catch {
        $webResponse = $_.Exception.Response
        if ($null -eq $webResponse) {
            return [pscustomobject]@{ StatusCode = 0; Content = '' }
        }
        $statusCode = 0
        try { $statusCode = [int]$webResponse.StatusCode } catch { }
        $content = ''
        try {
            $reader = New-Object IO.StreamReader($webResponse.GetResponseStream())
            $content = $reader.ReadToEnd()
            $reader.Dispose()
        } catch { }
        return [pscustomobject]@{
            StatusCode = $statusCode
            Content = $content
        }
    }
}

function Get-JwtClaims {
    param([Parameter(Mandatory = $true)][string] $Token)
    $parts = $Token.Split('.')
    if ($parts.Length -lt 2) { throw 'Invalid JWT format.' }
    $payload = $parts[1].Replace('-', '+').Replace('_', '/')
    switch ($payload.Length % 4) {
        0 { }
        2 { $payload += '==' }
        3 { $payload += '=' }
        default { throw 'Invalid JWT payload.' }
    }
    $bytes = [Convert]::FromBase64String($payload)
    $json = [Text.Encoding]::UTF8.GetString($bytes)
    return ConvertFrom-Json -InputObject $json
}

function Get-FinanceAccessExpectation {
    param([Parameter(Mandatory = $true)] $Claims)
    $tenantRole = [string]$Claims.tenant_role
    $accessLevel = [string]$Claims.access_level
    $jobRole = [string]$Claims.job_role
    $tenantAdministratorRoles = @('Owner', 'Administrator', 'Proprietario', 'Administrador')
    $readAccessLevels = @('Administrador', 'Gestor')
    $mayRead = ($tenantAdministratorRoles -contains $tenantRole) -or
        ($readAccessLevels -contains $accessLevel) -or
        [string]::Equals($jobRole, 'Financeiro', [StringComparison]::OrdinalIgnoreCase)
    $hasTenantContext = -not [string]::IsNullOrWhiteSpace([string]$Claims.tenant_id) -and
        -not [string]::IsNullOrWhiteSpace([string]$Claims.membership_id) -and
        -not [string]::IsNullOrWhiteSpace($tenantRole)
    return [pscustomobject]@{
        MayRead = [bool]$mayRead
        HasTenantContext = [bool]$hasTenantContext
        TenantId = [string]$Claims.tenant_id
    }
}

function Get-ResponseIds {
    param([Parameter(Mandatory = $true)][string] $Json)
    $trimmed = $Json.TrimStart()
    if (-not $trimmed.StartsWith('[')) { throw 'Expected a JSON array.' }
    $items = @(ConvertFrom-Json -InputObject $Json)
    $ids = New-Object 'System.Collections.Generic.List[string]'
    foreach ($item in $items) {
        if ($null -ne $item -and -not [string]::IsNullOrWhiteSpace([string]$item.id)) {
            $ids.Add([string]$item.id)
        }
    }
    return ,$ids.ToArray()
}

function Convert-SecureStringToText {
    param([Parameter(Mandatory = $true)][Security.SecureString] $Value)
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Value)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    }
}

$countInput = Read-Host 'Number of authorized Dev test accounts to validate (1-3)'
$count = 0
if (-not [int]::TryParse($countInput, [ref]$count) -or $count -lt 1 -or $count -gt 3) {
    throw 'Enter a number from 1 to 3.'
}
$profiles = New-Object 'System.Collections.Generic.List[object]'
$allRequestsPassed = $true

for ($index = 1; $index -le $count; $index++) {
    Write-Host "Test identity $index/$count"
    $email = Read-Host 'Email for an authorized Dev test account'
    $securePassword = Read-Host 'Password for the authorized Dev test account' -AsSecureString
    if ([string]::IsNullOrWhiteSpace($email) -or $securePassword.Length -eq 0) {
        throw 'Email and password are required.'
    }

    $password = Convert-SecureStringToText -Value $securePassword
    $loginBody = $null
    $loginResponse = $null
    $token = $null
    try {
        $loginBody = @{ email = $email; password = $password } | ConvertTo-Json -Compress
        $loginResponse = Invoke-DevRequest -Uri "$authBaseUrl/login" -Method POST -Body $loginBody
        if ($loginResponse.StatusCode -ne 200) {
            Write-Host "Login: HTTP $($loginResponse.StatusCode) (FAIL)"
            $allRequestsPassed = $false
            continue
        }

        try {
            $loginResult = ConvertFrom-Json -InputObject $loginResponse.Content
            $token = [string]$loginResult.token
        } catch {
            Write-Host 'Login: HTTP 200 but response format was invalid (FAIL).'
            $allRequestsPassed = $false
            continue
        }
        $loginResponse.Content = ''
        if ([string]::IsNullOrWhiteSpace($token)) {
            Write-Host 'Login: HTTP 200 but no token was returned (FAIL).'
            $allRequestsPassed = $false
            continue
        }

        try {
            $claims = Get-JwtClaims -Token $token
            $access = Get-FinanceAccessExpectation -Claims $claims
        } catch {
            Write-Host 'Login: token claims could not be inspected (FAIL).'
            $allRequestsPassed = $false
            continue
        }
        $expectedStatus = if ($access.MayRead -and $access.HasTenantContext) { 200 } else { 403 }
        $headers = @{ Authorization = "Bearer $token" }
        $profile = [pscustomobject]@{
            TenantId = $access.TenantId
            EntriesIds = @()
            InvoiceIds = @()
        }

        foreach ($path in $readPaths) {
            $response = Invoke-DevRequest -Uri "$financeBaseUrl$path" -Method GET -Headers $headers
            try {
                $passed = $response.StatusCode -eq $expectedStatus
                $allRequestsPassed = $allRequestsPassed -and $passed
                $label = if ($passed) { 'PASS' } else { 'FAIL' }
                Write-Host "Identity $index GET $($path): HTTP $($response.StatusCode); expected $expectedStatus ($label)"
                if ($passed -and $response.StatusCode -eq 200 -and $path -ne '/dashboard/summary') {
                    try {
                        $ids = Get-ResponseIds -Json $response.Content
                        if ($path -eq '/entries') { $profile.EntriesIds = $ids }
                        else { $profile.InvoiceIds = $ids }
                        Write-Host "  JSON valid; records returned = $($ids.Count -gt 0)"
                    } catch {
                        Write-Host '  JSON response format invalid (FAIL).'
                        $allRequestsPassed = $false
                    }
                } elseif ($passed -and $response.StatusCode -eq 200) {
                    try {
                        $summaryJson = $response.Content.TrimStart()
                        if (-not $summaryJson.StartsWith('{')) { throw 'Expected a JSON object.' }
                        $null = ConvertFrom-Json -InputObject $response.Content
                        Write-Host '  JSON valid; response contents omitted.'
                    } catch {
                        Write-Host '  JSON response format invalid (FAIL).'
                        $allRequestsPassed = $false
                    }
                }
            } finally {
                $response.Content = ''
            }
        }
        $profiles.Add($profile)
        Write-Host "Identity $($index): login HTTP 200; Finance.Read expected = $(if ($expectedStatus -eq 200) { 'allow' } else { 'deny' }); tenant context present = $($access.HasTenantContext)"
    } finally {
        if ($null -ne $loginResponse) { $loginResponse.Content = '' }
        $password = $null
        $loginBody = $null
        $token = $null
        $securePassword.Dispose()
        $email = $null
    }
}

$distinctTenantPairs = New-Object 'System.Collections.Generic.List[object]'
for ($left = 0; $left -lt $profiles.Count; $left++) {
    for ($right = $left + 1; $right -lt $profiles.Count; $right++) {
        $first = $profiles[$left]
        $second = $profiles[$right]
        if (-not [string]::IsNullOrWhiteSpace($first.TenantId) -and
            -not [string]::IsNullOrWhiteSpace($second.TenantId) -and
            $first.TenantId -ne $second.TenantId) {
            $distinctTenantPairs.Add([pscustomobject]@{ First = $first; Second = $second })
        }
    }
}
if ($distinctTenantPairs.Count -eq 0) {
    Write-Host 'Cross-tenant check: inconclusive (no two identities from distinct tenants).'
} else {
    foreach ($pair in $distinctTenantPairs) {
        $first = $pair.First
        $second = $pair.Second
        foreach ($collection in @('Entries', 'Invoice')) {
            $firstIds = if ($collection -eq 'Entries') { $first.EntriesIds } else { $first.InvoiceIds }
            $secondIds = if ($collection -eq 'Entries') { $second.EntriesIds } else { $second.InvoiceIds }
            if ($firstIds.Count -eq 0 -or $secondIds.Count -eq 0) {
                Write-Host "Cross-tenant $($collection) check: inconclusive (one response had no records)."
                continue
            }
            $overlap = @($firstIds | Where-Object { $secondIds -contains $_ }).Count -gt 0
            if ($overlap) {
                Write-Host "Cross-tenant $($collection) check: FAIL (repeated IDs; IDs omitted)."
                $allRequestsPassed = $false
            } else {
                Write-Host "Cross-tenant $($collection) check: no repeated IDs in observed responses."
            }
        }
    }
}
$profiles.Clear()
if ($allRequestsPassed) {
    Write-Host 'Result: read-only smoke completed without status or JSON-format failures.'
} else {
    Write-Host 'Result: status or JSON-format failures occurred; review permissions without sharing tokens or response bodies.'
    exit 1
}
