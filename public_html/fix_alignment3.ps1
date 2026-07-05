$gamesDir = "C:\Users\Kevin\.gemini\antigravity-ide\scratch\revolution"
$files = Get-ChildItem -Path $gamesDir -Filter "index.html" -Recurse | Where-Object { $_.DirectoryName -match "game\d+_" }

$oldInjectionPattern = '(?s)  <!-- Mobile Touch Support -->.*?flex: none !important;\s*\}\s*\}\s*</style>'

$fluidGames = @("game3_ludo", "game4_tetris", "game8_pacman", "game12_snake", "game13_pong")

$fluidCSS = @"
  <!-- Mobile Touch Support -->
  <script src="https://bernardo-castilho.github.io/DragDropTouch/DragDropTouch.js"></script>
  <style>
    body {
      -webkit-user-select: none;
      user-select: none;
    }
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
      }
      canvas, .board {
        max-width: 100% !important;
        height: auto !important;
      }
      .panel, .side-panel {
        width: 100% !important;
        max-width: 500px !important;
        margin-top: 15px !important;
        flex: none !important;
      }
    }
  </style>
"@

$fixedCSS = @"
  <!-- Mobile Touch Support -->
  <script src="https://bernardo-castilho.github.io/DragDropTouch/DragDropTouch.js"></script>
  <style>
    body {
      -webkit-user-select: none;
      user-select: none;
    }
    canvas, .board, #chessboard, .board-wrapper {
      touch-action: none !important;
    }
    @media (max-width: 900px) {
      body {
        align-items: flex-start !important;
        padding-top: 10px !important;
        overflow-y: auto !important;
        overflow-x: hidden !important;
      }
      .game-container, .game-wrapper {
        flex-direction: column !important;
        width: max-content !important;
        max-width: none !important;
        padding: 10px !important;
        margin: 0 auto !important;
        align-items: center !important;
        zoom: 0.8;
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
        zoom: 0.65;
      }
    }
  </style>
"@

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $gameFolder = $file.Directory.Name
    
    $newCss = $fixedCSS
    if ($fluidGames -contains $gameFolder) {
        $newCss = $fluidCSS
    }

    if ($content -match $oldInjectionPattern) {
        $content = $content -replace $oldInjectionPattern, $newCss
        Set-Content -Path $file.FullName -Value $content
        Write-Host "Updated $($file.Name) in $gameFolder"
    } else {
        Write-Host "Could not find old injection block in $gameFolder"
    }
}
