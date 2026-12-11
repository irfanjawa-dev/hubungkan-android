# Dialog pemilih perangkat untuk "Hubungkan Perangkat Android".
# Menampilkan semua HP/tablet yang tersambung (USB atau Wi-Fi), lalu menampilkan layar yang dicentang
# di jendela scrcpy masing-masing. Emulator dilewati.
#   -App <folder>        folder berisi adb.exe dan scrcpy.exe (bawaan: .\app di sebelah skrip ini)
#   -Semua               langsung hubungkan semua perangkat yang siap tanpa dialog (untuk skrip)
#   -Daftar              (uji) cetak daftar perangkat lalu keluar
#   -TangkapLayar <png>  (uji) simpan gambar dialog lalu keluar
param(
  [string]$App = (Join-Path $PSScriptRoot 'app'),
  [switch]$Daftar,
  [switch]$Semua,
  [string]$TangkapLayar = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$adb = Join-Path $App 'adb.exe'
$scrcpy = Join-Path $App 'scrcpy.exe'
$folderPengaturan = Join-Path $env:LOCALAPPDATA 'HubungkanAndroid'
$berkasPengaturan = Join-Path $folderPengaturan 'pengaturan.txt'

function Baca-Pengaturan {
  try { return (Test-Path $berkasPengaturan) -and ((Get-Content $berkasPengaturan -ErrorAction Stop) -contains 'langsung-jika-satu=1') } catch { return $false }
}
function Simpan-Pengaturan([bool]$nyala) {
  try {
    New-Item -ItemType Directory -Force $folderPengaturan | Out-Null
    Set-Content -Path $berkasPengaturan -Value ('langsung-jika-satu=' + [int]$nyala) -Encoding ASCII
  } catch { }
}
function Prop([string]$serial, [string]$nama) {
  try { return ((& $adb -s $serial shell getprop $nama 2>$null) -join '').Trim() } catch { return '' }
}
function Bersihkan([string]$t) { return ($t -replace '["\r\n]', '').Trim() }

# Kembalikan @{ Siap = @(perangkat...); Belum = @(serial...) }
function Ambil-Perangkat {
  $keluar = @(& $adb devices -l 2>$null)
  $siap = @(); $belum = @()
  foreach ($b in $keluar) {
    if ($b -match '^(\S+)\s+(device|unauthorized|offline)\b(.*)$') {
      $serial = $Matches[1]; $status = $Matches[2]; $sisa = $Matches[3]
      if ($serial -like 'emulator-*') { continue }
      if ($status -ne 'device') { $belum += $serial; continue }
      $nama = ''
      foreach ($p in 'ro.product.marketname', 'ro.vivo.market.name', 'ro.config.marketing_name', 'ro.product.model') {
        $nama = Bersihkan (Prop $serial $p)
        if ($nama) { break }
      }
      if (-not $nama -and $sisa -match 'model:(\S+)') { $nama = $Matches[1] -replace '_', ' ' }
      if (-not $nama) { $nama = $serial }
      $merek = Bersihkan (Prop $serial 'ro.product.manufacturer')
      if ($merek -and $nama -notlike "$merek*") { $nama = ($merek.Substring(0, 1).ToUpper() + $merek.Substring(1)) + ' ' + $nama }
      $siap += [pscustomobject]@{
        Serial = $serial
        Nama   = $nama
        Cara   = $(if ($serial -match ':\d+$') { 'Wi-Fi' } else { 'USB' })
        Judul  = ('Layar ' + $nama)
      }
    }
  }
  return @{ Siap = $siap; Belum = $belum }
}
function Sudah-Terbuka($p) {
  return [bool](Get-Process scrcpy -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -eq $p.Judul })
}
function Hubungkan($daftar) {
  foreach ($p in $daftar) {
    if (Sudah-Terbuka $p) { continue }
    $arg = @('-s', $p.Serial, '--stay-awake', ('--window-title="' + $p.Judul + '"'), '-m1600', '-b8M')
    Start-Process -FilePath $scrcpy -ArgumentList $arg -WorkingDirectory $App
  }
}

$data = Ambil-Perangkat
if ($Daftar) {
  $data.Siap | Format-Table Serial, Nama, Cara, Judul -AutoSize | Out-String -Width 200
  'Belum diizinkan/offline: ' + ($data.Belum -join ', ')
  return
}
if ($Semua) { Hubungkan $data.Siap; return }
if ($TangkapLayar -eq '' -and $data.Siap.Count -eq 1 -and (Baca-Pengaturan)) {
  Hubungkan $data.Siap
  return
}

# ---------- dialog ----------
$font = New-Object System.Drawing.Font('Segoe UI', 10)
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Hubungkan Perangkat Android'
$form.Font = $font
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false; $form.MinimizeBox = $false
$form.TopMost = $true
$form.ClientSize = New-Object System.Drawing.Size(520, 372)
$form.BackColor = [System.Drawing.Color]::White

$judul = New-Object System.Windows.Forms.Label
$judul.Text = 'Pilih perangkat yang mau ditampilkan'
$judul.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 13)
$judul.Location = New-Object System.Drawing.Point(18, 14); $judul.AutoSize = $true
$form.Controls.Add($judul)

$sub = New-Object System.Windows.Forms.Label
$sub.Text = 'Centang satu atau beberapa. Tiap perangkat dibuka di jendelanya sendiri.'
$sub.ForeColor = [System.Drawing.Color]::FromArgb(91, 107, 130)
$sub.Location = New-Object System.Drawing.Point(20, 46); $sub.Size = New-Object System.Drawing.Size(480, 22)
$form.Controls.Add($sub)

$daftarUI = New-Object System.Windows.Forms.CheckedListBox
$daftarUI.CheckOnClick = $true
$daftarUI.IntegralHeight = $false
$daftarUI.Location = New-Object System.Drawing.Point(20, 76); $daftarUI.Size = New-Object System.Drawing.Size(480, 130)
$daftarUI.BorderStyle = 'FixedSingle'
$form.Controls.Add($daftarUI)

$info = New-Object System.Windows.Forms.Label
$info.Location = New-Object System.Drawing.Point(20, 212); $info.Size = New-Object System.Drawing.Size(480, 68)
$info.ForeColor = [System.Drawing.Color]::FromArgb(180, 83, 9)
$form.Controls.Add($info)

$langsung = New-Object System.Windows.Forms.CheckBox
$langsung.Text = 'Langsung hubungkan bila hanya ada satu perangkat'
$langsung.Location = New-Object System.Drawing.Point(20, 286); $langsung.AutoSize = $true
$langsung.Checked = Baca-Pengaturan
$form.Controls.Add($langsung)

function Tombol($teks, $x, $lebar, $utama) {
  $b = New-Object System.Windows.Forms.Button
  $b.Text = $teks; $b.Location = New-Object System.Drawing.Point($x, 322); $b.Size = New-Object System.Drawing.Size($lebar, 36)
  $b.FlatStyle = 'Flat'
  if ($utama) { $b.BackColor = [System.Drawing.Color]::FromArgb(21, 101, 192); $b.ForeColor = [System.Drawing.Color]::White; $b.FlatAppearance.BorderSize = 0 }
  else { $b.BackColor = [System.Drawing.Color]::White; $b.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(180, 190, 205) }
  $form.Controls.Add($b); return $b
}
$bSegar = Tombol 'Segarkan' 20 92 $false
$bSemua = Tombol 'Pilih semua' 118 104 $false
$bBatal = Tombol 'Batal' 306 80 $false
$bOk = Tombol 'Hubungkan' 392 108 $true
$form.CancelButton = $bBatal

$script:perangkat = @()
function Isi-Daftar {
  $d = Ambil-Perangkat
  $script:perangkat = @($d.Siap)
  $daftarUI.Items.Clear()
  foreach ($p in $script:perangkat) {
    $teks = '{0}    [{1}]  {2}' -f $p.Nama, $p.Cara, $p.Serial
    $terbuka = Sudah-Terbuka $p
    if ($terbuka) { $teks += '   - sudah tampil' }
    [void]$daftarUI.Items.Add($teks, (-not $terbuka))
  }
  $pesan = ''
  if ($script:perangkat.Count -eq 0) {
    $pesan = "Tidak ada HP atau tablet yang siap. Periksa:`n 1. Kabel USB tersambung (harus kabel data)`n 2. Debugging USB aktif di perangkat`n 3. Setujui dialog 'Izinkan debugging USB', lalu klik Segarkan"
  }
  if ($d.Belum.Count -gt 0) {
    $pesan += $(if ($pesan) { "`n" } else { '' }) + 'Menunggu izin di perangkat (setujui dialog debugging USB): ' + ($d.Belum -join ', ')
  }
  $info.Text = $pesan
  $bOk.Enabled = ($script:perangkat.Count -gt 0)
  $bSemua.Enabled = ($script:perangkat.Count -gt 0)
}
Isi-Daftar

$bSegar.Add_Click({ Isi-Daftar })
$bSemua.Add_Click({ for ($i = 0; $i -lt $daftarUI.Items.Count; $i++) { $daftarUI.SetItemChecked($i, $true) } })
$bOk.Add_Click({
  $dipilih = @()
  for ($i = 0; $i -lt $daftarUI.Items.Count; $i++) { if ($daftarUI.GetItemChecked($i)) { $dipilih += $script:perangkat[$i] } }
  if ($dipilih.Count -eq 0) {
    [void][System.Windows.Forms.MessageBox]::Show('Centang minimal satu perangkat dulu.', 'Hubungkan Perangkat Android')
    return
  }
  Simpan-Pengaturan $langsung.Checked
  Hubungkan $dipilih
  $form.Close()
})
$langsung.Add_CheckedChanged({ Simpan-Pengaturan $langsung.Checked })

if ($TangkapLayar -ne '') {
  $form.Show(); [System.Windows.Forms.Application]::DoEvents()
  $bmp = New-Object System.Drawing.Bitmap($form.ClientSize.Width, $form.ClientSize.Height)
  $form.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle(0, 0, $bmp.Width, $bmp.Height)))
  $bmp.Save($TangkapLayar, [System.Drawing.Imaging.ImageFormat]::Png)
  $form.Close(); return
}
[void]$form.ShowDialog()
