param(
    [string]$Maven,
    [switch]$SoloComprobar
)

$ErrorActionPreference = 'Stop'
$raizProyecto = $PSScriptRoot
$conexionLocal = Join-Path $raizProyecto 'src/resources/db.properties'
$plantillaConexion = Join-Path $raizProyecto 'src/resources/db.properties.example'
if (-not (Test-Path -LiteralPath (Join-Path $raizProyecto 'pom.xml'))) {
    throw 'Ejecuta el archivo desde la carpeta del proyecto que contiene pom.xml.'
}
if (-not $SoloComprobar -and -not (Test-Path -LiteralPath $conexionLocal)) {
    Copy-Item -LiteralPath $plantillaConexion -Destination $conexionLocal
    Write-Output 'Se creo src/resources/db.properties. Completa TU_USUARIO_MYSQL y TU_CONTRASENA_MYSQL con la conexion de tu equipo.'
} elseif (Test-Path -LiteralPath $conexionLocal) {
    Write-Output 'La configuracion MySQL local ya existe y se conserva sin cambios.'
} else {
    Write-Output 'Falta la configuracion MySQL local. Ejecuta sin -SoloComprobar o copia db.properties.example como db.properties.'
}

$fallosEquipo = 0
$comandoJava = Get-Command java -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
$comandoJavac = Get-Command javac -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($comandoJava) {
    $versionJava = (& $comandoJava.Source --version 2>&1 | Out-String)
    $numeroJava = [regex]::Match($versionJava, '(?:version\s+"?|^(?:openjdk|java)\s+)(\d+)').Groups[1].Value
    if ($numeroJava -and [int]$numeroJava -ge 21 -and $comandoJavac) {
        Write-Output "JDK disponible: Java $numeroJava."
    } else {
        Write-Output 'ERROR: el proyecto necesita JDK 21 o superior. Selecciona ese JDK tambien para Maven y Tomcat en NetBeans.'
        $fallosEquipo++
    }
} else {
    Write-Output 'ERROR: Java no aparece en PATH. Instala/configura un JDK 21 o superior.'
    $fallosEquipo++
}

if (-not $Maven) {
    $comandoMaven = Get-Command mvn -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($comandoMaven) { $Maven = $comandoMaven.Source }
    elseif ($env:ProgramFiles) {
        $mavenNetBeans = Join-Path $env:ProgramFiles 'Apache NetBeans/java/maven/bin/mvn.cmd'
        if (Test-Path -LiteralPath $mavenNetBeans) { $Maven = $mavenNetBeans }
    }
}
if ($Maven) {
    $versionMaven = (& $Maven --version 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo iniciar Maven. Revisa su instalacion o indica -Maven con su ruta.' }
    Write-Output ($versionMaven -split "`r?`n" | Where-Object { $_ -match '^Apache Maven|^Java version:' })
    $javaMaven = [regex]::Match($versionMaven, 'Java version:\s*(\d+)').Groups[1].Value
    if (-not $javaMaven -or [int]$javaMaven -lt 21) {
        Write-Output 'ERROR: Maven esta utilizando un Java anterior a 21. Corrige el JDK que usa Maven, no solamente el editor.'
        $fallosEquipo++
    }
} else {
    Write-Output 'Maven no esta en PATH. Puedes usar el integrado en NetBeans o indicar -Maven con la ruta de mvn.cmd.'
}

Write-Output 'Usa Apache Tomcat 10.1 con JDK 21 o superior. No uses Tomcat 9 para este proyecto Jakarta.'
Write-Output 'Este script no ejecuta SQL, no cambia la base de datos y no modifica las credenciales existentes.'
Write-Output 'Siguiente paso: seguir docs/EJECUTAR_EN_OTRO_EQUIPO.md y aplicar manualmente los SQL que correspondan.'
if ($fallosEquipo -gt 0) { exit 2 }
