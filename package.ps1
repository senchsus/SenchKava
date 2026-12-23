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
Get-PackageZip vosk https://api.nuget.org/v3-flatcontainer/vosk/0.3.38/vosk.0.3.38.nupkg D01F96E306F3B6ABD68BD0EEF6D8AACB15C870B7873A74074C775B13DD50397F .setup\vosk
Get-PackageZip ru https://alphacephei.com/vosk/models/vosk-model-small-ru-0.22.zip 961D5FF98A17F4AA6DE69864D0AA71FA5BAC682301D2B5D17A3F24C5C99A46D4 dist
Get-PackageZip python https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip 4ACBED6DD1C744B0376E3B1CF57CE906F9DC9E95E68824584C8099A63025A3C3 dist\python
Copy-Item .setup\naudio\lib\net35\NAudio.dll dist
Copy-Item .setup\vosk\build\lib\win-x64\*.dll dist
Copy-Item Kava.cs,Kava.ico,build.ps1,fast_voice.py,README.md,THIRD-PARTY.md,preview.wav,intro.wav dist
Copy-Item quick\*.wav dist\quick
python -m pip install --only-binary=:all: --no-compile --target dist\packages playwright==1.66.1
if($LASTEXITCODE){throw 'Playwright install failed'}
Push-Location dist
try{
 ./build.ps1
 if($LASTEXITCODE){throw 'Build failed'}
 Remove-Item -LiteralPath Kava.cs,build.ps1
 & .\python\python.exe -c "import ctypes,wave,glob; ctypes.CDLL('./libvosk.dll'); files=glob.glob('quick/*.wav')+['preview.wav','intro.wav']; assert len(files)==12 and all(wave.open(f).getnframes()>0 for f in files)"
 if($LASTEXITCODE){throw 'Audio check failed'}
}finally{Pop-Location}
