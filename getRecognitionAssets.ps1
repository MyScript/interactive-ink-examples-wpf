Set-PSDebug -Trace 1
$shell_app=new-object -com shell.application
$destination = $shell_app.namespace("$PSScriptRoot")

$baseUrl = "https://download.myscript.com/iink/recognitionAssets_iink_4.5"
$zipNames = @(
  "myscript-iink-recognition-math.zip",
  "myscript-iink-recognition-math2.zip",
  "myscript-iink-recognition-diagram.zip",
  "myscript-iink-recognition-raw-content.zip",
  "myscript-iink-recognition-raw-content2.zip",
  "myscript-iink-recognition-text-en_US.zip",
  "myscript-iink-handwriting-recognition.zip"
)
$zipDir = "$PSScriptRoot\tmp-assets\zips"
New-Item -ItemType Directory -Force $zipDir | Out-Null

$firstUnzip = -not (Test-Path "$PSScriptRoot\recognition-assets")

foreach ($zipName in $zipNames) {
  $url = "$baseUrl/$zipName"
  $file = "$zipDir\$zipName"

  $previousTimestamp = if (Test-Path $file) { (Get-Item $file).LastWriteTimeUtc } else { $null }
  # curl -z: download only if newer than the local copy
  # curl -R: keep the server's date upon download
  curl.exe --silent --show-error --fail --location --remove-on-error -R -z $file -o $file $url

  if ($firstUnzip -or (Get-Item $file).LastWriteTimeUtc -ne $previousTimestamp) {
    $destination.CopyHere($shell_app.namespace($file).items(), 16)
  }
}
