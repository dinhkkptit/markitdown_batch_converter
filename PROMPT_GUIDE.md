# Prompt Guide (Reusable)
You are a senior engineer. Improve a Windows PowerShell project that batch-converts files under `input/` into Markdown under `output/` using MarkItDown.

Requirements:
- Keep directory structure mirrored in output
- Convert to `.md` using `python -m markitdown <src> -o <dst>`
- Params: InputDir, OutputDir, Extensions list, Recurse, UsePlugins, DocumentIntelligenceEndpoint, OcrPdf, OcrLang, OcrMode
- If OcrPdf is enabled, run `python -m ocrmypdf -l <lang> (--skip-text|--force-ocr) <in.pdf> <temp.pdf>` before MarkItDown
- Validate that `temp.pdf` exists before using it, otherwise fall back to original pdf
- Clean up temp files
- Print OK/FAIL per file, continue on errors
- Add preflight check for Ghostscript (gswin64c) and warn/disable OCR if missing

Deliver:
- Updated `ToMarkdown.ps1` and README changes (if needed).
