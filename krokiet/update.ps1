Import-Module Chocolatey-AU

$releases = 'https://api.github.com/repos/qarmin/czkawka/releases/latest'

function global:au_SearchReplace {
    @{
        ".\tools\chocolateyinstall.ps1" = @{
            "(^[$]url64\s*=\s*)('.*')" = "`$1'$( $Latest.URL64 )'"           #1
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$( $Latest.Checksum64 )'"      #2
        }
    }
}

function global:au_GetLatest {
    $AllProtocols = [System.Net.SecurityProtocolType]'Tls11,Tls12'
    [System.Net.ServicePointManager]::SecurityProtocol = $AllProtocols

    $download_page = Invoke-WebRequest -Uri $releases -UseBasicParsing

    $file    = 'windows_krokiet_on_windows_skia_opengl\.exe$'
    $release = $download_page.Content | ConvertFrom-Json
    $url     = ($release.assets | Where-Object browser_download_url -Match $file).browser_download_url
    if (!$url) { throw "No file matching $file in release $($release.tag_name)" }

    return @{
        URL64   = $url
        Version = $release.tag_name
    }
}

Update-Package -ChecksumFor 64
