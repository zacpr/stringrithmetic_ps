# Stringrithmetic

A silly PowerShell module that performs arithmetic on English number words.

## Usage

Import the module:

```powershell
Import-Module ./Stringrithmetic.psm1
```

Perform math:

```powershell
Invoke-StringMath -Expression "twenty plus five"
# Output: twenty-five
```

Supported operations:
- `plus`, `add`
- `minus`, `subtract`
- `times`, `multiplied by`
- `divided by`

## Why?

Because sometimes strings just want to be numbers.
