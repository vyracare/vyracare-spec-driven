param([System.Management.Automation.PSCredential] $Credential)

$ErrorActionPreference = 'Stop'
if (-not $Credential) {
    $Credential = Get-Credential -Message 'Informe a conta de teste do ambiente de desenvolvimento.'
}
if (-not $Credential) { throw 'Autenticacao cancelada.' }

Add-Type -AssemblyName System.Net.Http
$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$client = [System.Net.Http.HttpClient]::new($handler)
$client.Timeout = [TimeSpan]::FromSeconds(30)
$loginResponse = $null
try {
    $payload = @{
        email = $Credential.UserName
        password = $Credential.GetNetworkCredential().Password
    } | ConvertTo-Json -Compress
    $content = [System.Net.Http.StringContent]::new($payload, [Text.Encoding]::UTF8, 'application/json')
    try {
        $loginResponse = $client.PostAsync('https://axswteu0u1.execute-api.us-east-1.amazonaws.com/api/auth/login', $content).GetAwaiter().GetResult()
    } finally { $content.Dispose(); $payload = $null }
    Write-Output "Login: HTTP $([int]$loginResponse.StatusCode)"
    if (-not $loginResponse.IsSuccessStatusCode) { throw 'Login falhou; verifique a conta de teste e o ambiente.' }
    $login = $loginResponse.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($login.token)) { throw 'A resposta de login nao contem token.' }
    $client.DefaultRequestHeaders.Authorization = [System.Net.Http.Headers.AuthenticationHeaderValue]::new('Bearer', $login.token)
    $login = $null
    $checks = @(
        @{ Name = 'Atendimentos'; Url = 'https://b7bbqimau6.execute-api.us-east-1.amazonaws.com/api/appointments' },
        @{ Name = 'Clientes'; Url = 'https://028k6c7rpb.execute-api.us-east-1.amazonaws.com/api/client/patients' },
        @{ Name = 'Financeiro'; Url = 'https://mspd7uj8ne.execute-api.us-east-1.amazonaws.com/api/finance/entries' }
    )
    $failed = $false
    foreach ($check in $checks) {
        try {
            $response = $client.GetAsync($check.Url).GetAwaiter().GetResult()
            try {
                Write-Output "$($check.Name): HTTP $([int]$response.StatusCode)"
                if (-not $response.IsSuccessStatusCode) { $failed = $true }
            } finally { $response.Dispose() }
        } catch {
            Write-Output "$($check.Name): falha de conexao"
            $failed = $true
        }
    }
    if ($failed) { throw 'Uma ou mais verificacoes falharam. Confira as permissoes da conta e as respostas HTTP.' }
} finally {
    if ($loginResponse) { $loginResponse.Dispose() }
    $client.DefaultRequestHeaders.Authorization = $null
    $client.Dispose()
    $handler.Dispose()
    $Credential = $null
}
