$gamesDir = "C:\Users\Kevin\.gemini\antigravity-ide\scratch\revolution"
$files = Get-ChildItem -Path $gamesDir -Filter "index.html" -Recurse | Where-Object { $_.DirectoryName -match "game\d+_" }

$oldInjection = '(?s)  <!-- Mobile Touch Support -->\s*<script src="https://bernardo-castilho.github.io/DragDropTouch/DragDropTouch.js"></script>\s*<style>\s*body \{\s*touch-action: none;\s*-webkit-user-select: none;\s*user-select: none;\s*overscroll-behavior: none;\s*\}\s*</style>'

$newInjection = @"
  <!-- Mobile Touch Support -->
  <script src="https://bernardo-castilho.github.io/DragDropTouch/DragDropTouch.js"></script>
  <style>
    body {
      -webkit-user-select: none;
      user-select: none;
    }
    
    @media (max-width: 900px) {
      body {
        align-items: flex-start !important;
        overflow-y: auto !important;
        touch-action: pan-y !important;
        padding: 10px !important;
      }
      .game-container {
        flex-direction: column !important;
        width: 100% !important;
        padding: 15px !important;
        margin: 0 auto !important;
      }
      .game-wrapper {
        flex-direction: column !important;
        width: 100% !important;
        padding: 0 !important;
      }
      canvas, .board-wrapper, .board, #gameCanvas {
        max-width: 100% !important;
        height: auto !important;
        touch-action: none !important;
        margin: 0 auto !important;
      }
      .panel, .side-panel {
        width: 100% !important;
        margin-top: 15px !important;
        flex: none !important;
      }
    }
  </style>
"@

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    if ($content -match $oldInjection) {
        $content = $content -replace $oldInjection, $newInjection
        Set-Content -Path $file.FullName -Value $content
        Write-Host "Updated $($file.Name) in $($file.Directory.Name)"
    } else {
        Write-Host "Could not find exact block in $($file.Directory.Name)"
    }
}
