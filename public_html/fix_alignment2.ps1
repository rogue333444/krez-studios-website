$gamesDir = "C:\Users\Kevin\.gemini\antigravity-ide\scratch\revolution"
$files = Get-ChildItem -Path $gamesDir -Filter "index.html" -Recurse | Where-Object { $_.DirectoryName -match "game\d+_" }

# This matches the CURRENT bad injection so we can replace it
$oldInjection = '(?s)  <!-- Mobile Touch Support -->\s*<script src="https://bernardo-castilho.github.io/DragDropTouch/DragDropTouch.js"></script>\s*<style>.*?flex: none !important;\s*\}\s*\}\s*</style>'

$newInjection = @"
  <!-- Mobile Touch Support -->
  <script src="https://bernardo-castilho.github.io/DragDropTouch/DragDropTouch.js"></script>
  <style>
    body {
      -webkit-user-select: none;
      user-select: none;
    }
    /* Prevent page scrolling when interacting directly with game boards */
    canvas, .board, #chessboard, .board-wrapper {
      touch-action: none !important;
    }
    
    @media (max-width: 900px) {
      body {
        align-items: flex-start !important;
        padding-top: 10px !important;
        overflow-y: auto !important;
      }
      .game-container, .game-wrapper {
        flex-direction: column !important;
        width: 100% !important;
        max-width: 100% !important;
        padding: 5px !important;
        margin: 0 auto !important;
        align-items: center !important;
        zoom: 0.8; /* Scale down for mobile */
      }
      .panel, .side-panel {
        width: 100% !important;
        max-width: 500px !important;
        margin-top: 15px !important;
        flex: none !important;
      }
    }

    @media (max-width: 480px) {
      .game-container, .game-wrapper {
        zoom: 0.65; /* Scale down further for narrow phones */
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
