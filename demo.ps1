Import-Module ./Stringrithmetic.psm1

Write-Host "--- Stringrithmetic Demo ---" -ForegroundColor Cyan

$examples = @(
    "four plus sixteen",
    "twenty-two minus ten",
    "three times seven",
    "one hundred divided by two",
    "one thousand two hundred thirty-four plus one",
    "ninety-nine plus one",
    "one million minus one"
)

foreach ($ex in $examples) {
    $result = Invoke-StringMath -Expression $ex
    Write-Host "Query: '$ex'"
    Write-Host "Result: $result"
    Write-Host "----------------"
}
