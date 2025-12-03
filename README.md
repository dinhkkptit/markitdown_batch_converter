# MarkItDown Batch Converter (Windows PowerShell)

Batch convert many file types to Markdown using **MarkItDown**, optionally running **OCRmyPDF** first for PDFs (to add a searchable text layer).

## Project structure

```
markitdown_batch_converter/
├─ input/                 # put your files here (can be nested)
├─ output/                # generated .md files go here
├─ ToMarkdown.ps1         # batch conversion script
├─ PROMPT_GUIDE.md        # reusable prompt for future enhancements
└─ .gitignore
```

## Requirements

### Python packages
```powershell
python -m pip install "markitdown[all]"
python -m pip install ocrmypdf
```

### Optional (for OCR PDFs)
- **Ghostscript** must be installed and `gswin64c` must be on PATH.
- **Tesseract** must be installed if you want OCR in specific languages (e.g., `eng`, `vie`).
  - Check: `tesseract --list-langs`

> If `vie` is missing, install Vietnamese language data (`vie.traineddata`) into your Tesseract `tessdata` folder.

## Usage

### Basic (recursive)
```powershell
.\ToMarkdown.ps1 -InputDir .\input -OutputDir .\output -Recurse
```

### Limit to certain extensions
```powershell
.\ToMarkdown.ps1 -InputDir .\input -OutputDir .\output -Recurse -Extensions ".pdf,.docx,.xlsx"
```

### Enable plugins
```powershell
.\ToMarkdown.ps1 -InputDir .\input -OutputDir .\output -Recurse -UsePlugins
```

### OCR PDFs first (recommended mode: skip OCR if PDF already has text)
```powershell
.\ToMarkdown.ps1 -InputDir .\input -OutputDir .\output -Recurse -OcrPdf -OcrLang "eng+vie" -OcrMode "skip-text"
```

### OCR PDFs even if they already have text
```powershell
.\ToMarkdown.ps1 -InputDir .\input -OutputDir .\output -Recurse -OcrPdf -OcrLang "eng+vie" -OcrMode "force-ocr"
```

## Notes

- The script calls MarkItDown via `python -m markitdown` to avoid PATH issues on Windows Store Python installs.
- If Ghostscript is missing, the script will skip OCR and still convert PDFs normally (where possible).
