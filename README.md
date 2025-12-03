# MarkItDown Batch Converter (Windows PowerShell)

Batch convert many file types to **Markdown** using **MarkItDown**, with optional **OCRmyPDF** preprocessing for scanned PDFs.

This script mirrors directory structure, converts supported files, and writes `.md` output into an `output/` folder.

## Project Structure

```
markitdown_batch_converter/
├─ input/                 # put files or folders here (default InputDir)
├─ output/                # generated .md files appear here (default OutputDir)
├─ ToMarkdown.ps1         # batch conversion script
├─ PROMPT_GUIDE.md        # reusable prompt for future enhancements
└─ .gitignore
```

Defaults:
- **InputDir:** `./input`
- **OutputDir:** `./output`

## Requirements

### Python packages
```powershell
python -m pip install "markitdown[all]"
python -m pip install ocrmypdf
```

### Ghostscript (required only if using `-OcrPdf`)
Install Ghostscript and ensure `gswin64c` is on PATH.

Verify:
```powershell
gswin64c --version
```

### Tesseract (optional — for OCR languages like Vietnamese)
Check available languages:
```powershell
tesseract --list-langs
```

If `vie` is missing, install Vietnamese language data (`vie.traineddata`) into your Tesseract `tessdata` folder.

## Usage

### Basic (defaults to `input/` → `output/`)
```powershell
.\ToMarkdown.ps1
```

### Recursive conversion
```powershell
.\ToMarkdown.ps1 -Recurse
```

### OCR PDFs (recommended: skip OCR when PDF already has text)
```powershell
.\ToMarkdown.ps1 -Recurse -OcrPdf -OcrLang "eng+vie" -OcrMode "skip-text"
```

### Force OCR even if PDF already contains text
```powershell
.\ToMarkdown.ps1 -Recurse -OcrPdf -OcrMode "force-ocr"
```

### Process only specific extensions
```powershell
.\ToMarkdown.ps1 -Recurse -Extensions ".pdf,.docx,.xlsx"
```

### Enable plugins
```powershell
.\ToMarkdown.ps1 -Recurse -UsePlugins
```

### Custom input/output folders
```powershell
.\ToMarkdown.ps1 -InputDir "C:\data\raw" -OutputDir "C:\data\md" -Recurse
```

## Notes

- The script calls MarkItDown via `python -m markitdown` to avoid PATH issues on Windows Store Python installs.
- If Ghostscript is missing, OCR is auto-disabled with a warning and PDFs are still converted normally.
- If OCR output isn’t created, the script falls back to the original PDF.
