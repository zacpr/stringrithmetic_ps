# Dictionaries for number mapping
$Script:NumberMap = @{
    "zero" = 0; "one" = 1; "two" = 2; "three" = 3; "four" = 4; "five" = 5;
    "six" = 6; "seven" = 7; "eight" = 8; "nine" = 9; "ten" = 10;
    "eleven" = 11; "twelve" = 12; "thirteen" = 13; "fourteen" = 14;
    "fifteen" = 15; "sixteen" = 16; "seventeen" = 17; "eighteen" = 18; "nineteen" = 19;
    "twenty" = 20; "thirty" = 30; "forty" = 40; "fifty" = 50;
    "sixty" = 60; "seventy" = 70; "eighty" = 80; "ninety" = 90
}

$Script:Multipliers = @{
    "hundred" = 100
    "thousand" = 1000
    "million"  = 1000000
    "billion"  = 1000000000
}

function Convert-WordToInt {
    param([string]$InputString)

    # Normalize: lowercase, remove commas/hyphens for parsing
    $cleanStr = $InputString.ToLower().Replace("-", " ").Replace(",", "")
    $words = $cleanStr -split "\s+" | Where-Object { $_ -ne "" -and $_ -ne "and" }

    $total = 0
    $currentChunk = 0

    foreach ($word in $words) {
        if ($Script:NumberMap.ContainsKey($word)) {
            $currentChunk += $Script:NumberMap[$word]
        }
        elseif ($word -eq "hundred") {
            $currentChunk *= 100
        }
        elseif ($Script:Multipliers.ContainsKey($word)) {
            $mult = $Script:Multipliers[$word]
            $total += ($currentChunk * $mult)
            $currentChunk = 0
        }
        else {
            Write-Warning "Unknown number word: '$word'. Skipping."
        }
    }
    
    return $total + $currentChunk
}

function Convert-IntToWord {
    param([long]$Number)

    if ($Number -eq 0) { return "zero" }
    
    if ($Number -lt 0) {
        return "negative " + (Convert-IntToWord ([Math]::Abs($Number)))
    }

    $words = ""

    # Define maps inside or script scope. 
    # To be safe, we'll redefine them or use script scope if they were constant.
    # But defining here is fine.
    $tensMap = @{ 2="twenty"; 3="thirty"; 4="forty"; 5="fifty"; 6="sixty"; 7="seventy"; 8="eighty"; 9="ninety" }
    $teensMap = @{ 0="ten"; 1="eleven"; 2="twelve"; 3="thirteen"; 4="fourteen"; 5="fifteen"; 6="sixteen"; 7="seventeen"; 8="eighteen"; 9="nineteen" }
    $onesMap = @{ 1="one"; 2="two"; 3="three"; 4="four"; 5="five"; 6="six"; 7="seven"; 8="eight"; 9="nine" }

    function Get-ChunkText($n) {
        $str = ""
        
        # Hundreds
        if ($n -ge 100) {
            $h = [Math]::Floor($n / 100)
            $str += $onesMap[[int]$h] + " hundred"
            $n = $n % 100
            if ($n -gt 0) { $str += " " }
        }

        # Tens/Ones
        if ($n -ge 20) {
            $t = [Math]::Floor($n / 10)
            $str += $tensMap[[int]$t]
            $n = $n % 10
            if ($n -gt 0) { $str += "-" + $onesMap[[int]$n] }
        }
        elseif ($n -ge 10) {
            $str += $teensMap[[int]($n - 10)]
        }
        elseif ($n -gt 0) {
            $str += $onesMap[[int]$n]
        }
        
        return $str
    }

    # Billions
    if ($Number -ge 1000000000) {
        $b = [Math]::Floor($Number / 1000000000)
        $words += (Get-ChunkText $b) + " billion"
        $Number = $Number % 1000000000
        if ($Number -gt 0) { $words += " " }
    }

    # Millions
    if ($Number -ge 1000000) {
        $m = [Math]::Floor($Number / 1000000)
        $words += (Get-ChunkText $m) + " million"
        $Number = $Number % 1000000
        if ($Number -gt 0) { $words += " " }
    }

    # Thousands
    if ($Number -ge 1000) {
        $k = [Math]::Floor($Number / 1000)
        $words += (Get-ChunkText $k) + " thousand"
        $Number = $Number % 1000
        if ($Number -gt 0) { $words += " " }
    }

    # Remainder
    if ($Number -gt 0) {
        $words += (Get-ChunkText $Number)
    }

    return $words.Trim()
}

function Invoke-StringMath {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Expression
    )

    $cleanExp = $Expression.ToLower()
    
    $op = ""
    $splitToken = ""
    
    # Order matters: check longer phrases first to avoid partial matches
    if ($cleanExp -match " multiplied by ") { $op = "*"; $splitToken = " multiplied by " }
    elseif ($cleanExp -match " divided by ") { $op = "/"; $splitToken = " divided by " }
    elseif ($cleanExp -match " plus ") { $op = "+"; $splitToken = " plus " }
    elseif ($cleanExp -match " add ") { $op = "+"; $splitToken = " add " }
    elseif ($cleanExp -match " minus ") { $op = "-"; $splitToken = " minus " }
    elseif ($cleanExp -match " subtract ") { $op = "-"; $splitToken = " subtract " }
    elseif ($cleanExp -match " times ") { $op = "*"; $splitToken = " times " }
    
    if ($op -eq "") {
        Write-Error "Could not identify operation in '$Expression'."
        return
    }

    $parts = $cleanExp -split $splitToken
    if ($parts.Count -lt 2) {
        Write-Error "Could not parse two operands from '$Expression'."
        return
    }

    $num1 = Convert-WordToInt $parts[0]
    $num2 = Convert-WordToInt $parts[1]
    
    $result = 0
    switch ($op) {
        "+" { $result = $num1 + $num2 }
        "-" { $result = $num1 - $num2 }
        "*" { $result = $num1 * $num2 }
        "/" { $result = $num1 / $num2 }
    }
    
    if ($op -eq "/" -and $result -is [double]) {
        $result = [Math]::Round($result)
    }

    return Convert-IntToWord ([long]$result)
}

Export-ModuleMember -Function Invoke-StringMath, Convert-WordToInt, Convert-IntToWord