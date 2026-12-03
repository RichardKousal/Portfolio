# Notifikace Windows (toast). Windows PowerShell 5.1: powershell.exe -File toast.ps1 "titulek" "text"
# Soubor je schválně jen v ASCII, český text chodí v argumentech.
param([string]$Titulek, [string]$Text)
[void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
[void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
$appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
$esc = { param($s) [Security.SecurityElement]::Escape($s) }
$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$xml.LoadXml("<toast scenario=`"reminder`"><visual><binding template=`"ToastGeneric`"><text>$(& $esc $Titulek)</text><text>$(& $esc $Text)</text><text placement=`"attribution`">Portfolio - vydani clanku</text></binding></visual><actions><action content=`"OK`" activationType=`"system`" arguments=`"dismiss`"/></actions></toast>")
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
