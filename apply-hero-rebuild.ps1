# ============================================================
# apply-hero-rebuild.ps1 - Hero-Umbau + Menü-Highlight
# ============================================================
# Idempotent: kann mehrfach laufen, dupliziert nichts.
# Reine String-Replacements, kein Regex.
# ============================================================

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Read-Utf8 ([string]$p) {
    return [IO.File]::ReadAllText($p, [Text.UTF8Encoding]::new($false))
}
function Write-Utf8 ([string]$p, [string]$c) {
    [IO.File]::WriteAllText($p, $c, [Text.UTF8Encoding]::new($false))
}

# --- 1) Menue-Patch in 4 Subseiten ---------------------------
$menuOld = '<li><a href="index.html#app">App</a></li>'
$menuNew = '<li><a href="index.html#app" class="is-highlight">Frag Benjamin</a></li>'

$subFiles = @('sofort.html','verstehen.html','datenschutz.html','impressum.html')
foreach ($f in $subFiles) {
    if (-not (Test-Path $f)) {
        Write-Host "WARN $f fehlt" -ForegroundColor Yellow
        continue
    }
    $c = Read-Utf8 $f
    if ($c.Contains($menuNew)) {
        Write-Host "SKIP $f (Menue bereits gepatcht)" -ForegroundColor Cyan
    } elseif ($c.Contains($menuOld)) {
        $c = $c.Replace($menuOld, $menuNew)
        Write-Utf8 $f $c
        Write-Host "OK   $f Menue gepatcht" -ForegroundColor Green
    } else {
        Write-Host "WARN $f Anker-Zeile nicht gefunden" -ForegroundColor Yellow
    }
}

# --- 2) index.html: Menue (Desktop + Mobile) -----------------
$idx = Read-Utf8 'index.html'

$idxMenuDesktopOld = '<li><a href="#app"     data-nav="app">App</a></li>'
$idxMenuDesktopNew = '<li><a href="#app"     data-nav="app" class="is-highlight">Frag Benjamin</a></li>'
$idxMenuMobileOld  = '<li><a href="#app">App</a></li>'
$idxMenuMobileNew  = '<li><a href="#app" class="is-highlight">Frag Benjamin</a></li>'

if ($idx.Contains($idxMenuDesktopNew)) {
    Write-Host "SKIP index.html Desktop-Menue (bereits gepatcht)" -ForegroundColor Cyan
} elseif ($idx.Contains($idxMenuDesktopOld)) {
    $idx = $idx.Replace($idxMenuDesktopOld, $idxMenuDesktopNew)
    Write-Host "OK   index.html Desktop-Menue gepatcht" -ForegroundColor Green
} else {
    Write-Host "WARN index.html Desktop-Menue Anker nicht gefunden" -ForegroundColor Yellow
}

if ($idx.Contains($idxMenuMobileNew)) {
    Write-Host "SKIP index.html Mobile-Menue (bereits gepatcht)" -ForegroundColor Cyan
} elseif ($idx.Contains($idxMenuMobileOld)) {
    $idx = $idx.Replace($idxMenuMobileOld, $idxMenuMobileNew)
    Write-Host "OK   index.html Mobile-Menue gepatcht" -ForegroundColor Green
} else {
    Write-Host "WARN index.html Mobile-Menue Anker nicht gefunden" -ForegroundColor Yellow
}

# --- 3) index.html: Hero-Block ersetzen ----------------------
$heroOld = @'
<section class="hero" id="top">
  <div class="hero__inner container">
    <p class="eyebrow eyebrow--gold">Betroffenen-Plattform</p>
    <h1 class="hero__title">
      Hier findest<br>Du Hilfe.
    </h1>
    <p class="hero__lead">
      Manche Beziehungen hinterlassen keine blauen Flecken –<br>
      aber tiefe Spuren.
    </p>
    <div class="hero__ctas">
      <a href="#tueren" class="btn btn-emergency btn-md">Ich bin gerade mittendrin</a>
      <a href="#tueren" class="btn btn-primary btn-md">Ich will verstehen</a>
      <a href="#buch"   class="btn btn-outline-light btn-md">Zum Buch</a>
    </div>
    <p class="hero__note">Diese Seite ist anonym nutzbar. Keine Anmeldung. Keine Cookies.</p>
  </div>
  <div class="hero__decoration" aria-hidden="true">
    <img src="project/assets/shield-labyrinth-logo.svg" alt="">
  </div>
</section>
'@

$heroNew = @'
<section class="hero" id="top">
  <div class="hero__inner container">
    <p class="eyebrow eyebrow--gold">Buch + KI-Begleiter</p>
    <h1 class="hero__title">
      Hier findest<br>Du Hilfe.
    </h1>
    <p class="hero__lead">
      Ein Buch, das aufklärt — und ein KI-Begleiter, der zuhört.<br>
      Anonym, jederzeit, ohne Login.
    </p>
    <p class="hero__quote">
      „Manche Beziehungen hinterlassen keine blauen Flecken – aber tiefe Spuren."
    </p>
    <div class="hero__ctas">
      <a href="https://frag-benjamin-production.up.railway.app/"
         target="_blank" rel="noopener"
         class="btn btn-primary btn-md">Mit Frag Benjamin sprechen →</a>
      <a href="#tueren" class="btn btn-outline-light btn-md">Ich will verstehen</a>
      <a href="#buch"   class="btn btn-outline-light btn-md">Zum Buch</a>
    </div>
    <p class="hero__note">Frag Benjamin ist völlig anonym nutzbar – keine Anmeldung, keine Cookies.</p>
  </div>
  <div class="hero__decoration" aria-hidden="true">
    <img src="project/assets/shield-labyrinth-logo.svg" alt="">
  </div>
</section>

<!-- ============================================================
     KRISEN-SOFORTZUGANG (eine Ebene unter dem Hero)
     ============================================================ -->
<section class="hero-crisis-bar" aria-label="Krisen-Sofortzugang">
  <div class="container hero-crisis-bar__inner">
    <p class="hero-crisis-bar__lead">Du steckst gerade mittendrin?</p>
    <a href="#soforthilfe" class="btn btn-emergency btn-md">Ich bin gerade mittendrin</a>
  </div>
</section>
'@

if ($idx.Contains('hero-crisis-bar')) {
    Write-Host "SKIP index.html Hero (bereits umgebaut)" -ForegroundColor Cyan
} elseif ($idx.Contains($heroOld)) {
    $idx = $idx.Replace($heroOld, $heroNew)
    Write-Host "OK   index.html Hero ersetzt + Krisen-Bar eingefuegt" -ForegroundColor Green
} else {
    Write-Host "WARN index.html alter Hero-Block nicht gefunden - bitte manuell pruefen" -ForegroundColor Yellow
}

Write-Utf8 'index.html' $idx

# --- 4) project/site.css: drei Erweiterungen -----------------
$css = Read-Utf8 'project/site.css'

# 4a) .is-highlight nach dem .is-current-page::after-Block einfuegen
$cssAnchor1Old = @'
.site-nav a.is-current-page::after {
  content: ""; display: block; height: 2px; background: var(--gold-500);
  margin-top: 6px; border-radius: 1px;
}
'@

$cssAnchor1New = @'
.site-nav a.is-current-page::after {
  content: ""; display: block; height: 2px; background: var(--gold-500);
  margin-top: 6px; border-radius: 1px;
}
/* Highlight: Hauptelement im Menue (z. B. "Frag Benjamin") */
.site-nav a.is-highlight,
.site-nav__mobile a.is-highlight {
  color: var(--gold-700);
  font-weight: 600;
}
'@

if ($css.Contains('a.is-highlight')) {
    Write-Host "SKIP site.css .is-highlight (vorhanden)" -ForegroundColor Cyan
} elseif ($css.Contains($cssAnchor1Old)) {
    $css = $css.Replace($cssAnchor1Old, $cssAnchor1New)
    Write-Host "OK   site.css .is-highlight ergaenzt" -ForegroundColor Green
} else {
    Write-Host "WARN site.css .is-current-page::after-Anker nicht gefunden" -ForegroundColor Yellow
}

# 4b) .hero__lead anpassen + .hero__quote einfuegen
$cssLeadOld = @'
.hero__lead {
  font-size: clamp(1.25rem, 1.9vw, 1.625rem);
  line-height: 1.45;
  font-weight: 300;
  color: rgba(245,240,232,.88);
  margin: 0 0 var(--s-7);
  max-width: 34ch;
}
.hero__ctas { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: var(--s-6); }
'@

$cssLeadNew = @'
.hero__lead {
  font-size: clamp(1.25rem, 1.9vw, 1.625rem);
  line-height: 1.45;
  font-weight: 300;
  color: rgba(245,240,232,.88);
  margin: 0 0 var(--s-5);
  max-width: 38ch;
}
.hero__quote {
  font-size: clamp(0.95rem, 1.3vw, 1.0625rem);
  line-height: 1.5;
  font-style: italic;
  color: rgba(245,240,232,.55);
  margin: 0 0 var(--s-7);
  max-width: 38ch;
}
.hero__ctas { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: var(--s-6); }
'@

if ($css.Contains('.hero__quote')) {
    Write-Host "SKIP site.css .hero__quote (vorhanden)" -ForegroundColor Cyan
} elseif ($css.Contains($cssLeadOld)) {
    $css = $css.Replace($cssLeadOld, $cssLeadNew)
    Write-Host "OK   site.css .hero__lead/.hero__quote angepasst" -ForegroundColor Green
} else {
    Write-Host "WARN site.css .hero__lead-Anker nicht gefunden" -ForegroundColor Yellow
}

# 4c) .hero-crisis-bar vor "DREI TUEREN"-Marker einfuegen
$cssCrisisOld = @'
.hero__decoration img { width: 100%; height: auto; display: block; }

/* -------- DREI TÜREN -------- */
'@

$cssCrisisNew = @'
.hero__decoration img { width: 100%; height: auto; display: block; }

/* -------- HERO-CRISIS-BAR (Sofortzugang direkt unter Hero) -------- */
.hero-crisis-bar {
  background: var(--marine-700);
  border-top: 1px solid rgba(201,168,76,.18);
  padding: var(--s-5) 0 var(--s-6);
  text-align: center;
}
.hero-crisis-bar__inner {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--s-3);
}
.hero-crisis-bar__lead {
  font-size: 14.5px;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  color: rgba(245,240,232,.55);
  margin: 0;
}

/* -------- DREI TÜREN -------- */
'@

if ($css.Contains('.hero-crisis-bar')) {
    Write-Host "SKIP site.css .hero-crisis-bar (vorhanden)" -ForegroundColor Cyan
} elseif ($css.Contains($cssCrisisOld)) {
    $css = $css.Replace($cssCrisisOld, $cssCrisisNew)
    Write-Host "OK   site.css .hero-crisis-bar ergaenzt" -ForegroundColor Green
} else {
    Write-Host "WARN site.css DREI-TUEREN-Anker nicht gefunden" -ForegroundColor Yellow
}

Write-Utf8 'project/site.css' $css

Write-Host ""
Write-Host "Fertig. Browser-Test:" -ForegroundColor Green
Write-Host "  1. index.html im Browser oeffnen (Strg+F5 fuer Hard-Reload)"
Write-Host "  2. Hero pruefen: Eyebrow / Headline / Lead / Quote / 3 Buttons"
Write-Host "  3. Klick 'Mit Frag Benjamin sprechen' -> oeffnet Railway-URL im neuen Tab?"
Write-Host "  4. Krisen-Bar direkt unter Hero sichtbar?"
Write-Host "  5. Menue oben rechts: 'Frag Benjamin' in Gold + fett?"
Write-Host "  6. sofort/verstehen/impressum/datenschutz: Menue ebenfalls 'Frag Benjamin' gold?"