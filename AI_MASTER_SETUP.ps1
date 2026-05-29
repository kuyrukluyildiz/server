# AI MASTER SYSTEM - FULL AUTOMATIC INSTALLER
# Masaüstüne tüm sistemi kurar, EXE ve kısayol oluşturur

$Desktop = [Environment]::GetFolderPath("Desktop")
$InstallDir = "$Desktop\AI_MASTER"
$AppDir = "$InstallDir\app"

# --- Temizlik ve klasör oluştur ---
if (Test-Path $InstallDir) { Remove-Item $InstallDir -Recurse -Force }
New-Item -ItemType Directory -Path $AppDir -Force

cd $AppDir

Write-Host "🚀 AI MASTER SYSTEM KURULUYOR..." -ForegroundColor Cyan

# --- Node.js kontrol ---
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host "Node.js bulunamadı, yükleniyor..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1'))
    choco install nodejs -y
}

# --- NPM paketleri ---
npm init -y | Out-Null
npm install express whatsapp-web.js qrcode puppeteer instagram-private-api body-parser fs-extra pkg | Out-Null

# --- Config dosyası ---
echo '{}' > config.json

# --- server.js ---
@"
const express = require('express');
const fs = require('fs');
const bodyParser = require('body-parser');
const app = express();
app.use(bodyParser.urlencoded({extended:true}));

app.get('/', (req,res)=>{
    let qr = 'QR BEKLENİYOR...';
    try { qr = fs.readFileSync('qr.txt','utf8'); } catch(e){}

    let config = {};
    try { config = JSON.parse(fs.readFileSync('config.json')); } catch(e){}

    res.send(`
        <h1>🚀 AI CONTROL PANEL</h1>
        <h2>📲 WhatsApp QR</h2><pre>${qr}</pre>
        <h2>🔐 Instagram Login</h2>
        <form method="POST" action="/save">
            <input name="user" placeholder="Kullanıcı adı" value="${config.user||''}"/><br>
            <input name="pass" placeholder="Şifre" type="password"/><br>
            <button type="submit">Kaydet</button>
        </form>
        <meta http-equiv="refresh" content="5">
    `);
});

app.post('/save',(req,res)=>{
    let data = {user:req.body.user, pass:req.body.pass};
    fs.writeFileSync('config.json', JSON.stringify(data));
    res.redirect('/');
});

app.listen(3000, ()=>console.log('SERVER OK'));
"@ | Out-File server.js -Encoding UTF8

# --- WhatsApp bot ---
@"
const { Client, LocalAuth } = require('whatsapp-web.js');
const fs = require('fs');
const qrcode = require('qrcode');

const client = new Client({
    authStrategy: new LocalAuth({ clientId: 'AI_BOT' }),
    puppeteer: { headless: true, args: ['--no-sandbox','--disable-setuid-sandbox'] }
});

client.on('qr', async qr => {
    const qrData = await qrcode.toString(qr,{type:'terminal'});
    fs.writeFileSync('qr.txt', qrData);
});

client.on('ready', () => {
    console.log('WHATSAPP HAZIR');
    fs.writeFileSync('qr.txt','BAĞLANDI');
});

client.on('message', msg => {
    const m = msg.body.toLowerCase();
    if(m.includes('fiyat')) msg.reply('📦 Paketler: Başlangıç / Detoks / Bağışıklık');
    if(m.includes('randevu')) msg.reply('📅 Numaranızı bırakın, sizi arayalım.');
});

client.initialize();
"@ | Out-File whatsapp.js -Encoding UTF8

# --- Instagram bot ---
@"
const { IgApiClient } = require('instagram-private-api');
const fs = require('fs');
const ig = new IgApiClient();

async function start(){
    try {
        let config = JSON.parse(fs.readFileSync('config.json'));
        if(!config.user) return;
        ig.state.generateDevice(config.user);
        await ig.account.login(config.user, config.pass);
        console.log('INSTAGRAM BAĞLANDI');
    } catch(e){
        console.log('INSTAGRAM HATA:', e.message);
    }
}

setInterval(start,15000);
"@ | Out-File instagram.js -Encoding UTF8

# --- Otomasyon log ---
@"
setInterval(()=>{ console.log('🤖 AI sistem görevleri çalışıyor...'); },5000);
"@ | Out-File auto.js -Encoding UTF8

# --- Start.bat ---
@"
cd $AppDir
start /B node server.js > ../server.log 2>&1
start /B node whatsapp.js > ../wa.log 2>&1
start /B node instagram.js > ../ig.log 2>&1
start /B node auto.js > ../auto.log 2>&1
"@ | Out-File start.bat -Encoding UTF8

# --- EXE oluştur ---
Write-Host "📦 EXE oluşturuluyor..."
npx pkg .\server.js --targets node22-win-x64 --output "$InstallDir\AI_MASTER.exe"

# --- Masaüstü kısayol ---
$ShortcutPath = "$Desktop\AI_MASTER.lnk"
$WScriptShell = New-Object -ComObject WScript.Shell
$Shortcut = $WScriptShell.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = "$InstallDir\AI_MASTER.exe"
$Shortcut.WorkingDirectory = $InstallDir
$Shortcut.Save()

Write-Host "🔥 AI MASTER SYSTEM KURULDU VE HAZIR!" -ForegroundColor Green
Write-Host "💻 Masaüstünden 'AI_MASTER.exe' ile başlatabilirsiniz."
Write-Host "🌐 Web panel: http://localhost:3000"