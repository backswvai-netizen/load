function load {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Url
    )

    $Url = $Url -replace 'huggingface\.co/(.+)/blob/', 'huggingface.co/$1/resolve/'
    $base = "E:\comfyui\ComfyUI\models"
    $filename = ($Url -split "/")[-1] -replace "\?.*$", ""

    # ========== กรณีเป็นวิดีโอจาก YouTube / X / Facebook ==========
    if ($Url -notmatch "\.(safetensors|gguf|ckpt|pt|pth|bin|onnx|zip)(\?|$)" -and $Url -notmatch "huggingface\.co|civitai\.com") {
        
        $downloadPath = "$HOME\Downloads\clips"
        
        # สร้างโฟลเดอร์ถ้ายังไม่มี
        if (!(Test-Path $downloadPath)) {
            New-Item -ItemType Directory -Path $downloadPath -Force | Out-Null
        }

        Write-Host "ตรวจพบลิงก์วิดีโอ → ใช้ yt-dlp" -ForegroundColor Magenta
        Write-Host "กำลังดาวน์โหลดไปที่: $downloadPath" -ForegroundColor Cyan

        py -m yt_dlp -P $downloadPath -o "%(title)s.%(ext)s" $Url
        return
    }

    # ========== กรณีเป็นโมเดล ComfyUI ==========
    if ($Url -match "diffusion_models|unet") {
        $dir = "$base\diffusion_models"
    }
    elseif ($Url -match "checkpoints?|safetensors.*checkpoint") {
        $dir = "$base\checkpoints"
    }
    elseif ($Url -match "text_encoders|clip|t5xxl|t5") {
        $dir = "$base\text_encoders"
    }
    elseif ($Url -match "vae") {
        $dir = "$base\vae"
    }
    elseif ($Url -match "loras?|lycoris") {
        $dir = "$base\loras"
    }
    elseif ($Url -match "controlnet|control_v") {
        $dir = "$base\controlnet"
    }
    elseif ($Url -match "upscale|esrgan|4x|8x|realesrgan") {
        $dir = "$base\upscale_models"
    }
    elseif ($Url -match "embeddings|textual.?inversion|ti_") {
        $dir = "$base\embeddings"
    }
    elseif ($Url -match "hypernetworks?") {
        $dir = "$base\hypernetworks"
    }
    elseif ($Url -match "clip_vision|clip-vision") {
        $dir = "$base\clip_vision"
    }
    elseif ($Url -match "ip-?adapter|ipadapter") {
        $dir = "$base\ipadapter"
    }
    elseif ($Url -match "animatediff|motion.?module|mm_") {
        $dir = "$base\animatediff_models"
    }
    elseif ($Url -match "gligen") {
        $dir = "$base\gligen"
    }
    elseif ($Url -match "photomaker") {
        $dir = "$base\photomaker"
    }
    elseif ($Url -match "insightface|buffalo|antelope") {
        $dir = "$base\insightface"
    }
    elseif ($Url -match "ultralytics|yolo") {
        $dir = "$base\ultralytics"
    }
    else {
        $dir = "$base\diffusion_models"
        Write-Host "ไม่เจอประเภทโมเดลที่ชัดเจน → เซฟที่ diffusion_models" -ForegroundColor Yellow
    }

    # สร้างโฟลเดอร์ถ้ายังไม่มี
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    Write-Host "กำลังดาวน์โหลดไปที่: $dir\$filename" -ForegroundColor Cyan

    & "C:\aria2\aria2c.exe" --conf-path="C:\aria2\aria2.conf" -d $dir -o $filename $Url
}
