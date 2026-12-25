$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
New-Item dist,dist\python,dist\quick,.setup -ItemType Directory -Force|Out-Null
function Get-PackageZip($name,$url,$sha,$dst){
 $path=".setup\$name.zip"
 if(!(Test-Path $path)){
  curl.exe -fsSL --retry 3 $url -o $path
  if($LASTEXITCODE){throw "Download failed: $name"}
 }
 if((Get-FileHash $path).Hash -ne $sha){throw "Hash mismatch: $name"}
 Expand-Archive $path $dst -Force
}
Get-PackageZip naudio https://api.nuget.org/v3-flatcontainer/naudio/1.10.0/naudio.1.10.0.nupkg E4A80EED41DAD794695F9C114432DE4667D20BDFA80825AA94D159708CF29217 .setup\naudio
Get-PackageZip python https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip 4ACBED6DD1C744B0376E3B1CF57CE906F9DC9E95E68824584C8099A63025A3C3 dist\python
Copy-Item .setup\naudio\lib\net35\NAudio.dll dist
Copy-Item Kava.cs,Kava.ico,build.ps1,fast_voice.py,README.md,THIRD-PARTY.md,preview.wav,intro.wav dist
Copy-Item quick\*.wav dist\quick
python -m pip install --only-binary=:all: --no-compile --target dist\packages playwright==1.66.1
if($LASTEXITCODE){throw 'Playwright install failed'}
Copy-Item speech.py dist
python -m pip install --only-binary=:all: --no-compile --python-version 3.12 --target dist\python sherpa-onnx==1.12.29
if($LASTEXITCODE){throw 'sherpa install failed'}
$name='sherpa-onnx-nemo-ctc-giga-am-v3-russian-2025-12-16'
curl.exe -fsSL --retry 3 "https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/$name.tar.bz2" -o .setup/giga.tar.bz2
if((Get-FileHash .setup/giga.tar.bz2).Hash -ne 'E1291D704460CAB4A01716081170C86C12F6B15338A1534F71CC5956922ADB52'){throw 'GigaAM hash'}
python -c "import tarfile; tarfile.open('.setup/giga.tar.bz2').extractall('.setup',filter='data')"
New-Item dist/giga -ItemType Directory -Force | Out-Null
Copy-Item ".setup/$name/model.int8.onnx",".setup/$name/tokens.txt",".setup/$name/LICENSE" dist/giga
Push-Location dist
try{
 ./build.ps1
 if($LASTEXITCODE){throw 'Build failed'}
 Remove-Item -LiteralPath Kava.cs,build.ps1
 & .\python\python.exe -c "import sherpa_onnx,wave,glob; files=glob.glob('quick/*.wav')+['preview.wav','intro.wav']; assert len(files)==12 and all(wave.open(f).getnframes()>0 for f in files)"
 if($LASTEXITCODE){throw 'Audio check failed'}
}finally{Pop-Location}
