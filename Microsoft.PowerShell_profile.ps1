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
