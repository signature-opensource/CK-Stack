#Requires -Version 5.1

<#
.SYNOPSIS
Adds the 'partial' modifiers that the immutable Poco generator of CK.Abstractions requires (error CS0260).

.DESCRIPTION
The generator of CK.Abstractions adds a member to every Poco interface in a second, generated declaration: the
declarations of a project must be 'partial', and so must the types that contain a nested Poco.

This script builds the solution or the project, inserts 'partial' before the type keyword of every declaration that a
CS0260 error reports, and builds again until no CS0260 remains: a project is compiled only once the projects it
references build, so the fixes come in rounds. The compiler decides what changes: only the reported declarations are
touched. The encoding (UTF-8, with or without a byte order mark) and the line endings of each file are kept.

It runs with Windows PowerShell 5.1 and with PowerShell 7 (Windows, Linux and macOS), and needs the .NET SDK of the
solution.

The exit code is 0 when the build succeeds at the end, 1 when other errors remain (they are listed), 2 when the
script can't do its job (no solution found, a file that is not UTF-8, a reported line that is not a declaration).

.PARAMETER Path
The solution (.slnx or .sln) or the project file to build. Defaults to the solution of the current folder, so that
"ckli exec" can run the script in every repository.

.PARAMETER SelfTest
Runs the tests of the script itself (the text edits, the error parsing, and the build of a temporary solution that
needs only the .NET SDK) and changes nothing else.

.EXAMPLE
pwsh -NoProfile -File Make-PocoPartial.ps1 MySolution.slnx

.EXAMPLE
powershell -NoProfile -ExecutionPolicy Bypass -File Make-PocoPartial.ps1 MySolution.slnx

.EXAMPLE
ckli exec pwsh -NoProfile -File <stack>/.PublicStack/Tools/Make-PocoPartial.ps1 --ckli-all --ckli-continue-on-error
#>
[CmdletBinding()]
param(
    [string] $Path,
    [switch] $SelfTest
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ErrorPattern = [regex]'(?m)^(?:\s*\d+>)?(?<file>[^\s(][^(\r\n]*?\.cs)\((?<line>\d+),(?<col>\d+)\): error CS0260:'
$StObjGenCs0535 = '\$StObjGen[\\/][^\r\n]*: error CS0535:'
$Keywords = 'interface', 'class', 'struct', 'record'
# Throws on invalid bytes: a file that is not UTF-8 is never rewritten.
$Utf8 = [System.Text.UTF8Encoding]::new( $false, $true )

function Get-WordBefore( [string] $Text, [int] $End ) {
    # The identifier-like word that ends before $End (whitespace skipped), and its start.
    $i = $End
    while( $i -gt 0 -and [char]::IsWhiteSpace( $Text[$i - 1] ) ) { $i-- }
    $j = $i
    while( $j -gt 0 -and ( [char]::IsLetterOrDigit( $Text[$j - 1] ) -or $Text[$j - 1] -eq '_' ) ) { $j-- }
    return @{ Word = $Text.Substring( $j, $i - $j ); Start = $j }
}

function Get-InsertionPoint( [string] $Text, [int] $Offset ) {
    # Where 'partial ' goes for the type whose name starts at $Offset, or -1 when the declaration is already partial.
    $k = Get-WordBefore $Text $Offset
    if( $k.Word -cnotin $Keywords ) { throw "Expected a type keyword before the name, found '$($k.Word)'." }
    if( $k.Word -cin 'class', 'struct' ) {
        $previous = Get-WordBefore $Text $k.Start
        if( $previous.Word -ceq 'record' ) { $k = $previous }
    }
    if( (Get-WordBefore $Text $k.Start).Word -ceq 'partial' ) { return -1 }
    return $k.Start
}

function Get-Cs0260( [string] $Output, [string] $Root ) {
    # The CS0260 locations of a build output: full path -> set of "line,column".
    $byFile = [hashtable]::new( [StringComparer]::Ordinal )
    foreach( $m in $ErrorPattern.Matches( $Output ) ) {
        $file = [System.IO.Path]::GetFullPath( [System.IO.Path]::Combine( $Root, $m.Groups['file'].Value ) )
        if( -not $byFile.ContainsKey( $file ) ) { $byFile[$file] = [System.Collections.Generic.HashSet[string]]::new() }
        [void]$byFile[$file].Add( "$($m.Groups['line'].Value),$($m.Groups['col'].Value)" )
    }
    return $byFile
}

function Update-File( [string] $File, $Positions ) {
    # Inserts 'partial' in the reported declarations of a file. Returns the number of declarations changed.
    $bytes = [System.IO.File]::ReadAllBytes( $File )
    $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    $skip = if( $bom ) { 3 } else { 0 }
    $text = $Utf8.GetString( $bytes, $skip, $bytes.Length - $skip )
    $lineStarts = [System.Collections.Generic.List[int]]::new()
    $lineStarts.Add( 0 )
    foreach( $m in [regex]::Matches( $text, "`n" ) ) { $lineStarts.Add( $m.Index + 1 ) }
    $points = [System.Collections.Generic.SortedSet[int]]::new()
    foreach( $p in $Positions ) {
        $line, $col = $p.Split( ',' ) | ForEach-Object { [int]$_ }
        $at = Get-InsertionPoint $text ( $lineStarts[$line - 1] + $col - 1 )
        if( $at -ge 0 ) { [void]$points.Add( $at ) }
    }
    if( $points.Count -eq 0 ) { return 0 }
    foreach( $at in $points.Reverse() ) { $text = $text.Insert( $at, 'partial ' ) }
    [System.IO.File]::WriteAllText( $File, $text, [System.Text.UTF8Encoding]::new( $bom ) )
    return $points.Count
}

function Invoke-Main( [string] $Target ) {
    # Builds and fixes until no CS0260 remains. Returns the exit code.
    $root = Split-Path $Target -Parent
    $total = 0
    $round = 0
    while( $true ) {
        $round++
        $output = & dotnet build $Target -nologo -tl:off -clp:NoSummary | Out-String
        $code = $LASTEXITCODE
        $found = Get-Cs0260 $output $root
        $changed = 0
        foreach( $file in $found.Keys | Sort-Object ) {
            $n = Update-File $file $found[$file]
            $shown = if( $file.StartsWith( $root ) ) { $file.Substring( $root.Length ).TrimStart( '\', '/' ) } else { $file }
            if( $n -gt 0 ) { Write-Host ( '{0,3} {1}' -f $n, $shown ) }
            $changed += $n
        }
        if( $changed -eq 0 ) { break }
        $total += $changed
        Write-Host "Round ${round}: $changed declarations made partial."
    }
    if( $code -eq 0 ) {
        Write-Host "Done: $total declarations made partial. The build succeeds."
        return 0
    }
    Write-Host "Done: $total declarations made partial. The build still fails:"
    Get-Errors $output | ForEach-Object { Write-Host "  $_" }
    if( $output -match ': error CS0234:' ) {
        Write-Host 'A CS0234 in a generated file: a Poco extends a Poco of a package that has not been rebuilt yet. Rebuild that package, then run this script again.'
    }
    if( $output -match $StObjGenCs0535 ) {
        Write-Host 'A CS0535 in $StObjGen: that code was generated by an older engine. Delete the $StObjGen folders and build again.'
    }
    return 1
}

function Get-Errors( [string] $Output ) {
    # The error lines of a build output, once each (MSBuild repeats them, with or without a node prefix).
    [regex]::Matches( $Output, '(?m)^(?:\s*\d+>)?(?<e>[^\r\n]*: error \w+:[^\r\n]*)' ) |
        ForEach-Object { $_.Groups['e'].Value.Trim() } | Sort-Object -Unique
}

function Assert( [bool] $Condition, [string] $What ) {
    if( -not $Condition ) { throw "Self-test failed: $What" }
}

function Invoke-SelfTest {
    $cases = @(
        @( 'public interface IFoo : IPoco', 'IFoo', 'public partial interface IFoo : IPoco' ),
        @( 'public static class Outer', 'Outer', 'public static partial class Outer' ),
        @( 'internal record struct R', 'R', 'internal partial record struct R' ),
        @( 'public record class C', 'C', 'public partial record class C' ),
        @( 'sealed record Rec', 'Rec', 'sealed partial record Rec' ),
        @( "public interface`r`n    IBar<out T> : IPoco", 'IBar', "public partial interface`r`n    IBar<out T> : IPoco" ),
        @( 'readonly ref struct S', 'S', 'readonly ref partial struct S' ) )
    foreach( $c in $cases ) {
        $at = Get-InsertionPoint $c[0] $c[0].IndexOf( $c[1] )
        Assert ( $c[0].Insert( $at, 'partial ' ) -ceq $c[2] ) "'$($c[0])' becomes '$($c[2])'"
    }
    Assert ( (Get-InsertionPoint 'public partial interface IFoo' 25) -eq -1 ) 'a partial declaration is kept'

    # The error lines of the console logger: with a node prefix, relative, Unix and Windows paths, other errors.
    $output = "Build FAILED.`n/r/T/A.cs(12,14): error CS0260: Missing partial [/r/T/T.csproj]`n  3>B.cs(1,2): error CS0260: x`n" +
              "C:\r\T\C D.cs(3,4): error CS0260: y`n/r/T/E.cs(5,6): error CS0101: z`n"
    $parsed = $ErrorPattern.Matches( $output ) | ForEach-Object { "$($_.Groups['file'].Value)|$($_.Groups['line'].Value)|$($_.Groups['col'].Value)" }
    Assert ( ($parsed -join ';') -ceq '/r/T/A.cs|12|14;B.cs|1|2;C:\r\T\C D.cs|3|4' ) 'the CS0260 lines are parsed'
    $twice = "  3>/r/T/E.cs(5,6): error CS0101: z [/r/T/T.csproj]`n/r/T/E.cs(5,6): error CS0101: z [/r/T/T.csproj]`nwarning CS0109: w`n"
    Assert ( (@(Get-Errors $twice) -join ';') -ceq '/r/T/E.cs(5,6): error CS0101: z [/r/T/T.csproj]' ) 'an error repeated by MSBuild is listed once'
    Assert ( 'C:\r\T\$StObjGen\G0.cs(892,83): error CS0535: x' -match $StObjGenCs0535 ) 'a CS0535 in $StObjGen is recognized'

    # A temporary solution, where a second 'partial' declaration stands for the generated one: App references Lib, so
    # App is compiled (and fixed) only once Lib builds. Lib's file has a byte order mark and CRLF, App's has neither.
    $dir = Join-Path ([System.IO.Path]::GetTempPath()) "Make-PocoPartial-$([guid]::NewGuid().ToString( 'N' ))"
    try {
        $major = ([version]((& dotnet --version) -replace '-.*$', '')).Major
        $project = "<Project Sdk=`"Microsoft.NET.Sdk`"><PropertyGroup><TargetFramework>net$major.0</TargetFramework></PropertyGroup>{0}</Project>"
        $null = New-Item -ItemType Directory "$dir/Lib", "$dir/App"
        $utf8Bom = [System.Text.UTF8Encoding]::new( $true )
        [System.IO.File]::WriteAllText( "$dir/Lib/Lib.csproj", ($project -f '') )
        [System.IO.File]::WriteAllText( "$dir/Lib/Pocos.cs", ( "namespace Lib`r`n{`r`n    public interface IFoo { }`r`n    public static class Outer`r`n    {`r`n" +
            "        public interface INested { }`r`n    }`r`n    internal record struct R( int A );`r`n}`r`n" ), $utf8Bom )
        [System.IO.File]::WriteAllText( "$dir/Lib/Generated.cs", "namespace Lib { partial interface IFoo { } static partial class Outer { partial interface INested { } } partial record struct R { } }`n" )
        [System.IO.File]::WriteAllText( "$dir/App/App.csproj", ($project -f '<ItemGroup><ProjectReference Include="../Lib/Lib.csproj" /></ItemGroup>') )
        [System.IO.File]::WriteAllText( "$dir/App/App.cs", "namespace App`n{`n    public interface IBar : Lib.IFoo { }`n}`n" )
        [System.IO.File]::WriteAllText( "$dir/App/Generated.cs", "namespace App { partial interface IBar { } }`n" )

        $code = Invoke-Main ( Join-Path $dir 'App/App.csproj' )

        Assert ( $code -eq 0 ) "the temporary solution builds (exit code $code)"
        $expectedLib = [byte[]](0xEF, 0xBB, 0xBF) + [System.Text.Encoding]::UTF8.GetBytes( "namespace Lib`r`n{`r`n    public partial interface IFoo { }`r`n" +
            "    public static partial class Outer`r`n    {`r`n        public partial interface INested { }`r`n    }`r`n" +
            "    internal partial record struct R( int A );`r`n}`r`n" )
        Assert ( [Convert]::ToBase64String( [byte[]]$expectedLib ) -ceq [Convert]::ToBase64String( [System.IO.File]::ReadAllBytes( "$dir/Lib/Pocos.cs" ) ) ) 'Lib/Pocos.cs keeps its byte order mark and CRLF'
        $expectedApp = [System.Text.Encoding]::UTF8.GetBytes( "namespace App`n{`n    public partial interface IBar : Lib.IFoo { }`n}`n" )
        Assert ( [Convert]::ToBase64String( $expectedApp ) -ceq [Convert]::ToBase64String( [System.IO.File]::ReadAllBytes( "$dir/App/App.cs" ) ) ) 'App/App.cs keeps LF and no byte order mark'
    }
    finally {
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host 'Self-test passed.'
}

try {
    if( $SelfTest ) {
        Invoke-SelfTest
        exit 0
    }
    if( -not $Path ) {
        # Windows matches '*.sln' with '.slnx' files too: the '.slnx' are looked for first.
        $solutions = @( Get-ChildItem -File -Filter '*.slnx' )
        if( $solutions.Count -eq 0 ) { $solutions = @( Get-ChildItem -File -Filter '*.sln' ) }
        if( $solutions.Count -ne 1 ) {
            Write-Host "$($solutions.Count) solutions in '$(Get-Location)': give the one to build with -Path."
            exit 2
        }
        $Path = $solutions[0].FullName
    }
    exit ( Invoke-Main (Resolve-Path -LiteralPath $Path).ProviderPath )
}
catch {
    Write-Host "Error: $_"
    exit 2
}
