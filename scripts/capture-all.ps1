# 批量生成作业截图
# 用法：powershell -File scripts\capture-all.ps1
$ErrorActionPreference = 'Continue'
$cap = Join-Path $PSScriptRoot 'capture.ps1'
$img = 'D:\projects\pi-agent-homework\report\images'
$PI = 'set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH% &&'

$jobs = @(
  @{
    n = '03-model-switch.png'
    t = 'PiShot-S3a'
    c = "$PI echo === pi --list-models (可用模型) === && pi --list-models && echo. && echo === 切换后模型: deepseek-v4-pro === && pi -p `"请用一句话解释持续集成`" --provider deepseek --model deepseek-v4-pro"
    w = 'D:\projects\study\pi-test'
    pw = 3; aw = 16
  },
  @{
    n = '03-thinking-level.png'
    t = 'PiShot-S3b'
    c = "$PI echo === 思考级别: off (默认) === && echo === 思考级别: high === && pi -p `"请用一句话解释持续集成`" --provider deepseek --model deepseek-flash --thinking high"
    w = 'D:\projects\study\pi-test'
    pw = 3; aw = 16
  },
  @{
    n = '04-at-reference.png'
    t = 'PiShot-S4'
    c = "$PI echo === pi -p `"问题`" -- @hello.py  引用代码文件 === && pi -p `"请解释这个文件的功能，说明运行后输出什么。只解释，不修改文件。`" --provider deepseek --model deepseek-flash -- @hello.py"
    w = 'D:\projects\study\pi-test'
    pw = 3; aw = 18
  },
  @{
    n = '05-image-paste.png'
    t = 'PiShot-S5'
    c = "$PI echo === 图片输入测试: pi-image-test.png === && pi -p `"请描述图片中的颜色、形状和数字。`" --provider deepseek --model deepseek-flash -- pi-image-test.png"
    w = 'D:\projects\study\pi-test'
    pw = 3; aw = 18
  },
  @{
    n = '06-extension.png'
    t = 'PiShot-S6'
    c = "$PI echo === pi list --approve (已装插件) === && cd /d D:\projects\study && pi list --approve && echo. && echo === 插件功能试用: 获取 example.com 标题 === && pi -p `"请获取 https://example.com 的页面标题`" --provider deepseek --model deepseek-flash"
    w = 'D:\projects\study'
    pw = 3; aw = 20
  },
  @{
    n = '08-skill-call.png'
    t = 'PiShot-S8b'
    c = "$PI echo === pi list --approve (项目资源) === && pi list --approve && echo. && echo === /skill:pptx 调用 === && pi -p `"/skill:pptx 请说明这个 Skill 的名称、用途和所在目录。`" --provider deepseek --model deepseek-flash"
    w = 'D:\projects\study'
    pw = 3; aw = 20
  }
)

foreach ($j in $jobs) {
  $out = Join-Path $img $j.n
  Write-Host ("--> {0}" -f $j.n)
  & powershell -NoProfile -ExecutionPolicy Bypass -File $cap `
    -Title $j.t -Command $j.c -OutFile $out `
    -WorkDir $j.w -PreWait $j.pw -PostWait $j.aw 2>&1 |
    Where-Object { $_ -match '^OK|error|错误|窗口未出现' } |
    ForEach-Object { Write-Host ("    {0}" -f $_) }
  Start-Sleep -Seconds 2
}
Write-Host "全部完成"
