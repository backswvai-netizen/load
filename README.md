<img width="2048" height="1152" alt="image" src="https://github.com/user-attachments/assets/62a52968-e60f-4ee9-91bb-efff1f464595" />

# load — โหลดโมเดล ComfyUI / โหลดคลิป ด้วยคำสั่งเดียว

PowerShell function ชื่อ `load` วางลิงก์เดียวจบ:

- ลิงก์โมเดล (HuggingFace / Civitai / ไฟล์ `.safetensors .gguf .ckpt .pt .pth .bin .onnx .zip`) → โหลดด้วย **aria2** แยกโฟลเดอร์ใน ComfyUI ให้เอง
- ลิงก์อื่นทั้งหมด → โหลดด้วย **yt-dlp** (รองรับ 1,800+ เว็บ: YouTube, TikTok, Instagram, Facebook, X, Threads, Reddit, Twitch ฯลฯ) เซฟที่ `%USERPROFILE%\Downloads\clips`

```powershell
load https://huggingface.co/Comfy-Org/Qwen-Image-Edit_ComfyUI/blob/main/split_files/diffusion_models/qwen_image_edit_fp8_e4m3fn.safetensors
load https://www.threads.com/@user/post/XXXX/media
load https://www.youtube.com/watch?v=XXXX
```

ลิงก์ HuggingFace แบบ `blob/` เปลี่ยนเป็น `resolve/` (ลิงก์โหลดตรง) ให้อัตโนมัติ

## ติดตั้งบรรทัดเดียว

```powershell
irm https://raw.githubusercontent.com/backswvai-netizen/load/main/install.ps1 | iex
```

คำสั่งนี้ดึง [`install.ps1`](install.ps1) ใน repo นี้มารัน มันทำให้ครบ:

1. สร้างโฟลเดอร์ `C:\aria2` `C:\yt-dlp` และโฟลเดอร์ profile
2. โหลด aria2 ตัวล่าสุด แตกเอา `aria2c.exe` ใส่ `C:\aria2\`
3. เขียน `C:\aria2\aria2.conf` (มีอยู่แล้วไม่ทับ)
4. โหลด `yt-dlp.exe` + `ffmpeg.exe` ใส่ `C:\yt-dlp\`
5. เพิ่ม `C:\aria2\` กับ `C:\yt-dlp\` ใน PATH ใช้ได้ทันทีไม่ต้องเปิด PowerShell ใหม่
6. โหลด `Microsoft.PowerShell_profile.ps1` ปลดบล็อก และเปิดใช้เลย

เสร็จแล้วเหลือแก้อย่างเดียว: `$base` ใน profile ให้ตรงโฟลเดอร์ `models` ของ ComfyUI ในเครื่องคุณ (ดูหัวข้อ "จุดที่ต้องแก้")

ไม่อยากใช้ตัวติดตั้ง ลงเองทีละขั้นตามหัวข้อข้างล่างได้

## ลงแบบเร็ว ไม่ติดบล็อก (แนะนำ)

ไฟล์ที่โหลดผ่านเบราว์เซอร์จะโดนแปะ Mark of the Web เปิดใช้จะฟ้อง `not digitally signed` ต้อง `Unblock-File` ก่อนทุกครั้ง

โหลดผ่าน PowerShell แทน ไม่โดนแปะ บรรทัดเดียวจบ มันสร้าง `C:\aria2` `C:\yt-dlp` โหลด aria2/yt-dlp/ffmpeg เขียน `aria2.conf` ใส่ PATH และลง profile ให้ครบ:

```powershell
irm https://raw.githubusercontent.com/backswvai-netizen/load/main/install.ps1 | iex
```

หรือ clone ทั้ง repo ก็ไม่โดนแปะเหมือนกัน:

```powershell
git clone https://github.com/backswvai-netizen/load.git
Copy-Item .\load\Microsoft.PowerShell_profile.ps1 $PROFILE -Force
. $PROFILE
```

ถ้าโหลดผ่านเบราว์เซอร์มาแล้ว ติดบล็อกอยู่ แก้:

```powershell
Unblock-File $PROFILE; . $PROFILE
```

หรือคลิกขวาไฟล์ → Properties → ติ๊ก **Unblock** → OK

> หมายเหตุ: ทับไฟล์ profile ใหม่ทุกครั้งที่โหลดผ่านเบราว์เซอร์ จะติดบล็อกใหม่ทุกครั้ง แต่ถ้า `reload` โหลดอยู่ในเครื่องแล้ว พิมพ์ `reload` อย่างเดียวพอ มันปลดบล็อกให้เองก่อนโหลดใหม่

## ต้องมีก่อน

| ตัว | วางที่ | โหลดจาก |
| --- | --- | --- |
| aria2 (`aria2c.exe`) | `C:\aria2\` | https://github.com/aria2/aria2/releases (ตัว `win-64bit`) |
| yt-dlp (`yt-dlp.exe`) | `C:\yt-dlp\` | https://github.com/yt-dlp/yt-dlp/releases |
| ffmpeg (yt-dlp ใช้รวมภาพ+เสียง) | วางคู่ `yt-dlp.exe` ใน `C:\yt-dlp\` | https://www.gyan.dev/ffmpeg/builds/ |
| ComfyUI | ที่ไหนก็ได้ แก้ path ในสคริปต์ | — |

หรือลง yt-dlp ผ่าน Python แทนก็ได้ สคริปต์ถอยไปใช้ `py -m yt_dlp` ให้เอง:

```powershell
py -m pip install -U yt-dlp
```

> ระวัง: `py` ชี้ Python ตัวไหน ต้องลงใส่ตัวนั้น เช็กด้วย `py -0p`

## 1. สร้างโฟลเดอร์ + ไฟล์ตั้งค่า aria2

```powershell
New-Item -ItemType Directory -Force C:\aria2, C:\yt-dlp
```

เอา `aria2c.exe` ใส่ `C:\aria2\` เอา `yt-dlp.exe` + `ffmpeg.exe` ใส่ `C:\yt-dlp\`

สร้างไฟล์ `C:\aria2\aria2.conf`:

```ini
# โหลดขนาน 16 เส้น ต่อไฟล์
split=16
max-connection-per-server=16
min-split-size=1M
# โหลดต่อจากเดิมได้ถ้าหลุด
continue=true
# ลองใหม่เมื่อหลุด
max-tries=5
retry-wait=3
# ไม่เขียนทับไฟล์เดิมที่มีอยู่แล้ว
auto-file-renaming=false
allow-overwrite=false
```

## 2. เพิ่ม PATH

เปิด **Edit environment variables for your account** → เลือก `Path` → Edit → New เพิ่ม 2 บรรทัด:

```text
C:\aria2\
C:\yt-dlp\
```

(ถ้าใช้ yt-dlp ผ่าน Python ให้เพิ่มโฟลเดอร์ `Scripts` ของ Python ตัวนั้นด้วย เช่น `E:\LocalAI\Python311\Scripts\`)

ปิดเปิด PowerShell ใหม่ แล้วเช็ก:

```powershell
where.exe aria2c
where.exe yt-dlp
yt-dlp --version
```

## 3. ลงสคริปต์

เปิดไฟล์ profile (ไม่มีจะสร้างให้):

```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Force $PROFILE }
notepad $PROFILE
```

> `$PROFILE` ปกติอยู่ที่ `C:\Users\<ชื่อ>\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`
> ถ้า Documents อยู่บน OneDrive จะเป็น `C:\Users\<ชื่อ>\OneDrive\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`

วางโค้ดทั้งหมดนี้ลงไป เซฟเป็น **UTF-8 with BOM** (สำคัญ: PowerShell 5.1 อ่านภาษาไทยในไฟล์ไม่มี BOM ไม่ได้ จะฟ้อง `Missing closing '}'`):

```powershell
function global:load {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Url
    )

    # HuggingFace: blob -> resolve (ลิงก์โหลดตรง)
    $Url = $Url -replace 'huggingface\.co/(.+)/blob/', 'huggingface.co/$1/resolve/'

    # ===== แก้ตรงนี้: โฟลเดอร์ models ของ ComfyUI ในเครื่องคุณ =====
    $base = "E:\comfyui\ComfyUI\models"

    $filename = ($Url -split "/")[-1] -replace "\?.*$", ""

    # ไม่ใช่ไฟล์โมเดล และไม่ใช่ huggingface/civitai = วิดีโอ -> yt-dlp (รองรับ 1,800+ เว็บ)
    if ($Url -notmatch "\.(safetensors|gguf|ckpt|pt|pth|bin|onnx|zip)(\?|$)" -and $Url -notmatch "huggingface\.co|civitai\.com") {
        $downloadPath = "$HOME\Downloads\clips"
        if (!(Test-Path $downloadPath)) {
            New-Item -ItemType Directory -Path $downloadPath -Force | Out-Null
        }
        Write-Host "ตรวจพบลิงก์วิดีโอ -> ใช้ yt-dlp" -ForegroundColor Magenta
        Write-Host "กำลังดาวน์โหลดไปที่: $downloadPath" -ForegroundColor Cyan
        if (Get-Command yt-dlp -ErrorAction SilentlyContinue) {
            yt-dlp -P $downloadPath -o "%(title)s.%(ext)s" $Url
        } else {
            py -m yt_dlp -P $downloadPath -o "%(title)s.%(ext)s" $Url
        }
        return
    }

    # ===== แยกประเภทโมเดลจากชื่อลิงก์ (เช็ก LoRA ก่อน) =====
    if ($Url -match "loras?|lycoris|lightning")              { $dir = "$base\loras" }
    elseif ($Url -match "diffusion_models|unet")             { $dir = "$base\diffusion_models" }
    elseif ($Url -match "checkpoints?|safetensors.*checkpoint") { $dir = "$base\checkpoints" }
    elseif ($Url -match "text_encoders|clip|t5xxl|t5")       { $dir = "$base\text_encoders" }
    elseif ($Url -match "vae")                               { $dir = "$base\vae" }
    elseif ($Url -match "controlnet|control_v")              { $dir = "$base\controlnet" }
    elseif ($Url -match "upscale|esrgan|4x|8x|realesrgan")  { $dir = "$base\upscale_models" }
    elseif ($Url -match "embeddings|textual.?inversion|ti_") { $dir = "$base\embeddings" }
    elseif ($Url -match "hypernetworks?")                    { $dir = "$base\hypernetworks" }
    elseif ($Url -match "clip_vision|clip-vision")           { $dir = "$base\clip_vision" }
    elseif ($Url -match "ip-?adapter|ipadapter")             { $dir = "$base\ipadapter" }
    elseif ($Url -match "animatediff|motion.?module|mm_")    { $dir = "$base\animatediff_models" }
    elseif ($Url -match "gligen")                            { $dir = "$base\gligen" }
    elseif ($Url -match "photomaker")                        { $dir = "$base\photomaker" }
    elseif ($Url -match "insightface|buffalo|antelope")      { $dir = "$base\insightface" }
    elseif ($Url -match "ultralytics|yolo")                  { $dir = "$base\ultralytics" }
    else {
        $dir = "$base\diffusion_models"
        Write-Host "ไม่เจอประเภทโมเดลที่ชัดเจน -> เซฟที่ diffusion_models" -ForegroundColor Yellow
    }

    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    Write-Host "กำลังดาวน์โหลดไปที่: $dir\$filename" -ForegroundColor Cyan
    & "C:\aria2\aria2c.exe" --conf-path="C:\aria2\aria2.conf" -d $dir -o $filename $Url
}

function global:reload {
    Unblock-File $PROFILE
    . $PROFILE
    Write-Host "โหลดใหม่แล้ว" -ForegroundColor Green
}
```

## 4. ปลดบล็อก + เปิดใช้ครั้งแรก

ไฟล์ที่โหลดมาจากเน็ตจะโดนบล็อก ฟ้อง `not digitally signed` แก้ครั้งเดียว:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
Unblock-File $PROFILE
. $PROFILE
```

หลังจากนี้แก้ไฟล์เสร็จ พิมพ์แค่ `reload` ไม่ต้องปิดเปิดใหม่ (มันปลดบล็อกให้เองในตัว)

## 5. จุดที่ต้องแก้ให้ตรงเครื่องตัวเอง
```powershell
C:\Users\Username\Documents\WindowsPowerShell
```
บรรทัดเดียวในฟังก์ชัน `load`:

```powershell
$base = "E:\comfyui\ComfyUI\models"
```

เปลี่ยนเป็นโฟลเดอร์ `models` ของ ComfyUI ในเครื่องคุณ เช่น `D:\ComfyUI\models`

จุดอื่นถ้าอยากเปลี่ยน:

| อะไร | บรรทัด |
| --- | --- |
| โฟลเดอร์เซฟคลิป | `$downloadPath = "$HOME\Downloads\clips"` |
| ที่อยู่ aria2 | `& "C:\aria2\aria2c.exe" --conf-path="C:\aria2\aria2.conf"` |
| ชื่อไฟล์คลิป | `-o "%(title)s.%(ext)s"` |

## แยกโฟลเดอร์โมเดลยังไง

ดูคำในลิงก์ เช็กจากบนลงล่าง เจอก่อนชนะ (เช็ก LoRA ก่อน กันไฟล์ LoRA ที่ชื่อมีคำอื่นปน):

| คำในลิงก์ | เซฟที่ |
| --- | --- |
| `lora` `lycoris` `lightning` | `models\loras` |
| `diffusion_models` `unet` | `models\diffusion_models` |
| `checkpoint` | `models\checkpoints` |
| `text_encoders` `clip` `t5` | `models\text_encoders` |
| `vae` | `models\vae` |
| `controlnet` | `models\controlnet` |
| `upscale` `esrgan` `4x` `8x` | `models\upscale_models` |
| `embeddings` `ti_` | `models\embeddings` |
| `hypernetwork` | `models\hypernetworks` |
| `clip_vision` | `models\clip_vision` |
| `ipadapter` | `models\ipadapter` |
| `animatediff` `mm_` | `models\animatediff_models` |
| `gligen` / `photomaker` / `insightface` / `ultralytics` `yolo` | โฟลเดอร์ชื่อเดียวกัน |
| ไม่เจอคำไหนเลย | `models\diffusion_models` (มีเตือนสีเหลือง) |

โฟลเดอร์ปลายทางไม่มี สคริปต์สร้างให้เอง

> ข้อจำกัด: ชื่อไฟล์ไม่มีคำบอกประเภทเลยจะแยกผิดได้ เช่น LoRA ที่ชื่อไม่มี `lora/lightning` จะตกไป `diffusion_models` เพิ่มคำของไฟล์นั้นในบรรทัด `loras?|lycoris|lightning` ได้เลย

## ปัญหาที่เจอบ่อย

| ฟ้อง | แก้ |
| --- | --- |
| `Missing closing '}'` | ไฟล์ไม่ได้เซฟเป็น UTF-8 with BOM |
| `not digitally signed` | `Unblock-File $PROFILE` แล้ว `. $PROFILE` |
| `yt-dlp is not recognized` | ยังไม่เพิ่ม `C:\yt-dlp\` ใน PATH หรือยังไม่ปิดเปิด PowerShell |
| `No module named yt_dlp` | ลง yt-dlp คนละ Python กับที่ `py` ชี้ เช็ก `py -0p` แล้วลงใส่ตัวนั้น |
| `Specify at least one URL` (aria2) | ชื่อไฟล์ดึงไม่ออก มักมาจาก regex `?.*$` ต้องเป็น `\?.*$` |
| โหลดคลิปไม่เข้า | เว็บต้องล็อกอิน / ติด DRM / ลิงก์หมดอายุ ไม่ใช่ที่สคริปต์ ดูเว็บที่รองรับ: `yt-dlp --list-extractors \| Select-String tiktok` |
