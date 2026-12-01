$ErrorActionPreference = 'Stop'

$reportDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourcePath = Join-Path $reportDir 'MethodSpecification.html'
$outputPath = Join-Path $reportDir 'MethodSpecification.docx'
$raw = Get-Content -LiteralPath $sourcePath -Raw -Encoding UTF8
$sections = [regex]::Matches($raw, '(?s)<section class="page(?: last)?">(.*?)</section>')
if ($sections.Count -ne 8) {
    throw "Expected 8 content sections, found $($sections.Count)."
}

function Convert-ToXmlText([string] $value) {
    $decoded = [System.Net.WebUtility]::HtmlDecode($value)
    return [System.Security.SecurityElement]::Escape($decoded)
}

function New-Run([string] $text, [bool] $emphasized) {
    if ([string]::IsNullOrEmpty($text)) { return '' }
    $safe = Convert-ToXmlText $text
    if ($emphasized) {
        return '<w:r><w:rPr><w:rStyle w:val="MethodName"/></w:rPr><w:t xml:space="preserve">' + $safe + '</w:t></w:r>'
    }
    return '<w:r><w:t xml:space="preserve">' + $safe + '</w:t></w:r>'
}

function Convert-InlineHtml([string] $html) {
    $builder = [System.Text.StringBuilder]::new()
    $parts = [regex]::Split($html, '(?s)(<span class="name">.*?</span>)')
    foreach ($part in $parts) {
        if ([string]::IsNullOrWhiteSpace($part)) { continue }
        if ($part -match '(?s)^<span class="name">(.*?)</span>$') {
            $text = [regex]::Replace($Matches[1], '<[^>]+>', '')
            [void]$builder.Append((New-Run $text $true))
        }
        else {
            $text = [regex]::Replace($part, '<[^>]+>', '')
            if (-not [string]::IsNullOrEmpty($text)) {
                [void]$builder.Append((New-Run $text $false))
            }
        }
    }
    return $builder.ToString()
}

function New-Paragraph([string] $style, [string] $innerHtml) {
    $runs = Convert-InlineHtml $innerHtml
    return '<w:p><w:pPr><w:pStyle w:val="' + $style + '"/></w:pPr>' + $runs + '</w:p>'
}

$body = [System.Text.StringBuilder]::new()
$pageIndex = 0
foreach ($section in $sections) {
    $pageIndex++
    $blocks = [regex]::Matches(
        $section.Groups[1].Value,
        '(?s)<(h1|h2|p)(?:\s+class="([^"]*)")?[^>]*>(.*?)</\1>'
    )
    foreach ($block in $blocks) {
        $tag = $block.Groups[1].Value
        $className = $block.Groups[2].Value
        $inner = $block.Groups[3].Value
        if ($tag -eq 'h1') {
            [void]$body.Append((New-Paragraph 'Title' $inner))
        }
        elseif ($tag -eq 'h2') {
            [void]$body.Append((New-Paragraph 'Heading1' $inner))
        }
        elseif ($className -eq 'meta') {
            [void]$body.Append((New-Paragraph 'Meta' $inner))
        }
        else {
            [void]$body.Append((New-Paragraph 'Normal' $inner))
        }
    }
    if ($pageIndex -lt $sections.Count) {
        [void]$body.Append('<w:p><w:r><w:br w:type="page"/></w:r></w:p>')
    }
}

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>$($body.ToString())
    <w:sectPr>
      <w:footerReference w:type="default" r:id="rId2"/>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="850" w:right="900" w:bottom="850" w:left="900" w:header="425" w:footer="425" w:gutter="0"/>
      <w:cols w:space="425"/>
      <w:docGrid w:linePitch="312"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

$stylesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault><w:rPr><w:rFonts w:ascii="Cambria" w:hAnsi="Cambria" w:eastAsia="Cambria"/><w:sz w:val="21"/><w:lang w:val="vi-VN"/></w:rPr></w:rPrDefault>
    <w:pPrDefault><w:pPr><w:spacing w:after="90" w:line="276" w:lineRule="auto"/><w:jc w:val="both"/></w:pPr></w:pPrDefault>
  </w:docDefaults>
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>
  <w:style w:type="paragraph" w:styleId="Title">
    <w:name w:val="Title"/><w:basedOn w:val="Normal"/>
    <w:pPr><w:spacing w:after="150" w:line="276" w:lineRule="auto"/><w:keepNext/></w:pPr>
    <w:rPr><w:b/><w:color w:val="123B66"/><w:sz w:val="36"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading1">
    <w:name w:val="heading 1"/><w:basedOn w:val="Normal"/>
    <w:pPr><w:spacing w:before="120" w:after="60" w:line="276" w:lineRule="auto"/><w:keepNext/></w:pPr>
    <w:rPr><w:b/><w:color w:val="174A7E"/><w:sz w:val="24"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Meta">
    <w:name w:val="Meta"/><w:basedOn w:val="Normal"/>
    <w:pPr><w:spacing w:after="120" w:line="264" w:lineRule="auto"/></w:pPr>
    <w:rPr><w:color w:val="536579"/><w:i/><w:sz w:val="19"/></w:rPr>
  </w:style>
  <w:style w:type="character" w:styleId="MethodName">
    <w:name w:val="Method name"/><w:rPr><w:b/><w:color w:val="123B66"/></w:rPr>
  </w:style>
</w:styles>
'@

$footerXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p><w:pPr><w:jc w:val="center"/></w:pPr>
    <w:r><w:rPr><w:color w:val="64748B"/><w:sz w:val="18"/></w:rPr><w:t>Đặc tả phương thức backend CineTicket · </w:t></w:r>
    <w:r><w:rPr><w:color w:val="64748B"/><w:sz w:val="18"/></w:rPr><w:fldChar w:fldCharType="begin"/></w:r>
    <w:r><w:instrText xml:space="preserve"> PAGE </w:instrText></w:r>
    <w:r><w:rPr><w:color w:val="64748B"/><w:sz w:val="18"/></w:rPr><w:fldChar w:fldCharType="separate"/></w:r>
    <w:r><w:rPr><w:color w:val="64748B"/><w:sz w:val="18"/></w:rPr><w:t>1</w:t></w:r>
    <w:r><w:rPr><w:color w:val="64748B"/><w:sz w:val="18"/></w:rPr><w:fldChar w:fldCharType="end"/></w:r>
  </w:p>
</w:ftr>
'@

$rootRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
'@
$documentRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>
</Relationships>
'@
$contentTypes = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
  <Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>
</Types>
'@

$stagePath = Join-Path $reportDir ('.method-spec-stage-' + [Guid]::NewGuid().ToString('N'))
$utf8 = [System.Text.UTF8Encoding]::new($false)
try {
    [void][IO.Directory]::CreateDirectory((Join-Path $stagePath '_rels'))
    [void][IO.Directory]::CreateDirectory((Join-Path $stagePath 'word'))
    [void][IO.Directory]::CreateDirectory((Join-Path $stagePath 'word\_rels'))
    [IO.File]::WriteAllText((Join-Path $stagePath '[Content_Types].xml'), $contentTypes, $utf8)
    [IO.File]::WriteAllText((Join-Path $stagePath '_rels\.rels'), $rootRels, $utf8)
    [IO.File]::WriteAllText((Join-Path $stagePath 'word\document.xml'), $documentXml, $utf8)
    [IO.File]::WriteAllText((Join-Path $stagePath 'word\styles.xml'), $stylesXml, $utf8)
    [IO.File]::WriteAllText((Join-Path $stagePath 'word\footer1.xml'), $footerXml, $utf8)
    [IO.File]::WriteAllText((Join-Path $stagePath 'word\_rels\document.xml.rels'), $documentRels, $utf8)

    if (Test-Path -LiteralPath $outputPath) { Remove-Item -LiteralPath $outputPath -Force }
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::Open(
        $outputPath,
        [System.IO.Compression.ZipArchiveMode]::Create
    )
    try {
        Get-ChildItem -LiteralPath $stagePath -File -Recurse | ForEach-Object {
            $relativePath = $_.FullName.Substring($stagePath.Length + 1).Replace('\', '/')
            $entry = $archive.CreateEntry(
                $relativePath,
                [System.IO.Compression.CompressionLevel]::Optimal
            )
            $sourceStream = [IO.File]::OpenRead($_.FullName)
            $entryStream = $entry.Open()
            try {
                $sourceStream.CopyTo($entryStream)
            }
            finally {
                $entryStream.Dispose()
                $sourceStream.Dispose()
            }
        }
    }
    finally {
        $archive.Dispose()
    }
}
finally {
    if (Test-Path -LiteralPath $stagePath) { Remove-Item -LiteralPath $stagePath -Recurse -Force }
}

Write-Output "Created $outputPath with $($sections.Count) explicitly separated sections."
