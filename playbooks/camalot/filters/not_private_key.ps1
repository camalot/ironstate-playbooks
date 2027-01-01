#! /usr/bin/env pwsh
param($Value, [object[]] $ArgValues)
if ($null -eq $Value) { return $null }


function Test-NotPrivateKeyString {
  param($Value)
  if ($null -eq $Value) { return $null }
  $FirstLines = $Value -split "`n" | ForEach-Object { $_.Trim() }
  $ContainsPrivateKeyIndicators = $FirstLines -match 'PRIVATE KEY'
  # if $FirstLines is a Single Line, $FirstLines may be a string, and not an array, so we need to handle that case
  if ($FirstLines -is [string]) {
    $IsMultiLine = $false
  } else {
    $IsMultiLine = $FirstLines.Count -gt 1
  }
  $IsPrivateKey = $ContainsPrivateKeyIndicators -or $IsMultiLine
  return -not $IsPrivateKey
}


if ($Value -is [string] -and (Test-Path $Value)) {
  $IsNotHidden = -not ((Get-Item $Value -Force).Attributes -band [System.IO.FileAttributes]::Hidden)
  # check if file contains private key indicators or is multi-line
  # we should only need to read the first few lines to determine if it's a private key
  $FirstLines = Get-Content $Value -TotalCount 5
  # trim any leading or trailing whitespace from the lines
  $FirstLines = $FirstLines | ForEach-Object { $_.Trim() }

  $IsNotPrivateKey = Test-NotPrivateKeyString -Value ($FirstLines -join "`n")
  return $IsNotHidden -and $IsNotPrivateKey
}

# Value is not a file, at least one that exists.
# In this case, we treat the value as a string and check if it contains private key indicators or is multi-line.
if ($Value -is [string]) {
  return Test-NotPrivateKeyString -Value $Value
}

# If the value is not a string or a file, we cannot determine if it's a private key
return $false
