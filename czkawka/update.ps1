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

    $file    = 'windows_czkawka_gui_gtk_\d+\.zip$'
    $release = $download_page.Content | ConvertFrom-Json
    $url     = ($release.assets | Where-Object browser_download_url -Match $file).browser_download_url
    # Version 12 is the last one with the GTK app, so later releases won't have this file
    if (!$url) { return 'ignore' }

    return @{
        URL64   = $url
        Version = $release.tag_name
    }
}

Update-Package -ChecksumFor 64
