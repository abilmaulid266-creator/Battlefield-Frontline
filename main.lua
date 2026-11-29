require "import"
local AlertDialog = luajava.bindClass("android.app.AlertDialog")
local Context = luajava.bindClass("android.content.Context")
local Looper = luajava.bindClass("android.os.Looper")
local Intent = luajava.bindClass("android.content.Intent")
local Uri = luajava.bindClass("android.net.Uri")
local ClipData = luajava.bindClass("android.content.ClipData")
local Base64 = luajava.bindClass("android.util.Base64")
local System = luajava.bindClass("java.lang.System")
local Typeface = luajava.bindClass("android.graphics.Typeface")
local ctx, current_version = activity or service, "1.6"
local mainHandler = luajava.newInstance("android.os.Handler", Looper.getMainLooper())
math.randomseed(os.time())
local default_audio_dir = "/sdcard/Download/project/Battlefield Frontline/Asset/Audio/"
local lua_dir = "/sdcard/Download/project/Battlefield Frontline"
pcall(function()
if activity and activity.getLuaDir then
lua_dir = activity.getLuaDir()
elseif service and service.getLuaDir then
lua_dir = service.getLuaDir()
end
end)
local folder_audio = lua_dir .. "/Asset/Audio/"
do
local f_audio = luajava.newInstance("java.io.File", folder_audio)
if not f_audio.exists() then f_audio.mkdirs() end
end
local folder_backup = ctx.getExternalFilesDir(nil).getAbsolutePath() .. "/Backup/"
do
local f_backup = luajava.newInstance("java.io.File", folder_backup)
if not f_backup.exists() then f_backup.mkdirs() end
end
local file_backup = folder_backup .. "backup_battle.txt"
local file_naruto_shippuden = "/storage/emulated/0/Download/project/Battlefield Frontline/Naruto Shippuden.lua"
local url_pembaruan = "https://raw.githubusercontent.com/abilmaulid266-creator/Battlefield-Frontline/main/pembaruan%20txt"
local url_github_sound_api = "https://api.github.com/repos/abilmaulid266-creator/Battlefield-Frontline/contents/sound"
local url_github_sound_web = "https://github.com/abilmaulid266-creator/Battlefield-Frontline/tree/main/sound"
local url_github_sound_raw = "https://raw.githubusercontent.com/abilmaulid266-creator/Battlefield-Frontline/main/sound/"
local pref = ctx.getSharedPreferences("BattleExtData", 0)
local set_getar = pref.getBoolean("set_getar", true)
local set_sfx = pref.getBoolean("set_sfx", true)
local set_bgm = pref.getBoolean("set_bgm", true)
local set_medan_perang = pref.getBoolean("set_medan_perang", true)
local set_lagu_copyright = pref.getBoolean("set_lagu_copyright", false)
local volMusik = pref.getFloat("volMusik", 0.5)
local volEfek = pref.getFloat("volEfek", 0.5)
local tts_engine = pref.getString("tts_engine", "")
local tts_voice = pref.getString("tts_voice", "")
local tts_speed = pref.getFloat("tts_speed", 1.0)
local tts_pitch = pref.getFloat("tts_pitch", 1.0)
local waktu_cadangan_terakhir = pref.getString("waktu_cadangan_terakhir", "")
local player = {nama = "", email = "", sandi = "", gender = "Pria", hp = 100, uang = 200000, total_kill = 0}
local riwayat_mati = {}
local koper = {bom = 0, darah = 0, armor = 0, senjata = {}}
local senjata_dipakai = "Pistol Pemula"
local waktu_klaim_harian = pref.getLong("waktu_klaim_harian", 0)
local chapter_sekarang = pref.getInt("chapter_sekarang", 1)
local chapter_misi_aktif = 1
local body_armor_aktif, in_tank, in_helicopter = false, false, false
local in_arena, in_misi, in_arena_pertempuran, in_ninja_warriors = false, false, false, false
local waktu_radar_terakhir, arah_terakhir = 0, "Utara"
local auto_gerak_aktif, auto_gerak_runnable = false, nil
local target_terkunci = nil
local updateUIArenaPertarungan = nil
local sisa_musuh_misi, total_musuh_chapter = 100, 100
local musuh_misi_list = {}
local extState = {
in_turnamen = false,
session_kill_kita = 0,
updateUIArena = nil,
kabinPlayer = nil,
kabinPaused = false,
pos_x = 0,
pos_y = 0,
batas_peta = 1800,
reruntuhan = {}
}
local nama_hari_indonesia = {
[0] = "Minggu",
[1] = "Senin",
[2] = "Selasa",
[3] = "Rabu",
[4] = "Kamis",
[5] = "Jumat",
[6] = "Sabtu"
}
local bulan_indonesia = {
"Januari", "Februari", "Maret", "April", "Mei", "Juni",
"Juli", "Agustus", "September", "Oktober", "November", "Desember"
}
local daftar_level = {
{nama = "Rekrut", kill = 0},
{nama = "Prajurit Junior", kill = 25},
{nama = "Prajurit Senior", kill = 75},
{nama = "Kopral Junior", kill = 150},
{nama = "Kopral Senior", kill = 300},
{nama = "Sersan Junior", kill = 500},
{nama = "Sersan Senior", kill = 800},
{nama = "Letnan Junior", kill = 1200},
{nama = "Letnan Senior", kill = 1800},
{nama = "Kapten Junior", kill = 2600},
{nama = "Kapten Senior", kill = 3600},
{nama = "Mayor Junior", kill = 5000},
{nama = "Mayor Senior", kill = 7000},
{nama = "Letnan Kolonel", kill = 10000},
{nama = "Kolonel", kill = 14000},
{nama = "Jenderal Brigadir", kill = 19000},
{nama = "Jenderal Mayor", kill = 25000},
{nama = "Jenderal Letnan", kill = 32000},
{nama = "Jenderal", kill = 40000},
{nama = "Jenderal Senior", kill = 50000},
{nama = "Pensiun", kill = 65000}
}
local data_senjata = {
["Pisau Tempur"] = {min = 30, max = 50},
["AK-47"] = {min = 60, max = 120}
}
local hadiah_chapter_list = {
100000, 250000, 500000, 750000, 1000000, 1500000, 2000000, 2500000,
3000000, 4000000, 5000000, 6000000, 7000000, 8000000, 9500000
}
local nama_negara_chapter = {
"Australia", "Malaysia", "Singapura", "Filipina", "Thailand",
"Vietnam", "India", "Korea Selatan", "Jepang", "Mesir",
"Inggris", "Prancis", "Jerman", "Rusia", "Amerika Serikat"
}
local musuh_list = {
{nama = "Bandit Hutan", hp = 100, max_hp = 100, armor_hp = 100, x = 220, y = -140, jarak = 260, arah = "Timur", tepi = "Selatan", senjata = "Pistol", d_min = 5, d_max = 12, armor = false, kills = 0},
{nama = "Sniper Elit", hp = 100, max_hp = 100, armor_hp = 100, x = -210, y = 150, jarak = 258, arah = "Barat", tepi = "Utara", senjata = "Sniper", d_min = 25, d_max = 45, armor = true, kills = 0},
{nama = "Bos Mafia", hp = 100, max_hp = 100, armor_hp = 100, x = 140, y = -280, jarak = 313, arah = "Selatan", tepi = "Timur", senjata = "Bom", d_min = 0, d_max = 0, armor = false, kills = 0},
{nama = "Pasukan Bayaran", hp = 100, max_hp = 100, armor_hp = 100, x = 190, y = 120, jarak = 224, arah = "Timur", tepi = "Utara", senjata = "AK-47", d_min = 10, d_max = 60, armor = true, kills = 0},
{nama = "Ninja Bayangan", hp = 100, max_hp = 100, armor_hp = 100, x = -110, y = 190, jarak = 219, arah = "Utara", tepi = "Barat", senjata = "Pistol", d_min = 8, d_max = 15, armor = false, kills = 0},
{nama = "Cyborg Pembunuh", hp = 100, max_hp = 100, armor_hp = 100, x = -310, y = -170, jarak = 353, arah = "Barat", tepi = "Selatan", senjata = "Sniper", d_min = 30, d_max = 60, armor = true, kills = 0},
{nama = "Mutan Ganas", hp = 100, max_hp = 100, armor_hp = 100, x = 240, y = -130, jarak = 272, arah = "Timur", tepi = "Selatan", senjata = "Pistol", d_min = 15, d_max = 30, armor = false, kills = 0},
{nama = "Penembak Jitu", hp = 100, max_hp = 100, armor_hp = 100, x = -140, y = -260, jarak = 295, arah = "Selatan", tepi = "Barat", senjata = "Sniper", d_min = 20, d_max = 40, armor = false, kills = 0},
{nama = "Robot Petarung", hp = 100, max_hp = 100, armor_hp = 100, x = -200, y = 130, jarak = 238, arah = "Barat", tepi = "Utara", senjata = "Bom", d_min = 0, d_max = 0, armor = true, kills = 0},
{nama = "Raja Preman", hp = 100, max_hp = 100, armor_hp = 100, x = 160, y = 270, jarak = 313, arah = "Utara", tepi = "Timur", senjata = "AK-47", d_min = 15, d_max = 70, armor = false, kills = 0},
{nama = "Pasukan Khusus", hp = 100, max_hp = 100, armor_hp = 100, x = 330, y = 160, jarak = 366, arah = "Timur", tepi = "Utara", senjata = "Killer 7 Magnum", d_min = 30, d_max = 50, armor = true, kills = 0},
{nama = "Pemberontak", hp = 100, max_hp = 100, armor_hp = 100, x = -250, y = -140, jarak = 286, arah = "Barat", tepi = "Selatan", senjata = "AK-47", d_min = 15, d_max = 60, armor = false, kills = 0},
{nama = "Juggernaut", hp = 100, max_hp = 100, armor_hp = 100, x = -95, y = 210, jarak = 230, arah = "Utara", tepi = "Barat", senjata = "Bazooka", d_min = 70, d_max = 99, armor = true, kills = 0},
{nama = "Agen Rahasia", hp = 100, max_hp = 100, armor_hp = 100, x = 150, y = -280, jarak = 317, arah = "Selatan", tepi = "Timur", senjata = "Pistol", d_min = 10, d_max = 20, armor = false, kills = 0},
{nama = "Pemburu Hadiah", hp = 100, max_hp = 100, armor_hp = 100, x = 230, y = -120, jarak = 259, arah = "Timur", tepi = "Selatan", senjata = "Killer 7 Magnum", d_min = 25, d_max = 45, armor = true, kills = 0},
{nama = "Penghancur", hp = 100, max_hp = 100, armor_hp = 100, x = -380, y = 210, jarak = 434, arah = "Barat", tepi = "Utara", senjata = "Bazooka", d_min = 60, d_max = 90, armor = true, kills = 0}
}
local tampilkanMenuUtama, tampilkanLogin, tampilkanDaftar
local tampilkanKoperUI, tampilkanKoper, tampilkanMenuMisi
local tampilkanPusatLogistikUI, tampilkanJualItemUI, mulaiAksiMiliter
local gerakMisi, gerakKeArah, tampilkanStatistik, tampilkanDaftarLevel
local tampilkanPengaturan, tampilkanPengaturanUmum, tampilkanPengaturanTTS
local tampilkanPengaturanAudio, tampilkanPilihSuara, tampilkanAudioDatabase
local tampilkanDialogAudioBelumTerunduh
local autoShootRunnable, randomBattleRunnable, autoShootMisiRunnable
local function splitString(inputstr, sep)
local t = {}
for str in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
table.insert(t, str)
end
return t
end
local function formatWaktuIndonesia(timestamp)
local t = os.date("*t", timestamp)
local nama_bulan = bulan_indonesia[t.month] or tostring(t.month)
return string.format("%02d %s %04d, Pukul %02d:%02d:%02d", t.day, nama_bulan, t.year, t.hour, t.min, t.sec)
end
local function dapatkanLevel(total_kill)
local sisa_kill = total_kill % 65000
local current_lvl = 1
for i = #daftar_level, 1, -1 do
if sisa_kill >= daftar_level[i].kill then
current_lvl = i
break
end
end
return daftar_level[current_lvl].nama, current_lvl
end
local myTTS = nil
local function setTTSVoice(voiceName)
if myTTS == nil or voiceName == "" then return end
pcall(function()
local voices = myTTS.getVoices()
if voices ~= nil then
local iter = voices.iterator()
while iter.hasNext() do
local v = iter.next()
if v.getName() == voiceName then
myTTS.setVoice(v)
break
end
end
end
end)
end
local ttsListener = luajava.createProxy("android.speech.tts.TextToSpeech$OnInitListener", {
onInit = function(status)
if status == 0 and myTTS ~= nil then
setTTSVoice(tts_voice)
myTTS.setSpeechRate(tts_speed)
myTTS.setPitch(tts_pitch)
end
end
})
local function inisialisasiTTS()
if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
if tts_engine == "" then
myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener)
else
pcall(function() myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener, tts_engine) end)
if myTTS == nil then
myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener)
end
end
end
inisialisasiTTS()
local function bicaraCustom(teks)
if myTTS ~= nil then
pcall(function() myTTS.speak(teks, 0, nil, nil) end)
elseif service and service.speak then
pcall(function() service.speak(teks) end)
end
end
local function bicara(teks)
if service and service.speak then
pcall(function() service.speak(teks) end)
else
bicaraCustom(teks)
end
end
local bgmLoopPlayer, heliLoopPlayer, medanPerangLoopPlayer, tankLoopPlayer, nwLoopPlayer = nil, nil, nil, nil, nil
local radarPlayer, arenaClickSfxPlayer, tembakSfxPlayer, uangPlayer, lariPlayer = nil, nil, nil, nil, nil
local poolPertarungan = {}
local poolPertarunganIdx, MAX_POOL_PERTARUNGAN = 1, 24
local suara_p_list = {"punch1.mp3", "punch2.mp3", "punch4.mp3", "punch5.mp3", "punch6.mp3"}
local suara_ah_pria_list = {"ah1.mp3", "ah2.mp3", "ah4.mp3", "ah5.mp3", "ah6.mp3"}
local suara_ah_wanita_list = {"ahp1.mp3", "ahp2.mp3", "ahp3.mp3", "ahp4.mp3"}
local waktu_tts_pukulan_terakhir = 0
local peringatan_audio_ditampilkan, isPlayerRunning = false, false
local dialog_audio_belum_terunduh_aktif = false
local ninja_expected_action, nw_meter, nw_uang, lari_position = "", 0, 0, 0
local ninja_timer_runnable, ninja_command_runnable = nil, nil
local function cekFileAudioLokal(nama_file)
local path1 = folder_audio .. nama_file
local f1 = luajava.newInstance("java.io.File", path1)
if f1.exists() and f1.length() > 0 then return path1 end
local path2 = default_audio_dir .. nama_file
local f2 = luajava.newInstance("java.io.File", path2)
if f2.exists() and f2.length() > 0 then return path2 end
return nil
end
local function dapatkanPathAudio(nama_file, abaikanDialogUnduh)
local path = cekFileAudioLokal(nama_file)
if path ~= nil then return path end
if not abaikanDialogUnduh and not peringatan_audio_ditampilkan then
peringatan_audio_ditampilkan = true
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
if tampilkanDialogAudioBelumTerunduh ~= nil then
tampilkanDialogAudioBelumTerunduh(nama_file)
else
bicara("Audio belum terunduh.")
end
end
}))
end
return nil
end
local function terapkanPitchMediaPlayer(mp, pitchVal)
if mp == nil or pitchVal == nil then return end
pcall(function()
local params = mp.getPlaybackParams()
if params == nil then
params = luajava.newInstance("android.media.PlaybackParams")
end
params.setPitch(pitchVal)
mp.setPlaybackParams(params)
end)
end
local function buatGaplessLoopPlayer(filePath, volume, isRandomStart, pitchVal)
local stopped = false
local paused = false
local curVol = volume
local curPitch = pitchVal
local players = {nil, nil}
local ready = {false, false}
local activeIdx = 1
local transitioning = false
local trackDuration = 0
local monitorRunnable = nil
local fadeRunnable = nil
local scheduleMonitor, triggerCrossfade, prepareSlot
local function hitungStartOffset(durMs)
if not isRandomStart then return 0 end
local offset
if math.random(1, 100) <= 80 then
offset = math.random(4000, 8000)
else
offset = math.random(1000, 3999)
end
if durMs ~= nil and durMs > 0 and offset >= durMs - 600 then
offset = math.max(0, math.floor(durMs * 0.35))
end
return offset
end
triggerCrossfade = function(fromIdx)
if stopped or paused or transitioning then return end
transitioning = true
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
local toIdx = (fromIdx == 1) and 2 or 1
local fromMp = players[fromIdx]
local toMp = players[toIdx]
if toMp == nil or not ready[toIdx] then
pcall(function() if toMp ~= nil then toMp.release() end end)
players[toIdx] = nil
ready[toIdx] = false
pcall(function()
prepareSlot(toIdx, true)
toMp = players[toIdx]
end)
end
if toMp == nil then
transitioning = false
return
end
pcall(function()
if curPitch ~= nil then terapkanPitchMediaPlayer(toMp, curPitch) end
toMp.setVolume(curVol * 0.65, curVol * 0.65)
toMp.start()
end)
activeIdx = toIdx
local totalSteps = 4
local stepInterval = 15
local currentStep = 0
fadeRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if stopped or paused then
transitioning = false
return
end
currentStep = currentStep + 1
if currentStep < totalSteps then
local ratio = currentStep / totalSteps
local gainIn = 0.65 + (0.35 * ratio)
local gainOut = math.max(0.0, 1.0 - ratio)
pcall(function()
if fromMp ~= nil then
fromMp.setVolume(curVol * gainOut, curVol * gainOut)
end
end)
pcall(function()
if toMp ~= nil then
toMp.setVolume(curVol * gainIn, curVol * gainIn)
end
end)
mainHandler.postDelayed(fadeRunnable, stepInterval)
else
fadeRunnable = nil
pcall(function()
if toMp ~= nil then
toMp.setVolume(curVol, curVol)
end
end)
pcall(function()
if fromMp ~= nil then
fromMp.stop()
fromMp.release()
end
end)
players[fromIdx] = nil
ready[fromIdx] = false
transitioning = false
pcall(function() prepareSlot(fromIdx, false) end)
scheduleMonitor(toIdx)
end
end
})
mainHandler.postDelayed(fadeRunnable, stepInterval)
end
prepareSlot = function(idx, isInitial)
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setAudioStreamType(3)
mp.setDataSource(filePath)
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function()
if stopped or paused then return end
if activeIdx == idx and not transitioning then
triggerCrossfade(idx)
end
end
}))
if isInitial then
mp.prepare()
local d = mp.getDuration()
if d ~= nil and d > 0 then trackDuration = d end
local off = hitungStartOffset(trackDuration)
if off > 0 then mp.seekTo(off) end
if curPitch ~= nil then terapkanPitchMediaPlayer(mp, curPitch) end
mp.setVolume(curVol, curVol)
players[idx] = mp
ready[idx] = true
else
players[idx] = mp
ready[idx] = false
mp.setVolume(0, 0)
mp.setOnPreparedListener(luajava.createProxy("android.media.MediaPlayer$OnPreparedListener", {
onPrepared = function(prepMp)
if stopped then
pcall(function() prepMp.release() end)
return
end
pcall(function()
local d = prepMp.getDuration()
if d ~= nil and d > 0 then trackDuration = d end
local off = hitungStartOffset(trackDuration)
if off > 0 then
local seekDone = false
prepMp.setOnSeekCompleteListener(luajava.createProxy("android.media.MediaPlayer$OnSeekCompleteListener", {
onSeekComplete = function()
if not seekDone then
seekDone = true
ready[idx] = true
end
end
}))
prepMp.seekTo(off)
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
if not seekDone and not stopped then
seekDone = true
ready[idx] = true
end
end
}), 80)
else
ready[idx] = true
end
end)
end
}))
mp.prepareAsync()
end
end
scheduleMonitor = function(idx)
if stopped or paused then return end
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
monitorRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if stopped or paused or transitioning or activeIdx ~= idx then return end
local curMp = players[idx]
if curMp == nil then return end
local dur = trackDuration
local pos = 0
local okRead = pcall(function()
local d = curMp.getDuration()
if d ~= nil and d > 0 then dur = d end
pos = curMp.getCurrentPosition()
end)
if not okRead or dur <= 0 then return end
local remaining = dur - pos
if remaining <= 75 then
triggerCrossfade(idx)
elseif remaining > 500 then
mainHandler.postDelayed(monitorRunnable, remaining - 300)
else
mainHandler.postDelayed(monitorRunnable, 15)
end
end
})
mainHandler.postDelayed(monitorRunnable, 20)
end
local ok = pcall(function()
prepareSlot(1, true)
activeIdx = 1
players[1].start()
prepareSlot(2, false)
scheduleMonitor(1)
end)
if not ok then
for i = 1, 2 do
pcall(function() if players[i] ~= nil then players[i].release() end end)
players[i] = nil
ready[i] = false
end
pcall(function()
local fb = luajava.newInstance("android.media.MediaPlayer")
fb.setAudioStreamType(3)
fb.setDataSource(filePath)
fb.setLooping(true)
if curPitch ~= nil then terapkanPitchMediaPlayer(fb, curPitch) end
fb.setVolume(curVol, curVol)
fb.prepare()
local d = fb.getDuration()
local off = hitungStartOffset(d)
if off > 0 then fb.seekTo(off) end
fb.start()
players[1] = fb
ready[1] = true
activeIdx = 1
end)
end
return {
setVolume = function(v)
curVol = v
if not transitioning then
pcall(function()
if players[activeIdx] ~= nil then
players[activeIdx].setVolume(v, v)
end
end)
end
end,
setPitch = function(p)
curPitch = p
pcall(function()
if players[activeIdx] ~= nil then
terapkanPitchMediaPlayer(players[activeIdx], p)
end
end)
end,
pause = function()
if stopped or paused then return end
paused = true
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
pcall(function()
if players[activeIdx] ~= nil and players[activeIdx].isPlaying() then
players[activeIdx].pause()
end
end)
end,
resume = function()
if stopped or not paused then return end
paused = false
pcall(function()
if players[activeIdx] ~= nil then
if curPitch ~= nil then terapkanPitchMediaPlayer(players[activeIdx], curPitch) end
players[activeIdx].setVolume(curVol, curVol)
players[activeIdx].start()
end
end)
scheduleMonitor(activeIdx)
end,
isPaused = function()
return paused
end,
seekTo = function(ms)
pcall(function()
local cur = players[activeIdx]
if cur ~= nil then cur.seekTo(ms) end
end)
end,
stop = function()
stopped = true
paused = false
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
if fadeRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(fadeRunnable) end)
fadeRunnable = nil
end
for i = 1, 2 do
pcall(function()
if players[i] ~= nil then
players[i].stop()
players[i].release()
end
end)
players[i] = nil
ready[i] = false
end
end
}
end
local function mainkanBGM(nama_file)
if bgmLoopPlayer ~= nil then
bgmLoopPlayer.stop()
bgmLoopPlayer = nil
end
if not set_bgm then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
bgmLoopPlayer = buatGaplessLoopPlayer(path, volMusik)
end
local function hentikanBGM()
if bgmLoopPlayer ~= nil then
bgmLoopPlayer.stop()
bgmLoopPlayer = nil
end
end
local function mainkanSuaraTembak(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
if tembakSfxPlayer ~= nil then
pcall(function() tembakSfxPlayer.stop() tembakSfxPlayer.release() end)
tembakSfxPlayer = nil
end
pcall(function()
tembakSfxPlayer = luajava.newInstance("android.media.MediaPlayer")
tembakSfxPlayer.setDataSource(path)
tembakSfxPlayer.setVolume(volEfek, volEfek)
tembakSfxPlayer.prepare()
tembakSfxPlayer.start()
tembakSfxPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
if tembakSfxPlayer == m then tembakSfxPlayer = nil end
end
}))
end)
end
local function mainkanEfek(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
if in_arena then
if nama_file == "dapat uang.ogg" then
if uangPlayer ~= nil then
pcall(function() uangPlayer.stop() uangPlayer.release() end)
uangPlayer = nil
end
pcall(function()
uangPlayer = luajava.newInstance("android.media.MediaPlayer")
uangPlayer.setDataSource(path)
uangPlayer.setVolume(volEfek, volEfek)
uangPlayer.prepare()
uangPlayer.start()
uangPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
if uangPlayer == m then uangPlayer = nil end
end
}))
end)
else
if arenaClickSfxPlayer ~= nil then
pcall(function() arenaClickSfxPlayer.stop() arenaClickSfxPlayer.release() end)
arenaClickSfxPlayer = nil
end
pcall(function()
arenaClickSfxPlayer = luajava.newInstance("android.media.MediaPlayer")
arenaClickSfxPlayer.setDataSource(path)
arenaClickSfxPlayer.setVolume(volEfek, volEfek)
arenaClickSfxPlayer.prepare()
arenaClickSfxPlayer.start()
arenaClickSfxPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
if arenaClickSfxPlayer == m then arenaClickSfxPlayer = nil end
end
}))
end)
end
return
end
pcall(function()
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setDataSource(path)
mp.setVolume(volEfek, volEfek)
mp.prepare()
mp.start()
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m) m.release() end
}))
end)
end
local function mainkanEfekPertempuran(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
pcall(function()
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setDataSource(path)
mp.setVolume(volEfek, volEfek)
mp.prepare()
mp.start()
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m) m.release() end
}))
end)
end
local function mainkanEfekPoolPertarungan(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
pcall(function()
local oldMp = poolPertarungan[poolPertarunganIdx]
if oldMp ~= nil then
pcall(function() oldMp.stop() oldMp.release() end)
end
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setDataSource(path)
mp.setVolume(volEfek, volEfek)
mp.prepare()
mp.start()
poolPertarungan[poolPertarunganIdx] = mp
poolPertarunganIdx = (poolPertarunganIdx % MAX_POOL_PERTARUNGAN) + 1
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
pcall(function() m.release() end)
for k, v in pairs(poolPertarungan) do
if v == m then poolPertarungan[k] = nil end
end
end
}))
end)
end
local function mainkanSuaraPukulanAcak(isWanita)
local f_punch = suara_p_list[math.random(1, #suara_p_list)]
local f_ah
if isWanita then
f_ah = suara_ah_wanita_list[math.random(1, #suara_ah_wanita_list)]
else
f_ah = suara_ah_pria_list[math.random(1, #suara_ah_pria_list)]
end
mainkanEfekPoolPertarungan(f_punch)
mainkanEfekPoolPertarungan(f_ah)
end
local function mainkanSuaraLariPemain()
if not set_sfx or isPlayerRunning then return end
local path = dapatkanPathAudio("running.mp3")
if path == nil then return end
pcall(function()
if lariPlayer == nil then
lariPlayer = luajava.newInstance("android.media.MediaPlayer")
lariPlayer.setDataSource(path)
lariPlayer.setVolume(1.0, 1.0)
lariPlayer.prepare()
lariPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function()
lari_position = 0
isPlayerRunning = false
end
}))
end
lariPlayer.seekTo(lari_position)
lariPlayer.start()
isPlayerRunning = true
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
if isPlayerRunning and lariPlayer ~= nil then
pcall(function()
lariPlayer.pause()
lari_position = lariPlayer.getCurrentPosition()
end)
isPlayerRunning = false
end
end
}), math.random(2000, 6000))
end)
end
extState.perbaruiAkustikKabin = function(sedangBergerak)
if not set_sfx or not (in_tank or in_helicopter) then return end
local targetVol = volEfek
local targetPitch = 1.0
if in_tank then
targetVol = sedangBergerak and math.min(1.0, volEfek * 1.05) or (volEfek * 0.85)
targetPitch = sedangBergerak and 0.92 or 0.80
if tankLoopPlayer ~= nil then
tankLoopPlayer.setVolume(sedangBergerak and math.min(0.45, volEfek * 0.5) or math.min(0.28, volEfek * 0.3))
tankLoopPlayer.setPitch(sedangBergerak and 0.98 or 0.84)
end
elseif in_helicopter then
targetVol = sedangBergerak and math.min(1.0, volEfek * 1.0) or (volEfek * 0.82)
targetPitch = sedangBergerak and 1.22 or 1.10
if heliLoopPlayer ~= nil then
heliLoopPlayer.setVolume(sedangBergerak and (volEfek * 0.58) or (volEfek * 0.40))
heliLoopPlayer.setPitch(sedangBergerak and 1.04 or 0.92)
end
end
if extState.kabinPlayer ~= nil then
extState.kabinPlayer.setPitch(targetPitch)
extState.kabinPlayer.setVolume(targetVol)
if extState.kabinPlayer.isPaused() then
extState.kabinPlayer.resume()
end
extState.kabinPaused = false
else
local path = dapatkanPathAudio("Kabin.mp3")
if path ~= nil then
extState.kabinPlayer = buatGaplessLoopPlayer(path, targetVol, false, targetPitch)
extState.kabinPaused = false
end
end
end
extState.mulaiAtauLanjutSuaraKabin = function()
extState.perbaruiAkustikKabin(true)
end
extState.jedaSuaraKabin = function()
if in_tank or in_helicopter then
extState.perbaruiAkustikKabin(false)
elseif extState.kabinPlayer ~= nil then
extState.kabinPlayer.pause()
extState.kabinPaused = true
end
end
extState.hentikanSuaraKabin = function()
if extState.kabinPlayer ~= nil then
extState.kabinPlayer.stop()
extState.kabinPlayer = nil
end
extState.kabinPaused = false
end
local function mainkanSuaraTank()
if not set_sfx then return end
if tankLoopPlayer == nil then
local path = dapatkanPathAudio("Tank.ogg")
if path ~= nil then
tankLoopPlayer = buatGaplessLoopPlayer(path, math.min(0.28, volEfek * 0.3), false, 0.84)
end
end
extState.perbaruiAkustikKabin(false)
end
local function hentikanSuaraTank()
if tankLoopPlayer ~= nil then
tankLoopPlayer.stop()
tankLoopPlayer = nil
end
if not in_helicopter then
extState.hentikanSuaraKabin()
end
end
local function playHeli(custom_vol)
if not set_sfx then return end
local v = custom_vol or volEfek
local p = in_helicopter and 0.92 or 1.0
if heliLoopPlayer ~= nil then
heliLoopPlayer.setPitch(p)
heliLoopPlayer.setVolume(in_helicopter and (v * 0.40) or v)
else
local path = dapatkanPathAudio("Helikopter.mp3")
if path ~= nil then
heliLoopPlayer = buatGaplessLoopPlayer(path, in_helicopter and (v * 0.40) or v, false, p)
end
end
if in_helicopter then
extState.perbaruiAkustikKabin(false)
end
end
local function stopHeli()
if heliLoopPlayer ~= nil then
heliLoopPlayer.stop()
heliLoopPlayer = nil
end
if not in_tank then
extState.hentikanSuaraKabin()
end
end
local function playRadar()
if not set_sfx then return end
if radarPlayer ~= nil then
pcall(function() radarPlayer.stop() radarPlayer.release() end)
radarPlayer = nil
end
local path = dapatkanPathAudio("radar.mp3")
if path == nil then return end
pcall(function()
radarPlayer = luajava.newInstance("android.media.MediaPlayer")
radarPlayer.setDataSource(path)
radarPlayer.setVolume(volEfek, volEfek)
radarPlayer.prepare()
radarPlayer.start()
radarPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
radarPlayer = nil
end
}))
end)
end
local function stopRadar()
if radarPlayer ~= nil then
pcall(function() radarPlayer.stop() radarPlayer.release() end)
radarPlayer = nil
end
end
local function playMedanPerang()
if not set_sfx or not set_medan_perang or medanPerangLoopPlayer ~= nil then return end
local path = dapatkanPathAudio("perang.mp3")
if path ~= nil then
medanPerangLoopPlayer = buatGaplessLoopPlayer(path, volEfek)
end
end
local function stopMedanPerang()
if medanPerangLoopPlayer ~= nil then
medanPerangLoopPlayer.stop()
medanPerangLoopPlayer = nil
end
end
local function hentikanAutoGerak()
auto_gerak_aktif = false
if auto_gerak_runnable ~= nil then
mainHandler.removeCallbacks(auto_gerak_runnable)
auto_gerak_runnable = nil
end
extState.jedaSuaraKabin()
end
local function hentikanSemuaSuaraArena()
hentikanAutoGerak()
extState.hentikanSuaraKabin()
stopHeli()
stopMedanPerang()
hentikanSuaraTank()
stopRadar()
if autoShootRunnable ~= nil then
mainHandler.removeCallbacks(autoShootRunnable)
end
if tembakSfxPlayer ~= nil then
pcall(function() tembakSfxPlayer.stop() tembakSfxPlayer.release() end)
tembakSfxPlayer = nil
end
if arenaClickSfxPlayer ~= nil then
pcall(function() arenaClickSfxPlayer.stop() arenaClickSfxPlayer.release() end)
arenaClickSfxPlayer = nil
end
if uangPlayer ~= nil then
pcall(function() uangPlayer.stop() uangPlayer.release() end)
uangPlayer = nil
end
if lariPlayer ~= nil then
pcall(function() lariPlayer.stop() lariPlayer.release() end)
lariPlayer = nil
end
for k, mp in pairs(poolPertarungan) do
pcall(function() if mp ~= nil then mp.stop() mp.release() end end)
poolPertarungan[k] = nil
end
poolPertarunganIdx = 1
lari_position, isPlayerRunning = 0, false
end
local function getar(ms)
if not set_getar then return end
local vibrator = ctx.getSystemService(Context.VIBRATOR_SERVICE)
if vibrator then vibrator.vibrate(ms) end
end
local function getarPanjang()
getar(1200)
end
local function putarBGMArena()
if set_lagu_copyright then
mainkanBGM("The Reason (256kbps).mp3")
else
local bgmArena = {
"Free Hybrid Noir Music Justify the Lie Royalty Free (320kbps).mp3",
"Ultra by Savfk [CC-BY royalty free music - intense epic sci-fi] (320kbps).mp3",
"background3.nzr.mp3"
}
mainkanBGM(bgmArena[math.random(1, #bgmArena)])
end
end
local function pulihkanBGMSetelahLogistik()
if in_arena then
putarBGMArena()
elseif in_arena_pertempuran then
mainkanBGM("Battle Of The Beast.mp3")
elseif in_misi then
mainkanBGM("Signal to Noise (320kbps).mp3")
else
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
end
local dialogStack = {}
local function tampilkanDialog(dialog)
if service then dialog.getWindow().setType(2032) end
dialog.show()
table.insert(dialogStack, dialog)
return dialog
end
local function tutupDialog(dialog)
if dialog ~= nil then
pcall(function() dialog.dismiss() end)
end
end
local function tutupSemuaDialog()
for _, d in ipairs(dialogStack) do
tutupDialog(d)
end
dialogStack = {}
end
local function bersihkanSemuaResource()
tutupSemuaDialog()
hentikanBGM()
hentikanSemuaSuaraArena()
if _G.hentikanSemuaNaruto ~= nil then pcall(function() _G.hentikanSemuaNaruto() end) end
if auto_gerak_runnable ~= nil then mainHandler.removeCallbacks(auto_gerak_runnable) end
if autoShootMisiRunnable ~= nil then mainHandler.removeCallbacks(autoShootMisiRunnable) end
if autoShootRunnable ~= nil then mainHandler.removeCallbacks(autoShootRunnable) end
if randomBattleRunnable ~= nil then mainHandler.removeCallbacks(randomBattleRunnable) end
if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
if nwLoopPlayer ~= nil then nwLoopPlayer.stop() nwLoopPlayer = nil end
if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
in_arena_pertempuran = false
extState.in_turnamen = false
extState.updateUIArena = nil
updateUIArenaPertarungan = nil
end
local function keluarDariGame()
bersihkanSemuaResource()
if activity then pcall(function() activity.finish() end) end
end
local function restartAplikasi()
bersihkanSemuaResource()
pcall(function()
local intent = ctx.getPackageManager().getLaunchIntentForPackage(ctx.getPackageName())
intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
ctx.startActivity(intent)
if activity then activity.finish() end
end)
end
local function buatTombol(teks, aksi, soundOverride)
local btn = luajava.newInstance("android.widget.Button", ctx)
btn.setAllCaps(false)
btn.setText(teks)
btn.setTextSize(16)
btn.setPadding(28, 25, 28, 25)
btn.setFocusable(true)
btn.setClickable(true)
pcall(function()
local lp = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
lp.setMargins(0, 5, 0, 5)
btn.setLayoutParams(lp)
end)
btn.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function(v)
if soundOverride == "NONE" then
elseif soundOverride then
mainkanEfek(soundOverride)
elseif in_arena_pertempuran then
if teks ~= "Pukul" then
mainkanEfek("Tombolgame.rnz.mp3")
end
elseif teks ~= "Tembak" and teks ~= "Pukul" and teks ~= "Utara" and teks ~= "Selatan" and teks ~= "Timur" and teks ~= "Barat" then
mainkanEfek("tombol.nzr.mp3")
end
aksi(v)
end
}))
return btn
end
local function buatTeks(teks)
local tv = luajava.newInstance("android.widget.TextView", ctx)
tv.setText(teks)
tv.setTextSize(16)
tv.setPadding(14, 10, 14, 10)
pcall(function()
local lp = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
tv.setLayoutParams(lp)
end)
return tv
end
local function simpanData()
local editor = pref.edit()
editor.putString("nama", player.nama)
editor.putString("email", player.email)
editor.putString("sandi", player.sandi)
editor.putString("gender", player.gender)
editor.putInt("hp", player.hp)
editor.putInt("uang", math.floor(player.uang))
editor.putInt("total_kill", player.total_kill)
local temp_mati = {}
for k, v in pairs(riwayat_mati) do
table.insert(temp_mati, k .. "=" .. v)
end
editor.putString("riwayat_mati", table.concat(temp_mati, ","))
editor.putInt("bom", koper.bom)
editor.putInt("darah", koper.darah)
editor.putInt("armor", koper.armor)
editor.putString("senjata_dipakai", senjata_dipakai)
if #koper.senjata > 0 then
editor.putString("senjata_list", table.concat(koper.senjata, ","))
else
editor.putString("senjata_list", "Pistol Pemula")
end
editor.putBoolean("set_getar", set_getar)
editor.putBoolean("set_sfx", set_sfx)
editor.putBoolean("set_bgm", set_bgm)
editor.putBoolean("set_medan_perang", set_medan_perang)
editor.putBoolean("set_lagu_copyright", set_lagu_copyright)
editor.putFloat("volMusik", volMusik)
editor.putFloat("volEfek", volEfek)
editor.putLong("waktu_klaim_harian", waktu_klaim_harian)
editor.putInt("chapter_sekarang", chapter_sekarang)
editor.putString("tts_engine", tts_engine)
editor.putString("tts_voice", tts_voice)
editor.putFloat("tts_speed", tts_speed)
editor.putFloat("tts_pitch", tts_pitch)
editor.commit()
end
local function muatData()
player.nama = pref.getString("nama", "")
player.email = pref.getString("email", "")
player.sandi = pref.getString("sandi", "")
player.gender = pref.getString("gender", "Pria")
player.hp = pref.getInt("hp", 100)
player.uang = pref.getInt("uang", 200000)
player.total_kill = pref.getInt("total_kill", 0)
local riwayat_str = pref.getString("riwayat_mati", "")
riwayat_mati = {}
if riwayat_str ~= "" then
for k, v in string.gmatch(riwayat_str, "([^,]+)=([^,]+)") do
riwayat_mati[k] = tonumber(v)
end
end
koper.bom = pref.getInt("bom", 0)
koper.darah = pref.getInt("darah", 0)
koper.armor = pref.getInt("armor", 0)
senjata_dipakai = pref.getString("senjata_dipakai", "Pistol Pemula")
local saved_senjata = pref.getString("senjata_list", "Pistol Pemula")
koper.senjata = splitString(saved_senjata, ",")
waktu_klaim_harian = pref.getLong("waktu_klaim_harian", 0)
chapter_sekarang = pref.getInt("chapter_sekarang", 1)
tts_engine = pref.getString("tts_engine", "")
tts_voice = pref.getString("tts_voice", "")
tts_speed = pref.getFloat("tts_speed", 1.0)
tts_pitch = pref.getFloat("tts_pitch", 1.0)
set_lagu_copyright = pref.getBoolean("set_lagu_copyright", false)
set_medan_perang = pref.getBoolean("set_medan_perang", true)
waktu_cadangan_terakhir = pref.getString("waktu_cadangan_terakhir", "")
local new_senjata = {}
for _, w in ipairs(koper.senjata) do
if w ~= "Killer Magnum" then
table.insert(new_senjata, w)
end
end
koper.senjata = new_senjata
if senjata_dipakai == "Killer Magnum" then
senjata_dipakai = "Pistol Pemula"
end
simpanData()
end
local function catatKematian(nama_musuh)
local nama_bersih = string.gsub(nama_musuh, " %d+$", "")
if not riwayat_mati[nama_bersih] then
riwayat_mati[nama_bersih] = 0
end
riwayat_mati[nama_bersih] = riwayat_mati[nama_bersih] + 1
simpanData()
end
local function dapatkanInfoWaktuCadangan()
if waktu_cadangan_terakhir ~= "" then
return waktu_cadangan_terakhir
end
local f_cek = luajava.newInstance("java.io.File", file_backup)
if f_cek.exists() then
local last_mod = math.floor(f_cek.lastModified() / 1000)
if last_mod > 0 then
return formatWaktuIndonesia(last_mod)
end
end
return "Belum pernah dicadangkan"
end
local function dapatkanFileSuaraSenjataPemain()
if in_tank then
return "roket.mp3"
elseif in_helicopter then
return "senjatamusuh2.nzr.mp3"
elseif senjata_dipakai == "Bazooka" then
return "Bazook.mp3"
elseif senjata_dipakai == "Killer 7 Magnum" then
return "killer 7 Magnum.mp3"
elseif senjata_dipakai == "Sniper Rifle" or senjata_dipakai == "Sniper" then
return "sniper rifle sound effect.mp3"
elseif senjata_dipakai == "AK-47" then
return "AK 47.mp3"
else
return "senjatasaya4.nzr.mp3"
end
end
local function hitungDamagePemain(target_max_hp)
local damageKita = 10
local isCrit = false
if in_helicopter then
damageKita = 4
if math.random(1, 100) <= 2 then
damageKita = damageKita * 3
isCrit = true
end
elseif in_tank then
damageKita = math.random(math.floor(target_max_hp * 0.07), math.floor(target_max_hp * 0.12))
elseif senjata_dipakai == "Bazooka" then
damageKita = 99999
elseif senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then
damageKita = math.random(math.floor(target_max_hp * 0.10), math.floor(target_max_hp * 0.15))
elseif senjata_dipakai == "Killer 7 Magnum" then
damageKita = math.random(math.floor(target_max_hp * 0.20), math.floor(target_max_hp * 0.25))
if math.random(1, 100) <= 15 then
damageKita = damageKita * 3
isCrit = true
end
elseif senjata_dipakai == "Pistol Pemula" or string.find(senjata_dipakai, "Pistol") then
damageKita = math.random(10, 25)
else
local ds = data_senjata[senjata_dipakai]
if ds then
damageKita = math.random(ds.min, ds.max)
end
end
if damageKita < 1 then damageKita = 1 end
return damageKita, isCrit
end
local function hitungArahDanTepi2D(px, py, tx, ty)
local dx = tx - px
local dy = ty - py
local jarak = math.max(10, math.floor(math.sqrt(dx * dx + dy * dy)))
local arah_utama, arah_tepi = "Utara", ""
if math.abs(dx) >= math.abs(dy) then
arah_utama = (dx >= 0) and "Timur" or "Barat"
if dy >= 12 then
arah_tepi = "Utara"
elseif dy <= -12 then
arah_tepi = "Selatan"
end
else
arah_utama = (dy >= 0) and "Utara" or "Selatan"
if dx >= 12 then
arah_tepi = "Timur"
elseif dx <= -12 then
arah_tepi = "Barat"
end
end
return jarak, arah_utama, arah_tepi
end
local function sinkronPosisiMusuhArena()
for _, m in ipairs(musuh_list) do
if m.hp > 0 then
local j, a, t = hitungArahDanTepi2D(extState.pos_x, extState.pos_y, m.x, m.y)
m.jarak = j
m.arah = a
m.tepi = t
end
end
end
extState.resetPeta = function(batas_wilayah)
extState.pos_x = 0
extState.pos_y = 0
extState.batas_peta = batas_wilayah or 1800
extState.reruntuhan = {}
local batas_ruin = math.max(200, extState.batas_peta - 150)
local digunakan = {["0,0"] = true}
for i = 1, 28 do
local rx = math.random(-math.floor(batas_ruin / 10), math.floor(batas_ruin / 10)) * 10
local ry = math.random(-math.floor(batas_ruin / 10), math.floor(batas_ruin / 10)) * 10
local kunci = rx .. "," .. ry
if not digunakan[kunci] then
digunakan[kunci] = true
table.insert(extState.reruntuhan, {x = rx, y = ry})
end
end
end
extState.cekLangkahPeta = function(arah_tujuan)
local nx, ny = extState.pos_x, extState.pos_y
if arah_tujuan == "Utara" then
ny = ny + 10
elseif arah_tujuan == "Selatan" then
ny = ny - 10
elseif arah_tujuan == "Timur" then
nx = nx + 10
elseif arah_tujuan == "Barat" then
nx = nx - 10
end
if nx > extState.batas_peta or nx < -extState.batas_peta or ny > extState.batas_peta or ny < -extState.batas_peta then
return false, "mentok"
end
for _, r in ipairs(extState.reruntuhan) do
if r.x == nx and r.y == ny then
return false, "reruntuhan"
end
end
extState.pos_x = nx
extState.pos_y = ny
return true, "aman"
end
extState.bukaSinyal = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("SINYAL PERTEMPURAN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
local nama_kita = (player.nama ~= nil and player.nama ~= "") and player.nama or "Kamu"
local teksKillKita = buatTeks("Kamu (" .. nama_kita .. "): " .. extState.session_kill_kita .. " kali membunuh")
teksKillKita.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(teksKillKita)
local subMusuh = buatTeks("\nDaftar Kill Musuh:")
subMusuh.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(subMusuh)
local daftar_tts = {}
for _, m in ipairs(musuh_list) do
local k_musuh = m.kills or 0
layout.addView(buatTeks(m.nama .. ": " .. k_musuh .. " kali membunuh"))
table.insert(daftar_tts, m.nama .. " membunuh " .. k_musuh .. " kali")
end
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialog = AlertDialog.Builder(ctx).setView(scroll).create()
layout.addView(buatTombol("Tutup", function() dialog.dismiss() end))
tampilkanDialog(dialog)
bicaraCustom("Sinyal. Kamu membunuh " .. extState.session_kill_kita .. " kali. " .. table.concat(daftar_tts, ". ") .. ".")
end
extState.toggleKunciRadarTekanLama = function()
if target_terkunci ~= nil then
local nama_lepas = target_terkunci.nama
target_terkunci = nil
mainHandler.removeCallbacks(autoShootRunnable)
getar(80)
bicaraCustom("Kunci pada " .. nama_lepas .. " dilepaskan.")
return
end
local max_jarak = 60
if not in_arena_pertempuran then
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
end
local kandidat = nil
local jarak_terdekat = 999999
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then
local skor_jarak = musuh.jarak - ((musuh.arah == arah_terakhir or musuh.tepi == arah_terakhir) and 5 or 0)
if skor_jarak < jarak_terdekat then
jarak_terdekat = skor_jarak
kandidat = musuh
end
end
end
if kandidat ~= nil then
target_terkunci = kandidat
getar(100)
bicaraCustom(kandidat.nama .. " terkunci. Bersiap!")
mainHandler.removeCallbacks(autoShootRunnable)
local jeda_awal = in_arena_pertempuran and math.random(700, 900) or 1500
mainHandler.postDelayed(autoShootRunnable, jeda_awal)
else
bicaraCustom("Tidak ada musuh di jangkauan radar untuk dikunci.")
end
end
local function mulaiAutoGerak(arah, mode)
auto_gerak_aktif = true
arah_terakhir = arah
local tick_speed = 400
if in_tank then
tick_speed = 300
elseif in_helicopter then
tick_speed = 500
end
if auto_gerak_runnable ~= nil then
mainHandler.removeCallbacks(auto_gerak_runnable)
end
local ada_musuh_awal, terhalang_awal = false, false
if mode == "arena" or mode == "arena_pertempuran" then
ada_musuh_awal, terhalang_awal = gerakKeArah(arah_terakhir, true)
else
ada_musuh_awal, terhalang_awal = gerakMisi(arah_terakhir, true)
end
if terhalang_awal or ada_musuh_awal then
hentikanAutoGerak()
return
end
extState.mulaiAtauLanjutSuaraKabin()
auto_gerak_runnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if not auto_gerak_aktif or not (in_tank or in_helicopter) then
extState.jedaSuaraKabin()
return
end
local ada_musuh, terhalang = false, false
if mode == "arena" or mode == "arena_pertempuran" then
ada_musuh, terhalang = gerakKeArah(arah_terakhir, true)
else
ada_musuh, terhalang = gerakMisi(arah_terakhir, true)
end
if ada_musuh or terhalang then
hentikanAutoGerak()
else
extState.mulaiAtauLanjutSuaraKabin()
mainHandler.postDelayed(auto_gerak_runnable, tick_speed)
end
end
})
mainHandler.postDelayed(auto_gerak_runnable, tick_speed)
end
local function prosesMusuhMati(musuh, hadiah)
musuh.hp = 0
player.uang = player.uang + hadiah
player.total_kill = player.total_kill + 1
extState.session_kill_kita = extState.session_kill_kita + 1
simpanData()
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
musuh.hp = musuh.max_hp
musuh.armor_hp = 100
musuh.armor = (math.random(1, 2) == 1)
musuh.x = math.max(-extState.batas_peta + 60, math.min(extState.batas_peta - 60, extState.pos_x + math.random(-550, 550)))
musuh.y = math.max(-extState.batas_peta + 60, math.min(extState.batas_peta - 60, extState.pos_y + math.random(-550, 550)))
sinkronPosisiMusuhArena()
end
}), 60000)
end
autoShootRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if target_terkunci ~= nil and target_terkunci.hp > 0 and player.hp > 0 and (in_arena or in_arena_pertempuran) then
if in_arena_pertempuran then
getar(30)
mainkanSuaraPukulanAcak(player.gender == "Wanita")
player.hp = player.hp - 1
if player.hp < 0 then player.hp = 0 end
if updateUIArenaPertarungan then updateUIArenaPertarungan() end
local now = System.currentTimeMillis()
if now - waktu_tts_pukulan_terakhir >= 2500 then
bicaraCustom(target_terkunci.nama .. " memukul! Darah sisa " .. player.hp)
waktu_tts_pukulan_terakhir = now
end
else
getar(300)
local file_kena = (player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3"
if target_terkunci.senjata == "Bom" then
if math.random(1, 4) == 1 then
mainkanEfekPertempuran("bom.nzr.mp3")
bicaraCustom(target_terkunci.nama .. " melempar BOM!")
player.hp = 0
else
mainkanEfekPertempuran(file_kena)
if body_armor_aktif then
bicaraCustom(target_terkunci.nama .. " menembak, tapi ditahan Body Armor!")
else
player.hp = player.hp - math.random(target_terkunci.d_min, target_terkunci.d_max)
if player.hp < 0 then player.hp = 0 end
bicaraCustom(target_terkunci.nama .. " menembak! Darah sisa " .. player.hp)
end
end
else
mainkanEfekPertempuran(file_kena)
if body_armor_aktif then
bicaraCustom("Tembakan " .. target_terkunci.nama .. " ditahan Body Armor!")
else
player.hp = player.hp - math.random(target_terkunci.d_min, target_terkunci.d_max)
if player.hp < 0 then player.hp = 0 end
bicaraCustom(target_terkunci.nama .. " menembak! Darah sisa " .. player.hp)
end
end
if extState.updateUIArena then extState.updateUIArena() end
simpanData()
end
if player.hp <= 0 then
target_terkunci.kills = (target_terkunci.kills or 0) + 1
catatKematian(target_terkunci.nama)
getarPanjang()
local file_mati
if in_arena_pertempuran then
file_mati = (player.gender == "Wanita") and "mati perempuan01.mp3" or "mati07.mp3"
else
file_mati = (player.gender == "Wanita") and "mati perempuan.mp3" or "KO.nzr.mp3"
end
mainkanEfek(file_mati)
bicaraCustom("Kamu dibunuh oleh " .. target_terkunci.nama .. ".")
in_arena = false
extState.in_turnamen = false
in_arena_pertempuran = false
extState.updateUIArena = nil
updateUIArenaPertarungan = nil
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
hentikanSemuaSuaraArena()
pref.edit().putLong("waktu_mati", os.time()).commit()
player.hp = 100
simpanData()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
else
local jeda_serang = in_arena_pertempuran and math.random(700, 900) or 2500
mainHandler.postDelayed(autoShootRunnable, jeda_serang)
end
end
end
})
randomBattleRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if in_arena or in_arena_pertempuran then
for _, m in ipairs(musuh_list) do
if m.hp > 0 and math.random(1, 100) <= 45 then
m.x = math.max(-extState.batas_peta + 40, math.min(extState.batas_peta - 40, m.x + math.random(-65, 65)))
m.y = math.max(-extState.batas_peta + 40, math.min(extState.batas_peta - 40, m.y + math.random(-65, 65)))
end
end
sinkronPosisiMusuhArena()
local hidup = {}
for _, m in ipairs(musuh_list) do
if m.hp > 0 then table.insert(hidup, m) end
end
if #hidup >= 2 and math.random(1, 3) == 1 then
local p1 = hidup[math.random(1, #hidup)]
local p2 = hidup[math.random(1, #hidup)]
if p1 ~= p2 then
p2.hp = p2.hp - math.random(10, 30)
if p2.hp <= 0 then
p2.hp = 0
p1.kills = (p1.kills or 0) + 1
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function() p2.hp = p2.max_hp end
}), 60000)
end
end
end
mainHandler.postDelayed(randomBattleRunnable, 7000)
end
end
})
gerakKeArah = function(arah_tujuan, is_auto)
arah_terakhir = arah_tujuan
local bisa_jalan, alasan = extState.cekLangkahPeta(arah_tujuan)
if not bisa_jalan then
if is_auto then hentikanAutoGerak() end
getar(120)
if alasan == "mentok" then
bicaraCustom("Mentok di tepi batas wilayah " .. string.lower(arah_tujuan) .. ", coba arah lain.")
else
bicaraCustom("Ada reruntuhan di " .. string.lower(arah_tujuan) .. ", coba arah lain.")
end
return false, true
end
if not in_helicopter and not in_tank then mainkanSuaraLariPemain() end
local max_jarak = 60
if not in_arena_pertempuran then
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
end
local radarDimainkan, enemy_in_range = false, false
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 then
local prev_jarak = musuh.jarak
local j, a, t = hitungArahDanTepi2D(extState.pos_x, extState.pos_y, musuh.x, musuh.y)
musuh.jarak = j
musuh.arah = a
musuh.tepi = t
if musuh.jarak <= max_jarak then
enemy_in_range = true
if prev_jarak > max_jarak and not radarDimainkan then
local now = System.currentTimeMillis()
if now - waktu_radar_terakhir > 1500 then
bicaraCustom(musuh.nama .. " ketemu dan masuk di jangkauan radar!")
playRadar()
waktu_radar_terakhir = now
end
radarDimainkan = true
end
end
end
end
return enemy_in_range, false
end
local function bukaRadar()
local ada_musuh, max_jarak = false, 60
if not in_arena_pertempuran then
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
end
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then ada_musuh = true end
end
if not ada_musuh then
bicaraCustom("tidak ada musuh di jangkauan radar")
return
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
local lblRadar = buatTeks("RADAR")
lblRadar.setGravity(1)
lblRadar.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lblRadar)
layout.addView(buatTeks("Ketuk di bawah untuk mengunci musuh"))
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then
layout.addView(buatTombol(musuh.nama .. " - Jarak: " .. musuh.jarak .. "m", function()
target_terkunci = musuh
bicaraCustom(musuh.nama .. " terkunci. Bersiap!")
dialog.dismiss()
mainHandler.removeCallbacks(autoShootRunnable)
local jeda_awal = in_arena_pertempuran and math.random(700, 900) or 1500
mainHandler.postDelayed(autoShootRunnable, jeda_awal)
end))
end
end
layout.addView(buatTombol("Batal", function() dialog.dismiss() end))
tampilkanDialog(dialog)
end
local function bacaRadarPetaArena()
sinkronPosisiMusuhArena()
local teks = ""
local arah_cek = {"Utara", "Selatan", "Timur", "Barat"}
local ada_musuh = false
for _, arah in ipairs(arah_cek) do
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.arah == arah then
local info_tepi = (musuh.tepi ~= nil and musuh.tepi ~= "") and (" ke " .. musuh.tepi) or ""
teks = teks .. "Di " .. arah .. info_tepi .. " ada " .. musuh.nama .. " berjarak " .. musuh.jarak .. " meter. "
ada_musuh = true
end
end
end
if ada_musuh then
bicaraCustom(teks)
else
bicaraCustom("Peta bersih dari musuh.")
end
end
local function tampilkanDialogKematianMisi()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 30, 30, 30)
layout.addView(buatTeks("Kamu telah dibunuh. Aksi Militer Gagal."))
layout.addView(buatTombol("Coba Lagi", function()
player.hp = 100
simpanData()
tutupSemuaDialog()
mulaiAksiMiliter()
end))
layout.addView(buatTombol("Kembali", function()
player.hp = 100
body_armor_aktif = false
in_tank = false
in_helicopter = false
simpanData()
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end))
tampilkanDialog(AlertDialog.Builder(ctx).setView(layout).setCancelable(false).create())
end
local function tampilkanDialogChapterSelesai(reward)
tutupSemuaDialog()
hentikanSemuaSuaraArena()
local layoutSelesai = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutSelesai.setOrientation(1)
layoutSelesai.setPadding(30, 30, 30, 30)
local txtSelesai = buatTeks("Chapter Selesai\nKamu mendapatkan uang Rp" .. reward)
txtSelesai.setGravity(1)
txtSelesai.setTypeface(Typeface.DEFAULT_BOLD)
layoutSelesai.addView(txtSelesai)
layoutSelesai.addView(buatTombol("Salin", function()
pcall(function()
local clipboard = ctx.getSystemService(Context.CLIPBOARD_SERVICE)
local clip = ClipData.newPlainText("Reward", "Kamu mendapatkan uang Rp" .. reward)
clipboard.setPrimaryClip(clip)
bicaraCustom("Teks disalin ke papan klip.")
end)
end))
layoutSelesai.addView(buatTombol("Kembali", function()
tutupSemuaDialog()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end))
tampilkanDialog(AlertDialog.Builder(ctx).setView(layoutSelesai).setCancelable(false).create())
bicaraCustom("Aksi Militer Selesai! Kamu mendapatkan uang " .. reward .. " rupiah.")
end
autoShootMisiRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if in_misi and player.hp > 0 then
local max_jarak = 60
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
local diserang = false
for _, musuh in ipairs(musuh_misi_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then
local file_kena = (player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3"
if body_armor_aktif then
getar(100)
mainkanEfekPertempuran(file_kena)
bicaraCustom(musuh.nama .. " menembak, tapi peluru ditahan Body Armor!")
else
getar(300)
mainkanEfekPertempuran(file_kena)
player.hp = player.hp - math.random(musuh.d_min, musuh.d_max)
bicaraCustom(musuh.nama .. " menyerang! Darah sisa " .. player.hp)
if player.hp <= 0 then catatKematian(musuh.nama) end
end
diserang = true
break
end
end
if diserang then
simpanData()
if player.hp <= 0 then
in_misi = false
getarPanjang()
mainkanEfek((player.gender == "Wanita") and "mati perempuan.mp3" or "KO.nzr.mp3")
bicaraCustom("Kamu kehabisan darah.")
tampilkanDialogKematianMisi()
return
end
end
mainHandler.postDelayed(autoShootMisiRunnable, math.random(1000, 3000))
end
end
})
gerakMisi = function(arah_tujuan, is_auto)
arah_terakhir = arah_tujuan
local bisa_jalan, alasan = extState.cekLangkahPeta(arah_tujuan)
if not bisa_jalan then
if is_auto then hentikanAutoGerak() end
getar(120)
if alasan == "mentok" then
bicaraCustom("Mentok! Kamu tidak bisa bergerak ke " .. string.lower(arah_tujuan) .. ", coba arah lain.")
else
bicaraCustom("Ada reruntuhan di " .. string.lower(arah_tujuan) .. ", coba arah lain.")
end
return false, true
end
if not in_helicopter and not in_tank then mainkanSuaraLariPemain() end
local max_jarak = 60
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
local lawan_arah = {Utara = "Selatan", Selatan = "Utara", Timur = "Barat", Barat = "Timur"}
local radarDimainkan, enemy_in_range = false, false
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 then
if m.arah == arah_tujuan then
m.jarak = math.max(10, m.jarak - 15)
if m.jarak <= max_jarak then
enemy_in_range = true
if m.jarak > (max_jarak - 15) and not radarDimainkan then
local now = System.currentTimeMillis()
if now - waktu_radar_terakhir > 1500 then
playRadar()
bicaraCustom("Musuh masuk di jangkauan radar!")
waktu_radar_terakhir = now
end
radarDimainkan = true
end
end
elseif m.arah == lawan_arah[arah_tujuan] then
m.jarak = m.jarak + 15
end
end
end
return enemy_in_range, false
end
local function tampilkanAksiMiliterUI()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local idx_negara = (chapter_misi_aktif - 1) % 15 + 1
local nama_negara = nama_negara_chapter[idx_negara] or "Negara Asing"
local labelJudul = buatTeks("AKSI MILITER CHAPTER " .. chapter_misi_aktif)
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
labelJudul.setTextSize(18)
layout.addView(labelJudul)
local teksStatus = luajava.newInstance("android.widget.TextView", ctx)
teksStatus.setTextSize(16)
teksStatus.setPadding(14, 10, 14, 20)
local function updateStatusUI()
local status_hp = body_armor_aktif and "[Body Armor Aktif]" or ("Darah: " .. player.hp)
teksStatus.setText("Target: " .. nama_negara .. "\nSisa Tentara: " .. sisa_musuh_misi .. "\nStatus: " .. status_hp)
end
updateStatusUI()
layout.addView(teksStatus)
layout.addView(buatTeks("Senjata Aktif: " .. senjata_dipakai))
for _, arah in ipairs({"Barat", "Timur", "Utara", "Selatan"}) do
layout.addView(buatTombol(arah, function()
if in_tank or in_helicopter then
mulaiAutoGerak(arah, "misi")
else
gerakMisi(arah, false)
end
end))
end
layout.addView(buatTombol("Tembak", function()
getar(200)
mainkanEfek(dapatkanFileSuaraSenjataPemain())
local max_jarak = 60
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 and m.jarak <= max_jarak and m.arah == arah_terakhir then
local damageKita, isCrit = hitungDamagePemain(m.max_hp)
m.hp = m.hp - damageKita
if m.hp <= 0 then
mainkanEfek("musuhmati.nzr.mp3")
if isCrit then
bicaraCustom("Kritikal mematikan! Berhasil membunuh " .. m.nama)
else
bicaraCustom("Berhasil membunuh " .. m.nama)
end
sisa_musuh_misi = sisa_musuh_misi - 1
player.total_kill = player.total_kill + 1
updateStatusUI()
if sisa_musuh_misi <= 0 then
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
local reward = hadiah_chapter_list[chapter_misi_aktif] or (chapter_misi_aktif * 1000000)
player.uang = player.uang + reward
if chapter_misi_aktif == chapter_sekarang and chapter_sekarang < 40 then
chapter_sekarang = chapter_sekarang + 1
end
simpanData()
tampilkanDialogChapterSelesai(reward)
return
end
else
mainkanEfek("musuhmenjerit.nzr.mp3")
if isCrit then
bicaraCustom("Serangan Kritikal! Sisa darah musuh " .. m.hp)
else
bicaraCustom("Kena! Sisa darah musuh " .. m.hp)
end
end
break
end
end
end))
layout.addView(buatTombol("Peta", function()
local teks = ""
local limit = 0
local ada_musuh = false
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 and limit < 3 then
teks = teks .. m.nama .. " di " .. m.arah .. " berjarak " .. m.jarak .. "m. "
ada_musuh = true
limit = limit + 1
end
end
if ada_musuh then
bicaraCustom("Radar Peta: " .. teks)
else
bicaraCustom("Peta bersih.")
end
end))
layout.addView(buatTombol("Tindakan", function()
local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutTindakan.setOrientation(1)
layoutTindakan.setPadding(24, 24, 24, 24)
local labelTindakan = buatTeks("TINDAKAN")
labelTindakan.setGravity(1)
labelTindakan.setTypeface(Typeface.DEFAULT_BOLD)
layoutTindakan.addView(labelTindakan)
local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
layoutTindakan.addView(buatTombol("Lempar Bom (Stock: " .. koper.bom .. ")", function()
if koper.bom > 0 then
koper.bom = koper.bom - 1
simpanData()
mainkanEfek("bom.nzr.mp3")
bicaraCustom("Bom dilemparkan!")
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
local hit = false
local kill_count = 0
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 and m.jarak <= 150 then
m.hp = 0
hit = true
kill_count = kill_count + 1
sisa_musuh_misi = sisa_musuh_misi - 1
end
end
if hit then
player.total_kill = player.total_kill + kill_count
mainkanEfek("musuhmati.nzr.mp3")
bicaraCustom("Bom meledak! " .. kill_count .. " tentara hancur lebur.")
updateStatusUI()
if sisa_musuh_misi <= 0 then
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
local reward = hadiah_chapter_list[chapter_misi_aktif] or (chapter_misi_aktif * 1000000)
player.uang = player.uang + reward
if chapter_misi_aktif == chapter_sekarang and chapter_sekarang < 40 then
chapter_sekarang = chapter_sekarang + 1
end
simpanData()
tampilkanDialogChapterSelesai(reward)
return
end
else
bicaraCustom("Bom meledak di area 150 meter, tapi tidak ada musuh di jangkauan.")
end
end
}), 2000)
dialogTindakan.dismiss()
else
bicaraCustom("Bom habis.")
end
end))
layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
if koper.darah > 0 then
if player.hp >= 100 then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(100, player.hp + 30)
simpanData()
updateStatusUI()
bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/100")
dialogTindakan.dismiss()
end
else
bicaraCustom("Kamu tidak memiliki Transfusi Darah.")
end
end))
layoutTindakan.addView(buatTombol("Pusat Logistik", function()
dialogTindakan.dismiss()
tampilkanPusatLogistikUI(nil)
end))
if not in_tank then
layoutTindakan.addView(buatTombol("Naik Tank", function()
in_tank = true
mainkanSuaraTank()
bicaraCustom("kamu menaiki tank")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun dari Tank", function()
in_tank = false
hentikanSuaraTank()
hentikanAutoGerak()
bicaraCustom("kamu turun dari tank")
dialogTindakan.dismiss()
end))
end
if not in_helicopter then
layoutTindakan.addView(buatTombol("Naik Helikopter", function()
in_helicopter = true
playHeli(volEfek)
bicaraCustom("kamu menaiki helikopter")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun Helikopter", function()
in_helicopter = false
playHeli(0.1)
hentikanAutoGerak()
bicaraCustom("kamu turun dari helikopter")
dialogTindakan.dismiss()
end))
end
layoutTindakan.addView(buatTombol("Rudal (Beta)", function()
bicaraCustom("Fitur rudal masih beta. Tunggu di kemudian hari.")
end))
layoutTindakan.addView(buatTombol("Ransel Taktis", function()
dialogTindakan.dismiss()
tampilkanKoper()
end))
layoutTindakan.addView(buatTombol("Mundur dari Misi", function()
local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
layKonf.setOrientation(1)
layKonf.setPadding(24, 24, 24, 24)
layKonf.addView(buatTeks("Apakah kamu ingin mundur dari misi?"))
local dKonf = AlertDialog.Builder(ctx).setView(layKonf).create()
layKonf.addView(buatTombol("Ya", function()
dKonf.dismiss()
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
dialogTindakan.dismiss()
tutupSemuaDialog()
tampilkanMenuMisi()
end))
layKonf.addView(buatTombol("Tidak", function() dKonf.dismiss() end))
tampilkanDialog(dKonf)
end))
layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end))
tampilkanDialog(dialogTindakan)
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
dialogBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogBaru)
end
mulaiAksiMiliter = function()
in_misi = true
arah_terakhir = "Utara"
extState.resetPeta(1600)
total_musuh_chapter = 100 + ((chapter_misi_aktif - 1) * 20)
sisa_musuh_misi = total_musuh_chapter
musuh_misi_list = {}
in_tank = false
in_helicopter = false
local idx_negara = (chapter_misi_aktif - 1) % 15 + 1
local negara = nama_negara_chapter[idx_negara] or "Negara Asing"
local arah_opsi = {"Utara", "Selatan", "Timur", "Barat"}
local base_hp = math.min(99, chapter_misi_aktif * 3)
for i = 1, total_musuh_chapter do
local is_general = (i == total_musuh_chapter)
local cur_hp = is_general and 100 or base_hp
local nama_musuh = is_general and ("Jenderal " .. negara) or ("Tentara " .. negara .. " " .. i)
table.insert(musuh_misi_list, {
nama = nama_musuh,
hp = cur_hp,
max_hp = cur_hp,
jarak = math.random(90, 950),
arah = arah_opsi[math.random(1, 4)],
d_min = 5 + chapter_misi_aktif,
d_max = 15 + chapter_misi_aktif
})
end
hentikanSemuaSuaraArena()
mainkanBGM("Signal to Noise (320kbps).mp3")
playMedanPerang()
playHeli(0.1)
bicara("Aksi Militer Chapter " .. chapter_misi_aktif .. " di negara " .. negara .. " dimulai. Habisi " .. total_musuh_chapter .. " musuh.")
mainHandler.postDelayed(autoShootMisiRunnable, 15000)
tampilkanAksiMiliterUI()
end
tampilkanMenuMisi = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("MISI")
lbl.setGravity(1)
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
local ch = math.min(40, chapter_sekarang)
local idx_negara = (ch - 1) % 15 + 1
local nama_negara = nama_negara_chapter[idx_negara] or "Negara Asing"
layout.addView(buatTombol("Chapter " .. ch .. " " .. nama_negara, function()
if pref.getBoolean("temp_armor_checked", false) and koper.armor > 0 then
koper.armor = koper.armor - 1
body_armor_aktif = true
else
body_armor_aktif = false
end
pref.edit().putBoolean("temp_armor_checked", false).commit()
simpanData()
tutupSemuaDialog()
chapter_misi_aktif = ch
mulaiAksiMiliter()
end))
local chkArmorMisi = luajava.newInstance("android.widget.Switch", ctx)
local armor_diaktifkan = pref.getBoolean("temp_armor_checked", false)
if koper.armor > 0 then
chkArmorMisi.setText("Body Armor (Stock: " .. koper.armor .. ")")
chkArmorMisi.setEnabled(true)
chkArmorMisi.setChecked(armor_diaktifkan)
else
chkArmorMisi.setText("Body Armor (Stock: 0)")
chkArmorMisi.setEnabled(false)
chkArmorMisi.setChecked(false)
armor_diaktifkan = false
end
chkArmorMisi.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
if koper.armor > 0 then
armor_diaktifkan = isChecked
pref.edit().putBoolean("temp_armor_checked", armor_diaktifkan).commit()
else
btn.setChecked(false)
end
end
}))
chkArmorMisi.setTextSize(16)
chkArmorMisi.setPadding(14, 20, 14, 20)
layout.addView(chkArmorMisi)
layout.addView(buatTombol("Kembali", function()
body_armor_aktif = false
tutupSemuaDialog()
tampilkanMenuUtama()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanArena()
in_arena = true
arah_terakhir = "Utara"
target_terkunci = nil
in_helicopter = false
in_tank = false
extState.session_kill_kita = 0
extState.resetPeta(1800)
for _, m in ipairs(musuh_list) do
m.kills = 0
m.hp = m.max_hp
m.armor_hp = 100
m.x = math.random(-650, 650)
m.y = math.random(-650, 650)
end
sinkronPosisiMusuhArena()
hentikanSemuaSuaraArena()
putarBGMArena()
playMedanPerang()
playHeli(0.1)
mainHandler.postDelayed(randomBattleRunnable, 3000)
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
if extState.in_turnamen then
local lblTurnamen = buatTeks("ARENA TURNAMEN")
lblTurnamen.setGravity(1)
lblTurnamen.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lblTurnamen)
end
local teksSenjataArena = buatTeks("Senjata Aktif: " .. senjata_dipakai)
layout.addView(teksSenjataArena)
local info_armor_awal = body_armor_aktif and " [Body Armor Aktif]" or ""
local teksDarahArena = buatTeks("Darah: " .. player.hp .. "/100" .. info_armor_awal)
teksDarahArena.setTypeface(Typeface.DEFAULT_BOLD)
teksDarahArena.setTextSize(18)
layout.addView(teksDarahArena)
extState.updateUIArena = function()
if teksSenjataArena ~= nil then
teksSenjataArena.setText("Senjata Aktif: " .. senjata_dipakai)
end
if teksDarahArena ~= nil then
local info_armor = body_armor_aktif and " [Body Armor Aktif]" or ""
teksDarahArena.setText("Darah: " .. player.hp .. "/100" .. info_armor)
end
end
layout.addView(buatTombol("Sinyal", function() extState.bukaSinyal() end))
for _, arah in ipairs({"Barat", "Timur", "Utara", "Selatan"}) do
layout.addView(buatTombol(arah, function()
if in_tank or in_helicopter then
mulaiAutoGerak(arah, "arena")
else
gerakKeArah(arah, false)
end
end))
end
layout.addView(buatTombol("Tembak", function()
getar(200)
if target_terkunci == nil then
bicaraCustom("Kunci musuh di radar terlebih dahulu.")
else
mainkanSuaraTembak(dapatkanFileSuaraSenjataPemain())
if target_terkunci.armor then
if senjata_dipakai == "Bazooka" or senjata_dipakai == "Killer 7 Magnum" or in_tank then
local armor_dmg = (senjata_dipakai == "Bazooka" or in_tank) and math.random(10, 16) or math.random(6, 10)
target_terkunci.armor_hp = target_terkunci.armor_hp - armor_dmg
if target_terkunci.armor_hp <= 0 then
target_terkunci.armor = false
target_terkunci.hp = 0
local musuh_mati = target_terkunci
target_terkunci = nil
bicaraCustom("Body armor hancur dan musuh dibunuh!")
mainkanEfek("dapat uang.ogg")
prosesMusuhMati(musuh_mati, 100000)
return
else
bicaraCustom("Serangan mengenai Body Armor musuh!")
return
end
else
bicaraCustom("Serangan ditahan oleh Body Armor " .. target_terkunci.nama .. "! Gunakan Killer 7 Magnum atau Bazooka.")
return
end
end
local damageKita, isCrit = hitungDamagePemain(target_terkunci.max_hp)
target_terkunci.hp = target_terkunci.hp - damageKita
if target_terkunci.hp <= 0 then
local musuh_mati = target_terkunci
target_terkunci = nil
if isCrit then bicaraCustom("Serangan kritikal mematikan!") end
mainkanEfek("dapat uang.ogg")
prosesMusuhMati(musuh_mati, 100000)
else
if isCrit then
bicaraCustom("Serangan Kritikal! Sisa darah musuh " .. target_terkunci.hp)
else
bicaraCustom("Kena! Sisa darah musuh " .. target_terkunci.hp)
end
end
end
end))
local btnRadarArena = buatTombol("Radar tekan lama untuk mengunci musuh", function() bukaRadar() end)
btnRadarArena.setOnLongClickListener(luajava.createProxy("android.view.View$OnLongClickListener", {
onLongClick = function(v)
extState.toggleKunciRadarTekanLama()
return true
end
}))
layout.addView(btnRadarArena)
layout.addView(buatTombol("Peta", function() bacaRadarPetaArena() end))
layout.addView(buatTombol("Tindakan", function()
local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutTindakan.setOrientation(1)
layoutTindakan.setPadding(24, 24, 24, 24)
local labelJudulTindakan = buatTeks("TINDAKAN")
labelJudulTindakan.setGravity(1)
labelJudulTindakan.setTypeface(Typeface.DEFAULT_BOLD)
layoutTindakan.addView(labelJudulTindakan)
local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
layoutTindakan.addView(buatTombol("Lempar Bom (Stock: " .. koper.bom .. ")", function()
if koper.bom > 0 then
koper.bom = koper.bom - 1
simpanData()
mainkanEfek("bom.nzr.mp3")
bicaraCustom("Bom dilemparkan!")
target_terkunci = nil
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
local kill_count = 0
for _, m in ipairs(musuh_list) do
if m.hp > 0 and m.jarak <= 150 then
kill_count = kill_count + 1
prosesMusuhMati(m, 100000)
end
end
if kill_count > 0 then
mainkanEfek("dapat uang.ogg")
local total_dapat = kill_count * 100000
bicaraCustom("Bom meledak! " .. kill_count .. " musuh hancur lebur. Dapat Rp" .. total_dapat)
else
bicaraCustom("Bom meledak, tapi tidak ada musuh di dalam jangkauan 150 meter.")
end
end
}), 2000)
dialogTindakan.dismiss()
else
bicaraCustom("Kamu tidak punya bom.")
end
end))
layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
if koper.darah > 0 then
if player.hp >= 100 then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(100, player.hp + 30)
simpanData()
if extState.updateUIArena then extState.updateUIArena() end
bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/100")
dialogTindakan.dismiss()
end
else
bicaraCustom("Kamu tidak memiliki Transfusi Darah.")
end
end))
layoutTindakan.addView(buatTombol("Pusat Logistik", function()
dialogTindakan.dismiss()
tampilkanPusatLogistikUI(nil)
end))
if not in_tank then
layoutTindakan.addView(buatTombol("Naik Tank", function()
in_tank = true
mainkanSuaraTank()
bicaraCustom("kamu menaiki tank")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun dari Tank", function()
in_tank = false
hentikanSuaraTank()
hentikanAutoGerak()
bicaraCustom("kamu turun dari tank")
dialogTindakan.dismiss()
end))
end
if not in_helicopter then
layoutTindakan.addView(buatTombol("Naik Helikopter", function()
in_helicopter = true
playHeli(volEfek)
bicaraCustom("kamu menaiki helikopter")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun Helikopter", function()
in_helicopter = false
playHeli(0.1)
hentikanAutoGerak()
bicaraCustom("kamu turun dari helikopter")
dialogTindakan.dismiss()
end))
end
layoutTindakan.addView(buatTombol("Rudal (Beta)", function()
bicaraCustom("Fitur rudal masih beta. Tunggu di kemudian hari.")
end))
layoutTindakan.addView(buatTombol("Ransel Taktis", function()
dialogTindakan.dismiss()
tampilkanKoper()
end))
layoutTindakan.addView(buatTombol("Mundur dari Arena", function()
local layConf = luajava.newInstance("android.widget.LinearLayout", ctx)
layConf.setOrientation(1)
layConf.setPadding(24, 24, 24, 24)
layConf.addView(buatTeks("Apakah kamu ingin mundur dari arena?"))
local dConf = AlertDialog.Builder(ctx).setView(layConf).create()
layConf.addView(buatTombol("Ya", function()
dConf.dismiss()
in_arena = false
extState.in_turnamen = false
extState.updateUIArena = nil
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
dialogTindakan.dismiss()
tampilkanMenuUtama()
end))
layConf.addView(buatTombol("Tidak", function() dConf.dismiss() end))
tampilkanDialog(dConf)
end))
layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end))
tampilkanDialog(dialogTindakan)
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogArena = AlertDialog.Builder(ctx).setView(scroll).create()
dialogArena.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
in_arena = false
extState.in_turnamen = false
extState.updateUIArena = nil
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogArena)
end
local function tampilkanArenaPertempuran()
in_arena_pertempuran = true
player.hp = 300
arah_terakhir = "Utara"
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
waktu_tts_pukulan_terakhir = 0
extState.session_kill_kita = 0
extState.resetPeta(1600)
for _, m in ipairs(musuh_list) do
m.kills = 0
m.hp = m.max_hp
m.armor_hp = 100
m.x = math.random(-550, 550)
m.y = math.random(-550, 550)
end
sinkronPosisiMusuhArena()
hentikanSemuaSuaraArena()
mainkanBGM("Battle Of The Beast.mp3")
mainHandler.postDelayed(randomBattleRunnable, 3000)
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local teksDarahPertarungan = buatTeks("Darah: " .. player.hp .. "/300")
teksDarahPertarungan.setTypeface(Typeface.DEFAULT_BOLD)
teksDarahPertarungan.setTextSize(18)
layout.addView(teksDarahPertarungan)
updateUIArenaPertarungan = function()
if teksDarahPertarungan ~= nil then
teksDarahPertarungan.setText("Darah: " .. player.hp .. "/300")
end
end
layout.addView(buatTombol("Sinyal", function() extState.bukaSinyal() end, "Tombolgame.rnz.mp3"))
for _, arah in ipairs({"Barat", "Timur", "Utara", "Selatan"}) do
layout.addView(buatTombol(arah, function() gerakKeArah(arah, false) end, "Tombolgame.rnz.mp3"))
end
layout.addView(buatTombol("Pukul", function()
getar(150)
mainkanSuaraPukulanAcak(false)
if target_terkunci ~= nil and target_terkunci.hp > 0 then
target_terkunci.hp = target_terkunci.hp - 1
if target_terkunci.hp <= 0 then
local musuh_mati = target_terkunci
target_terkunci = nil
mainkanEfek("dapat uang.ogg")
bicaraCustom("Berhasil menghabisi " .. musuh_mati.nama .. " dengan pukulan! Dapat Rp50.000")
prosesMusuhMati(musuh_mati, 50000)
else
bicaraCustom("Kena! Sisa darah musuh " .. target_terkunci.hp)
end
end
end, "NONE"))
local btnRadarPertarungan = buatTombol("Radar tekan lama untuk mengunci musuh", function() bukaRadar() end, "Tombolgame.rnz.mp3")
btnRadarPertarungan.setOnLongClickListener(luajava.createProxy("android.view.View$OnLongClickListener", {
onLongClick = function(v)
extState.toggleKunciRadarTekanLama()
return true
end
}))
layout.addView(btnRadarPertarungan)
layout.addView(buatTombol("Peta", function() bacaRadarPetaArena() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tindakan", function()
local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutTindakan.setOrientation(1)
layoutTindakan.setPadding(24, 24, 24, 24)
local labelJudulTindakan = buatTeks("TINDAKAN")
labelJudulTindakan.setGravity(1)
labelJudulTindakan.setTypeface(Typeface.DEFAULT_BOLD)
layoutTindakan.addView(labelJudulTindakan)
local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
if koper.darah > 0 then
if player.hp >= 300 then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(300, player.hp + 30)
if updateUIArenaPertarungan then updateUIArenaPertarungan() end
bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/300")
dialogTindakan.dismiss()
end
else
bicaraCustom("Kamu tidak memiliki Transfusi Darah.")
end
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Pusat Logistik", function()
dialogTindakan.dismiss()
tampilkanPusatLogistikUI(nil)
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Ransel Taktis", function()
dialogTindakan.dismiss()
tampilkanKoper()
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Mundur dari Arena Pertarungan", function()
local layConf = luajava.newInstance("android.widget.LinearLayout", ctx)
layConf.setOrientation(1)
layConf.setPadding(24, 24, 24, 24)
layConf.addView(buatTeks("Apakah kamu ingin mundur dari arena pertarungan?"))
local dConf = AlertDialog.Builder(ctx).setView(layConf).create()
layConf.addView(buatTombol("Ya", function()
dConf.dismiss()
in_arena_pertempuran = false
updateUIArenaPertarungan = nil
target_terkunci = nil
player.hp = 100
simpanData()
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
dialogTindakan.dismiss()
tampilkanMenuUtama()
end, "Tombolgame.rnz.mp3"))
layConf.addView(buatTombol("Tidak", function() dConf.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dConf)
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialogTindakan)
end, "Tombolgame.rnz.mp3"))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogArena = AlertDialog.Builder(ctx).setView(scroll).create()
dialogArena.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
in_arena_pertempuran = false
updateUIArenaPertarungan = nil
target_terkunci = nil
player.hp = 100
simpanData()
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogArena)
end
local function cekPenangguhanDanMasuk(fungsiMasuk)
local waktu_mati = pref.getLong("waktu_mati", 0)
local selisih = os.time() - waktu_mati
if selisih < 60 then
local sisa = 60 - selisih
bicaraCustom("Anda masih ditangguhkan.")
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local teksMundur = buatTeks("Ditangguhkan selama: " .. sisa .. " detik.")
layout.addView(teksMundur)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Tutup", function() dialog.dismiss() end))
tampilkanDialog(dialog)
local tick
tick = luajava.createProxy("java.lang.Runnable", {
run = function()
local sisa_waktu = 60 - (os.time() - waktu_mati)
if sisa_waktu > 0 then
teksMundur.setText("Ditangguhkan selama: " .. sisa_waktu .. " detik.")
mainHandler.postDelayed(tick, 1000)
else
teksMundur.setText("Penangguhan selesai. Silakan tutup dan masuk.")
bicaraCustom("Penangguhan selesai.")
end
end
})
mainHandler.postDelayed(tick, 1000)
else
fungsiMasuk()
end
end
local function stopNinjaWarriors()
in_ninja_warriors = false
if nwLoopPlayer ~= nil then
nwLoopPlayer.stop()
nwLoopPlayer = nil
end
if ninja_timer_runnable ~= nil then
mainHandler.removeCallbacks(ninja_timer_runnable)
ninja_timer_runnable = nil
end
if ninja_command_runnable ~= nil then
mainHandler.removeCallbacks(ninja_command_runnable)
ninja_command_runnable = nil
end
end
local function failNinjaWarriors()
if not in_ninja_warriors then return end
stopNinjaWarriors()
hentikanBGM()
mainkanEfek("game_over.mp3")
player.uang = player.uang + nw_uang
simpanData()
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
local tts_text = "Game over. Kamu berlari sejauh " .. nw_meter .. " meter. "
if nw_uang > 0 then
tts_text = tts_text .. "Kamu mendapatkan saldo " .. nw_uang .. " rupiah."
else
tts_text = tts_text .. "Tidak ada saldo yang didapat."
end
bicaraCustom(tts_text)
end
}), 6000)
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
tutupSemuaDialog()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}), 12000)
end
local function nwNextCommand()
if not in_ninja_warriors then return end
local actions = {"Kiri", "Kanan", "Atas", "Bawah"}
local commands = {"belok kiri", "belok kanan", "lompat", "dobrak"}
local r = math.random(1, 4)
ninja_expected_action = actions[r]
bicaraCustom(commands[r])
if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
ninja_timer_runnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if in_ninja_warriors then failNinjaWarriors() end
end
})
mainHandler.postDelayed(ninja_timer_runnable, 10000)
end
local function prosesUsapan(arah)
if not in_ninja_warriors or ninja_expected_action == "" then return end
if arah == ninja_expected_action then
nw_meter = nw_meter + 15
nw_uang = nw_uang + 500
local suara_ha = (player.gender == "Wanita") and "h02.mp3" or "h01.mp3"
if arah == "Atas" then
mainkanEfek(suara_ha)
elseif arah == "Bawah" then
local suara_dobrak = (math.random(1, 2) == 1) and "kaca02.mp3" or "open.mp3"
mainkanEfek(suara_dobrak)
mainkanEfek(suara_ha)
elseif arah == "Kiri" then
mainkanEfek("left_0" .. math.random(1, 6) .. ".wav")
elseif arah == "Kanan" then
mainkanEfek("right_01.wav")
end
ninja_expected_action = ""
if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
ninja_command_runnable = luajava.createProxy("java.lang.Runnable", {
run = function() nwNextCommand() end
})
mainHandler.postDelayed(ninja_command_runnable, math.random(1000, 8000))
else
failNinjaWarriors()
end
end
local function tampilkanNinjaWarriors()
in_ninja_warriors, ninja_expected_action, nw_meter, nw_uang = true, "", 0, 0
hentikanBGM()
mainkanBGM("c1.mp3")
if set_sfx then
local path = dapatkanPathAudio("dikejar.mp3")
if path ~= nil then
nwLoopPlayer = buatGaplessLoopPlayer(path, volEfek, true)
end
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
local petunjuk = buatTeks("")
petunjuk.setMinimumHeight(5000)
petunjuk.setMinimumWidth(5000)
layout.addView(petunjuk)
local startX, startY = 0, 0
layout.setOnTouchListener(luajava.createProxy("android.view.View$OnTouchListener", {
onTouch = function(v, event)
local action = event.getAction()
if action == 0 then
startX = event.getX()
startY = event.getY()
elseif action == 1 then
local dx = event.getX() - startX
local dy = event.getY() - startY
if math.abs(dx) > 50 or math.abs(dy) > 50 then
if math.abs(dx) > math.abs(dy) then
prosesUsapan(dx > 0 and "Kanan" or "Kiri")
else
prosesUsapan(dy > 0 and "Bawah" or "Atas")
end
end
end
return true
end
}))
local dialogNW = AlertDialog.Builder(ctx).setView(layout).setCancelable(true).create()
dialogNW.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
stopNinjaWarriors()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogNW)
ninja_command_runnable = luajava.createProxy("java.lang.Runnable", {
run = function() nwNextCommand() end
})
mainHandler.postDelayed(ninja_command_runnable, math.random(1000, 8000))
end
_G.kembaliKeMenuUtamaDariMiniGame = function()
muatData()
tutupSemuaDialog()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
local function bukaNarutoShippudenTerpisah()
local fileObj = luajava.newInstance("java.io.File", file_naruto_shippuden)
if not fileObj.exists() then
bicaraCustom("File game Naruto Shippuden tidak ditemukan di penyimpanan.")
return
end
simpanData()
tutupSemuaDialog()
hentikanBGM()
hentikanSemuaSuaraArena()
local ok, err = pcall(function()
dofile(file_naruto_shippuden)
end)
if not ok then
bicaraCustom("Gagal membuka Naruto Shippuden: " .. tostring(err))
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
end
tampilkanKoperUI = function(dialogLama)
if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelKoper = buatTeks("RANSEL TAKTIS")
labelKoper.setGravity(1)
labelKoper.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelKoper)
local max_hp_pemain = in_arena_pertempuran and 300 or 100
local persen_hp = (player.hp / max_hp_pemain) * 100
local status_text = "Sangat Kritis"
if persen_hp >= 100 then
status_text = "Penuh"
elseif persen_hp >= 80 then
status_text = "Cukup Penuh"
elseif persen_hp >= 60 then
status_text = "Sedang"
elseif persen_hp >= 40 then
status_text = "Cukup Sedang"
elseif persen_hp >= 20 then
status_text = "Kritis"
end
layout.addView(buatTeks("Status Darah: " .. status_text .. " (" .. player.hp .. "/" .. max_hp_pemain .. ")"))
layout.addView(buatTeks("Keperluan Umum:"))
local dialogBaru
layout.addView(buatTombol("Gunakan Transfusi Darah +30", function()
if koper.darah > 0 then
if player.hp >= max_hp_pemain then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(max_hp_pemain, player.hp + 30)
if not in_arena_pertempuran then simpanData() end
if extState.updateUIArena then extState.updateUIArena() end
if updateUIArenaPertarungan then updateUIArenaPertarungan() end
bicaraCustom("Transfusi dipakai. Darah: " .. player.hp .. "/" .. max_hp_pemain)
tampilkanKoperUI(dialogBaru)
end
else
bicaraCustom("Tidak ada transfusi darah.")
end
end))
layout.addView(buatTeks("Senjata:"))
local checkBoxes = {}
for _, senjata in ipairs(koper.senjata) do
local cb = luajava.newInstance("android.widget.CheckBox", ctx)
cb.setText(senjata)
cb.setTextSize(16)
if senjata == senjata_dipakai then cb.setChecked(true) end
cb.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
if isChecked then
if senjata_dipakai ~= senjata then
mainkanEfek("tombol.nzr.mp3")
senjata_dipakai = senjata
simpanData()
if extState.updateUIArena then extState.updateUIArena() end
bicaraCustom(senjata .. " sekarang digunakan.")
for _, otherCb in ipairs(checkBoxes) do
if otherCb ~= btn then otherCb.setChecked(false) end
end
end
elseif senjata_dipakai == senjata then
mainkanEfek("tombol.nzr.mp3")
btn.setChecked(true)
end
end
}))
table.insert(checkBoxes, cb)
layout.addView(cb)
end
layout.addView(buatTombol("Kembali", function()
if dialogBaru ~= nil then pcall(function() dialogBaru.dismiss() end) end
if not in_arena and not in_misi and not in_arena_pertempuran then
tutupSemuaDialog()
tampilkanMenuUtama()
end
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
tampilkanDialog(dialogBaru)
end
tampilkanKoper = function()
tampilkanKoperUI(nil)
end
tampilkanJualItemUI = function(dialogLama)
if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("JUAL ITEM")
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
layout.addView(buatTeks("Uang Anda: Rp" .. player.uang))
local dBaru
local weapon_prices = {
["Pisau Tempur"] = 25000,
["Sniper Rifle"] = 0,
["AK-47"] = 1250000,
["Sniper"] = 2500000,
["Killer 7 Magnum"] = 50000000,
["Bazooka"] = 500000000
}
layout.addView(buatTeks("Senjata (Klik untuk jual):"))
for i, s in ipairs(koper.senjata) do
if s ~= "Pistol Pemula" then
layout.addView(buatTombol(s .. " (Harga Jual: Rp" .. (weapon_prices[s] or 0) .. ")", function()
local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
layKonf.setOrientation(1)
layKonf.setPadding(24, 24, 24, 24)
layKonf.addView(buatTeks("Apakah Anda ingin menjual senjata ini?"))
local dKonf = AlertDialog.Builder(ctx).setView(layKonf).create()
layKonf.addView(buatTombol("Jual", function()
dKonf.dismiss()
player.uang = player.uang + (weapon_prices[s] or 0)
table.remove(koper.senjata, i)
if senjata_dipakai == s then senjata_dipakai = "Pistol Pemula" end
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom(s .. " berhasil dijual.")
tampilkanJualItemUI(dBaru)
end))
layKonf.addView(buatTombol("Batal", function() dKonf.dismiss() end))
tampilkanDialog(dKonf)
end))
end
end
layout.addView(buatTeks("\nItem Tambahan:"))
local function dialogJual(nama, harga, sisa, aksiSukses)
local lay = luajava.newInstance("android.widget.LinearLayout", ctx)
lay.setOrientation(1)
lay.setPadding(24, 24, 24, 24)
lay.addView(buatTeks("Jual " .. nama))
lay.addView(buatTeks("Stock Anda: " .. sisa))
local ed = luajava.newInstance("android.widget.EditText", ctx)
ed.setHint("Masukkan jumlah untuk dijual")
ed.setInputType(2)
lay.addView(ed)
local d = AlertDialog.Builder(ctx).setView(lay).create()
lay.addView(buatTombol("Jual", function()
local teksJml = ed.getText().toString()
if teksJml ~= "" then
local jml = tonumber(teksJml)
if jml ~= nil and jml > 0 and jml <= sisa then
d.dismiss()
player.uang = player.uang + (jml * harga)
aksiSukses(jml)
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom(jml .. " " .. nama .. " berhasil dijual.")
tampilkanJualItemUI(dBaru)
else
bicaraCustom("Jumlah tidak valid atau melebihi stock.")
end
else
bicaraCustom("Masukkan jumlah.")
end
end))
lay.addView(buatTombol("Batal", function() d.dismiss() end))
tampilkanDialog(d)
end
local btnDarah = buatTombol("Transfusi Darah (Stock: " .. koper.darah .. " | Harga Jual: Rp100)", function()
if koper.darah > 0 then
dialogJual("Transfusi Darah", 100, koper.darah, function(j) koper.darah = koper.darah - j end)
end
end)
if koper.darah <= 0 then btnDarah.setEnabled(false) end
layout.addView(btnDarah)
local btnBom = buatTombol("Bom (Stock: " .. koper.bom .. " | Harga Jual: Rp150.000)", function()
if koper.bom > 0 then
dialogJual("Bom", 150000, koper.bom, function(j) koper.bom = koper.bom - j end)
end
end)
if koper.bom <= 0 then btnBom.setEnabled(false) end
layout.addView(btnBom)
local btnArmor = buatTombol("Body Armor (Stock: " .. koper.armor .. " | Harga Jual: Rp10.000.000)", function()
if koper.armor > 0 then
dialogJual("Body Armor", 10000000, koper.armor, function(j) koper.armor = koper.armor - j end)
end
end)
if koper.armor <= 0 then btnArmor.setEnabled(false) end
layout.addView(btnArmor)
layout.addView(buatTombol("Kembali", function()
if dBaru ~= nil then pcall(function() dBaru.dismiss() end) end
tampilkanPusatLogistikUI(nil)
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dBaru = AlertDialog.Builder(ctx).setView(scroll).create()
dBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() tampilkanPusatLogistikUI(nil) end
}))
tampilkanDialog(dBaru)
end
tampilkanPusatLogistikUI = function(dialogLama)
if dialogLama ~= nil then
pcall(function() dialogLama.dismiss() end)
else
mainkanBGM("background3.nzr.mp3")
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelToko = buatTeks("PUSAT LOGISTIK")
labelToko.setGravity(1)
labelToko.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelToko)
layout.addView(buatTeks("Uang Anda: Rp" .. player.uang))
layout.addView(buatTeks("Senjata yang dibeli: " .. table.concat(koper.senjata, ", ")))
local dialogBaru
layout.addView(buatTombol("Jual Item", function() tampilkanJualItemUI(dialogBaru) end))
local daftarBeli = {
{"Pisau Tempur", 50000, "Senjata tajam jarak dekat."},
{"Sniper Rifle", 0, "Senapan presisi jarak jauh (Gratis)."},
{"AK-47", 2500000, "Senapan serbu otomatis andalan."},
{"Sniper", 5000000, "Senapan runduk kelas atas yang mematikan."},
{"Killer 7 Magnum", 100000000, "Senjata legendaris dengan daya tembak luar biasa mematikan."},
{"Bazooka", 1000000000, "Satu tembakan langsung mematikan."}
}
for _, item in ipairs(daftarBeli) do
local btnBeli = buatTombol("Beli " .. item[1] .. " (Rp" .. item[2] .. ")\n" .. item[3], function()
local harga = tonumber(item[2])
if player.uang >= harga then
player.uang = player.uang - harga
table.insert(koper.senjata, item[1])
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom(item[1] .. " dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end)
local punya = false
for _, s in ipairs(koper.senjata) do
if s == item[1] then punya = true break end
end
if punya then
btnBeli.setEnabled(false)
btnBeli.setText(item[1] .. " [SUDAH DIBELI]")
end
layout.addView(btnBeli)
end
layout.addView(buatTombol("Beli Transfusi Darah (Rp2.000 / 10 Item)\nMemulihkan darah saat darurat.", function()
if player.uang >= 2000 then
player.uang = player.uang - 2000
koper.darah = koper.darah + 10
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("10 Transfusi Darah berhasil dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end))
layout.addView(buatTombol("Beli Bom (Rp300.000 / 1 Item)\nMenghancurkan musuh dalam jangkauan luas.", function()
if player.uang >= 300000 then
player.uang = player.uang - 300000
koper.bom = koper.bom + 1
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("Bom berhasil dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end))
layout.addView(buatTombol("Beli Body Armor (Rp20.000.000 / 1 Item)\nMenahan serangan peluru biasa.", function()
if player.uang >= 20000000 then
player.uang = player.uang - 20000000
koper.armor = koper.armor + 1
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("Body Armor berhasil dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end))
layout.addView(buatTombol("Kembali", function()
if dialogBaru ~= nil then pcall(function() dialogBaru.dismiss() end) end
pulihkanBGMSetelahLogistik()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
dialogBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() pulihkanBGMSetelahLogistik() end
}))
tampilkanDialog(dialogBaru)
end
local function tampilkanPencadanganPemulihan()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
layout.addView(buatTeks("CADANGKAN & PULIHKAN"))
layout.addView(buatTeks("Pencadangan akan disimpan dalam file:\n" .. file_backup))
local teksTerakhirCadang = buatTeks("Terakhir dicadangkan: " .. dapatkanInfoWaktuCadangan())
teksTerakhirCadang.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(teksTerakhirCadang)
layout.addView(buatTombol("Cadangkan Data", function()
local confLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
confLayout.setOrientation(1)
confLayout.setPadding(24, 24, 24, 24)
confLayout.addView(buatTeks("Apakah Anda ingin mencadangkan data ke file?"))
local dialogConf = AlertDialog.Builder(ctx).setView(confLayout).create()
confLayout.addView(buatTombol("Cadangkan", function()
dialogConf.dismiss()
pcall(function()
local saved_senjata = table.concat(koper.senjata, ",")
local temp_mati = {}
for k, v in pairs(riwayat_mati) do
table.insert(temp_mati, k .. "=" .. v)
end
local waktu_sekarang = formatWaktuIndonesia(os.time())
local formatTeks = string.format(
"email:%s\nnama:%s\nsandi:%s\ngender:%s\nhp:%d\nuang:%d\nbom:%d\ndarah:%d\nsenjata_dipakai:%s\nsenjata_list:%s\nset_getar:%s\nset_sfx:%s\nset_bgm:%s\nvolMusik:%f\nvolEfek:%f\nwaktu_klaim_harian:%s\ntts_engine:%s\ntts_voice:%s\ntts_speed:%f\ntts_pitch:%f\nchapter_sekarang:%d\narmor:%d\nset_lagu_copyright:%s\nset_medan_perang:%s\ntotal_kill:%d\nriwayat_mati:%s\nwaktu_cadangan:%s",
player.email, player.nama, player.sandi, player.gender, player.hp, player.uang, koper.bom, koper.darah,
senjata_dipakai, saved_senjata, tostring(set_getar), tostring(set_sfx), tostring(set_bgm),
volMusik, volEfek, tostring(waktu_klaim_harian), tts_engine, tts_voice, tts_speed, tts_pitch,
chapter_sekarang, koper.armor, tostring(set_lagu_copyright), tostring(set_medan_perang),
player.total_kill, table.concat(temp_mati, ","), waktu_sekarang
)
local bytes = luajava.newInstance("java.lang.String", formatTeks).getBytes()
local encrypted = Base64.encodeToString(bytes, 0)
local io_file = io.open(file_backup, "w")
if io_file then
io_file:write(encrypted)
io_file:close()
waktu_cadangan_terakhir = waktu_sekarang
pref.edit().putString("waktu_cadangan_terakhir", waktu_cadangan_terakhir).commit()
teksTerakhirCadang.setText("Terakhir dicadangkan: " .. waktu_cadangan_terakhir)
bicaraCustom("Data berhasil dicadangkan pada " .. waktu_cadangan_terakhir)
else
bicaraCustom("Gagal menyimpan file cadangan.")
end
end)
end))
confLayout.addView(buatTombol("Batal", function() dialogConf.dismiss() end))
tampilkanDialog(dialogConf)
end))
layout.addView(buatTombol("Pulihkan Data", function()
local confLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
confLayout.setOrientation(1)
confLayout.setPadding(24, 24, 24, 24)
confLayout.addView(buatTeks("Apakah Anda ingin memulihkan data dari file? File lama akan ditimpa jika mencadangkan lagi."))
local dialogConf = AlertDialog.Builder(ctx).setView(confLayout).create()
confLayout.addView(buatTombol("Pulihkan", function()
dialogConf.dismiss()
pcall(function()
local f = io.open(file_backup, "r")
if not f then
bicaraCustom("File cadangan tidak ditemukan di folder perangkat.")
return
end
local teksBck = f:read("*a")
f:close()
if teksBck == nil or teksBck == "" then
bicaraCustom("File cadangan kosong atau tidak valid.")
return
end
local bytes = Base64.decode(teksBck, 0)
local decrypted = luajava.newInstance("java.lang.String", bytes).toString()
local dataCadangan = {}
for baris in string.gmatch(decrypted, "[^\r\n]+") do
local k, v = string.match(baris, "([^:]+):(.*)")
if k then dataCadangan[k] = v end
end
if dataCadangan["email"] ~= player.email then
bicaraCustom("Gagal memulihkan, akun berbeda.")
return
end
player.nama = dataCadangan["nama"] or player.nama
player.gender = dataCadangan["gender"] or player.gender
player.hp = tonumber(dataCadangan["hp"]) or player.hp
player.uang = tonumber(dataCadangan["uang"]) or player.uang
player.total_kill = tonumber(dataCadangan["total_kill"]) or player.total_kill
if dataCadangan["riwayat_mati"] and dataCadangan["riwayat_mati"] ~= "" then
riwayat_mati = {}
for mk, mv in string.gmatch(dataCadangan["riwayat_mati"], "([^,]+)=([^,]+)") do
riwayat_mati[mk] = tonumber(mv)
end
end
koper.bom = tonumber(dataCadangan["bom"]) or koper.bom
koper.darah = tonumber(dataCadangan["darah"]) or koper.darah
koper.armor = tonumber(dataCadangan["armor"]) or koper.armor
senjata_dipakai = dataCadangan["senjata_dipakai"] or senjata_dipakai
if dataCadangan["senjata_list"] and dataCadangan["senjata_list"] ~= "" then
koper.senjata = splitString(dataCadangan["senjata_list"], ",")
end
set_getar = (dataCadangan["set_getar"] == "true")
set_sfx = (dataCadangan["set_sfx"] == "true")
set_bgm = (dataCadangan["set_bgm"] == "true")
volMusik = tonumber(dataCadangan["volMusik"]) or volMusik
volEfek = tonumber(dataCadangan["volEfek"]) or volEfek
waktu_klaim_harian = tonumber(dataCadangan["waktu_klaim_harian"]) or waktu_klaim_harian
tts_engine = dataCadangan["tts_engine"] or tts_engine
tts_voice = dataCadangan["tts_voice"] or tts_voice
tts_speed = tonumber(dataCadangan["tts_speed"]) or tts_speed
tts_pitch = tonumber(dataCadangan["tts_pitch"]) or tts_pitch
chapter_sekarang = tonumber(dataCadangan["chapter_sekarang"]) or chapter_sekarang
if dataCadangan["set_lagu_copyright"] ~= nil then
set_lagu_copyright = (dataCadangan["set_lagu_copyright"] == "true")
end
if dataCadangan["set_medan_perang"] ~= nil then
set_medan_perang = (dataCadangan["set_medan_perang"] == "true")
end
if dataCadangan["waktu_cadangan"] and dataCadangan["waktu_cadangan"] ~= "" then
waktu_cadangan_terakhir = dataCadangan["waktu_cadangan"]
pref.edit().putString("waktu_cadangan_terakhir", waktu_cadangan_terakhir).commit()
teksTerakhirCadang.setText("Terakhir dicadangkan: " .. waktu_cadangan_terakhir)
end
simpanData()
inisialisasiTTS()
bicaraCustom("Statistik berhasil dipulihkan dari file.")
end)
end))
confLayout.addView(buatTombol("Batal", function() dialogConf.dismiss() end))
tampilkanDialog(dialogConf)
end))
local dialogMenu = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function()
dialogMenu.dismiss()
tampilkanPengaturan()
end))
tampilkanDialog(dialogMenu)
end
local function encodeUrlSegment(str)
local out = string.gsub(str, "([^%w%-_%.~])", function(c)
return string.format("%%%02X", string.byte(c))
end)
return out
end
local function isFileAudioValid(name)
if name == nil or name == "" then return false end
local lower = string.lower(name)
return string.match(lower, "%.mp3$") or string.match(lower, "%.ogg$") or string.match(lower, "%.wav$") or string.match(lower, "%.m4a$")
end
tampilkanAudioDatabase = function()
local musikDijeda = false
if bgmLoopPlayer ~= nil and not bgmLoopPlayer.isPaused() then
bgmLoopPlayer.pause()
musikDijeda = true
end
local previewPlayer = nil
local previewPlayingIdx = nil
local previewBtnRef = nil
local function hentikanPreviewAudioDB()
if previewPlayer ~= nil then
pcall(function()
previewPlayer.stop()
previewPlayer.release()
end)
previewPlayer = nil
end
if previewBtnRef ~= nil then
pcall(function() previewBtnRef.setText("Putar") end)
previewBtnRef = nil
end
previewPlayingIdx = nil
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local title = buatTeks("AUDIO DATABASE")
title.setGravity(1)
title.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(title)
local infoKet = buatTeks("Unduh satu persatu audio agar tidak mengakibatkan error.\nJika audio rusak atau tidak bunyi saat diputar, silakan unduh ulang.")
layout.addView(infoKet)
local statusSummary = buatTeks("Memuat daftar audio dari GitHub...")
statusSummary.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(statusSummary)
local listContainer = luajava.newInstance("android.widget.LinearLayout", ctx)
listContainer.setOrientation(1)
layout.addView(listContainer)
local dialogDB = nil
local function pulihkanMusikSaatKeluarDB()
hentikanPreviewAudioDB()
if musikDijeda and bgmLoopPlayer ~= nil and bgmLoopPlayer.isPaused() then
bgmLoopPlayer.resume()
end
end
layout.addView(buatTombol("Kembali", function()
pulihkanMusikSaatKeluarDB()
if dialogDB ~= nil then pcall(function() dialogDB.dismiss() end) end
end, "Tombolgame.rnz.mp3"))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogDB = AlertDialog.Builder(ctx).setView(scroll).create()
dialogDB.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
pulihkanMusikSaatKeluarDB()
end
}))
tampilkanDialog(dialogDB)
local audioItems = {}
local function hitungStatusAudio(umumkanTTS)
local total = #audioItems
local belum = 0
for _, item in ipairs(audioItems) do
if cekFileAudioLokal(item.name) == nil then
belum = belum + 1
end
end
if total == 0 then
statusSummary.setText("Tidak ada file audio ditemukan.")
return
end
if belum == 0 then
statusSummary.setText(total .. " audio tersedia, semua audio sudah terunduh.")
if umumkanTTS then
bicaraCustom(total .. " audio tersedia, semua audio sudah terunduh.")
end
else
statusSummary.setText(total .. " audio tersedia, " .. belum .. " belum terunduh, silahkan diunduh dulu untuk stabilisasi.")
if umumkanTTS then
bicaraCustom(total .. " audio tersedia, " .. belum .. " belum terunduh, silahkan diunduh dulu untuk stabilisasi.")
end
end
end
local renderAudioDatabaseList
renderAudioDatabaseList = function(umumkanTTS)
listContainer.removeAllViews()
hitungStatusAudio(umumkanTTS)
for idx, item in ipairs(audioItems) do
local localPath = cekFileAudioLokal(item.name)
local sudahUnduh = (localPath ~= nil)
local lblNomor = buatTeks(idx .. ". " .. item.name)
lblNomor.setTypeface(Typeface.DEFAULT_BOLD)
listContainer.addView(lblNomor)
local rowAksi = luajava.newInstance("android.widget.LinearLayout", ctx)
rowAksi.setOrientation(0)
pcall(function()
local lpRow = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
lpRow.setMargins(0, 4, 0, 4)
rowAksi.setLayoutParams(lpRow)
end)
local btnUnduh = luajava.newInstance("android.widget.Button", ctx)
btnUnduh.setAllCaps(false)
btnUnduh.setTextSize(15)
btnUnduh.setPadding(22, 20, 22, 20)
pcall(function()
local lpBtn = luajava.newInstance("android.widget.LinearLayout$LayoutParams", 0, -2, 1.0)
lpBtn.setMargins(0, 0, 8, 0)
btnUnduh.setLayoutParams(lpBtn)
end)
if sudahUnduh then
btnUnduh.setText("Terunduh")
btnUnduh.setEnabled(false)
else
btnUnduh.setText("Unduh")
btnUnduh.setEnabled(true)
btnUnduh.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function()
mainkanEfek("Tombolgame.rnz.mp3")
btnUnduh.setEnabled(false)
btnUnduh.setText("Mengunduh...")
bicaraCustom("Mengunduh " .. item.name)
luajava.newInstance("java.lang.Thread", luajava.createProxy("java.lang.Runnable", {
run = function()
local okDl = pcall(function()
local dlUrl = item.download_url or (url_github_sound_raw .. encodeUrlSegment(item.name))
local urlObj = luajava.newInstance("java.net.URL", dlUrl)
local conn = urlObj.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setConnectTimeout(15000)
conn.setReadTimeout(20000)
local is = conn.getInputStream()
local targetFile = luajava.newInstance("java.io.File", folder_audio .. item.name)
local parentDir = targetFile.getParentFile()
if parentDir ~= nil and not parentDir.exists() then parentDir.mkdirs() end
local fos = luajava.newInstance("java.io.FileOutputStream", targetFile)
local buffer = luajava.newInstance("byte[]", 4096)
while true do
local n = is.read(buffer)
if n == -1 then break end
fos.write(buffer, 0, n)
end
fos.flush()
fos.close()
is.close()
end)
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
if okDl and cekFileAudioLokal(item.name) ~= nil then
peringatan_audio_ditampilkan = false
bicaraCustom("Berhasil mengunduh " .. item.name)
renderAudioDatabaseList(false)
else
btnUnduh.setEnabled(true)
btnUnduh.setText("Unduh")
bicaraCustom("Gagal mengunduh " .. item.name .. ". Silakan coba lagi.")
end
end
}))
end
})).start()
end
}))
end
rowAksi.addView(btnUnduh)
if sudahUnduh then
local btnPutar = luajava.newInstance("android.widget.Button", ctx)
btnPutar.setAllCaps(false)
btnPutar.setTextSize(15)
btnPutar.setPadding(22, 20, 22, 20)
btnPutar.setText((previewPlayingIdx == idx) and "Jeda" or "Putar")
pcall(function()
local lpBtn2 = luajava.newInstance("android.widget.LinearLayout$LayoutParams", 0, -2, 1.0)
lpBtn2.setMargins(8, 0, 0, 0)
btnPutar.setLayoutParams(lpBtn2)
end)
btnPutar.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function()
if previewPlayingIdx == idx and previewPlayer ~= nil then
local sedangMain = false
pcall(function() sedangMain = previewPlayer.isPlaying() end)
if sedangMain then
pcall(function() previewPlayer.pause() end)
btnPutar.setText("Putar")
else
pcall(function() previewPlayer.start() end)
btnPutar.setText("Jeda")
end
return
end
hentikanPreviewAudioDB()
local filePlay = cekFileAudioLokal(item.name)
if filePlay == nil then
renderAudioDatabaseList(false)
return
end
local okPlay = pcall(function()
previewPlayer = luajava.newInstance("android.media.MediaPlayer")
previewPlayer.setAudioStreamType(3)
previewPlayer.setDataSource(filePlay)
previewPlayer.setVolume(volEfek, volEfek)
previewPlayer.prepare()
previewPlayer.start()
previewPlayingIdx = idx
previewBtnRef = btnPutar
btnPutar.setText("Jeda")
previewPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
pcall(function() m.release() end)
if previewPlayer == m then
previewPlayer = nil
previewPlayingIdx = nil
previewBtnRef = nil
end
btnPutar.setText("Putar")
end
}))
end)
if not okPlay then
hentikanPreviewAudioDB()
bicaraCustom("Audio rusak atau tidak dapat diputar, silakan unduh ulang.")
end
end
}))
rowAksi.addView(btnPutar)
end
listContainer.addView(rowAksi)
if sudahUnduh then
local btnHapus = buatTombol("Hapus Audio", function()
local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
layKonf.setOrientation(1)
layKonf.setPadding(24, 24, 24, 24)
local txtKonf = buatTeks("Apakah Anda ingin menghapus audio dari penyimpanan?\nAudio ini bisa diunduh.")
layKonf.addView(txtKonf)
local dKonf = AlertDialog.Builder(ctx).setView(layKonf).create()
layKonf.addView(buatTombol("Batal", function()
dKonf.dismiss()
end, "Tombolgame.rnz.mp3"))
layKonf.addView(buatTombol("Hapus", function()
dKonf.dismiss()
if previewPlayingIdx == idx then
hentikanPreviewAudioDB()
end
pcall(function()
local f1 = luajava.newInstance("java.io.File", folder_audio .. item.name)
if f1.exists() then f1.delete() end
local f2 = luajava.newInstance("java.io.File", default_audio_dir .. item.name)
if f2.exists() then f2.delete() end
end)
bicaraCustom("Audio " .. item.name .. " berhasil dihapus.")
renderAudioDatabaseList(false)
end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dKonf)
end, "Tombolgame.rnz.mp3")
listContainer.addView(btnHapus)
end
end
end
luajava.newInstance("java.lang.Thread", luajava.createProxy("java.lang.Runnable", {
run = function()
local fetchedList = {}
local seenNames = {}
local okApi = pcall(function()
local url = luajava.newInstance("java.net.URL", url_github_sound_api)
local conn = url.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setRequestProperty("Accept", "application/vnd.github.v3+json")
conn.setConnectTimeout(12000)
conn.setReadTimeout(12000)
local is = conn.getInputStream()
local scanner = luajava.newInstance("java.util.Scanner", is).useDelimiter("\\A")
local jsonStr = scanner.hasNext() and scanner.next() or ""
scanner.close()
if jsonStr ~= "" then
local JSONArray = luajava.bindClass("org.json.JSONArray")
local arr = luajava.newInstance("org.json.JSONArray", jsonStr)
local len = arr.length()
for i = 0, len - 1 do
local obj = arr.getJSONObject(i)
local ftype = obj.optString("type", "")
local fname = obj.optString("name", "")
local fdl = obj.optString("download_url", "")
if ftype == "file" and isFileAudioValid(fname) and not seenNames[fname] then
seenNames[fname] = true
if fdl == "" then
fdl = url_github_sound_raw .. encodeUrlSegment(fname)
end
table.insert(fetchedList, {name = fname, download_url = fdl})
end
end
end
end)
if #fetchedList == 0 then
pcall(function()
local url = luajava.newInstance("java.net.URL", url_github_sound_web)
local conn = url.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setConnectTimeout(12000)
conn.setReadTimeout(12000)
local is = conn.getInputStream()
local scanner = luajava.newInstance("java.util.Scanner", is).useDelimiter("\\A")
local html = scanner.hasNext() and scanner.next() or ""
scanner.close()
for fname in string.gmatch(html, '"name":"([^"]+)"') do
if isFileAudioValid(fname) and not seenNames[fname] then
seenNames[fname] = true
table.insert(fetchedList, {
name = fname,
download_url = url_github_sound_raw .. encodeUrlSegment(fname)
})
end
end
end)
end
local function kumpulkanLokal(dirPath)
pcall(function()
local dir = luajava.newInstance("java.io.File", dirPath)
if dir.exists() and dir.isDirectory() then
local files = dir.listFiles()
if files ~= nil then
for i = 0, #files - 1 do
local f = files[i]
if f ~= nil and f.isFile() then
local fn = f.getName()
if isFileAudioValid(fn) and not seenNames[fn] then
seenNames[fn] = true
table.insert(fetchedList, {
name = fn,
download_url = url_github_sound_raw .. encodeUrlSegment(fn)
})
end
end
end
end
end
end)
end
kumpulkanLokal(folder_audio)
kumpulkanLokal(default_audio_dir)
table.sort(fetchedList, function(a, b)
return string.lower(a.name) < string.lower(b.name)
end)
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
audioItems = fetchedList
renderAudioDatabaseList(true)
end
}))
end
})).start()
end
tampilkanDialogAudioBelumTerunduh = function(nama_file)
if dialog_audio_belum_terunduh_aktif then return end
dialog_audio_belum_terunduh_aktif = true
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local teksInfo = buatTeks("Audio belum terunduh" .. (nama_file and ("\nFile: " .. nama_file) or ""))
teksInfo.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(teksInfo)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
dialog.setOnDismissListener(luajava.createProxy("android.content.DialogInterface$OnDismissListener", {
onDismiss = function()
dialog_audio_belum_terunduh_aktif = false
end
}))
layout.addView(buatTombol("Buka Audio Database", function()
dialog.dismiss()
tampilkanAudioDatabase()
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
bicaraCustom("Audio belum terunduh.")
end
local function tampilkanPengembang()
mainkanBGM("At the Threshold.ogg")
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local title = buatTeks("PENGEMBANG")
title.setGravity(1)
title.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(title)
layout.addView(buatTeks("Developer by Abil Maulid Al Fatah"))
layout.addView(buatTombol("Subscribe YouTube Channel", function()
pcall(function()
local intent = luajava.newInstance("android.content.Intent", Intent.ACTION_VIEW)
intent.setData(Uri.parse("https://youtube.com/@abilmaulid214?si=K6ZH1_3_pH-Uel2s"))
intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
ctx.startActivity(intent)
end)
keluarDariGame()
end, "Tombolgame.rnz.mp3"))
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
dialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() mainkanBGM("background1.nzr.mp3") end
}))
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
mainkanBGM("background1.nzr.mp3")
end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
tampilkanPengaturanUmum = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PENGATURAN UMUM")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local chkGetar = luajava.newInstance("android.widget.Switch", ctx)
chkGetar.setText("Aktifkan Getaran")
chkGetar.setTextSize(16)
chkGetar.setChecked(set_getar)
chkGetar.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_getar = isChecked
simpanData()
end
}))
layout.addView(chkGetar)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
tampilkanPengaturan()
end))
tampilkanDialog(dialog)
end
tampilkanPilihSuara = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PILIH SUARA")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local editCari = luajava.newInstance("android.widget.EditText", ctx)
editCari.setHint("Cari Suara...")
layout.addView(editCari)
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
local listLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
listLayout.setOrientation(1)
scroll.addView(listLayout)
local allVoices = {}
if myTTS ~= nil then
pcall(function()
local voices = myTTS.getVoices()
if voices ~= nil then
local iter = voices.iterator()
while iter.hasNext() do
local v = iter.next()
table.insert(allVoices, {name = v.getName(), locale = v.getLocale().toString()})
end
end
end)
end
local dialog
local function renderVoices(keyword)
listLayout.removeAllViews()
local count = 0
for _, v in ipairs(allVoices) do
if keyword == "" or string.find(string.lower(v.name), string.lower(keyword)) or string.find(string.lower(v.locale), string.lower(keyword)) then
local namaTampil = v.name .. " (" .. v.locale .. ")"
if tts_voice == v.name then namaTampil = "[TERPILIH] " .. namaTampil end
listLayout.addView(buatTombol(namaTampil, function()
tts_voice = v.name
simpanData()
setTTSVoice(tts_voice)
bicaraCustom("Suara berhasil dipilih.")
renderVoices(keyword)
end))
count = count + 1
end
end
if count == 0 then
listLayout.addView(buatTeks("Tidak ada suara yang ditemukan."))
end
end
layout.addView(buatTombol("Cari Suara", function() renderVoices(editCari.getText().toString()) end))
layout.addView(buatTombol("Kembali", function()
if dialog then dialog.dismiss() end
tampilkanPengaturanTTS()
end))
layout.addView(scroll)
renderVoices("")
dialog = AlertDialog.Builder(ctx).setView(layout).create()
tampilkanDialog(dialog)
end
tampilkanPengaturanTTS = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PENGATURAN NARATOR TTS")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
layout.addView(buatTeks("Pilih Mesin TTS:"))
local spinnerTTS = luajava.newInstance("android.widget.Spinner", ctx)
local listEngines = luajava.newInstance("java.util.ArrayList")
local enginePackages = {}
listEngines.add("Sistem Default TTS")
table.insert(enginePackages, "")
if myTTS ~= nil then
pcall(function()
local engines = myTTS.getEngines()
local size = engines.size()
for i = 0, size - 1 do
local info = engines.get(i)
listEngines.add(info.label .. " (" .. info.name .. ")")
table.insert(enginePackages, info.name)
end
end)
end
local adapter = luajava.newInstance("android.widget.ArrayAdapter", ctx, 17367048, listEngines)
adapter.setDropDownViewResource(17367049)
spinnerTTS.setAdapter(adapter)
local currentSelection = 0
for idx, pkg in ipairs(enginePackages) do
if pkg == tts_engine then
currentSelection = idx - 1
break
end
end
spinnerTTS.setSelection(currentSelection)
local dialog
spinnerTTS.setOnItemSelectedListener(luajava.createProxy("android.widget.AdapterView$OnItemSelectedListener", {
onItemSelected = function(parent, view, position, id)
local selectedPkg = enginePackages[position + 1]
if tts_engine ~= selectedPkg then
tts_engine = selectedPkg
tts_voice = ""
simpanData()
inisialisasiTTS()
end
end,
onNothingSelected = function() end
}))
layout.addView(spinnerTTS)
layout.addView(buatTombol("Pilih Suara", function()
dialog.dismiss()
tampilkanPilihSuara()
end))
layout.addView(buatTeks("Kecepatan (10-200%):"))
local sliderSpeed = luajava.newInstance("android.widget.SeekBar", ctx)
sliderSpeed.setMax(200)
sliderSpeed.setProgress(math.floor(tts_speed * 100))
sliderSpeed.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
tts_speed = math.max(0.1, prog / 100)
pref.edit().putFloat("tts_speed", tts_speed).commit()
if myTTS ~= nil then pcall(function() myTTS.setSpeechRate(tts_speed) end) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderSpeed)
layout.addView(buatTeks("Nada (10-200%):"))
local sliderPitch = luajava.newInstance("android.widget.SeekBar", ctx)
sliderPitch.setMax(200)
sliderPitch.setProgress(math.floor(tts_pitch * 100))
sliderPitch.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
tts_pitch = math.max(0.1, prog / 100)
pref.edit().putFloat("tts_pitch", tts_pitch).commit()
if myTTS ~= nil then pcall(function() myTTS.setPitch(tts_pitch) end) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderPitch)
layout.addView(buatTombol("Putar Contoh", function()
bicaraCustom("Ini adalah contoh TTS dari game Battlefield Frontline")
end))
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
tampilkanPengaturan()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialog = AlertDialog.Builder(ctx).setView(scroll).create()
tampilkanDialog(dialog)
end
tampilkanPengaturanAudio = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PENGATURAN AUDIO")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local chkBgm = luajava.newInstance("android.widget.Switch", ctx)
chkBgm.setText("Aktifkan Background Musik")
chkBgm.setTextSize(16)
chkBgm.setChecked(set_bgm)
chkBgm.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_bgm = isChecked
simpanData()
if not set_bgm then
hentikanBGM()
else
mainkanBGM("background1.nzr.mp3")
end
end
}))
layout.addView(chkBgm)
local chkSfx = luajava.newInstance("android.widget.Switch", ctx)
chkSfx.setText("Aktifkan Sound Effects")
chkSfx.setTextSize(16)
chkSfx.setChecked(set_sfx)
chkSfx.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
set_sfx = isChecked
mainkanEfek("tombol.nzr.mp3")
simpanData()
if not set_sfx then
extState.hentikanSuaraKabin()
end
end
}))
layout.addView(chkSfx)
local chkMedanPerang = luajava.newInstance("android.widget.Switch", ctx)
chkMedanPerang.setText("Aktifkan Suara Medan Perang")
chkMedanPerang.setTextSize(16)
chkMedanPerang.setChecked(set_medan_perang)
chkMedanPerang.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_medan_perang = isChecked
simpanData()
if not set_medan_perang then
stopMedanPerang()
elseif in_arena or in_misi then
playMedanPerang()
end
end
}))
layout.addView(chkMedanPerang)
local chkLaguCopy = luajava.newInstance("android.widget.Switch", ctx)
chkLaguCopy.setText("Aktifkan Lagu Copyright (Arena)")
chkLaguCopy.setTextSize(16)
chkLaguCopy.setChecked(set_lagu_copyright)
chkLaguCopy.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_lagu_copyright = isChecked
simpanData()
if in_arena then putarBGMArena() end
end
}))
layout.addView(chkLaguCopy)
local teksInfoCopy = buatTeks("Silahkan dinonaktifkan jika anda ingin mereview game ini di YouTube, karena lagu ini mengandung copyright.")
teksInfoCopy.setTextSize(14)
layout.addView(teksInfoCopy)
layout.addView(buatTeks("Volume Background Musik (0-100%):"))
local sliderBGM = luajava.newInstance("android.widget.SeekBar", ctx)
sliderBGM.setMax(100)
sliderBGM.setProgress(math.floor(volMusik * 100))
sliderBGM.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
volMusik = prog / 100
pref.edit().putFloat("volMusik", volMusik).commit()
if bgmLoopPlayer ~= nil then bgmLoopPlayer.setVolume(volMusik) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderBGM)
layout.addView(buatTeks("Volume Sound Effects (0-100%):"))
local sliderSFX = luajava.newInstance("android.widget.SeekBar", ctx)
sliderSFX.setMax(100)
sliderSFX.setProgress(math.floor(volEfek * 100))
sliderSFX.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
volEfek = prog / 100
pref.edit().putFloat("volEfek", volEfek).commit()
if heliLoopPlayer ~= nil then heliLoopPlayer.setVolume(in_helicopter and (volEfek * 0.40) or volEfek) end
if tankLoopPlayer ~= nil then tankLoopPlayer.setVolume(math.min(0.28, volEfek * 0.3)) end
if nwLoopPlayer ~= nil then nwLoopPlayer.setVolume(volEfek) end
if medanPerangLoopPlayer ~= nil then medanPerangLoopPlayer.setVolume(volEfek) end
if extState.kabinPlayer ~= nil then extState.kabinPlayer.setVolume(volEfek) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderSFX)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
tampilkanPengaturan()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialog.setView(scroll)
tampilkanDialog(dialog)
end
tampilkanPengaturan = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(36, 36, 36, 36)
local labelJudul = buatTeks("PENGATURAN")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local dialogMenu = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Pengaturan Umum", function()
dialogMenu.dismiss()
tampilkanPengaturanUmum()
end))
layout.addView(buatTombol("Pengaturan Narator TTS", function()
dialogMenu.dismiss()
tampilkanPengaturanTTS()
end))
layout.addView(buatTombol("Pengaturan Audio", function()
dialogMenu.dismiss()
tampilkanPengaturanAudio()
end))
layout.addView(buatTombol("Pencadangan dan Pemulihan", function()
dialogMenu.dismiss()
tampilkanPencadanganPemulihan()
end))
layout.addView(buatTombol("Kembali", function()
dialogMenu.dismiss()
tampilkanMenuUtama()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogMenu.setView(scroll)
tampilkanDialog(dialogMenu)
end
local function tampilkanKlaimHarian()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 36, 30, 36)
local labelJudul = buatTeks("KLAIM HARIAN")
labelJudul.setGravity(1)
labelJudul.setTextSize(22)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local selisih = os.time() - waktu_klaim_harian
local sisa_detik = 86400 - selisih
local btnKlaim = luajava.newInstance("android.widget.Button", ctx)
btnKlaim.setAllCaps(false)
btnKlaim.setTextSize(18)
btnKlaim.setPadding(25, 25, 25, 25)
btnKlaim.setFocusable(true)
btnKlaim.setClickable(true)
pcall(function()
local lp = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
btnKlaim.setLayoutParams(lp)
end)
if selisih >= 86400 then
btnKlaim.setText("Klaim Rp500.000")
btnKlaim.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function()
mainkanEfek("tombol.nzr.mp3")
player.uang = player.uang + 500000
waktu_klaim_harian = os.time()
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("Berhasil klaim Rp500.000")
tutupSemuaDialog()
tampilkanKlaimHarian()
end
}))
else
local jam = math.floor(sisa_detik / 3600)
local menit = math.floor((sisa_detik % 3600) / 60)
btnKlaim.setText("Sudah diklaim, tunggu " .. jam .. " jam " .. menit .. " menit")
btnKlaim.setEnabled(false)
end
layout.addView(btnKlaim)
layout.addView(buatTombol("Kembali", function() tampilkanMenuUtama() end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanProfil()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lblProfil = buatTeks("PROFIL")
lblProfil.setGravity(1)
lblProfil.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lblProfil)
layout.addView(buatTeks("Nama: " .. player.nama))
layout.addView(buatTeks("Email: " .. player.email))
layout.addView(buatTeks("Password: " .. player.sandi))
layout.addView(buatTeks("Gender:"))
local spinnerGender = luajava.newInstance("android.widget.Spinner", ctx)
local listGender = luajava.newInstance("java.util.ArrayList")
listGender.add("Pria")
listGender.add("Wanita")
local adapter = luajava.newInstance("android.widget.ArrayAdapter", ctx, 17367048, listGender)
adapter.setDropDownViewResource(17367049)
spinnerGender.setAdapter(adapter)
spinnerGender.setSelection(player.gender == "Wanita" and 1 or 0)
spinnerGender.setOnItemSelectedListener(luajava.createProxy("android.widget.AdapterView$OnItemSelectedListener", {
onItemSelected = function(parent, view, position, id)
player.gender = (position == 0) and "Pria" or "Wanita"
simpanData()
end,
onNothingSelected = function() end
}))
layout.addView(spinnerGender)
layout.addView(buatTombol("Log Out (Keluar Akun)", function()
bicara("Apakah Anda ingin keluar dari akun?")
local konfLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
konfLayout.setOrientation(1)
konfLayout.setPadding(24, 24, 24, 24)
konfLayout.addView(buatTeks("Apakah Anda ingin keluar dari akun?"))
local dialogKonf = AlertDialog.Builder(ctx).setView(konfLayout).create()
konfLayout.addView(buatTombol("Ya", function()
dialogKonf.dismiss()
bicara("Log out dari akun berhasil.")
pref.edit().clear().commit()
tutupSemuaDialog()
hentikanBGM()
if tampilkanLogin then tampilkanLogin() else pcall(function() activity.finish() end) end
end))
konfLayout.addView(buatTombol("Tidak", function() dialogKonf.dismiss() end))
tampilkanDialog(dialogKonf)
end))
layout.addView(buatTombol("Kembali", function() tampilkanMenuUtama() end))
tampilkanDialog(AlertDialog.Builder(ctx).setView(layout).create())
end
tampilkanDaftarLevel = function()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("DAFTAR LEVEL")
lbl.setGravity(1)
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
for i, v in ipairs(daftar_level) do
layout.addView(buatTeks("Level " .. i .. " " .. v.nama .. " " .. v.kill .. " kill"))
end
local navigasiMaju = false
layout.addView(buatTombol("Kembali", function()
navigasiMaju = true
tampilkanStatistik()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogLevel = AlertDialog.Builder(ctx).setView(scroll).setCancelable(true).create()
dialogLevel.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
if not navigasiMaju then
mainkanEfek("tombol.nzr.mp3")
tampilkanStatistik()
end
end
}))
tampilkanDialog(dialogLevel)
end
tampilkanStatistik = function()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("STATISTIK")
lbl.setGravity(1)
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
local lvl_nama, lvl_num = dapatkanLevel(player.total_kill)
layout.addView(buatTeks("Level: " .. lvl_num .. " (" .. lvl_nama .. ")"))
layout.addView(buatTeks("Total Kill: " .. player.total_kill))
layout.addView(buatTeks("\nRiwayat Kematian:"))
local ada_mati = false
local stat_teks = "Level: " .. lvl_num .. " (" .. lvl_nama .. ")\nTotal Kill: " .. player.total_kill .. "\nRiwayat Kematian:\n"
for k, v in pairs(riwayat_mati) do
layout.addView(buatTeks("Terbunuh oleh " .. k .. " : " .. v .. " kali"))
stat_teks = stat_teks .. "Terbunuh oleh " .. k .. " : " .. v .. " kali\n"
ada_mati = true
end
if not ada_mati then
layout.addView(buatTeks("Belum pernah terbunuh."))
stat_teks = stat_teks .. "Belum pernah terbunuh."
end
local navigasiMaju = false
layout.addView(buatTombol("Salin Statistik", function()
pcall(function()
local clipboard = ctx.getSystemService(Context.CLIPBOARD_SERVICE)
local clip = ClipData.newPlainText("Statistik", stat_teks)
clipboard.setPrimaryClip(clip)
bicaraCustom("Statistik disalin ke papan klip.")
end)
end))
layout.addView(buatTombol("Daftar Level", function()
navigasiMaju = true
tampilkanDaftarLevel()
end))
layout.addView(buatTombol("Kembali", function()
navigasiMaju = true
tutupSemuaDialog()
tampilkanMenuUtama()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogStatistik = AlertDialog.Builder(ctx).setView(scroll).setCancelable(true).create()
dialogStatistik.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
if not navigasiMaju then
mainkanEfek("tombol.nzr.mp3")
tampilkanMenuUtama()
end
end
}))
tampilkanDialog(dialogStatistik)
end
local function tampilkanPembaruan()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("PEMBARUAN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
local txtIsi = buatTeks("Sedang memuat artikel pembaruan...")
layout.addView(txtIsi)
luajava.newInstance("java.lang.Thread", luajava.createProxy("java.lang.Runnable", {
run = function()
local ok, res = pcall(function()
local url = luajava.newInstance("java.net.URL", url_pembaruan)
local conn = url.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setConnectTimeout(10000)
conn.setReadTimeout(10000)
local is = conn.getInputStream()
local scanner = luajava.newInstance("java.util.Scanner", is).useDelimiter("\\A")
local text = scanner.hasNext() and scanner.next() or ""
scanner.close()
return text
end)
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
if ok and res and res ~= "" then
txtIsi.setText(res)
else
txtIsi.setText("Gagal memuat pembaruan.\nPastikan internet stabil dan URL tidak kedaluwarsa.")
end
end
}))
end
})).start()
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialog = AlertDialog.Builder(ctx).setView(scroll).create()
layout.addView(buatTombol("Kembali", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArena()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("ARENA")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks("Apakah Anda ingin masuk arena?"))
local chkArmorArena = luajava.newInstance("android.widget.Switch", ctx)
local armor_diaktifkan = pref.getBoolean("temp_armor_arena_checked", false)
if koper.armor > 0 then
chkArmorArena.setText("Body Armor (Stock: " .. koper.armor .. ")")
chkArmorArena.setEnabled(true)
chkArmorArena.setChecked(armor_diaktifkan)
else
chkArmorArena.setText("Body Armor (Stock: 0)")
chkArmorArena.setEnabled(false)
chkArmorArena.setChecked(false)
armor_diaktifkan = false
end
chkArmorArena.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
if koper.armor > 0 then
armor_diaktifkan = isChecked
pref.edit().putBoolean("temp_armor_arena_checked", armor_diaktifkan).commit()
else
btn.setChecked(false)
end
end
}))
chkArmorArena.setTextSize(16)
chkArmorArena.setPadding(14, 20, 14, 20)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(chkArmorArena)
layout.addView(buatTombol("Ya", function()
dialog.dismiss()
extState.in_turnamen = false
if pref.getBoolean("temp_armor_arena_checked", false) and koper.armor > 0 then
koper.armor = koper.armor - 1
body_armor_aktif = true
else
body_armor_aktif = false
end
pref.edit().putBoolean("temp_armor_arena_checked", false).commit()
simpanData()
cekPenangguhanDanMasuk(tampilkanArena)
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArenaTurnamen()
local hari = tonumber(os.date("%w"))
if hari ~= 0 and hari ~= 6 then
local nama_hari_ini = nama_hari_indonesia[hari] or "Senin"
local pesanTutup = "Turnamen hanya bisa dimainkan hari Sabtu dan Minggu. Hari ini adalah hari " .. nama_hari_ini .. "."
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("TURNAMEN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks(pesanTutup))
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function() dialog.dismiss() end))
tampilkanDialog(dialog)
bicaraCustom(pesanTutup)
return
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("TURNAMEN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks("Kamu akan memasuki turnamen dengan empat pemain. Kamu harus bertahan dan membunuh semua orang di turnamen ini sampai tidak tersisa. Kamu akan memenangkan turnamen jika tidak ada musuh selama sepuluh menit. Bertahanlah selama mungkin dan jadilah yang terakhir berdiri."))
local chkArmorArena = luajava.newInstance("android.widget.Switch", ctx)
local armor_diaktifkan = pref.getBoolean("temp_armor_arena_checked", false)
if koper.armor > 0 then
chkArmorArena.setText("Body Armor (Stock: " .. koper.armor .. ")")
chkArmorArena.setEnabled(true)
chkArmorArena.setChecked(armor_diaktifkan)
else
chkArmorArena.setText("Body Armor (Stock: 0)")
chkArmorArena.setEnabled(false)
chkArmorArena.setChecked(false)
armor_diaktifkan = false
end
chkArmorArena.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
if koper.armor > 0 then
armor_diaktifkan = isChecked
pref.edit().putBoolean("temp_armor_arena_checked", armor_diaktifkan).commit()
else
btn.setChecked(false)
end
end
}))
chkArmorArena.setTextSize(16)
chkArmorArena.setPadding(14, 20, 14, 20)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(chkArmorArena)
layout.addView(buatTombol("Ya", function()
dialog.dismiss()
extState.in_turnamen = true
if pref.getBoolean("temp_armor_arena_checked", false) and koper.armor > 0 then
koper.armor = koper.armor - 1
body_armor_aktif = true
else
body_armor_aktif = false
end
pref.edit().putBoolean("temp_armor_arena_checked", false).commit()
simpanData()
cekPenangguhanDanMasuk(tampilkanArena)
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArenaPertempuran()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("ARENA PERTARUNGAN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks("Apakah kamu ingin memasuki arena pertarungan? Di arena pertarungan, Anda tidak boleh menggunakan senjata apapun dan bom juga tidak boleh."))
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Ya", function()
dialog.dismiss()
cekPenangguhanDanMasuk(tampilkanArenaPertempuran)
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
tampilkanMenuUtama = function()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
layout.addView(buatTombol("Pembaruan", function() tampilkanPembaruan() end, "Tombolgame.rnz.mp3"))
local judulEkstensi = buatTeks("BATTLEFIELD FRONTLINE")
judulEkstensi.setGravity(1)
judulEkstensi.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judulEkstensi)
layout.addView(buatTeks("Status: Uang Rp" .. player.uang .. " | Darah: " .. player.hp .. "/100 | Senjata: " .. senjata_dipakai))
layout.addView(buatTombol("Masuk Arena", function() tampilkanKonfirmasiArena() end))
layout.addView(buatTombol("Masuk Arena Turnamen", function() tampilkanKonfirmasiArenaTurnamen() end))
layout.addView(buatTombol("Masuk Arena Pertarungan", function() tampilkanKonfirmasiArenaPertempuran() end))
layout.addView(buatTombol("Aksi Militer", function() tampilkanMenuMisi() end))
layout.addView(buatTombol("Ransel Taktis", function() tampilkanKoper() end))
layout.addView(buatTombol("Statistik", function() tampilkanStatistik() end))
local txtMini = buatTeks("MINI GAME STATION")
txtMini.setGravity(1)
txtMini.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(txtMini)
layout.addView(buatTombol("Ninja Warriors", function() tampilkanNinjaWarriors() end))
layout.addView(buatTombol("Naruto Shippuden", function() bukaNarutoShippudenTerpisah() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Pusat Logistik", function() tampilkanPusatLogistikUI(nil) end))
layout.addView(buatTombol("Klaim Harian", function() tampilkanKlaimHarian() end))
local txtMore = buatTeks("ANY MORE")
txtMore.setGravity(1)
txtMore.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(txtMore)
layout.addView(buatTombol("Profil", function() tampilkanProfil() end))
layout.addView(buatTombol("Pengaturan", function() tampilkanPengaturan() end))
layout.addView(buatTombol("Pengembang", function() tampilkanPengembang() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Audio Database", function() tampilkanAudioDatabase() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Restart Game", function() restartAplikasi() end, "Tombolgame.rnz.mp3"))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local mainDialog = AlertDialog.Builder(ctx).setView(scroll).create()
mainDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() keluarDariGame() end
}))
tampilkanDialog(mainDialog)
end
tampilkanDaftar = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 30, 30, 30)
local editUser = luajava.newInstance("android.widget.EditText", ctx)
editUser.setHint("Masukkan Username")
layout.addView(editUser)
local editEmail = luajava.newInstance("android.widget.EditText", ctx)
editEmail.setHint("Masukkan Email")
layout.addView(editEmail)
local editSandi = luajava.newInstance("android.widget.EditText", ctx)
editSandi.setHint("Masukkan Kata Sandi")
layout.addView(editSandi)
layout.addView(buatTombol("Daftar", function()
local u, e, s = editUser.getText().toString(), editEmail.getText().toString(), editSandi.getText().toString()
if u ~= "" and e ~= "" and s ~= "" then
player.nama = u
player.email = e
player.sandi = s
simpanData()
bicara("Pendaftaran berhasil. Selamat datang, " .. player.nama)
mainkanBGM("background1.nzr.mp3")
tutupSemuaDialog()
tampilkanMenuUtama()
else
bicara("Harap isi semua kolom pendaftaran.")
end
end))
layout.addView(buatTombol("Batal", function()
tutupSemuaDialog()
tampilkanLogin()
end))
layout.addView(buatTombol("Restart Game", function() restartAplikasi() end, "Tombolgame.rnz.mp3"))
local daftarDialog = AlertDialog.Builder(ctx).setView(layout).create()
daftarDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() keluarDariGame() end
}))
tampilkanDialog(daftarDialog)
end
tampilkanLogin = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 30, 30, 30)
local editUser = luajava.newInstance("android.widget.EditText", ctx)
editUser.setHint("Masukkan Username")
layout.addView(editUser)
local editEmail = luajava.newInstance("android.widget.EditText", ctx)
editEmail.setHint("Masukkan Email")
layout.addView(editEmail)
local editSandi = luajava.newInstance("android.widget.EditText", ctx)
editSandi.setHint("Masukkan Kata Sandi")
layout.addView(editSandi)
layout.addView(buatTombol("Login", function()
local u, e, s = editUser.getText().toString(), editEmail.getText().toString(), editSandi.getText().toString()
if u == player.nama and e == player.email and s == player.sandi and u ~= "" and e ~= "" then
bicara("Login berhasil. Selamat datang kembali, " .. player.nama)
mainkanBGM("background1.nzr.mp3")
tutupSemuaDialog()
tampilkanMenuUtama()
else
bicara("Username, email, atau kata sandi salah, atau Anda belum mendaftar.")
end
end))
layout.addView(buatTombol("Daftar Akun Baru", function()
tutupSemuaDialog()
tampilkanDaftar()
end))
layout.addView(buatTombol("Restart Game", function() restartAplikasi() end, "Tombolgame.rnz.mp3"))
local loginDialog = AlertDialog.Builder(ctx).setView(layout).create()
loginDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() keluarDariGame() end
}))
tampilkanDialog(loginDialog)
end
_G.muatData = muatData
_G.bicaraCustom = bicaraCustom
_G.hentikanBGM = hentikanBGM
_G.hentikanSemuaSuaraArena = hentikanSemuaSuaraArena
_G.tampilkanDialogAudioBelumTerunduh = tampilkanDialogAudioBelumTerunduh
_G.bukaAudioDatabase = tampilkanAudioDatabase
muatData()
if pref.getInt("versi_klaim_baru", 0) < 1 then
waktu_klaim_harian = 0
pref.edit().putInt("versi_klaim_baru", 1).putLong("waktu_klaim_harian", 0).commit()
end
if player.email ~= "" and player.sandi ~= "" and player.nama ~= "" then
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
else
tampilkanLogin()
endrequire "import"
local AlertDialog = luajava.bindClass("android.app.AlertDialog")
local Context = luajava.bindClass("android.content.Context")
local Looper = luajava.bindClass("android.os.Looper")
local Intent = luajava.bindClass("android.content.Intent")
local Uri = luajava.bindClass("android.net.Uri")
local ClipData = luajava.bindClass("android.content.ClipData")
local Base64 = luajava.bindClass("android.util.Base64")
local System = luajava.bindClass("java.lang.System")
local Typeface = luajava.bindClass("android.graphics.Typeface")
local ctx, current_version = activity or service, "1.6"
local mainHandler = luajava.newInstance("android.os.Handler", Looper.getMainLooper())
math.randomseed(os.time())
local default_audio_dir = "/sdcard/Download/project/Battlefield Frontline/Asset/Audio/"
local lua_dir = "/sdcard/Download/project/Battlefield Frontline"
pcall(function()
if activity and activity.getLuaDir then
lua_dir = activity.getLuaDir()
elseif service and service.getLuaDir then
lua_dir = service.getLuaDir()
end
end)
local folder_audio = lua_dir .. "/Asset/Audio/"
do
local f_audio = luajava.newInstance("java.io.File", folder_audio)
if not f_audio.exists() then f_audio.mkdirs() end
end
local folder_backup = ctx.getExternalFilesDir(nil).getAbsolutePath() .. "/Backup/"
do
local f_backup = luajava.newInstance("java.io.File", folder_backup)
if not f_backup.exists() then f_backup.mkdirs() end
end
local file_backup = folder_backup .. "backup_battle.txt"
local file_naruto_shippuden = "/storage/emulated/0/Download/project/Battlefield Frontline/Naruto Shippuden.lua"
local url_pembaruan = "https://raw.githubusercontent.com/abilmaulid266-creator/Battlefield-Frontline/main/pembaruan%20txt"
local url_github_sound_api = "https://api.github.com/repos/abilmaulid266-creator/Battlefield-Frontline/contents/sound"
local url_github_sound_web = "https://github.com/abilmaulid266-creator/Battlefield-Frontline/tree/main/sound"
local url_github_sound_raw = "https://raw.githubusercontent.com/abilmaulid266-creator/Battlefield-Frontline/main/sound/"
local pref = ctx.getSharedPreferences("BattleExtData", 0)
local set_getar = pref.getBoolean("set_getar", true)
local set_sfx = pref.getBoolean("set_sfx", true)
local set_bgm = pref.getBoolean("set_bgm", true)
local set_medan_perang = pref.getBoolean("set_medan_perang", true)
local set_lagu_copyright = pref.getBoolean("set_lagu_copyright", false)
local volMusik = pref.getFloat("volMusik", 0.5)
local volEfek = pref.getFloat("volEfek", 0.5)
local tts_engine = pref.getString("tts_engine", "")
local tts_voice = pref.getString("tts_voice", "")
local tts_speed = pref.getFloat("tts_speed", 1.0)
local tts_pitch = pref.getFloat("tts_pitch", 1.0)
local waktu_cadangan_terakhir = pref.getString("waktu_cadangan_terakhir", "")
local player = {nama = "", email = "", sandi = "", gender = "Pria", hp = 100, uang = 200000, total_kill = 0}
local riwayat_mati = {}
local koper = {bom = 0, darah = 0, armor = 0, senjata = {}}
local senjata_dipakai = "Pistol Pemula"
local waktu_klaim_harian = pref.getLong("waktu_klaim_harian", 0)
local chapter_sekarang = pref.getInt("chapter_sekarang", 1)
local chapter_misi_aktif = 1
local body_armor_aktif, in_tank, in_helicopter = false, false, false
local in_arena, in_misi, in_arena_pertempuran, in_ninja_warriors = false, false, false, false
local waktu_radar_terakhir, arah_terakhir = 0, "Utara"
local auto_gerak_aktif, auto_gerak_runnable = false, nil
local target_terkunci = nil
local updateUIArenaPertarungan = nil
local sisa_musuh_misi, total_musuh_chapter = 100, 100
local musuh_misi_list = {}
local extState = {
in_turnamen = false,
session_kill_kita = 0,
updateUIArena = nil,
kabinPlayer = nil,
kabinPaused = false,
pos_x = 0,
pos_y = 0,
batas_peta = 1800,
reruntuhan = {}
}
local nama_hari_indonesia = {
[0] = "Minggu",
[1] = "Senin",
[2] = "Selasa",
[3] = "Rabu",
[4] = "Kamis",
[5] = "Jumat",
[6] = "Sabtu"
}
local bulan_indonesia = {
"Januari", "Februari", "Maret", "April", "Mei", "Juni",
"Juli", "Agustus", "September", "Oktober", "November", "Desember"
}
local daftar_level = {
{nama = "Rekrut", kill = 0},
{nama = "Prajurit Junior", kill = 25},
{nama = "Prajurit Senior", kill = 75},
{nama = "Kopral Junior", kill = 150},
{nama = "Kopral Senior", kill = 300},
{nama = "Sersan Junior", kill = 500},
{nama = "Sersan Senior", kill = 800},
{nama = "Letnan Junior", kill = 1200},
{nama = "Letnan Senior", kill = 1800},
{nama = "Kapten Junior", kill = 2600},
{nama = "Kapten Senior", kill = 3600},
{nama = "Mayor Junior", kill = 5000},
{nama = "Mayor Senior", kill = 7000},
{nama = "Letnan Kolonel", kill = 10000},
{nama = "Kolonel", kill = 14000},
{nama = "Jenderal Brigadir", kill = 19000},
{nama = "Jenderal Mayor", kill = 25000},
{nama = "Jenderal Letnan", kill = 32000},
{nama = "Jenderal", kill = 40000},
{nama = "Jenderal Senior", kill = 50000},
{nama = "Pensiun", kill = 65000}
}
local data_senjata = {
["Pisau Tempur"] = {min = 30, max = 50},
["AK-47"] = {min = 60, max = 120}
}
local hadiah_chapter_list = {
100000, 250000, 500000, 750000, 1000000, 1500000, 2000000, 2500000,
3000000, 4000000, 5000000, 6000000, 7000000, 8000000, 9500000
}
local nama_negara_chapter = {
"Australia", "Malaysia", "Singapura", "Filipina", "Thailand",
"Vietnam", "India", "Korea Selatan", "Jepang", "Mesir",
"Inggris", "Prancis", "Jerman", "Rusia", "Amerika Serikat"
}
local musuh_list = {
{nama = "Bandit Hutan", hp = 100, max_hp = 100, armor_hp = 100, x = 220, y = -140, jarak = 260, arah = "Timur", tepi = "Selatan", senjata = "Pistol", d_min = 5, d_max = 12, armor = false, kills = 0},
{nama = "Sniper Elit", hp = 100, max_hp = 100, armor_hp = 100, x = -210, y = 150, jarak = 258, arah = "Barat", tepi = "Utara", senjata = "Sniper", d_min = 25, d_max = 45, armor = true, kills = 0},
{nama = "Bos Mafia", hp = 100, max_hp = 100, armor_hp = 100, x = 140, y = -280, jarak = 313, arah = "Selatan", tepi = "Timur", senjata = "Bom", d_min = 0, d_max = 0, armor = false, kills = 0},
{nama = "Pasukan Bayaran", hp = 100, max_hp = 100, armor_hp = 100, x = 190, y = 120, jarak = 224, arah = "Timur", tepi = "Utara", senjata = "AK-47", d_min = 10, d_max = 60, armor = true, kills = 0},
{nama = "Ninja Bayangan", hp = 100, max_hp = 100, armor_hp = 100, x = -110, y = 190, jarak = 219, arah = "Utara", tepi = "Barat", senjata = "Pistol", d_min = 8, d_max = 15, armor = false, kills = 0},
{nama = "Cyborg Pembunuh", hp = 100, max_hp = 100, armor_hp = 100, x = -310, y = -170, jarak = 353, arah = "Barat", tepi = "Selatan", senjata = "Sniper", d_min = 30, d_max = 60, armor = true, kills = 0},
{nama = "Mutan Ganas", hp = 100, max_hp = 100, armor_hp = 100, x = 240, y = -130, jarak = 272, arah = "Timur", tepi = "Selatan", senjata = "Pistol", d_min = 15, d_max = 30, armor = false, kills = 0},
{nama = "Penembak Jitu", hp = 100, max_hp = 100, armor_hp = 100, x = -140, y = -260, jarak = 295, arah = "Selatan", tepi = "Barat", senjata = "Sniper", d_min = 20, d_max = 40, armor = false, kills = 0},
{nama = "Robot Petarung", hp = 100, max_hp = 100, armor_hp = 100, x = -200, y = 130, jarak = 238, arah = "Barat", tepi = "Utara", senjata = "Bom", d_min = 0, d_max = 0, armor = true, kills = 0},
{nama = "Raja Preman", hp = 100, max_hp = 100, armor_hp = 100, x = 160, y = 270, jarak = 313, arah = "Utara", tepi = "Timur", senjata = "AK-47", d_min = 15, d_max = 70, armor = false, kills = 0},
{nama = "Pasukan Khusus", hp = 100, max_hp = 100, armor_hp = 100, x = 330, y = 160, jarak = 366, arah = "Timur", tepi = "Utara", senjata = "Killer 7 Magnum", d_min = 30, d_max = 50, armor = true, kills = 0},
{nama = "Pemberontak", hp = 100, max_hp = 100, armor_hp = 100, x = -250, y = -140, jarak = 286, arah = "Barat", tepi = "Selatan", senjata = "AK-47", d_min = 15, d_max = 60, armor = false, kills = 0},
{nama = "Juggernaut", hp = 100, max_hp = 100, armor_hp = 100, x = -95, y = 210, jarak = 230, arah = "Utara", tepi = "Barat", senjata = "Bazooka", d_min = 70, d_max = 99, armor = true, kills = 0},
{nama = "Agen Rahasia", hp = 100, max_hp = 100, armor_hp = 100, x = 150, y = -280, jarak = 317, arah = "Selatan", tepi = "Timur", senjata = "Pistol", d_min = 10, d_max = 20, armor = false, kills = 0},
{nama = "Pemburu Hadiah", hp = 100, max_hp = 100, armor_hp = 100, x = 230, y = -120, jarak = 259, arah = "Timur", tepi = "Selatan", senjata = "Killer 7 Magnum", d_min = 25, d_max = 45, armor = true, kills = 0},
{nama = "Penghancur", hp = 100, max_hp = 100, armor_hp = 100, x = -380, y = 210, jarak = 434, arah = "Barat", tepi = "Utara", senjata = "Bazooka", d_min = 60, d_max = 90, armor = true, kills = 0}
}
local tampilkanMenuUtama, tampilkanLogin, tampilkanDaftar
local tampilkanKoperUI, tampilkanKoper, tampilkanMenuMisi
local tampilkanPusatLogistikUI, tampilkanJualItemUI, mulaiAksiMiliter
local gerakMisi, gerakKeArah, tampilkanStatistik, tampilkanDaftarLevel
local tampilkanPengaturan, tampilkanPengaturanUmum, tampilkanPengaturanTTS
local tampilkanPengaturanAudio, tampilkanPilihSuara, tampilkanAudioDatabase
local tampilkanDialogAudioBelumTerunduh
local autoShootRunnable, randomBattleRunnable, autoShootMisiRunnable
local function splitString(inputstr, sep)
local t = {}
for str in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
table.insert(t, str)
end
return t
end
local function formatWaktuIndonesia(timestamp)
local t = os.date("*t", timestamp)
local nama_bulan = bulan_indonesia[t.month] or tostring(t.month)
return string.format("%02d %s %04d, Pukul %02d:%02d:%02d", t.day, nama_bulan, t.year, t.hour, t.min, t.sec)
end
local function dapatkanLevel(total_kill)
local sisa_kill = total_kill % 65000
local current_lvl = 1
for i = #daftar_level, 1, -1 do
if sisa_kill >= daftar_level[i].kill then
current_lvl = i
break
end
end
return daftar_level[current_lvl].nama, current_lvl
end
local myTTS = nil
local function setTTSVoice(voiceName)
if myTTS == nil or voiceName == "" then return end
pcall(function()
local voices = myTTS.getVoices()
if voices ~= nil then
local iter = voices.iterator()
while iter.hasNext() do
local v = iter.next()
if v.getName() == voiceName then
myTTS.setVoice(v)
break
end
end
end
end)
end
local ttsListener = luajava.createProxy("android.speech.tts.TextToSpeech$OnInitListener", {
onInit = function(status)
if status == 0 and myTTS ~= nil then
setTTSVoice(tts_voice)
myTTS.setSpeechRate(tts_speed)
myTTS.setPitch(tts_pitch)
end
end
})
local function inisialisasiTTS()
if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
if tts_engine == "" then
myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener)
else
pcall(function() myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener, tts_engine) end)
if myTTS == nil then
myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener)
end
end
end
inisialisasiTTS()
local function bicaraCustom(teks)
if myTTS ~= nil then
pcall(function() myTTS.speak(teks, 0, nil, nil) end)
elseif service and service.speak then
pcall(function() service.speak(teks) end)
end
end
local function bicara(teks)
if service and service.speak then
pcall(function() service.speak(teks) end)
else
bicaraCustom(teks)
end
end
local bgmLoopPlayer, heliLoopPlayer, medanPerangLoopPlayer, tankLoopPlayer, nwLoopPlayer = nil, nil, nil, nil, nil
local radarPlayer, arenaClickSfxPlayer, tembakSfxPlayer, uangPlayer, lariPlayer = nil, nil, nil, nil, nil
local poolPertarungan = {}
local poolPertarunganIdx, MAX_POOL_PERTARUNGAN = 1, 24
local suara_p_list = {"punch1.mp3", "punch2.mp3", "punch4.mp3", "punch5.mp3", "punch6.mp3"}
local suara_ah_pria_list = {"ah1.mp3", "ah2.mp3", "ah4.mp3", "ah5.mp3", "ah6.mp3"}
local suara_ah_wanita_list = {"ahp1.mp3", "ahp2.mp3", "ahp3.mp3", "ahp4.mp3"}
local waktu_tts_pukulan_terakhir = 0
local peringatan_audio_ditampilkan, isPlayerRunning = false, false
local dialog_audio_belum_terunduh_aktif = false
local ninja_expected_action, nw_meter, nw_uang, lari_position = "", 0, 0, 0
local ninja_timer_runnable, ninja_command_runnable = nil, nil
local function cekFileAudioLokal(nama_file)
local path1 = folder_audio .. nama_file
local f1 = luajava.newInstance("java.io.File", path1)
if f1.exists() and f1.length() > 0 then return path1 end
local path2 = default_audio_dir .. nama_file
local f2 = luajava.newInstance("java.io.File", path2)
if f2.exists() and f2.length() > 0 then return path2 end
return nil
end
local function dapatkanPathAudio(nama_file, abaikanDialogUnduh)
local path = cekFileAudioLokal(nama_file)
if path ~= nil then return path end
if not abaikanDialogUnduh and not peringatan_audio_ditampilkan then
peringatan_audio_ditampilkan = true
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
if tampilkanDialogAudioBelumTerunduh ~= nil then
tampilkanDialogAudioBelumTerunduh(nama_file)
else
bicara("Audio belum terunduh.")
end
end
}))
end
return nil
end
local function terapkanPitchMediaPlayer(mp, pitchVal)
if mp == nil or pitchVal == nil then return end
pcall(function()
local params = mp.getPlaybackParams()
if params == nil then
params = luajava.newInstance("android.media.PlaybackParams")
end
params.setPitch(pitchVal)
mp.setPlaybackParams(params)
end)
end
local function buatGaplessLoopPlayer(filePath, volume, isRandomStart, pitchVal)
local stopped = false
local paused = false
local curVol = volume
local curPitch = pitchVal
local players = {nil, nil}
local ready = {false, false}
local activeIdx = 1
local transitioning = false
local trackDuration = 0
local monitorRunnable = nil
local fadeRunnable = nil
local scheduleMonitor, triggerCrossfade, prepareSlot
local function hitungStartOffset(durMs)
if not isRandomStart then return 0 end
local offset
if math.random(1, 100) <= 80 then
offset = math.random(4000, 8000)
else
offset = math.random(1000, 3999)
end
if durMs ~= nil and durMs > 0 and offset >= durMs - 600 then
offset = math.max(0, math.floor(durMs * 0.35))
end
return offset
end
triggerCrossfade = function(fromIdx)
if stopped or paused or transitioning then return end
transitioning = true
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
local toIdx = (fromIdx == 1) and 2 or 1
local fromMp = players[fromIdx]
local toMp = players[toIdx]
if toMp == nil or not ready[toIdx] then
pcall(function() if toMp ~= nil then toMp.release() end end)
players[toIdx] = nil
ready[toIdx] = false
pcall(function()
prepareSlot(toIdx, true)
toMp = players[toIdx]
end)
end
if toMp == nil then
transitioning = false
return
end
pcall(function()
if curPitch ~= nil then terapkanPitchMediaPlayer(toMp, curPitch) end
toMp.setVolume(curVol * 0.65, curVol * 0.65)
toMp.start()
end)
activeIdx = toIdx
local totalSteps = 4
local stepInterval = 15
local currentStep = 0
fadeRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if stopped or paused then
transitioning = false
return
end
currentStep = currentStep + 1
if currentStep < totalSteps then
local ratio = currentStep / totalSteps
local gainIn = 0.65 + (0.35 * ratio)
local gainOut = math.max(0.0, 1.0 - ratio)
pcall(function()
if fromMp ~= nil then
fromMp.setVolume(curVol * gainOut, curVol * gainOut)
end
end)
pcall(function()
if toMp ~= nil then
toMp.setVolume(curVol * gainIn, curVol * gainIn)
end
end)
mainHandler.postDelayed(fadeRunnable, stepInterval)
else
fadeRunnable = nil
pcall(function()
if toMp ~= nil then
toMp.setVolume(curVol, curVol)
end
end)
pcall(function()
if fromMp ~= nil then
fromMp.stop()
fromMp.release()
end
end)
players[fromIdx] = nil
ready[fromIdx] = false
transitioning = false
pcall(function() prepareSlot(fromIdx, false) end)
scheduleMonitor(toIdx)
end
end
})
mainHandler.postDelayed(fadeRunnable, stepInterval)
end
prepareSlot = function(idx, isInitial)
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setAudioStreamType(3)
mp.setDataSource(filePath)
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function()
if stopped or paused then return end
if activeIdx == idx and not transitioning then
triggerCrossfade(idx)
end
end
}))
if isInitial then
mp.prepare()
local d = mp.getDuration()
if d ~= nil and d > 0 then trackDuration = d end
local off = hitungStartOffset(trackDuration)
if off > 0 then mp.seekTo(off) end
if curPitch ~= nil then terapkanPitchMediaPlayer(mp, curPitch) end
mp.setVolume(curVol, curVol)
players[idx] = mp
ready[idx] = true
else
players[idx] = mp
ready[idx] = false
mp.setVolume(0, 0)
mp.setOnPreparedListener(luajava.createProxy("android.media.MediaPlayer$OnPreparedListener", {
onPrepared = function(prepMp)
if stopped then
pcall(function() prepMp.release() end)
return
end
pcall(function()
local d = prepMp.getDuration()
if d ~= nil and d > 0 then trackDuration = d end
local off = hitungStartOffset(trackDuration)
if off > 0 then
local seekDone = false
prepMp.setOnSeekCompleteListener(luajava.createProxy("android.media.MediaPlayer$OnSeekCompleteListener", {
onSeekComplete = function()
if not seekDone then
seekDone = true
ready[idx] = true
end
end
}))
prepMp.seekTo(off)
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
if not seekDone and not stopped then
seekDone = true
ready[idx] = true
end
end
}), 80)
else
ready[idx] = true
end
end)
end
}))
mp.prepareAsync()
end
end
scheduleMonitor = function(idx)
if stopped or paused then return end
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
monitorRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if stopped or paused or transitioning or activeIdx ~= idx then return end
local curMp = players[idx]
if curMp == nil then return end
local dur = trackDuration
local pos = 0
local okRead = pcall(function()
local d = curMp.getDuration()
if d ~= nil and d > 0 then dur = d end
pos = curMp.getCurrentPosition()
end)
if not okRead or dur <= 0 then return end
local remaining = dur - pos
if remaining <= 75 then
triggerCrossfade(idx)
elseif remaining > 500 then
mainHandler.postDelayed(monitorRunnable, remaining - 300)
else
mainHandler.postDelayed(monitorRunnable, 15)
end
end
})
mainHandler.postDelayed(monitorRunnable, 20)
end
local ok = pcall(function()
prepareSlot(1, true)
activeIdx = 1
players[1].start()
prepareSlot(2, false)
scheduleMonitor(1)
end)
if not ok then
for i = 1, 2 do
pcall(function() if players[i] ~= nil then players[i].release() end end)
players[i] = nil
ready[i] = false
end
pcall(function()
local fb = luajava.newInstance("android.media.MediaPlayer")
fb.setAudioStreamType(3)
fb.setDataSource(filePath)
fb.setLooping(true)
if curPitch ~= nil then terapkanPitchMediaPlayer(fb, curPitch) end
fb.setVolume(curVol, curVol)
fb.prepare()
local d = fb.getDuration()
local off = hitungStartOffset(d)
if off > 0 then fb.seekTo(off) end
fb.start()
players[1] = fb
ready[1] = true
activeIdx = 1
end)
end
return {
setVolume = function(v)
curVol = v
if not transitioning then
pcall(function()
if players[activeIdx] ~= nil then
players[activeIdx].setVolume(v, v)
end
end)
end
end,
setPitch = function(p)
curPitch = p
pcall(function()
if players[activeIdx] ~= nil then
terapkanPitchMediaPlayer(players[activeIdx], p)
end
end)
end,
pause = function()
if stopped or paused then return end
paused = true
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
pcall(function()
if players[activeIdx] ~= nil and players[activeIdx].isPlaying() then
players[activeIdx].pause()
end
end)
end,
resume = function()
if stopped or not paused then return end
paused = false
pcall(function()
if players[activeIdx] ~= nil then
if curPitch ~= nil then terapkanPitchMediaPlayer(players[activeIdx], curPitch) end
players[activeIdx].setVolume(curVol, curVol)
players[activeIdx].start()
end
end)
scheduleMonitor(activeIdx)
end,
isPaused = function()
return paused
end,
seekTo = function(ms)
pcall(function()
local cur = players[activeIdx]
if cur ~= nil then cur.seekTo(ms) end
end)
end,
stop = function()
stopped = true
paused = false
if monitorRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(monitorRunnable) end)
monitorRunnable = nil
end
if fadeRunnable ~= nil then
pcall(function() mainHandler.removeCallbacks(fadeRunnable) end)
fadeRunnable = nil
end
for i = 1, 2 do
pcall(function()
if players[i] ~= nil then
players[i].stop()
players[i].release()
end
end)
players[i] = nil
ready[i] = false
end
end
}
end
local function mainkanBGM(nama_file)
if bgmLoopPlayer ~= nil then
bgmLoopPlayer.stop()
bgmLoopPlayer = nil
end
if not set_bgm then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
bgmLoopPlayer = buatGaplessLoopPlayer(path, volMusik)
end
local function hentikanBGM()
if bgmLoopPlayer ~= nil then
bgmLoopPlayer.stop()
bgmLoopPlayer = nil
end
end
local function mainkanSuaraTembak(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
if tembakSfxPlayer ~= nil then
pcall(function() tembakSfxPlayer.stop() tembakSfxPlayer.release() end)
tembakSfxPlayer = nil
end
pcall(function()
tembakSfxPlayer = luajava.newInstance("android.media.MediaPlayer")
tembakSfxPlayer.setDataSource(path)
tembakSfxPlayer.setVolume(volEfek, volEfek)
tembakSfxPlayer.prepare()
tembakSfxPlayer.start()
tembakSfxPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
if tembakSfxPlayer == m then tembakSfxPlayer = nil end
end
}))
end)
end
local function mainkanEfek(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
if in_arena then
if nama_file == "dapat uang.ogg" then
if uangPlayer ~= nil then
pcall(function() uangPlayer.stop() uangPlayer.release() end)
uangPlayer = nil
end
pcall(function()
uangPlayer = luajava.newInstance("android.media.MediaPlayer")
uangPlayer.setDataSource(path)
uangPlayer.setVolume(volEfek, volEfek)
uangPlayer.prepare()
uangPlayer.start()
uangPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
if uangPlayer == m then uangPlayer = nil end
end
}))
end)
else
if arenaClickSfxPlayer ~= nil then
pcall(function() arenaClickSfxPlayer.stop() arenaClickSfxPlayer.release() end)
arenaClickSfxPlayer = nil
end
pcall(function()
arenaClickSfxPlayer = luajava.newInstance("android.media.MediaPlayer")
arenaClickSfxPlayer.setDataSource(path)
arenaClickSfxPlayer.setVolume(volEfek, volEfek)
arenaClickSfxPlayer.prepare()
arenaClickSfxPlayer.start()
arenaClickSfxPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
if arenaClickSfxPlayer == m then arenaClickSfxPlayer = nil end
end
}))
end)
end
return
end
pcall(function()
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setDataSource(path)
mp.setVolume(volEfek, volEfek)
mp.prepare()
mp.start()
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m) m.release() end
}))
end)
end
local function mainkanEfekPertempuran(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
pcall(function()
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setDataSource(path)
mp.setVolume(volEfek, volEfek)
mp.prepare()
mp.start()
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m) m.release() end
}))
end)
end
local function mainkanEfekPoolPertarungan(nama_file)
if not set_sfx then return end
local path = dapatkanPathAudio(nama_file)
if path == nil then return end
pcall(function()
local oldMp = poolPertarungan[poolPertarunganIdx]
if oldMp ~= nil then
pcall(function() oldMp.stop() oldMp.release() end)
end
local mp = luajava.newInstance("android.media.MediaPlayer")
mp.setDataSource(path)
mp.setVolume(volEfek, volEfek)
mp.prepare()
mp.start()
poolPertarungan[poolPertarunganIdx] = mp
poolPertarunganIdx = (poolPertarunganIdx % MAX_POOL_PERTARUNGAN) + 1
mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
pcall(function() m.release() end)
for k, v in pairs(poolPertarungan) do
if v == m then poolPertarungan[k] = nil end
end
end
}))
end)
end
local function mainkanSuaraPukulanAcak(isWanita)
local f_punch = suara_p_list[math.random(1, #suara_p_list)]
local f_ah
if isWanita then
f_ah = suara_ah_wanita_list[math.random(1, #suara_ah_wanita_list)]
else
f_ah = suara_ah_pria_list[math.random(1, #suara_ah_pria_list)]
end
mainkanEfekPoolPertarungan(f_punch)
mainkanEfekPoolPertarungan(f_ah)
end
local function mainkanSuaraLariPemain()
if not set_sfx or isPlayerRunning then return end
local path = dapatkanPathAudio("running.mp3")
if path == nil then return end
pcall(function()
if lariPlayer == nil then
lariPlayer = luajava.newInstance("android.media.MediaPlayer")
lariPlayer.setDataSource(path)
lariPlayer.setVolume(1.0, 1.0)
lariPlayer.prepare()
lariPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function()
lari_position = 0
isPlayerRunning = false
end
}))
end
lariPlayer.seekTo(lari_position)
lariPlayer.start()
isPlayerRunning = true
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
if isPlayerRunning and lariPlayer ~= nil then
pcall(function()
lariPlayer.pause()
lari_position = lariPlayer.getCurrentPosition()
end)
isPlayerRunning = false
end
end
}), math.random(2000, 6000))
end)
end
extState.perbaruiAkustikKabin = function(sedangBergerak)
if not set_sfx or not (in_tank or in_helicopter) then return end
local targetVol = volEfek
local targetPitch = 1.0
if in_tank then
targetVol = sedangBergerak and math.min(1.0, volEfek * 1.05) or (volEfek * 0.85)
targetPitch = sedangBergerak and 0.92 or 0.80
if tankLoopPlayer ~= nil then
tankLoopPlayer.setVolume(sedangBergerak and math.min(0.45, volEfek * 0.5) or math.min(0.28, volEfek * 0.3))
tankLoopPlayer.setPitch(sedangBergerak and 0.98 or 0.84)
end
elseif in_helicopter then
targetVol = sedangBergerak and math.min(1.0, volEfek * 1.0) or (volEfek * 0.82)
targetPitch = sedangBergerak and 1.22 or 1.10
if heliLoopPlayer ~= nil then
heliLoopPlayer.setVolume(sedangBergerak and (volEfek * 0.58) or (volEfek * 0.40))
heliLoopPlayer.setPitch(sedangBergerak and 1.04 or 0.92)
end
end
if extState.kabinPlayer ~= nil then
extState.kabinPlayer.setPitch(targetPitch)
extState.kabinPlayer.setVolume(targetVol)
if extState.kabinPlayer.isPaused() then
extState.kabinPlayer.resume()
end
extState.kabinPaused = false
else
local path = dapatkanPathAudio("Kabin.mp3")
if path ~= nil then
extState.kabinPlayer = buatGaplessLoopPlayer(path, targetVol, false, targetPitch)
extState.kabinPaused = false
end
end
end
extState.mulaiAtauLanjutSuaraKabin = function()
extState.perbaruiAkustikKabin(true)
end
extState.jedaSuaraKabin = function()
if in_tank or in_helicopter then
extState.perbaruiAkustikKabin(false)
elseif extState.kabinPlayer ~= nil then
extState.kabinPlayer.pause()
extState.kabinPaused = true
end
end
extState.hentikanSuaraKabin = function()
if extState.kabinPlayer ~= nil then
extState.kabinPlayer.stop()
extState.kabinPlayer = nil
end
extState.kabinPaused = false
end
local function mainkanSuaraTank()
if not set_sfx then return end
if tankLoopPlayer == nil then
local path = dapatkanPathAudio("Tank.ogg")
if path ~= nil then
tankLoopPlayer = buatGaplessLoopPlayer(path, math.min(0.28, volEfek * 0.3), false, 0.84)
end
end
extState.perbaruiAkustikKabin(false)
end
local function hentikanSuaraTank()
if tankLoopPlayer ~= nil then
tankLoopPlayer.stop()
tankLoopPlayer = nil
end
if not in_helicopter then
extState.hentikanSuaraKabin()
end
end
local function playHeli(custom_vol)
if not set_sfx then return end
local v = custom_vol or volEfek
local p = in_helicopter and 0.92 or 1.0
if heliLoopPlayer ~= nil then
heliLoopPlayer.setPitch(p)
heliLoopPlayer.setVolume(in_helicopter and (v * 0.40) or v)
else
local path = dapatkanPathAudio("Helikopter.mp3")
if path ~= nil then
heliLoopPlayer = buatGaplessLoopPlayer(path, in_helicopter and (v * 0.40) or v, false, p)
end
end
if in_helicopter then
extState.perbaruiAkustikKabin(false)
end
end
local function stopHeli()
if heliLoopPlayer ~= nil then
heliLoopPlayer.stop()
heliLoopPlayer = nil
end
if not in_tank then
extState.hentikanSuaraKabin()
end
end
local function playRadar()
if not set_sfx then return end
if radarPlayer ~= nil then
pcall(function() radarPlayer.stop() radarPlayer.release() end)
radarPlayer = nil
end
local path = dapatkanPathAudio("radar.mp3")
if path == nil then return end
pcall(function()
radarPlayer = luajava.newInstance("android.media.MediaPlayer")
radarPlayer.setDataSource(path)
radarPlayer.setVolume(volEfek, volEfek)
radarPlayer.prepare()
radarPlayer.start()
radarPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
m.release()
radarPlayer = nil
end
}))
end)
end
local function stopRadar()
if radarPlayer ~= nil then
pcall(function() radarPlayer.stop() radarPlayer.release() end)
radarPlayer = nil
end
end
local function playMedanPerang()
if not set_sfx or not set_medan_perang or medanPerangLoopPlayer ~= nil then return end
local path = dapatkanPathAudio("perang.mp3")
if path ~= nil then
medanPerangLoopPlayer = buatGaplessLoopPlayer(path, volEfek)
end
end
local function stopMedanPerang()
if medanPerangLoopPlayer ~= nil then
medanPerangLoopPlayer.stop()
medanPerangLoopPlayer = nil
end
end
local function hentikanAutoGerak()
auto_gerak_aktif = false
if auto_gerak_runnable ~= nil then
mainHandler.removeCallbacks(auto_gerak_runnable)
auto_gerak_runnable = nil
end
extState.jedaSuaraKabin()
end
local function hentikanSemuaSuaraArena()
hentikanAutoGerak()
extState.hentikanSuaraKabin()
stopHeli()
stopMedanPerang()
hentikanSuaraTank()
stopRadar()
if autoShootRunnable ~= nil then
mainHandler.removeCallbacks(autoShootRunnable)
end
if tembakSfxPlayer ~= nil then
pcall(function() tembakSfxPlayer.stop() tembakSfxPlayer.release() end)
tembakSfxPlayer = nil
end
if arenaClickSfxPlayer ~= nil then
pcall(function() arenaClickSfxPlayer.stop() arenaClickSfxPlayer.release() end)
arenaClickSfxPlayer = nil
end
if uangPlayer ~= nil then
pcall(function() uangPlayer.stop() uangPlayer.release() end)
uangPlayer = nil
end
if lariPlayer ~= nil then
pcall(function() lariPlayer.stop() lariPlayer.release() end)
lariPlayer = nil
end
for k, mp in pairs(poolPertarungan) do
pcall(function() if mp ~= nil then mp.stop() mp.release() end end)
poolPertarungan[k] = nil
end
poolPertarunganIdx = 1
lari_position, isPlayerRunning = 0, false
end
local function getar(ms)
if not set_getar then return end
local vibrator = ctx.getSystemService(Context.VIBRATOR_SERVICE)
if vibrator then vibrator.vibrate(ms) end
end
local function getarPanjang()
getar(1200)
end
local function putarBGMArena()
if set_lagu_copyright then
mainkanBGM("The Reason (256kbps).mp3")
else
local bgmArena = {
"Free Hybrid Noir Music Justify the Lie Royalty Free (320kbps).mp3",
"Ultra by Savfk [CC-BY royalty free music - intense epic sci-fi] (320kbps).mp3",
"background3.nzr.mp3"
}
mainkanBGM(bgmArena[math.random(1, #bgmArena)])
end
end
local function pulihkanBGMSetelahLogistik()
if in_arena then
putarBGMArena()
elseif in_arena_pertempuran then
mainkanBGM("Battle Of The Beast.mp3")
elseif in_misi then
mainkanBGM("Signal to Noise (320kbps).mp3")
else
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
end
local dialogStack = {}
local function tampilkanDialog(dialog)
if service then dialog.getWindow().setType(2032) end
dialog.show()
table.insert(dialogStack, dialog)
return dialog
end
local function tutupDialog(dialog)
if dialog ~= nil then
pcall(function() dialog.dismiss() end)
end
end
local function tutupSemuaDialog()
for _, d in ipairs(dialogStack) do
tutupDialog(d)
end
dialogStack = {}
end
local function bersihkanSemuaResource()
tutupSemuaDialog()
hentikanBGM()
hentikanSemuaSuaraArena()
if _G.hentikanSemuaNaruto ~= nil then pcall(function() _G.hentikanSemuaNaruto() end) end
if auto_gerak_runnable ~= nil then mainHandler.removeCallbacks(auto_gerak_runnable) end
if autoShootMisiRunnable ~= nil then mainHandler.removeCallbacks(autoShootMisiRunnable) end
if autoShootRunnable ~= nil then mainHandler.removeCallbacks(autoShootRunnable) end
if randomBattleRunnable ~= nil then mainHandler.removeCallbacks(randomBattleRunnable) end
if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
if nwLoopPlayer ~= nil then nwLoopPlayer.stop() nwLoopPlayer = nil end
if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
in_arena_pertempuran = false
extState.in_turnamen = false
extState.updateUIArena = nil
updateUIArenaPertarungan = nil
end
local function keluarDariGame()
bersihkanSemuaResource()
if activity then pcall(function() activity.finish() end) end
end
local function restartAplikasi()
bersihkanSemuaResource()
pcall(function()
local intent = ctx.getPackageManager().getLaunchIntentForPackage(ctx.getPackageName())
intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
ctx.startActivity(intent)
if activity then activity.finish() end
end)
end
local function buatTombol(teks, aksi, soundOverride)
local btn = luajava.newInstance("android.widget.Button", ctx)
btn.setAllCaps(false)
btn.setText(teks)
btn.setTextSize(16)
btn.setPadding(28, 25, 28, 25)
btn.setFocusable(true)
btn.setClickable(true)
pcall(function()
local lp = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
lp.setMargins(0, 5, 0, 5)
btn.setLayoutParams(lp)
end)
btn.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function(v)
if soundOverride == "NONE" then
elseif soundOverride then
mainkanEfek(soundOverride)
elseif in_arena_pertempuran then
if teks ~= "Pukul" then
mainkanEfek("Tombolgame.rnz.mp3")
end
elseif teks ~= "Tembak" and teks ~= "Pukul" and teks ~= "Utara" and teks ~= "Selatan" and teks ~= "Timur" and teks ~= "Barat" then
mainkanEfek("tombol.nzr.mp3")
end
aksi(v)
end
}))
return btn
end
local function buatTeks(teks)
local tv = luajava.newInstance("android.widget.TextView", ctx)
tv.setText(teks)
tv.setTextSize(16)
tv.setPadding(14, 10, 14, 10)
pcall(function()
local lp = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
tv.setLayoutParams(lp)
end)
return tv
end
local function simpanData()
local editor = pref.edit()
editor.putString("nama", player.nama)
editor.putString("email", player.email)
editor.putString("sandi", player.sandi)
editor.putString("gender", player.gender)
editor.putInt("hp", player.hp)
editor.putInt("uang", math.floor(player.uang))
editor.putInt("total_kill", player.total_kill)
local temp_mati = {}
for k, v in pairs(riwayat_mati) do
table.insert(temp_mati, k .. "=" .. v)
end
editor.putString("riwayat_mati", table.concat(temp_mati, ","))
editor.putInt("bom", koper.bom)
editor.putInt("darah", koper.darah)
editor.putInt("armor", koper.armor)
editor.putString("senjata_dipakai", senjata_dipakai)
if #koper.senjata > 0 then
editor.putString("senjata_list", table.concat(koper.senjata, ","))
else
editor.putString("senjata_list", "Pistol Pemula")
end
editor.putBoolean("set_getar", set_getar)
editor.putBoolean("set_sfx", set_sfx)
editor.putBoolean("set_bgm", set_bgm)
editor.putBoolean("set_medan_perang", set_medan_perang)
editor.putBoolean("set_lagu_copyright", set_lagu_copyright)
editor.putFloat("volMusik", volMusik)
editor.putFloat("volEfek", volEfek)
editor.putLong("waktu_klaim_harian", waktu_klaim_harian)
editor.putInt("chapter_sekarang", chapter_sekarang)
editor.putString("tts_engine", tts_engine)
editor.putString("tts_voice", tts_voice)
editor.putFloat("tts_speed", tts_speed)
editor.putFloat("tts_pitch", tts_pitch)
editor.commit()
end
local function muatData()
player.nama = pref.getString("nama", "")
player.email = pref.getString("email", "")
player.sandi = pref.getString("sandi", "")
player.gender = pref.getString("gender", "Pria")
player.hp = pref.getInt("hp", 100)
player.uang = pref.getInt("uang", 200000)
player.total_kill = pref.getInt("total_kill", 0)
local riwayat_str = pref.getString("riwayat_mati", "")
riwayat_mati = {}
if riwayat_str ~= "" then
for k, v in string.gmatch(riwayat_str, "([^,]+)=([^,]+)") do
riwayat_mati[k] = tonumber(v)
end
end
koper.bom = pref.getInt("bom", 0)
koper.darah = pref.getInt("darah", 0)
koper.armor = pref.getInt("armor", 0)
senjata_dipakai = pref.getString("senjata_dipakai", "Pistol Pemula")
local saved_senjata = pref.getString("senjata_list", "Pistol Pemula")
koper.senjata = splitString(saved_senjata, ",")
waktu_klaim_harian = pref.getLong("waktu_klaim_harian", 0)
chapter_sekarang = pref.getInt("chapter_sekarang", 1)
tts_engine = pref.getString("tts_engine", "")
tts_voice = pref.getString("tts_voice", "")
tts_speed = pref.getFloat("tts_speed", 1.0)
tts_pitch = pref.getFloat("tts_pitch", 1.0)
set_lagu_copyright = pref.getBoolean("set_lagu_copyright", false)
set_medan_perang = pref.getBoolean("set_medan_perang", true)
waktu_cadangan_terakhir = pref.getString("waktu_cadangan_terakhir", "")
local new_senjata = {}
for _, w in ipairs(koper.senjata) do
if w ~= "Killer Magnum" then
table.insert(new_senjata, w)
end
end
koper.senjata = new_senjata
if senjata_dipakai == "Killer Magnum" then
senjata_dipakai = "Pistol Pemula"
end
simpanData()
end
local function catatKematian(nama_musuh)
local nama_bersih = string.gsub(nama_musuh, " %d+$", "")
if not riwayat_mati[nama_bersih] then
riwayat_mati[nama_bersih] = 0
end
riwayat_mati[nama_bersih] = riwayat_mati[nama_bersih] + 1
simpanData()
end
local function dapatkanInfoWaktuCadangan()
if waktu_cadangan_terakhir ~= "" then
return waktu_cadangan_terakhir
end
local f_cek = luajava.newInstance("java.io.File", file_backup)
if f_cek.exists() then
local last_mod = math.floor(f_cek.lastModified() / 1000)
if last_mod > 0 then
return formatWaktuIndonesia(last_mod)
end
end
return "Belum pernah dicadangkan"
end
local function dapatkanFileSuaraSenjataPemain()
if in_tank then
return "roket.mp3"
elseif in_helicopter then
return "senjatamusuh2.nzr.mp3"
elseif senjata_dipakai == "Bazooka" then
return "Bazook.mp3"
elseif senjata_dipakai == "Killer 7 Magnum" then
return "killer 7 Magnum.mp3"
elseif senjata_dipakai == "Sniper Rifle" or senjata_dipakai == "Sniper" then
return "sniper rifle sound effect.mp3"
elseif senjata_dipakai == "AK-47" then
return "AK 47.mp3"
else
return "senjatasaya4.nzr.mp3"
end
end
local function hitungDamagePemain(target_max_hp)
local damageKita = 10
local isCrit = false
if in_helicopter then
damageKita = 4
if math.random(1, 100) <= 2 then
damageKita = damageKita * 3
isCrit = true
end
elseif in_tank then
damageKita = math.random(math.floor(target_max_hp * 0.07), math.floor(target_max_hp * 0.12))
elseif senjata_dipakai == "Bazooka" then
damageKita = 99999
elseif senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then
damageKita = math.random(math.floor(target_max_hp * 0.10), math.floor(target_max_hp * 0.15))
elseif senjata_dipakai == "Killer 7 Magnum" then
damageKita = math.random(math.floor(target_max_hp * 0.20), math.floor(target_max_hp * 0.25))
if math.random(1, 100) <= 15 then
damageKita = damageKita * 3
isCrit = true
end
elseif senjata_dipakai == "Pistol Pemula" or string.find(senjata_dipakai, "Pistol") then
damageKita = math.random(10, 25)
else
local ds = data_senjata[senjata_dipakai]
if ds then
damageKita = math.random(ds.min, ds.max)
end
end
if damageKita < 1 then damageKita = 1 end
return damageKita, isCrit
end
local function hitungArahDanTepi2D(px, py, tx, ty)
local dx = tx - px
local dy = ty - py
local jarak = math.max(10, math.floor(math.sqrt(dx * dx + dy * dy)))
local arah_utama, arah_tepi = "Utara", ""
if math.abs(dx) >= math.abs(dy) then
arah_utama = (dx >= 0) and "Timur" or "Barat"
if dy >= 12 then
arah_tepi = "Utara"
elseif dy <= -12 then
arah_tepi = "Selatan"
end
else
arah_utama = (dy >= 0) and "Utara" or "Selatan"
if dx >= 12 then
arah_tepi = "Timur"
elseif dx <= -12 then
arah_tepi = "Barat"
end
end
return jarak, arah_utama, arah_tepi
end
local function sinkronPosisiMusuhArena()
for _, m in ipairs(musuh_list) do
if m.hp > 0 then
local j, a, t = hitungArahDanTepi2D(extState.pos_x, extState.pos_y, m.x, m.y)
m.jarak = j
m.arah = a
m.tepi = t
end
end
end
extState.resetPeta = function(batas_wilayah)
extState.pos_x = 0
extState.pos_y = 0
extState.batas_peta = batas_wilayah or 1800
extState.reruntuhan = {}
local batas_ruin = math.max(200, extState.batas_peta - 150)
local digunakan = {["0,0"] = true}
for i = 1, 28 do
local rx = math.random(-math.floor(batas_ruin / 10), math.floor(batas_ruin / 10)) * 10
local ry = math.random(-math.floor(batas_ruin / 10), math.floor(batas_ruin / 10)) * 10
local kunci = rx .. "," .. ry
if not digunakan[kunci] then
digunakan[kunci] = true
table.insert(extState.reruntuhan, {x = rx, y = ry})
end
end
end
extState.cekLangkahPeta = function(arah_tujuan)
local nx, ny = extState.pos_x, extState.pos_y
if arah_tujuan == "Utara" then
ny = ny + 10
elseif arah_tujuan == "Selatan" then
ny = ny - 10
elseif arah_tujuan == "Timur" then
nx = nx + 10
elseif arah_tujuan == "Barat" then
nx = nx - 10
end
if nx > extState.batas_peta or nx < -extState.batas_peta or ny > extState.batas_peta or ny < -extState.batas_peta then
return false, "mentok"
end
for _, r in ipairs(extState.reruntuhan) do
if r.x == nx and r.y == ny then
return false, "reruntuhan"
end
end
extState.pos_x = nx
extState.pos_y = ny
return true, "aman"
end
extState.bukaSinyal = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("SINYAL PERTEMPURAN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
local nama_kita = (player.nama ~= nil and player.nama ~= "") and player.nama or "Kamu"
local teksKillKita = buatTeks("Kamu (" .. nama_kita .. "): " .. extState.session_kill_kita .. " kali membunuh")
teksKillKita.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(teksKillKita)
local subMusuh = buatTeks("\nDaftar Kill Musuh:")
subMusuh.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(subMusuh)
local daftar_tts = {}
for _, m in ipairs(musuh_list) do
local k_musuh = m.kills or 0
layout.addView(buatTeks(m.nama .. ": " .. k_musuh .. " kali membunuh"))
table.insert(daftar_tts, m.nama .. " membunuh " .. k_musuh .. " kali")
end
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialog = AlertDialog.Builder(ctx).setView(scroll).create()
layout.addView(buatTombol("Tutup", function() dialog.dismiss() end))
tampilkanDialog(dialog)
bicaraCustom("Sinyal. Kamu membunuh " .. extState.session_kill_kita .. " kali. " .. table.concat(daftar_tts, ". ") .. ".")
end
extState.toggleKunciRadarTekanLama = function()
if target_terkunci ~= nil then
local nama_lepas = target_terkunci.nama
target_terkunci = nil
mainHandler.removeCallbacks(autoShootRunnable)
getar(80)
bicaraCustom("Kunci pada " .. nama_lepas .. " dilepaskan.")
return
end
local max_jarak = 60
if not in_arena_pertempuran then
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
end
local kandidat = nil
local jarak_terdekat = 999999
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then
local skor_jarak = musuh.jarak - ((musuh.arah == arah_terakhir or musuh.tepi == arah_terakhir) and 5 or 0)
if skor_jarak < jarak_terdekat then
jarak_terdekat = skor_jarak
kandidat = musuh
end
end
end
if kandidat ~= nil then
target_terkunci = kandidat
getar(100)
bicaraCustom(kandidat.nama .. " terkunci. Bersiap!")
mainHandler.removeCallbacks(autoShootRunnable)
local jeda_awal = in_arena_pertempuran and math.random(700, 900) or 1500
mainHandler.postDelayed(autoShootRunnable, jeda_awal)
else
bicaraCustom("Tidak ada musuh di jangkauan radar untuk dikunci.")
end
end
local function mulaiAutoGerak(arah, mode)
auto_gerak_aktif = true
arah_terakhir = arah
local tick_speed = 400
if in_tank then
tick_speed = 300
elseif in_helicopter then
tick_speed = 500
end
if auto_gerak_runnable ~= nil then
mainHandler.removeCallbacks(auto_gerak_runnable)
end
local ada_musuh_awal, terhalang_awal = false, false
if mode == "arena" or mode == "arena_pertempuran" then
ada_musuh_awal, terhalang_awal = gerakKeArah(arah_terakhir, true)
else
ada_musuh_awal, terhalang_awal = gerakMisi(arah_terakhir, true)
end
if terhalang_awal or ada_musuh_awal then
hentikanAutoGerak()
return
end
extState.mulaiAtauLanjutSuaraKabin()
auto_gerak_runnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if not auto_gerak_aktif or not (in_tank or in_helicopter) then
extState.jedaSuaraKabin()
return
end
local ada_musuh, terhalang = false, false
if mode == "arena" or mode == "arena_pertempuran" then
ada_musuh, terhalang = gerakKeArah(arah_terakhir, true)
else
ada_musuh, terhalang = gerakMisi(arah_terakhir, true)
end
if ada_musuh or terhalang then
hentikanAutoGerak()
else
extState.mulaiAtauLanjutSuaraKabin()
mainHandler.postDelayed(auto_gerak_runnable, tick_speed)
end
end
})
mainHandler.postDelayed(auto_gerak_runnable, tick_speed)
end
local function prosesMusuhMati(musuh, hadiah)
musuh.hp = 0
player.uang = player.uang + hadiah
player.total_kill = player.total_kill + 1
extState.session_kill_kita = extState.session_kill_kita + 1
simpanData()
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
musuh.hp = musuh.max_hp
musuh.armor_hp = 100
musuh.armor = (math.random(1, 2) == 1)
musuh.x = math.max(-extState.batas_peta + 60, math.min(extState.batas_peta - 60, extState.pos_x + math.random(-550, 550)))
musuh.y = math.max(-extState.batas_peta + 60, math.min(extState.batas_peta - 60, extState.pos_y + math.random(-550, 550)))
sinkronPosisiMusuhArena()
end
}), 60000)
end
autoShootRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if target_terkunci ~= nil and target_terkunci.hp > 0 and player.hp > 0 and (in_arena or in_arena_pertempuran) then
if in_arena_pertempuran then
getar(30)
mainkanSuaraPukulanAcak(player.gender == "Wanita")
player.hp = player.hp - 1
if player.hp < 0 then player.hp = 0 end
if updateUIArenaPertarungan then updateUIArenaPertarungan() end
local now = System.currentTimeMillis()
if now - waktu_tts_pukulan_terakhir >= 2500 then
bicaraCustom(target_terkunci.nama .. " memukul! Darah sisa " .. player.hp)
waktu_tts_pukulan_terakhir = now
end
else
getar(300)
local file_kena = (player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3"
if target_terkunci.senjata == "Bom" then
if math.random(1, 4) == 1 then
mainkanEfekPertempuran("bom.nzr.mp3")
bicaraCustom(target_terkunci.nama .. " melempar BOM!")
player.hp = 0
else
mainkanEfekPertempuran(file_kena)
if body_armor_aktif then
bicaraCustom(target_terkunci.nama .. " menembak, tapi ditahan Body Armor!")
else
player.hp = player.hp - math.random(target_terkunci.d_min, target_terkunci.d_max)
if player.hp < 0 then player.hp = 0 end
bicaraCustom(target_terkunci.nama .. " menembak! Darah sisa " .. player.hp)
end
end
else
mainkanEfekPertempuran(file_kena)
if body_armor_aktif then
bicaraCustom("Tembakan " .. target_terkunci.nama .. " ditahan Body Armor!")
else
player.hp = player.hp - math.random(target_terkunci.d_min, target_terkunci.d_max)
if player.hp < 0 then player.hp = 0 end
bicaraCustom(target_terkunci.nama .. " menembak! Darah sisa " .. player.hp)
end
end
if extState.updateUIArena then extState.updateUIArena() end
simpanData()
end
if player.hp <= 0 then
target_terkunci.kills = (target_terkunci.kills or 0) + 1
catatKematian(target_terkunci.nama)
getarPanjang()
local file_mati
if in_arena_pertempuran then
file_mati = (player.gender == "Wanita") and "mati perempuan01.mp3" or "mati07.mp3"
else
file_mati = (player.gender == "Wanita") and "mati perempuan.mp3" or "KO.nzr.mp3"
end
mainkanEfek(file_mati)
bicaraCustom("Kamu dibunuh oleh " .. target_terkunci.nama .. ".")
in_arena = false
extState.in_turnamen = false
in_arena_pertempuran = false
extState.updateUIArena = nil
updateUIArenaPertarungan = nil
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
hentikanSemuaSuaraArena()
pref.edit().putLong("waktu_mati", os.time()).commit()
player.hp = 100
simpanData()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
else
local jeda_serang = in_arena_pertempuran and math.random(700, 900) or 2500
mainHandler.postDelayed(autoShootRunnable, jeda_serang)
end
end
end
})
randomBattleRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if in_arena or in_arena_pertempuran then
for _, m in ipairs(musuh_list) do
if m.hp > 0 and math.random(1, 100) <= 45 then
m.x = math.max(-extState.batas_peta + 40, math.min(extState.batas_peta - 40, m.x + math.random(-65, 65)))
m.y = math.max(-extState.batas_peta + 40, math.min(extState.batas_peta - 40, m.y + math.random(-65, 65)))
end
end
sinkronPosisiMusuhArena()
local hidup = {}
for _, m in ipairs(musuh_list) do
if m.hp > 0 then table.insert(hidup, m) end
end
if #hidup >= 2 and math.random(1, 3) == 1 then
local p1 = hidup[math.random(1, #hidup)]
local p2 = hidup[math.random(1, #hidup)]
if p1 ~= p2 then
p2.hp = p2.hp - math.random(10, 30)
if p2.hp <= 0 then
p2.hp = 0
p1.kills = (p1.kills or 0) + 1
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function() p2.hp = p2.max_hp end
}), 60000)
end
end
end
mainHandler.postDelayed(randomBattleRunnable, 7000)
end
end
})
gerakKeArah = function(arah_tujuan, is_auto)
arah_terakhir = arah_tujuan
local bisa_jalan, alasan = extState.cekLangkahPeta(arah_tujuan)
if not bisa_jalan then
if is_auto then hentikanAutoGerak() end
getar(120)
if alasan == "mentok" then
bicaraCustom("Mentok di tepi batas wilayah " .. string.lower(arah_tujuan) .. ", coba arah lain.")
else
bicaraCustom("Ada reruntuhan di " .. string.lower(arah_tujuan) .. ", coba arah lain.")
end
return false, true
end
if not in_helicopter and not in_tank then mainkanSuaraLariPemain() end
local max_jarak = 60
if not in_arena_pertempuran then
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
end
local radarDimainkan, enemy_in_range = false, false
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 then
local prev_jarak = musuh.jarak
local j, a, t = hitungArahDanTepi2D(extState.pos_x, extState.pos_y, musuh.x, musuh.y)
musuh.jarak = j
musuh.arah = a
musuh.tepi = t
if musuh.jarak <= max_jarak then
enemy_in_range = true
if prev_jarak > max_jarak and not radarDimainkan then
local now = System.currentTimeMillis()
if now - waktu_radar_terakhir > 1500 then
bicaraCustom(musuh.nama .. " ketemu dan masuk di jangkauan radar!")
playRadar()
waktu_radar_terakhir = now
end
radarDimainkan = true
end
end
end
end
return enemy_in_range, false
end
local function bukaRadar()
local ada_musuh, max_jarak = false, 60
if not in_arena_pertempuran then
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
end
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then ada_musuh = true end
end
if not ada_musuh then
bicaraCustom("tidak ada musuh di jangkauan radar")
return
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
local lblRadar = buatTeks("RADAR")
lblRadar.setGravity(1)
lblRadar.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lblRadar)
layout.addView(buatTeks("Ketuk di bawah untuk mengunci musuh"))
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then
layout.addView(buatTombol(musuh.nama .. " - Jarak: " .. musuh.jarak .. "m", function()
target_terkunci = musuh
bicaraCustom(musuh.nama .. " terkunci. Bersiap!")
dialog.dismiss()
mainHandler.removeCallbacks(autoShootRunnable)
local jeda_awal = in_arena_pertempuran and math.random(700, 900) or 1500
mainHandler.postDelayed(autoShootRunnable, jeda_awal)
end))
end
end
layout.addView(buatTombol("Batal", function() dialog.dismiss() end))
tampilkanDialog(dialog)
end
local function bacaRadarPetaArena()
sinkronPosisiMusuhArena()
local teks = ""
local arah_cek = {"Utara", "Selatan", "Timur", "Barat"}
local ada_musuh = false
for _, arah in ipairs(arah_cek) do
for _, musuh in ipairs(musuh_list) do
if musuh.hp > 0 and musuh.arah == arah then
local info_tepi = (musuh.tepi ~= nil and musuh.tepi ~= "") and (" ke " .. musuh.tepi) or ""
teks = teks .. "Di " .. arah .. info_tepi .. " ada " .. musuh.nama .. " berjarak " .. musuh.jarak .. " meter. "
ada_musuh = true
end
end
end
if ada_musuh then
bicaraCustom(teks)
else
bicaraCustom("Peta bersih dari musuh.")
end
end
local function tampilkanDialogKematianMisi()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 30, 30, 30)
layout.addView(buatTeks("Kamu telah dibunuh. Aksi Militer Gagal."))
layout.addView(buatTombol("Coba Lagi", function()
player.hp = 100
simpanData()
tutupSemuaDialog()
mulaiAksiMiliter()
end))
layout.addView(buatTombol("Kembali", function()
player.hp = 100
body_armor_aktif = false
in_tank = false
in_helicopter = false
simpanData()
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end))
tampilkanDialog(AlertDialog.Builder(ctx).setView(layout).setCancelable(false).create())
end
local function tampilkanDialogChapterSelesai(reward)
tutupSemuaDialog()
hentikanSemuaSuaraArena()
local layoutSelesai = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutSelesai.setOrientation(1)
layoutSelesai.setPadding(30, 30, 30, 30)
local txtSelesai = buatTeks("Chapter Selesai\nKamu mendapatkan uang Rp" .. reward)
txtSelesai.setGravity(1)
txtSelesai.setTypeface(Typeface.DEFAULT_BOLD)
layoutSelesai.addView(txtSelesai)
layoutSelesai.addView(buatTombol("Salin", function()
pcall(function()
local clipboard = ctx.getSystemService(Context.CLIPBOARD_SERVICE)
local clip = ClipData.newPlainText("Reward", "Kamu mendapatkan uang Rp" .. reward)
clipboard.setPrimaryClip(clip)
bicaraCustom("Teks disalin ke papan klip.")
end)
end))
layoutSelesai.addView(buatTombol("Kembali", function()
tutupSemuaDialog()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end))
tampilkanDialog(AlertDialog.Builder(ctx).setView(layoutSelesai).setCancelable(false).create())
bicaraCustom("Aksi Militer Selesai! Kamu mendapatkan uang " .. reward .. " rupiah.")
end
autoShootMisiRunnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if in_misi and player.hp > 0 then
local max_jarak = 60
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
local diserang = false
for _, musuh in ipairs(musuh_misi_list) do
if musuh.hp > 0 and musuh.jarak <= max_jarak then
local file_kena = (player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3"
if body_armor_aktif then
getar(100)
mainkanEfekPertempuran(file_kena)
bicaraCustom(musuh.nama .. " menembak, tapi peluru ditahan Body Armor!")
else
getar(300)
mainkanEfekPertempuran(file_kena)
player.hp = player.hp - math.random(musuh.d_min, musuh.d_max)
bicaraCustom(musuh.nama .. " menyerang! Darah sisa " .. player.hp)
if player.hp <= 0 then catatKematian(musuh.nama) end
end
diserang = true
break
end
end
if diserang then
simpanData()
if player.hp <= 0 then
in_misi = false
getarPanjang()
mainkanEfek((player.gender == "Wanita") and "mati perempuan.mp3" or "KO.nzr.mp3")
bicaraCustom("Kamu kehabisan darah.")
tampilkanDialogKematianMisi()
return
end
end
mainHandler.postDelayed(autoShootMisiRunnable, math.random(1000, 3000))
end
end
})
gerakMisi = function(arah_tujuan, is_auto)
arah_terakhir = arah_tujuan
local bisa_jalan, alasan = extState.cekLangkahPeta(arah_tujuan)
if not bisa_jalan then
if is_auto then hentikanAutoGerak() end
getar(120)
if alasan == "mentok" then
bicaraCustom("Mentok! Kamu tidak bisa bergerak ke " .. string.lower(arah_tujuan) .. ", coba arah lain.")
else
bicaraCustom("Ada reruntuhan di " .. string.lower(arah_tujuan) .. ", coba arah lain.")
end
return false, true
end
if not in_helicopter and not in_tank then mainkanSuaraLariPemain() end
local max_jarak = 60
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
local lawan_arah = {Utara = "Selatan", Selatan = "Utara", Timur = "Barat", Barat = "Timur"}
local radarDimainkan, enemy_in_range = false, false
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 then
if m.arah == arah_tujuan then
m.jarak = math.max(10, m.jarak - 15)
if m.jarak <= max_jarak then
enemy_in_range = true
if m.jarak > (max_jarak - 15) and not radarDimainkan then
local now = System.currentTimeMillis()
if now - waktu_radar_terakhir > 1500 then
playRadar()
bicaraCustom("Musuh masuk di jangkauan radar!")
waktu_radar_terakhir = now
end
radarDimainkan = true
end
end
elseif m.arah == lawan_arah[arah_tujuan] then
m.jarak = m.jarak + 15
end
end
end
return enemy_in_range, false
end
local function tampilkanAksiMiliterUI()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local idx_negara = (chapter_misi_aktif - 1) % 15 + 1
local nama_negara = nama_negara_chapter[idx_negara] or "Negara Asing"
local labelJudul = buatTeks("AKSI MILITER CHAPTER " .. chapter_misi_aktif)
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
labelJudul.setTextSize(18)
layout.addView(labelJudul)
local teksStatus = luajava.newInstance("android.widget.TextView", ctx)
teksStatus.setTextSize(16)
teksStatus.setPadding(14, 10, 14, 20)
local function updateStatusUI()
local status_hp = body_armor_aktif and "[Body Armor Aktif]" or ("Darah: " .. player.hp)
teksStatus.setText("Target: " .. nama_negara .. "\nSisa Tentara: " .. sisa_musuh_misi .. "\nStatus: " .. status_hp)
end
updateStatusUI()
layout.addView(teksStatus)
layout.addView(buatTeks("Senjata Aktif: " .. senjata_dipakai))
for _, arah in ipairs({"Barat", "Timur", "Utara", "Selatan"}) do
layout.addView(buatTombol(arah, function()
if in_tank or in_helicopter then
mulaiAutoGerak(arah, "misi")
else
gerakMisi(arah, false)
end
end))
end
layout.addView(buatTombol("Tembak", function()
getar(200)
mainkanEfek(dapatkanFileSuaraSenjataPemain())
local max_jarak = 60
if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
if in_tank then max_jarak = 200 end
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 and m.jarak <= max_jarak and m.arah == arah_terakhir then
local damageKita, isCrit = hitungDamagePemain(m.max_hp)
m.hp = m.hp - damageKita
if m.hp <= 0 then
mainkanEfek("musuhmati.nzr.mp3")
if isCrit then
bicaraCustom("Kritikal mematikan! Berhasil membunuh " .. m.nama)
else
bicaraCustom("Berhasil membunuh " .. m.nama)
end
sisa_musuh_misi = sisa_musuh_misi - 1
player.total_kill = player.total_kill + 1
updateStatusUI()
if sisa_musuh_misi <= 0 then
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
local reward = hadiah_chapter_list[chapter_misi_aktif] or (chapter_misi_aktif * 1000000)
player.uang = player.uang + reward
if chapter_misi_aktif == chapter_sekarang and chapter_sekarang < 40 then
chapter_sekarang = chapter_sekarang + 1
end
simpanData()
tampilkanDialogChapterSelesai(reward)
return
end
else
mainkanEfek("musuhmenjerit.nzr.mp3")
if isCrit then
bicaraCustom("Serangan Kritikal! Sisa darah musuh " .. m.hp)
else
bicaraCustom("Kena! Sisa darah musuh " .. m.hp)
end
end
break
end
end
end))
layout.addView(buatTombol("Peta", function()
local teks = ""
local limit = 0
local ada_musuh = false
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 and limit < 3 then
teks = teks .. m.nama .. " di " .. m.arah .. " berjarak " .. m.jarak .. "m. "
ada_musuh = true
limit = limit + 1
end
end
if ada_musuh then
bicaraCustom("Radar Peta: " .. teks)
else
bicaraCustom("Peta bersih.")
end
end))
layout.addView(buatTombol("Tindakan", function()
local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutTindakan.setOrientation(1)
layoutTindakan.setPadding(24, 24, 24, 24)
local labelTindakan = buatTeks("TINDAKAN")
labelTindakan.setGravity(1)
labelTindakan.setTypeface(Typeface.DEFAULT_BOLD)
layoutTindakan.addView(labelTindakan)
local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
layoutTindakan.addView(buatTombol("Lempar Bom (Stock: " .. koper.bom .. ")", function()
if koper.bom > 0 then
koper.bom = koper.bom - 1
simpanData()
mainkanEfek("bom.nzr.mp3")
bicaraCustom("Bom dilemparkan!")
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
local hit = false
local kill_count = 0
for _, m in ipairs(musuh_misi_list) do
if m.hp > 0 and m.jarak <= 150 then
m.hp = 0
hit = true
kill_count = kill_count + 1
sisa_musuh_misi = sisa_musuh_misi - 1
end
end
if hit then
player.total_kill = player.total_kill + kill_count
mainkanEfek("musuhmati.nzr.mp3")
bicaraCustom("Bom meledak! " .. kill_count .. " tentara hancur lebur.")
updateStatusUI()
if sisa_musuh_misi <= 0 then
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
local reward = hadiah_chapter_list[chapter_misi_aktif] or (chapter_misi_aktif * 1000000)
player.uang = player.uang + reward
if chapter_misi_aktif == chapter_sekarang and chapter_sekarang < 40 then
chapter_sekarang = chapter_sekarang + 1
end
simpanData()
tampilkanDialogChapterSelesai(reward)
return
end
else
bicaraCustom("Bom meledak di area 150 meter, tapi tidak ada musuh di jangkauan.")
end
end
}), 2000)
dialogTindakan.dismiss()
else
bicaraCustom("Bom habis.")
end
end))
layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
if koper.darah > 0 then
if player.hp >= 100 then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(100, player.hp + 30)
simpanData()
updateStatusUI()
bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/100")
dialogTindakan.dismiss()
end
else
bicaraCustom("Kamu tidak memiliki Transfusi Darah.")
end
end))
layoutTindakan.addView(buatTombol("Pusat Logistik", function()
dialogTindakan.dismiss()
tampilkanPusatLogistikUI(nil)
end))
if not in_tank then
layoutTindakan.addView(buatTombol("Naik Tank", function()
in_tank = true
mainkanSuaraTank()
bicaraCustom("kamu menaiki tank")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun dari Tank", function()
in_tank = false
hentikanSuaraTank()
hentikanAutoGerak()
bicaraCustom("kamu turun dari tank")
dialogTindakan.dismiss()
end))
end
if not in_helicopter then
layoutTindakan.addView(buatTombol("Naik Helikopter", function()
in_helicopter = true
playHeli(volEfek)
bicaraCustom("kamu menaiki helikopter")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun Helikopter", function()
in_helicopter = false
playHeli(0.1)
hentikanAutoGerak()
bicaraCustom("kamu turun dari helikopter")
dialogTindakan.dismiss()
end))
end
layoutTindakan.addView(buatTombol("Rudal (Beta)", function()
bicaraCustom("Fitur rudal masih beta. Tunggu di kemudian hari.")
end))
layoutTindakan.addView(buatTombol("Ransel Taktis", function()
dialogTindakan.dismiss()
tampilkanKoper()
end))
layoutTindakan.addView(buatTombol("Mundur dari Misi", function()
local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
layKonf.setOrientation(1)
layKonf.setPadding(24, 24, 24, 24)
layKonf.addView(buatTeks("Apakah kamu ingin mundur dari misi?"))
local dKonf = AlertDialog.Builder(ctx).setView(layKonf).create()
layKonf.addView(buatTombol("Ya", function()
dKonf.dismiss()
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
dialogTindakan.dismiss()
tutupSemuaDialog()
tampilkanMenuMisi()
end))
layKonf.addView(buatTombol("Tidak", function() dKonf.dismiss() end))
tampilkanDialog(dKonf)
end))
layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end))
tampilkanDialog(dialogTindakan)
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
dialogBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
in_misi = false
body_armor_aktif = false
in_tank = false
in_helicopter = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogBaru)
end
mulaiAksiMiliter = function()
in_misi = true
arah_terakhir = "Utara"
extState.resetPeta(1600)
total_musuh_chapter = 100 + ((chapter_misi_aktif - 1) * 20)
sisa_musuh_misi = total_musuh_chapter
musuh_misi_list = {}
in_tank = false
in_helicopter = false
local idx_negara = (chapter_misi_aktif - 1) % 15 + 1
local negara = nama_negara_chapter[idx_negara] or "Negara Asing"
local arah_opsi = {"Utara", "Selatan", "Timur", "Barat"}
local base_hp = math.min(99, chapter_misi_aktif * 3)
for i = 1, total_musuh_chapter do
local is_general = (i == total_musuh_chapter)
local cur_hp = is_general and 100 or base_hp
local nama_musuh = is_general and ("Jenderal " .. negara) or ("Tentara " .. negara .. " " .. i)
table.insert(musuh_misi_list, {
nama = nama_musuh,
hp = cur_hp,
max_hp = cur_hp,
jarak = math.random(90, 950),
arah = arah_opsi[math.random(1, 4)],
d_min = 5 + chapter_misi_aktif,
d_max = 15 + chapter_misi_aktif
})
end
hentikanSemuaSuaraArena()
mainkanBGM("Signal to Noise (320kbps).mp3")
playMedanPerang()
playHeli(0.1)
bicara("Aksi Militer Chapter " .. chapter_misi_aktif .. " di negara " .. negara .. " dimulai. Habisi " .. total_musuh_chapter .. " musuh.")
mainHandler.postDelayed(autoShootMisiRunnable, 15000)
tampilkanAksiMiliterUI()
end
tampilkanMenuMisi = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("MISI")
lbl.setGravity(1)
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
local ch = math.min(40, chapter_sekarang)
local idx_negara = (ch - 1) % 15 + 1
local nama_negara = nama_negara_chapter[idx_negara] or "Negara Asing"
layout.addView(buatTombol("Chapter " .. ch .. " " .. nama_negara, function()
if pref.getBoolean("temp_armor_checked", false) and koper.armor > 0 then
koper.armor = koper.armor - 1
body_armor_aktif = true
else
body_armor_aktif = false
end
pref.edit().putBoolean("temp_armor_checked", false).commit()
simpanData()
tutupSemuaDialog()
chapter_misi_aktif = ch
mulaiAksiMiliter()
end))
local chkArmorMisi = luajava.newInstance("android.widget.Switch", ctx)
local armor_diaktifkan = pref.getBoolean("temp_armor_checked", false)
if koper.armor > 0 then
chkArmorMisi.setText("Body Armor (Stock: " .. koper.armor .. ")")
chkArmorMisi.setEnabled(true)
chkArmorMisi.setChecked(armor_diaktifkan)
else
chkArmorMisi.setText("Body Armor (Stock: 0)")
chkArmorMisi.setEnabled(false)
chkArmorMisi.setChecked(false)
armor_diaktifkan = false
end
chkArmorMisi.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
if koper.armor > 0 then
armor_diaktifkan = isChecked
pref.edit().putBoolean("temp_armor_checked", armor_diaktifkan).commit()
else
btn.setChecked(false)
end
end
}))
chkArmorMisi.setTextSize(16)
chkArmorMisi.setPadding(14, 20, 14, 20)
layout.addView(chkArmorMisi)
layout.addView(buatTombol("Kembali", function()
body_armor_aktif = false
tutupSemuaDialog()
tampilkanMenuUtama()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanArena()
in_arena = true
arah_terakhir = "Utara"
target_terkunci = nil
in_helicopter = false
in_tank = false
extState.session_kill_kita = 0
extState.resetPeta(1800)
for _, m in ipairs(musuh_list) do
m.kills = 0
m.hp = m.max_hp
m.armor_hp = 100
m.x = math.random(-650, 650)
m.y = math.random(-650, 650)
end
sinkronPosisiMusuhArena()
hentikanSemuaSuaraArena()
putarBGMArena()
playMedanPerang()
playHeli(0.1)
mainHandler.postDelayed(randomBattleRunnable, 3000)
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
if extState.in_turnamen then
local lblTurnamen = buatTeks("ARENA TURNAMEN")
lblTurnamen.setGravity(1)
lblTurnamen.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lblTurnamen)
end
local teksSenjataArena = buatTeks("Senjata Aktif: " .. senjata_dipakai)
layout.addView(teksSenjataArena)
local info_armor_awal = body_armor_aktif and " [Body Armor Aktif]" or ""
local teksDarahArena = buatTeks("Darah: " .. player.hp .. "/100" .. info_armor_awal)
teksDarahArena.setTypeface(Typeface.DEFAULT_BOLD)
teksDarahArena.setTextSize(18)
layout.addView(teksDarahArena)
extState.updateUIArena = function()
if teksSenjataArena ~= nil then
teksSenjataArena.setText("Senjata Aktif: " .. senjata_dipakai)
end
if teksDarahArena ~= nil then
local info_armor = body_armor_aktif and " [Body Armor Aktif]" or ""
teksDarahArena.setText("Darah: " .. player.hp .. "/100" .. info_armor)
end
end
layout.addView(buatTombol("Sinyal", function() extState.bukaSinyal() end))
for _, arah in ipairs({"Barat", "Timur", "Utara", "Selatan"}) do
layout.addView(buatTombol(arah, function()
if in_tank or in_helicopter then
mulaiAutoGerak(arah, "arena")
else
gerakKeArah(arah, false)
end
end))
end
layout.addView(buatTombol("Tembak", function()
getar(200)
if target_terkunci == nil then
bicaraCustom("Kunci musuh di radar terlebih dahulu.")
else
mainkanSuaraTembak(dapatkanFileSuaraSenjataPemain())
if target_terkunci.armor then
if senjata_dipakai == "Bazooka" or senjata_dipakai == "Killer 7 Magnum" or in_tank then
local armor_dmg = (senjata_dipakai == "Bazooka" or in_tank) and math.random(10, 16) or math.random(6, 10)
target_terkunci.armor_hp = target_terkunci.armor_hp - armor_dmg
if target_terkunci.armor_hp <= 0 then
target_terkunci.armor = false
target_terkunci.hp = 0
local musuh_mati = target_terkunci
target_terkunci = nil
bicaraCustom("Body armor hancur dan musuh dibunuh!")
mainkanEfek("dapat uang.ogg")
prosesMusuhMati(musuh_mati, 100000)
return
else
bicaraCustom("Serangan mengenai Body Armor musuh!")
return
end
else
bicaraCustom("Serangan ditahan oleh Body Armor " .. target_terkunci.nama .. "! Gunakan Killer 7 Magnum atau Bazooka.")
return
end
end
local damageKita, isCrit = hitungDamagePemain(target_terkunci.max_hp)
target_terkunci.hp = target_terkunci.hp - damageKita
if target_terkunci.hp <= 0 then
local musuh_mati = target_terkunci
target_terkunci = nil
if isCrit then bicaraCustom("Serangan kritikal mematikan!") end
mainkanEfek("dapat uang.ogg")
prosesMusuhMati(musuh_mati, 100000)
else
if isCrit then
bicaraCustom("Serangan Kritikal! Sisa darah musuh " .. target_terkunci.hp)
else
bicaraCustom("Kena! Sisa darah musuh " .. target_terkunci.hp)
end
end
end
end))
local btnRadarArena = buatTombol("Radar tekan lama untuk mengunci musuh", function() bukaRadar() end)
btnRadarArena.setOnLongClickListener(luajava.createProxy("android.view.View$OnLongClickListener", {
onLongClick = function(v)
extState.toggleKunciRadarTekanLama()
return true
end
}))
layout.addView(btnRadarArena)
layout.addView(buatTombol("Peta", function() bacaRadarPetaArena() end))
layout.addView(buatTombol("Tindakan", function()
local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutTindakan.setOrientation(1)
layoutTindakan.setPadding(24, 24, 24, 24)
local labelJudulTindakan = buatTeks("TINDAKAN")
labelJudulTindakan.setGravity(1)
labelJudulTindakan.setTypeface(Typeface.DEFAULT_BOLD)
layoutTindakan.addView(labelJudulTindakan)
local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
layoutTindakan.addView(buatTombol("Lempar Bom (Stock: " .. koper.bom .. ")", function()
if koper.bom > 0 then
koper.bom = koper.bom - 1
simpanData()
mainkanEfek("bom.nzr.mp3")
bicaraCustom("Bom dilemparkan!")
target_terkunci = nil
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
local kill_count = 0
for _, m in ipairs(musuh_list) do
if m.hp > 0 and m.jarak <= 150 then
kill_count = kill_count + 1
prosesMusuhMati(m, 100000)
end
end
if kill_count > 0 then
mainkanEfek("dapat uang.ogg")
local total_dapat = kill_count * 100000
bicaraCustom("Bom meledak! " .. kill_count .. " musuh hancur lebur. Dapat Rp" .. total_dapat)
else
bicaraCustom("Bom meledak, tapi tidak ada musuh di dalam jangkauan 150 meter.")
end
end
}), 2000)
dialogTindakan.dismiss()
else
bicaraCustom("Kamu tidak punya bom.")
end
end))
layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
if koper.darah > 0 then
if player.hp >= 100 then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(100, player.hp + 30)
simpanData()
if extState.updateUIArena then extState.updateUIArena() end
bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/100")
dialogTindakan.dismiss()
end
else
bicaraCustom("Kamu tidak memiliki Transfusi Darah.")
end
end))
layoutTindakan.addView(buatTombol("Pusat Logistik", function()
dialogTindakan.dismiss()
tampilkanPusatLogistikUI(nil)
end))
if not in_tank then
layoutTindakan.addView(buatTombol("Naik Tank", function()
in_tank = true
mainkanSuaraTank()
bicaraCustom("kamu menaiki tank")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun dari Tank", function()
in_tank = false
hentikanSuaraTank()
hentikanAutoGerak()
bicaraCustom("kamu turun dari tank")
dialogTindakan.dismiss()
end))
end
if not in_helicopter then
layoutTindakan.addView(buatTombol("Naik Helikopter", function()
in_helicopter = true
playHeli(volEfek)
bicaraCustom("kamu menaiki helikopter")
dialogTindakan.dismiss()
end))
else
layoutTindakan.addView(buatTombol("Turun Helikopter", function()
in_helicopter = false
playHeli(0.1)
hentikanAutoGerak()
bicaraCustom("kamu turun dari helikopter")
dialogTindakan.dismiss()
end))
end
layoutTindakan.addView(buatTombol("Rudal (Beta)", function()
bicaraCustom("Fitur rudal masih beta. Tunggu di kemudian hari.")
end))
layoutTindakan.addView(buatTombol("Ransel Taktis", function()
dialogTindakan.dismiss()
tampilkanKoper()
end))
layoutTindakan.addView(buatTombol("Mundur dari Arena", function()
local layConf = luajava.newInstance("android.widget.LinearLayout", ctx)
layConf.setOrientation(1)
layConf.setPadding(24, 24, 24, 24)
layConf.addView(buatTeks("Apakah kamu ingin mundur dari arena?"))
local dConf = AlertDialog.Builder(ctx).setView(layConf).create()
layConf.addView(buatTombol("Ya", function()
dConf.dismiss()
in_arena = false
extState.in_turnamen = false
extState.updateUIArena = nil
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
dialogTindakan.dismiss()
tampilkanMenuUtama()
end))
layConf.addView(buatTombol("Tidak", function() dConf.dismiss() end))
tampilkanDialog(dConf)
end))
layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end))
tampilkanDialog(dialogTindakan)
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogArena = AlertDialog.Builder(ctx).setView(scroll).create()
dialogArena.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
in_arena = false
extState.in_turnamen = false
extState.updateUIArena = nil
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogArena)
end
local function tampilkanArenaPertempuran()
in_arena_pertempuran = true
player.hp = 300
arah_terakhir = "Utara"
target_terkunci = nil
in_helicopter = false
in_tank = false
body_armor_aktif = false
waktu_tts_pukulan_terakhir = 0
extState.session_kill_kita = 0
extState.resetPeta(1600)
for _, m in ipairs(musuh_list) do
m.kills = 0
m.hp = m.max_hp
m.armor_hp = 100
m.x = math.random(-550, 550)
m.y = math.random(-550, 550)
end
sinkronPosisiMusuhArena()
hentikanSemuaSuaraArena()
mainkanBGM("Battle Of The Beast.mp3")
mainHandler.postDelayed(randomBattleRunnable, 3000)
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local teksDarahPertarungan = buatTeks("Darah: " .. player.hp .. "/300")
teksDarahPertarungan.setTypeface(Typeface.DEFAULT_BOLD)
teksDarahPertarungan.setTextSize(18)
layout.addView(teksDarahPertarungan)
updateUIArenaPertarungan = function()
if teksDarahPertarungan ~= nil then
teksDarahPertarungan.setText("Darah: " .. player.hp .. "/300")
end
end
layout.addView(buatTombol("Sinyal", function() extState.bukaSinyal() end, "Tombolgame.rnz.mp3"))
for _, arah in ipairs({"Barat", "Timur", "Utara", "Selatan"}) do
layout.addView(buatTombol(arah, function() gerakKeArah(arah, false) end, "Tombolgame.rnz.mp3"))
end
layout.addView(buatTombol("Pukul", function()
getar(150)
mainkanSuaraPukulanAcak(false)
if target_terkunci ~= nil and target_terkunci.hp > 0 then
target_terkunci.hp = target_terkunci.hp - 1
if target_terkunci.hp <= 0 then
local musuh_mati = target_terkunci
target_terkunci = nil
mainkanEfek("dapat uang.ogg")
bicaraCustom("Berhasil menghabisi " .. musuh_mati.nama .. " dengan pukulan! Dapat Rp50.000")
prosesMusuhMati(musuh_mati, 50000)
else
bicaraCustom("Kena! Sisa darah musuh " .. target_terkunci.hp)
end
end
end, "NONE"))
local btnRadarPertarungan = buatTombol("Radar tekan lama untuk mengunci musuh", function() bukaRadar() end, "Tombolgame.rnz.mp3")
btnRadarPertarungan.setOnLongClickListener(luajava.createProxy("android.view.View$OnLongClickListener", {
onLongClick = function(v)
extState.toggleKunciRadarTekanLama()
return true
end
}))
layout.addView(btnRadarPertarungan)
layout.addView(buatTombol("Peta", function() bacaRadarPetaArena() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tindakan", function()
local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
layoutTindakan.setOrientation(1)
layoutTindakan.setPadding(24, 24, 24, 24)
local labelJudulTindakan = buatTeks("TINDAKAN")
labelJudulTindakan.setGravity(1)
labelJudulTindakan.setTypeface(Typeface.DEFAULT_BOLD)
layoutTindakan.addView(labelJudulTindakan)
local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
if koper.darah > 0 then
if player.hp >= 300 then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(300, player.hp + 30)
if updateUIArenaPertarungan then updateUIArenaPertarungan() end
bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/300")
dialogTindakan.dismiss()
end
else
bicaraCustom("Kamu tidak memiliki Transfusi Darah.")
end
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Pusat Logistik", function()
dialogTindakan.dismiss()
tampilkanPusatLogistikUI(nil)
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Ransel Taktis", function()
dialogTindakan.dismiss()
tampilkanKoper()
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Mundur dari Arena Pertarungan", function()
local layConf = luajava.newInstance("android.widget.LinearLayout", ctx)
layConf.setOrientation(1)
layConf.setPadding(24, 24, 24, 24)
layConf.addView(buatTeks("Apakah kamu ingin mundur dari arena pertarungan?"))
local dConf = AlertDialog.Builder(ctx).setView(layConf).create()
layConf.addView(buatTombol("Ya", function()
dConf.dismiss()
in_arena_pertempuran = false
updateUIArenaPertarungan = nil
target_terkunci = nil
player.hp = 100
simpanData()
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
dialogTindakan.dismiss()
tampilkanMenuUtama()
end, "Tombolgame.rnz.mp3"))
layConf.addView(buatTombol("Tidak", function() dConf.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dConf)
end, "Tombolgame.rnz.mp3"))
layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialogTindakan)
end, "Tombolgame.rnz.mp3"))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogArena = AlertDialog.Builder(ctx).setView(scroll).create()
dialogArena.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
in_arena_pertempuran = false
updateUIArenaPertarungan = nil
target_terkunci = nil
player.hp = 100
simpanData()
hentikanSemuaSuaraArena()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogArena)
end
local function cekPenangguhanDanMasuk(fungsiMasuk)
local waktu_mati = pref.getLong("waktu_mati", 0)
local selisih = os.time() - waktu_mati
if selisih < 60 then
local sisa = 60 - selisih
bicaraCustom("Anda masih ditangguhkan.")
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local teksMundur = buatTeks("Ditangguhkan selama: " .. sisa .. " detik.")
layout.addView(teksMundur)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Tutup", function() dialog.dismiss() end))
tampilkanDialog(dialog)
local tick
tick = luajava.createProxy("java.lang.Runnable", {
run = function()
local sisa_waktu = 60 - (os.time() - waktu_mati)
if sisa_waktu > 0 then
teksMundur.setText("Ditangguhkan selama: " .. sisa_waktu .. " detik.")
mainHandler.postDelayed(tick, 1000)
else
teksMundur.setText("Penangguhan selesai. Silakan tutup dan masuk.")
bicaraCustom("Penangguhan selesai.")
end
end
})
mainHandler.postDelayed(tick, 1000)
else
fungsiMasuk()
end
end
local function stopNinjaWarriors()
in_ninja_warriors = false
if nwLoopPlayer ~= nil then
nwLoopPlayer.stop()
nwLoopPlayer = nil
end
if ninja_timer_runnable ~= nil then
mainHandler.removeCallbacks(ninja_timer_runnable)
ninja_timer_runnable = nil
end
if ninja_command_runnable ~= nil then
mainHandler.removeCallbacks(ninja_command_runnable)
ninja_command_runnable = nil
end
end
local function failNinjaWarriors()
if not in_ninja_warriors then return end
stopNinjaWarriors()
hentikanBGM()
mainkanEfek("game_over.mp3")
player.uang = player.uang + nw_uang
simpanData()
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
local tts_text = "Game over. Kamu berlari sejauh " .. nw_meter .. " meter. "
if nw_uang > 0 then
tts_text = tts_text .. "Kamu mendapatkan saldo " .. nw_uang .. " rupiah."
else
tts_text = tts_text .. "Tidak ada saldo yang didapat."
end
bicaraCustom(tts_text)
end
}), 6000)
mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
run = function()
tutupSemuaDialog()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}), 12000)
end
local function nwNextCommand()
if not in_ninja_warriors then return end
local actions = {"Kiri", "Kanan", "Atas", "Bawah"}
local commands = {"belok kiri", "belok kanan", "lompat", "dobrak"}
local r = math.random(1, 4)
ninja_expected_action = actions[r]
bicaraCustom(commands[r])
if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
ninja_timer_runnable = luajava.createProxy("java.lang.Runnable", {
run = function()
if in_ninja_warriors then failNinjaWarriors() end
end
})
mainHandler.postDelayed(ninja_timer_runnable, 10000)
end
local function prosesUsapan(arah)
if not in_ninja_warriors or ninja_expected_action == "" then return end
if arah == ninja_expected_action then
nw_meter = nw_meter + 15
nw_uang = nw_uang + 500
local suara_ha = (player.gender == "Wanita") and "h02.mp3" or "h01.mp3"
if arah == "Atas" then
mainkanEfek(suara_ha)
elseif arah == "Bawah" then
local suara_dobrak = (math.random(1, 2) == 1) and "kaca02.mp3" or "open.mp3"
mainkanEfek(suara_dobrak)
mainkanEfek(suara_ha)
elseif arah == "Kiri" then
mainkanEfek("left_0" .. math.random(1, 6) .. ".wav")
elseif arah == "Kanan" then
mainkanEfek("right_01.wav")
end
ninja_expected_action = ""
if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
ninja_command_runnable = luajava.createProxy("java.lang.Runnable", {
run = function() nwNextCommand() end
})
mainHandler.postDelayed(ninja_command_runnable, math.random(1000, 8000))
else
failNinjaWarriors()
end
end
local function tampilkanNinjaWarriors()
in_ninja_warriors, ninja_expected_action, nw_meter, nw_uang = true, "", 0, 0
hentikanBGM()
mainkanBGM("c1.mp3")
if set_sfx then
local path = dapatkanPathAudio("dikejar.mp3")
if path ~= nil then
nwLoopPlayer = buatGaplessLoopPlayer(path, volEfek, true)
end
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
local petunjuk = buatTeks("")
petunjuk.setMinimumHeight(5000)
petunjuk.setMinimumWidth(5000)
layout.addView(petunjuk)
local startX, startY = 0, 0
layout.setOnTouchListener(luajava.createProxy("android.view.View$OnTouchListener", {
onTouch = function(v, event)
local action = event.getAction()
if action == 0 then
startX = event.getX()
startY = event.getY()
elseif action == 1 then
local dx = event.getX() - startX
local dy = event.getY() - startY
if math.abs(dx) > 50 or math.abs(dy) > 50 then
if math.abs(dx) > math.abs(dy) then
prosesUsapan(dx > 0 and "Kanan" or "Kiri")
else
prosesUsapan(dy > 0 and "Bawah" or "Atas")
end
end
end
return true
end
}))
local dialogNW = AlertDialog.Builder(ctx).setView(layout).setCancelable(true).create()
dialogNW.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
stopNinjaWarriors()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
}))
tampilkanDialog(dialogNW)
ninja_command_runnable = luajava.createProxy("java.lang.Runnable", {
run = function() nwNextCommand() end
})
mainHandler.postDelayed(ninja_command_runnable, math.random(1000, 8000))
end
_G.kembaliKeMenuUtamaDariMiniGame = function()
muatData()
tutupSemuaDialog()
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
local function bukaNarutoShippudenTerpisah()
local fileObj = luajava.newInstance("java.io.File", file_naruto_shippuden)
if not fileObj.exists() then
bicaraCustom("File game Naruto Shippuden tidak ditemukan di penyimpanan.")
return
end
simpanData()
tutupSemuaDialog()
hentikanBGM()
hentikanSemuaSuaraArena()
local ok, err = pcall(function()
dofile(file_naruto_shippuden)
end)
if not ok then
bicaraCustom("Gagal membuka Naruto Shippuden: " .. tostring(err))
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
end
end
tampilkanKoperUI = function(dialogLama)
if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelKoper = buatTeks("RANSEL TAKTIS")
labelKoper.setGravity(1)
labelKoper.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelKoper)
local max_hp_pemain = in_arena_pertempuran and 300 or 100
local persen_hp = (player.hp / max_hp_pemain) * 100
local status_text = "Sangat Kritis"
if persen_hp >= 100 then
status_text = "Penuh"
elseif persen_hp >= 80 then
status_text = "Cukup Penuh"
elseif persen_hp >= 60 then
status_text = "Sedang"
elseif persen_hp >= 40 then
status_text = "Cukup Sedang"
elseif persen_hp >= 20 then
status_text = "Kritis"
end
layout.addView(buatTeks("Status Darah: " .. status_text .. " (" .. player.hp .. "/" .. max_hp_pemain .. ")"))
layout.addView(buatTeks("Keperluan Umum:"))
local dialogBaru
layout.addView(buatTombol("Gunakan Transfusi Darah +30", function()
if koper.darah > 0 then
if player.hp >= max_hp_pemain then
bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
else
koper.darah = koper.darah - 1
player.hp = math.min(max_hp_pemain, player.hp + 30)
if not in_arena_pertempuran then simpanData() end
if extState.updateUIArena then extState.updateUIArena() end
if updateUIArenaPertarungan then updateUIArenaPertarungan() end
bicaraCustom("Transfusi dipakai. Darah: " .. player.hp .. "/" .. max_hp_pemain)
tampilkanKoperUI(dialogBaru)
end
else
bicaraCustom("Tidak ada transfusi darah.")
end
end))
layout.addView(buatTeks("Senjata:"))
local checkBoxes = {}
for _, senjata in ipairs(koper.senjata) do
local cb = luajava.newInstance("android.widget.CheckBox", ctx)
cb.setText(senjata)
cb.setTextSize(16)
if senjata == senjata_dipakai then cb.setChecked(true) end
cb.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
if isChecked then
if senjata_dipakai ~= senjata then
mainkanEfek("tombol.nzr.mp3")
senjata_dipakai = senjata
simpanData()
if extState.updateUIArena then extState.updateUIArena() end
bicaraCustom(senjata .. " sekarang digunakan.")
for _, otherCb in ipairs(checkBoxes) do
if otherCb ~= btn then otherCb.setChecked(false) end
end
end
elseif senjata_dipakai == senjata then
mainkanEfek("tombol.nzr.mp3")
btn.setChecked(true)
end
end
}))
table.insert(checkBoxes, cb)
layout.addView(cb)
end
layout.addView(buatTombol("Kembali", function()
if dialogBaru ~= nil then pcall(function() dialogBaru.dismiss() end) end
if not in_arena and not in_misi and not in_arena_pertempuran then
tutupSemuaDialog()
tampilkanMenuUtama()
end
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
tampilkanDialog(dialogBaru)
end
tampilkanKoper = function()
tampilkanKoperUI(nil)
end
tampilkanJualItemUI = function(dialogLama)
if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("JUAL ITEM")
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
layout.addView(buatTeks("Uang Anda: Rp" .. player.uang))
local dBaru
local weapon_prices = {
["Pisau Tempur"] = 25000,
["Sniper Rifle"] = 0,
["AK-47"] = 1250000,
["Sniper"] = 2500000,
["Killer 7 Magnum"] = 50000000,
["Bazooka"] = 500000000
}
layout.addView(buatTeks("Senjata (Klik untuk jual):"))
for i, s in ipairs(koper.senjata) do
if s ~= "Pistol Pemula" then
layout.addView(buatTombol(s .. " (Harga Jual: Rp" .. (weapon_prices[s] or 0) .. ")", function()
local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
layKonf.setOrientation(1)
layKonf.setPadding(24, 24, 24, 24)
layKonf.addView(buatTeks("Apakah Anda ingin menjual senjata ini?"))
local dKonf = AlertDialog.Builder(ctx).setView(layKonf).create()
layKonf.addView(buatTombol("Jual", function()
dKonf.dismiss()
player.uang = player.uang + (weapon_prices[s] or 0)
table.remove(koper.senjata, i)
if senjata_dipakai == s then senjata_dipakai = "Pistol Pemula" end
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom(s .. " berhasil dijual.")
tampilkanJualItemUI(dBaru)
end))
layKonf.addView(buatTombol("Batal", function() dKonf.dismiss() end))
tampilkanDialog(dKonf)
end))
end
end
layout.addView(buatTeks("\nItem Tambahan:"))
local function dialogJual(nama, harga, sisa, aksiSukses)
local lay = luajava.newInstance("android.widget.LinearLayout", ctx)
lay.setOrientation(1)
lay.setPadding(24, 24, 24, 24)
lay.addView(buatTeks("Jual " .. nama))
lay.addView(buatTeks("Stock Anda: " .. sisa))
local ed = luajava.newInstance("android.widget.EditText", ctx)
ed.setHint("Masukkan jumlah untuk dijual")
ed.setInputType(2)
lay.addView(ed)
local d = AlertDialog.Builder(ctx).setView(lay).create()
lay.addView(buatTombol("Jual", function()
local teksJml = ed.getText().toString()
if teksJml ~= "" then
local jml = tonumber(teksJml)
if jml ~= nil and jml > 0 and jml <= sisa then
d.dismiss()
player.uang = player.uang + (jml * harga)
aksiSukses(jml)
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom(jml .. " " .. nama .. " berhasil dijual.")
tampilkanJualItemUI(dBaru)
else
bicaraCustom("Jumlah tidak valid atau melebihi stock.")
end
else
bicaraCustom("Masukkan jumlah.")
end
end))
lay.addView(buatTombol("Batal", function() d.dismiss() end))
tampilkanDialog(d)
end
local btnDarah = buatTombol("Transfusi Darah (Stock: " .. koper.darah .. " | Harga Jual: Rp100)", function()
if koper.darah > 0 then
dialogJual("Transfusi Darah", 100, koper.darah, function(j) koper.darah = koper.darah - j end)
end
end)
if koper.darah <= 0 then btnDarah.setEnabled(false) end
layout.addView(btnDarah)
local btnBom = buatTombol("Bom (Stock: " .. koper.bom .. " | Harga Jual: Rp150.000)", function()
if koper.bom > 0 then
dialogJual("Bom", 150000, koper.bom, function(j) koper.bom = koper.bom - j end)
end
end)
if koper.bom <= 0 then btnBom.setEnabled(false) end
layout.addView(btnBom)
local btnArmor = buatTombol("Body Armor (Stock: " .. koper.armor .. " | Harga Jual: Rp10.000.000)", function()
if koper.armor > 0 then
dialogJual("Body Armor", 10000000, koper.armor, function(j) koper.armor = koper.armor - j end)
end
end)
if koper.armor <= 0 then btnArmor.setEnabled(false) end
layout.addView(btnArmor)
layout.addView(buatTombol("Kembali", function()
if dBaru ~= nil then pcall(function() dBaru.dismiss() end) end
tampilkanPusatLogistikUI(nil)
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dBaru = AlertDialog.Builder(ctx).setView(scroll).create()
dBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() tampilkanPusatLogistikUI(nil) end
}))
tampilkanDialog(dBaru)
end
tampilkanPusatLogistikUI = function(dialogLama)
if dialogLama ~= nil then
pcall(function() dialogLama.dismiss() end)
else
mainkanBGM("background3.nzr.mp3")
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelToko = buatTeks("PUSAT LOGISTIK")
labelToko.setGravity(1)
labelToko.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelToko)
layout.addView(buatTeks("Uang Anda: Rp" .. player.uang))
layout.addView(buatTeks("Senjata yang dibeli: " .. table.concat(koper.senjata, ", ")))
local dialogBaru
layout.addView(buatTombol("Jual Item", function() tampilkanJualItemUI(dialogBaru) end))
local daftarBeli = {
{"Pisau Tempur", 50000, "Senjata tajam jarak dekat."},
{"Sniper Rifle", 0, "Senapan presisi jarak jauh (Gratis)."},
{"AK-47", 2500000, "Senapan serbu otomatis andalan."},
{"Sniper", 5000000, "Senapan runduk kelas atas yang mematikan."},
{"Killer 7 Magnum", 100000000, "Senjata legendaris dengan daya tembak luar biasa mematikan."},
{"Bazooka", 1000000000, "Satu tembakan langsung mematikan."}
}
for _, item in ipairs(daftarBeli) do
local btnBeli = buatTombol("Beli " .. item[1] .. " (Rp" .. item[2] .. ")\n" .. item[3], function()
local harga = tonumber(item[2])
if player.uang >= harga then
player.uang = player.uang - harga
table.insert(koper.senjata, item[1])
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom(item[1] .. " dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end)
local punya = false
for _, s in ipairs(koper.senjata) do
if s == item[1] then punya = true break end
end
if punya then
btnBeli.setEnabled(false)
btnBeli.setText(item[1] .. " [SUDAH DIBELI]")
end
layout.addView(btnBeli)
end
layout.addView(buatTombol("Beli Transfusi Darah (Rp2.000 / 10 Item)\nMemulihkan darah saat darurat.", function()
if player.uang >= 2000 then
player.uang = player.uang - 2000
koper.darah = koper.darah + 10
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("10 Transfusi Darah berhasil dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end))
layout.addView(buatTombol("Beli Bom (Rp300.000 / 1 Item)\nMenghancurkan musuh dalam jangkauan luas.", function()
if player.uang >= 300000 then
player.uang = player.uang - 300000
koper.bom = koper.bom + 1
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("Bom berhasil dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end))
layout.addView(buatTombol("Beli Body Armor (Rp20.000.000 / 1 Item)\nMenahan serangan peluru biasa.", function()
if player.uang >= 20000000 then
player.uang = player.uang - 20000000
koper.armor = koper.armor + 1
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("Body Armor berhasil dibeli.")
tampilkanPusatLogistikUI(dialogBaru)
else
bicaraCustom("Uang tidak cukup.")
end
end))
layout.addView(buatTombol("Kembali", function()
if dialogBaru ~= nil then pcall(function() dialogBaru.dismiss() end) end
pulihkanBGMSetelahLogistik()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
dialogBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() pulihkanBGMSetelahLogistik() end
}))
tampilkanDialog(dialogBaru)
end
local function tampilkanPencadanganPemulihan()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
layout.addView(buatTeks("CADANGKAN & PULIHKAN"))
layout.addView(buatTeks("Pencadangan akan disimpan dalam file:\n" .. file_backup))
local teksTerakhirCadang = buatTeks("Terakhir dicadangkan: " .. dapatkanInfoWaktuCadangan())
teksTerakhirCadang.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(teksTerakhirCadang)
layout.addView(buatTombol("Cadangkan Data", function()
local confLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
confLayout.setOrientation(1)
confLayout.setPadding(24, 24, 24, 24)
confLayout.addView(buatTeks("Apakah Anda ingin mencadangkan data ke file?"))
local dialogConf = AlertDialog.Builder(ctx).setView(confLayout).create()
confLayout.addView(buatTombol("Cadangkan", function()
dialogConf.dismiss()
pcall(function()
local saved_senjata = table.concat(koper.senjata, ",")
local temp_mati = {}
for k, v in pairs(riwayat_mati) do
table.insert(temp_mati, k .. "=" .. v)
end
local waktu_sekarang = formatWaktuIndonesia(os.time())
local formatTeks = string.format(
"email:%s\nnama:%s\nsandi:%s\ngender:%s\nhp:%d\nuang:%d\nbom:%d\ndarah:%d\nsenjata_dipakai:%s\nsenjata_list:%s\nset_getar:%s\nset_sfx:%s\nset_bgm:%s\nvolMusik:%f\nvolEfek:%f\nwaktu_klaim_harian:%s\ntts_engine:%s\ntts_voice:%s\ntts_speed:%f\ntts_pitch:%f\nchapter_sekarang:%d\narmor:%d\nset_lagu_copyright:%s\nset_medan_perang:%s\ntotal_kill:%d\nriwayat_mati:%s\nwaktu_cadangan:%s",
player.email, player.nama, player.sandi, player.gender, player.hp, player.uang, koper.bom, koper.darah,
senjata_dipakai, saved_senjata, tostring(set_getar), tostring(set_sfx), tostring(set_bgm),
volMusik, volEfek, tostring(waktu_klaim_harian), tts_engine, tts_voice, tts_speed, tts_pitch,
chapter_sekarang, koper.armor, tostring(set_lagu_copyright), tostring(set_medan_perang),
player.total_kill, table.concat(temp_mati, ","), waktu_sekarang
)
local bytes = luajava.newInstance("java.lang.String", formatTeks).getBytes()
local encrypted = Base64.encodeToString(bytes, 0)
local io_file = io.open(file_backup, "w")
if io_file then
io_file:write(encrypted)
io_file:close()
waktu_cadangan_terakhir = waktu_sekarang
pref.edit().putString("waktu_cadangan_terakhir", waktu_cadangan_terakhir).commit()
teksTerakhirCadang.setText("Terakhir dicadangkan: " .. waktu_cadangan_terakhir)
bicaraCustom("Data berhasil dicadangkan pada " .. waktu_cadangan_terakhir)
else
bicaraCustom("Gagal menyimpan file cadangan.")
end
end)
end))
confLayout.addView(buatTombol("Batal", function() dialogConf.dismiss() end))
tampilkanDialog(dialogConf)
end))
layout.addView(buatTombol("Pulihkan Data", function()
local confLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
confLayout.setOrientation(1)
confLayout.setPadding(24, 24, 24, 24)
confLayout.addView(buatTeks("Apakah Anda ingin memulihkan data dari file? File lama akan ditimpa jika mencadangkan lagi."))
local dialogConf = AlertDialog.Builder(ctx).setView(confLayout).create()
confLayout.addView(buatTombol("Pulihkan", function()
dialogConf.dismiss()
pcall(function()
local f = io.open(file_backup, "r")
if not f then
bicaraCustom("File cadangan tidak ditemukan di folder perangkat.")
return
end
local teksBck = f:read("*a")
f:close()
if teksBck == nil or teksBck == "" then
bicaraCustom("File cadangan kosong atau tidak valid.")
return
end
local bytes = Base64.decode(teksBck, 0)
local decrypted = luajava.newInstance("java.lang.String", bytes).toString()
local dataCadangan = {}
for baris in string.gmatch(decrypted, "[^\r\n]+") do
local k, v = string.match(baris, "([^:]+):(.*)")
if k then dataCadangan[k] = v end
end
if dataCadangan["email"] ~= player.email then
bicaraCustom("Gagal memulihkan, akun berbeda.")
return
end
player.nama = dataCadangan["nama"] or player.nama
player.gender = dataCadangan["gender"] or player.gender
player.hp = tonumber(dataCadangan["hp"]) or player.hp
player.uang = tonumber(dataCadangan["uang"]) or player.uang
player.total_kill = tonumber(dataCadangan["total_kill"]) or player.total_kill
if dataCadangan["riwayat_mati"] and dataCadangan["riwayat_mati"] ~= "" then
riwayat_mati = {}
for mk, mv in string.gmatch(dataCadangan["riwayat_mati"], "([^,]+)=([^,]+)") do
riwayat_mati[mk] = tonumber(mv)
end
end
koper.bom = tonumber(dataCadangan["bom"]) or koper.bom
koper.darah = tonumber(dataCadangan["darah"]) or koper.darah
koper.armor = tonumber(dataCadangan["armor"]) or koper.armor
senjata_dipakai = dataCadangan["senjata_dipakai"] or senjata_dipakai
if dataCadangan["senjata_list"] and dataCadangan["senjata_list"] ~= "" then
koper.senjata = splitString(dataCadangan["senjata_list"], ",")
end
set_getar = (dataCadangan["set_getar"] == "true")
set_sfx = (dataCadangan["set_sfx"] == "true")
set_bgm = (dataCadangan["set_bgm"] == "true")
volMusik = tonumber(dataCadangan["volMusik"]) or volMusik
volEfek = tonumber(dataCadangan["volEfek"]) or volEfek
waktu_klaim_harian = tonumber(dataCadangan["waktu_klaim_harian"]) or waktu_klaim_harian
tts_engine = dataCadangan["tts_engine"] or tts_engine
tts_voice = dataCadangan["tts_voice"] or tts_voice
tts_speed = tonumber(dataCadangan["tts_speed"]) or tts_speed
tts_pitch = tonumber(dataCadangan["tts_pitch"]) or tts_pitch
chapter_sekarang = tonumber(dataCadangan["chapter_sekarang"]) or chapter_sekarang
if dataCadangan["set_lagu_copyright"] ~= nil then
set_lagu_copyright = (dataCadangan["set_lagu_copyright"] == "true")
end
if dataCadangan["set_medan_perang"] ~= nil then
set_medan_perang = (dataCadangan["set_medan_perang"] == "true")
end
if dataCadangan["waktu_cadangan"] and dataCadangan["waktu_cadangan"] ~= "" then
waktu_cadangan_terakhir = dataCadangan["waktu_cadangan"]
pref.edit().putString("waktu_cadangan_terakhir", waktu_cadangan_terakhir).commit()
teksTerakhirCadang.setText("Terakhir dicadangkan: " .. waktu_cadangan_terakhir)
end
simpanData()
inisialisasiTTS()
bicaraCustom("Statistik berhasil dipulihkan dari file.")
end)
end))
confLayout.addView(buatTombol("Batal", function() dialogConf.dismiss() end))
tampilkanDialog(dialogConf)
end))
local dialogMenu = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function()
dialogMenu.dismiss()
tampilkanPengaturan()
end))
tampilkanDialog(dialogMenu)
end
local function encodeUrlSegment(str)
local out = string.gsub(str, "([^%w%-_%.~])", function(c)
return string.format("%%%02X", string.byte(c))
end)
return out
end
local function isFileAudioValid(name)
if name == nil or name == "" then return false end
local lower = string.lower(name)
return string.match(lower, "%.mp3$") or string.match(lower, "%.ogg$") or string.match(lower, "%.wav$") or string.match(lower, "%.m4a$")
end
tampilkanAudioDatabase = function()
local musikDijeda = false
if bgmLoopPlayer ~= nil and not bgmLoopPlayer.isPaused() then
bgmLoopPlayer.pause()
musikDijeda = true
end
local previewPlayer = nil
local previewPlayingIdx = nil
local previewBtnRef = nil
local function hentikanPreviewAudioDB()
if previewPlayer ~= nil then
pcall(function()
previewPlayer.stop()
previewPlayer.release()
end)
previewPlayer = nil
end
if previewBtnRef ~= nil then
pcall(function() previewBtnRef.setText("Putar") end)
previewBtnRef = nil
end
previewPlayingIdx = nil
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local title = buatTeks("AUDIO DATABASE")
title.setGravity(1)
title.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(title)
local infoKet = buatTeks("Unduh satu persatu audio agar tidak mengakibatkan error.\nJika audio rusak atau tidak bunyi saat diputar, silakan unduh ulang.")
layout.addView(infoKet)
local statusSummary = buatTeks("Memuat daftar audio dari GitHub...")
statusSummary.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(statusSummary)
local listContainer = luajava.newInstance("android.widget.LinearLayout", ctx)
listContainer.setOrientation(1)
layout.addView(listContainer)
local dialogDB = nil
local function pulihkanMusikSaatKeluarDB()
hentikanPreviewAudioDB()
if musikDijeda and bgmLoopPlayer ~= nil and bgmLoopPlayer.isPaused() then
bgmLoopPlayer.resume()
end
end
layout.addView(buatTombol("Kembali", function()
pulihkanMusikSaatKeluarDB()
if dialogDB ~= nil then pcall(function() dialogDB.dismiss() end) end
end, "Tombolgame.rnz.mp3"))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogDB = AlertDialog.Builder(ctx).setView(scroll).create()
dialogDB.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
pulihkanMusikSaatKeluarDB()
end
}))
tampilkanDialog(dialogDB)
local audioItems = {}
local function hitungStatusAudio(umumkanTTS)
local total = #audioItems
local belum = 0
for _, item in ipairs(audioItems) do
if cekFileAudioLokal(item.name) == nil then
belum = belum + 1
end
end
if total == 0 then
statusSummary.setText("Tidak ada file audio ditemukan.")
return
end
if belum == 0 then
statusSummary.setText(total .. " audio tersedia, semua audio sudah terunduh.")
if umumkanTTS then
bicaraCustom(total .. " audio tersedia, semua audio sudah terunduh.")
end
else
statusSummary.setText(total .. " audio tersedia, " .. belum .. " belum terunduh, silahkan diunduh dulu untuk stabilisasi.")
if umumkanTTS then
bicaraCustom(total .. " audio tersedia, " .. belum .. " belum terunduh, silahkan diunduh dulu untuk stabilisasi.")
end
end
end
local renderAudioDatabaseList
renderAudioDatabaseList = function(umumkanTTS)
listContainer.removeAllViews()
hitungStatusAudio(umumkanTTS)
for idx, item in ipairs(audioItems) do
local localPath = cekFileAudioLokal(item.name)
local sudahUnduh = (localPath ~= nil)
local lblNomor = buatTeks(idx .. ". " .. item.name)
lblNomor.setTypeface(Typeface.DEFAULT_BOLD)
listContainer.addView(lblNomor)
local rowAksi = luajava.newInstance("android.widget.LinearLayout", ctx)
rowAksi.setOrientation(0)
pcall(function()
local lpRow = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
lpRow.setMargins(0, 4, 0, 4)
rowAksi.setLayoutParams(lpRow)
end)
local btnUnduh = luajava.newInstance("android.widget.Button", ctx)
btnUnduh.setAllCaps(false)
btnUnduh.setTextSize(15)
btnUnduh.setPadding(22, 20, 22, 20)
pcall(function()
local lpBtn = luajava.newInstance("android.widget.LinearLayout$LayoutParams", 0, -2, 1.0)
lpBtn.setMargins(0, 0, 8, 0)
btnUnduh.setLayoutParams(lpBtn)
end)
if sudahUnduh then
btnUnduh.setText("Terunduh")
btnUnduh.setEnabled(false)
else
btnUnduh.setText("Unduh")
btnUnduh.setEnabled(true)
btnUnduh.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function()
mainkanEfek("Tombolgame.rnz.mp3")
btnUnduh.setEnabled(false)
btnUnduh.setText("Mengunduh...")
bicaraCustom("Mengunduh " .. item.name)
luajava.newInstance("java.lang.Thread", luajava.createProxy("java.lang.Runnable", {
run = function()
local okDl = pcall(function()
local dlUrl = item.download_url or (url_github_sound_raw .. encodeUrlSegment(item.name))
local urlObj = luajava.newInstance("java.net.URL", dlUrl)
local conn = urlObj.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setConnectTimeout(15000)
conn.setReadTimeout(20000)
local is = conn.getInputStream()
local targetFile = luajava.newInstance("java.io.File", folder_audio .. item.name)
local parentDir = targetFile.getParentFile()
if parentDir ~= nil and not parentDir.exists() then parentDir.mkdirs() end
local fos = luajava.newInstance("java.io.FileOutputStream", targetFile)
local buffer = luajava.newInstance("byte[]", 4096)
while true do
local n = is.read(buffer)
if n == -1 then break end
fos.write(buffer, 0, n)
end
fos.flush()
fos.close()
is.close()
end)
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
if okDl and cekFileAudioLokal(item.name) ~= nil then
peringatan_audio_ditampilkan = false
bicaraCustom("Berhasil mengunduh " .. item.name)
renderAudioDatabaseList(false)
else
btnUnduh.setEnabled(true)
btnUnduh.setText("Unduh")
bicaraCustom("Gagal mengunduh " .. item.name .. ". Silakan coba lagi.")
end
end
}))
end
})).start()
end
}))
end
rowAksi.addView(btnUnduh)
if sudahUnduh then
local btnPutar = luajava.newInstance("android.widget.Button", ctx)
btnPutar.setAllCaps(false)
btnPutar.setTextSize(15)
btnPutar.setPadding(22, 20, 22, 20)
btnPutar.setText((previewPlayingIdx == idx) and "Jeda" or "Putar")
pcall(function()
local lpBtn2 = luajava.newInstance("android.widget.LinearLayout$LayoutParams", 0, -2, 1.0)
lpBtn2.setMargins(8, 0, 0, 0)
btnPutar.setLayoutParams(lpBtn2)
end)
btnPutar.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function()
if previewPlayingIdx == idx and previewPlayer ~= nil then
local sedangMain = false
pcall(function() sedangMain = previewPlayer.isPlaying() end)
if sedangMain then
pcall(function() previewPlayer.pause() end)
btnPutar.setText("Putar")
else
pcall(function() previewPlayer.start() end)
btnPutar.setText("Jeda")
end
return
end
hentikanPreviewAudioDB()
local filePlay = cekFileAudioLokal(item.name)
if filePlay == nil then
renderAudioDatabaseList(false)
return
end
local okPlay = pcall(function()
previewPlayer = luajava.newInstance("android.media.MediaPlayer")
previewPlayer.setAudioStreamType(3)
previewPlayer.setDataSource(filePlay)
previewPlayer.setVolume(volEfek, volEfek)
previewPlayer.prepare()
previewPlayer.start()
previewPlayingIdx = idx
previewBtnRef = btnPutar
btnPutar.setText("Jeda")
previewPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
pcall(function() m.release() end)
if previewPlayer == m then
previewPlayer = nil
previewPlayingIdx = nil
previewBtnRef = nil
end
btnPutar.setText("Putar")
end
}))
end)
if not okPlay then
hentikanPreviewAudioDB()
bicaraCustom("Audio rusak atau tidak dapat diputar, silakan unduh ulang.")
end
end
}))
rowAksi.addView(btnPutar)
end
listContainer.addView(rowAksi)
if sudahUnduh then
local btnHapus = buatTombol("Hapus Audio", function()
local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
layKonf.setOrientation(1)
layKonf.setPadding(24, 24, 24, 24)
local txtKonf = buatTeks("Apakah Anda ingin menghapus audio dari penyimpanan?\nAudio ini bisa diunduh.")
layKonf.addView(txtKonf)
local dKonf = AlertDialog.Builder(ctx).setView(layKonf).create()
layKonf.addView(buatTombol("Batal", function()
dKonf.dismiss()
end, "Tombolgame.rnz.mp3"))
layKonf.addView(buatTombol("Hapus", function()
dKonf.dismiss()
if previewPlayingIdx == idx then
hentikanPreviewAudioDB()
end
pcall(function()
local f1 = luajava.newInstance("java.io.File", folder_audio .. item.name)
if f1.exists() then f1.delete() end
local f2 = luajava.newInstance("java.io.File", default_audio_dir .. item.name)
if f2.exists() then f2.delete() end
end)
bicaraCustom("Audio " .. item.name .. " berhasil dihapus.")
renderAudioDatabaseList(false)
end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dKonf)
end, "Tombolgame.rnz.mp3")
listContainer.addView(btnHapus)
end
end
end
luajava.newInstance("java.lang.Thread", luajava.createProxy("java.lang.Runnable", {
run = function()
local fetchedList = {}
local seenNames = {}
local okApi = pcall(function()
local url = luajava.newInstance("java.net.URL", url_github_sound_api)
local conn = url.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setRequestProperty("Accept", "application/vnd.github.v3+json")
conn.setConnectTimeout(12000)
conn.setReadTimeout(12000)
local is = conn.getInputStream()
local scanner = luajava.newInstance("java.util.Scanner", is).useDelimiter("\\A")
local jsonStr = scanner.hasNext() and scanner.next() or ""
scanner.close()
if jsonStr ~= "" then
local JSONArray = luajava.bindClass("org.json.JSONArray")
local arr = luajava.newInstance("org.json.JSONArray", jsonStr)
local len = arr.length()
for i = 0, len - 1 do
local obj = arr.getJSONObject(i)
local ftype = obj.optString("type", "")
local fname = obj.optString("name", "")
local fdl = obj.optString("download_url", "")
if ftype == "file" and isFileAudioValid(fname) and not seenNames[fname] then
seenNames[fname] = true
if fdl == "" then
fdl = url_github_sound_raw .. encodeUrlSegment(fname)
end
table.insert(fetchedList, {name = fname, download_url = fdl})
end
end
end
end)
if #fetchedList == 0 then
pcall(function()
local url = luajava.newInstance("java.net.URL", url_github_sound_web)
local conn = url.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setConnectTimeout(12000)
conn.setReadTimeout(12000)
local is = conn.getInputStream()
local scanner = luajava.newInstance("java.util.Scanner", is).useDelimiter("\\A")
local html = scanner.hasNext() and scanner.next() or ""
scanner.close()
for fname in string.gmatch(html, '"name":"([^"]+)"') do
if isFileAudioValid(fname) and not seenNames[fname] then
seenNames[fname] = true
table.insert(fetchedList, {
name = fname,
download_url = url_github_sound_raw .. encodeUrlSegment(fname)
})
end
end
end)
end
local function kumpulkanLokal(dirPath)
pcall(function()
local dir = luajava.newInstance("java.io.File", dirPath)
if dir.exists() and dir.isDirectory() then
local files = dir.listFiles()
if files ~= nil then
for i = 0, #files - 1 do
local f = files[i]
if f ~= nil and f.isFile() then
local fn = f.getName()
if isFileAudioValid(fn) and not seenNames[fn] then
seenNames[fn] = true
table.insert(fetchedList, {
name = fn,
download_url = url_github_sound_raw .. encodeUrlSegment(fn)
})
end
end
end
end
end
end)
end
kumpulkanLokal(folder_audio)
kumpulkanLokal(default_audio_dir)
table.sort(fetchedList, function(a, b)
return string.lower(a.name) < string.lower(b.name)
end)
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
audioItems = fetchedList
renderAudioDatabaseList(true)
end
}))
end
})).start()
end
tampilkanDialogAudioBelumTerunduh = function(nama_file)
if dialog_audio_belum_terunduh_aktif then return end
dialog_audio_belum_terunduh_aktif = true
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local teksInfo = buatTeks("Audio belum terunduh" .. (nama_file and ("\nFile: " .. nama_file) or ""))
teksInfo.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(teksInfo)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
dialog.setOnDismissListener(luajava.createProxy("android.content.DialogInterface$OnDismissListener", {
onDismiss = function()
dialog_audio_belum_terunduh_aktif = false
end
}))
layout.addView(buatTombol("Buka Audio Database", function()
dialog.dismiss()
tampilkanAudioDatabase()
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
bicaraCustom("Audio belum terunduh.")
end
local function tampilkanPengembang()
mainkanBGM("At the Threshold.ogg")
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local title = buatTeks("PENGEMBANG")
title.setGravity(1)
title.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(title)
layout.addView(buatTeks("Developer by Abil Maulid Al Fatah"))
layout.addView(buatTombol("Subscribe YouTube Channel", function()
pcall(function()
local intent = luajava.newInstance("android.content.Intent", Intent.ACTION_VIEW)
intent.setData(Uri.parse("https://youtube.com/@abilmaulid214?si=K6ZH1_3_pH-Uel2s"))
intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
ctx.startActivity(intent)
end)
keluarDariGame()
end, "Tombolgame.rnz.mp3"))
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
dialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() mainkanBGM("background1.nzr.mp3") end
}))
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
mainkanBGM("background1.nzr.mp3")
end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
tampilkanPengaturanUmum = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PENGATURAN UMUM")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local chkGetar = luajava.newInstance("android.widget.Switch", ctx)
chkGetar.setText("Aktifkan Getaran")
chkGetar.setTextSize(16)
chkGetar.setChecked(set_getar)
chkGetar.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_getar = isChecked
simpanData()
end
}))
layout.addView(chkGetar)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
tampilkanPengaturan()
end))
tampilkanDialog(dialog)
end
tampilkanPilihSuara = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PILIH SUARA")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local editCari = luajava.newInstance("android.widget.EditText", ctx)
editCari.setHint("Cari Suara...")
layout.addView(editCari)
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
local listLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
listLayout.setOrientation(1)
scroll.addView(listLayout)
local allVoices = {}
if myTTS ~= nil then
pcall(function()
local voices = myTTS.getVoices()
if voices ~= nil then
local iter = voices.iterator()
while iter.hasNext() do
local v = iter.next()
table.insert(allVoices, {name = v.getName(), locale = v.getLocale().toString()})
end
end
end)
end
local dialog
local function renderVoices(keyword)
listLayout.removeAllViews()
local count = 0
for _, v in ipairs(allVoices) do
if keyword == "" or string.find(string.lower(v.name), string.lower(keyword)) or string.find(string.lower(v.locale), string.lower(keyword)) then
local namaTampil = v.name .. " (" .. v.locale .. ")"
if tts_voice == v.name then namaTampil = "[TERPILIH] " .. namaTampil end
listLayout.addView(buatTombol(namaTampil, function()
tts_voice = v.name
simpanData()
setTTSVoice(tts_voice)
bicaraCustom("Suara berhasil dipilih.")
renderVoices(keyword)
end))
count = count + 1
end
end
if count == 0 then
listLayout.addView(buatTeks("Tidak ada suara yang ditemukan."))
end
end
layout.addView(buatTombol("Cari Suara", function() renderVoices(editCari.getText().toString()) end))
layout.addView(buatTombol("Kembali", function()
if dialog then dialog.dismiss() end
tampilkanPengaturanTTS()
end))
layout.addView(scroll)
renderVoices("")
dialog = AlertDialog.Builder(ctx).setView(layout).create()
tampilkanDialog(dialog)
end
tampilkanPengaturanTTS = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PENGATURAN NARATOR TTS")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
layout.addView(buatTeks("Pilih Mesin TTS:"))
local spinnerTTS = luajava.newInstance("android.widget.Spinner", ctx)
local listEngines = luajava.newInstance("java.util.ArrayList")
local enginePackages = {}
listEngines.add("Sistem Default TTS")
table.insert(enginePackages, "")
if myTTS ~= nil then
pcall(function()
local engines = myTTS.getEngines()
local size = engines.size()
for i = 0, size - 1 do
local info = engines.get(i)
listEngines.add(info.label .. " (" .. info.name .. ")")
table.insert(enginePackages, info.name)
end
end)
end
local adapter = luajava.newInstance("android.widget.ArrayAdapter", ctx, 17367048, listEngines)
adapter.setDropDownViewResource(17367049)
spinnerTTS.setAdapter(adapter)
local currentSelection = 0
for idx, pkg in ipairs(enginePackages) do
if pkg == tts_engine then
currentSelection = idx - 1
break
end
end
spinnerTTS.setSelection(currentSelection)
local dialog
spinnerTTS.setOnItemSelectedListener(luajava.createProxy("android.widget.AdapterView$OnItemSelectedListener", {
onItemSelected = function(parent, view, position, id)
local selectedPkg = enginePackages[position + 1]
if tts_engine ~= selectedPkg then
tts_engine = selectedPkg
tts_voice = ""
simpanData()
inisialisasiTTS()
end
end,
onNothingSelected = function() end
}))
layout.addView(spinnerTTS)
layout.addView(buatTombol("Pilih Suara", function()
dialog.dismiss()
tampilkanPilihSuara()
end))
layout.addView(buatTeks("Kecepatan (10-200%):"))
local sliderSpeed = luajava.newInstance("android.widget.SeekBar", ctx)
sliderSpeed.setMax(200)
sliderSpeed.setProgress(math.floor(tts_speed * 100))
sliderSpeed.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
tts_speed = math.max(0.1, prog / 100)
pref.edit().putFloat("tts_speed", tts_speed).commit()
if myTTS ~= nil then pcall(function() myTTS.setSpeechRate(tts_speed) end) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderSpeed)
layout.addView(buatTeks("Nada (10-200%):"))
local sliderPitch = luajava.newInstance("android.widget.SeekBar", ctx)
sliderPitch.setMax(200)
sliderPitch.setProgress(math.floor(tts_pitch * 100))
sliderPitch.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
tts_pitch = math.max(0.1, prog / 100)
pref.edit().putFloat("tts_pitch", tts_pitch).commit()
if myTTS ~= nil then pcall(function() myTTS.setPitch(tts_pitch) end) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderPitch)
layout.addView(buatTombol("Putar Contoh", function()
bicaraCustom("Ini adalah contoh TTS dari game Battlefield Frontline")
end))
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
tampilkanPengaturan()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialog = AlertDialog.Builder(ctx).setView(scroll).create()
tampilkanDialog(dialog)
end
tampilkanPengaturanAudio = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local labelJudul = buatTeks("PENGATURAN AUDIO")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local chkBgm = luajava.newInstance("android.widget.Switch", ctx)
chkBgm.setText("Aktifkan Background Musik")
chkBgm.setTextSize(16)
chkBgm.setChecked(set_bgm)
chkBgm.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_bgm = isChecked
simpanData()
if not set_bgm then
hentikanBGM()
else
mainkanBGM("background1.nzr.mp3")
end
end
}))
layout.addView(chkBgm)
local chkSfx = luajava.newInstance("android.widget.Switch", ctx)
chkSfx.setText("Aktifkan Sound Effects")
chkSfx.setTextSize(16)
chkSfx.setChecked(set_sfx)
chkSfx.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
set_sfx = isChecked
mainkanEfek("tombol.nzr.mp3")
simpanData()
if not set_sfx then
extState.hentikanSuaraKabin()
end
end
}))
layout.addView(chkSfx)
local chkMedanPerang = luajava.newInstance("android.widget.Switch", ctx)
chkMedanPerang.setText("Aktifkan Suara Medan Perang")
chkMedanPerang.setTextSize(16)
chkMedanPerang.setChecked(set_medan_perang)
chkMedanPerang.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_medan_perang = isChecked
simpanData()
if not set_medan_perang then
stopMedanPerang()
elseif in_arena or in_misi then
playMedanPerang()
end
end
}))
layout.addView(chkMedanPerang)
local chkLaguCopy = luajava.newInstance("android.widget.Switch", ctx)
chkLaguCopy.setText("Aktifkan Lagu Copyright (Arena)")
chkLaguCopy.setTextSize(16)
chkLaguCopy.setChecked(set_lagu_copyright)
chkLaguCopy.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
set_lagu_copyright = isChecked
simpanData()
if in_arena then putarBGMArena() end
end
}))
layout.addView(chkLaguCopy)
local teksInfoCopy = buatTeks("Silahkan dinonaktifkan jika anda ingin mereview game ini di YouTube, karena lagu ini mengandung copyright.")
teksInfoCopy.setTextSize(14)
layout.addView(teksInfoCopy)
layout.addView(buatTeks("Volume Background Musik (0-100%):"))
local sliderBGM = luajava.newInstance("android.widget.SeekBar", ctx)
sliderBGM.setMax(100)
sliderBGM.setProgress(math.floor(volMusik * 100))
sliderBGM.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
volMusik = prog / 100
pref.edit().putFloat("volMusik", volMusik).commit()
if bgmLoopPlayer ~= nil then bgmLoopPlayer.setVolume(volMusik) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderBGM)
layout.addView(buatTeks("Volume Sound Effects (0-100%):"))
local sliderSFX = luajava.newInstance("android.widget.SeekBar", ctx)
sliderSFX.setMax(100)
sliderSFX.setProgress(math.floor(volEfek * 100))
sliderSFX.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
onProgressChanged = function(sb, prog)
volEfek = prog / 100
pref.edit().putFloat("volEfek", volEfek).commit()
if heliLoopPlayer ~= nil then heliLoopPlayer.setVolume(in_helicopter and (volEfek * 0.40) or volEfek) end
if tankLoopPlayer ~= nil then tankLoopPlayer.setVolume(math.min(0.28, volEfek * 0.3)) end
if nwLoopPlayer ~= nil then nwLoopPlayer.setVolume(volEfek) end
if medanPerangLoopPlayer ~= nil then medanPerangLoopPlayer.setVolume(volEfek) end
if extState.kabinPlayer ~= nil then extState.kabinPlayer.setVolume(volEfek) end
end,
onStartTrackingTouch = function() end,
onStopTrackingTouch = function() end
}))
layout.addView(sliderSFX)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function()
dialog.dismiss()
tampilkanPengaturan()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialog.setView(scroll)
tampilkanDialog(dialog)
end
tampilkanPengaturan = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(36, 36, 36, 36)
local labelJudul = buatTeks("PENGATURAN")
labelJudul.setGravity(1)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local dialogMenu = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Pengaturan Umum", function()
dialogMenu.dismiss()
tampilkanPengaturanUmum()
end))
layout.addView(buatTombol("Pengaturan Narator TTS", function()
dialogMenu.dismiss()
tampilkanPengaturanTTS()
end))
layout.addView(buatTombol("Pengaturan Audio", function()
dialogMenu.dismiss()
tampilkanPengaturanAudio()
end))
layout.addView(buatTombol("Pencadangan dan Pemulihan", function()
dialogMenu.dismiss()
tampilkanPencadanganPemulihan()
end))
layout.addView(buatTombol("Kembali", function()
dialogMenu.dismiss()
tampilkanMenuUtama()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
dialogMenu.setView(scroll)
tampilkanDialog(dialogMenu)
end
local function tampilkanKlaimHarian()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 36, 30, 36)
local labelJudul = buatTeks("KLAIM HARIAN")
labelJudul.setGravity(1)
labelJudul.setTextSize(22)
labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(labelJudul)
local selisih = os.time() - waktu_klaim_harian
local sisa_detik = 86400 - selisih
local btnKlaim = luajava.newInstance("android.widget.Button", ctx)
btnKlaim.setAllCaps(false)
btnKlaim.setTextSize(18)
btnKlaim.setPadding(25, 25, 25, 25)
btnKlaim.setFocusable(true)
btnKlaim.setClickable(true)
pcall(function()
local lp = luajava.newInstance("android.widget.LinearLayout$LayoutParams", -1, -2)
btnKlaim.setLayoutParams(lp)
end)
if selisih >= 86400 then
btnKlaim.setText("Klaim Rp500.000")
btnKlaim.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
onClick = function()
mainkanEfek("tombol.nzr.mp3")
player.uang = player.uang + 500000
waktu_klaim_harian = os.time()
simpanData()
mainkanEfek("dapat uang.ogg")
bicaraCustom("Berhasil klaim Rp500.000")
tutupSemuaDialog()
tampilkanKlaimHarian()
end
}))
else
local jam = math.floor(sisa_detik / 3600)
local menit = math.floor((sisa_detik % 3600) / 60)
btnKlaim.setText("Sudah diklaim, tunggu " .. jam .. " jam " .. menit .. " menit")
btnKlaim.setEnabled(false)
end
layout.addView(btnKlaim)
layout.addView(buatTombol("Kembali", function() tampilkanMenuUtama() end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanProfil()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lblProfil = buatTeks("PROFIL")
lblProfil.setGravity(1)
lblProfil.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lblProfil)
layout.addView(buatTeks("Nama: " .. player.nama))
layout.addView(buatTeks("Email: " .. player.email))
layout.addView(buatTeks("Password: " .. player.sandi))
layout.addView(buatTeks("Gender:"))
local spinnerGender = luajava.newInstance("android.widget.Spinner", ctx)
local listGender = luajava.newInstance("java.util.ArrayList")
listGender.add("Pria")
listGender.add("Wanita")
local adapter = luajava.newInstance("android.widget.ArrayAdapter", ctx, 17367048, listGender)
adapter.setDropDownViewResource(17367049)
spinnerGender.setAdapter(adapter)
spinnerGender.setSelection(player.gender == "Wanita" and 1 or 0)
spinnerGender.setOnItemSelectedListener(luajava.createProxy("android.widget.AdapterView$OnItemSelectedListener", {
onItemSelected = function(parent, view, position, id)
player.gender = (position == 0) and "Pria" or "Wanita"
simpanData()
end,
onNothingSelected = function() end
}))
layout.addView(spinnerGender)
layout.addView(buatTombol("Log Out (Keluar Akun)", function()
bicara("Apakah Anda ingin keluar dari akun?")
local konfLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
konfLayout.setOrientation(1)
konfLayout.setPadding(24, 24, 24, 24)
konfLayout.addView(buatTeks("Apakah Anda ingin keluar dari akun?"))
local dialogKonf = AlertDialog.Builder(ctx).setView(konfLayout).create()
konfLayout.addView(buatTombol("Ya", function()
dialogKonf.dismiss()
bicara("Log out dari akun berhasil.")
pref.edit().clear().commit()
tutupSemuaDialog()
hentikanBGM()
if tampilkanLogin then tampilkanLogin() else pcall(function() activity.finish() end) end
end))
konfLayout.addView(buatTombol("Tidak", function() dialogKonf.dismiss() end))
tampilkanDialog(dialogKonf)
end))
layout.addView(buatTombol("Kembali", function() tampilkanMenuUtama() end))
tampilkanDialog(AlertDialog.Builder(ctx).setView(layout).create())
end
tampilkanDaftarLevel = function()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("DAFTAR LEVEL")
lbl.setGravity(1)
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
for i, v in ipairs(daftar_level) do
layout.addView(buatTeks("Level " .. i .. " " .. v.nama .. " " .. v.kill .. " kill"))
end
local navigasiMaju = false
layout.addView(buatTombol("Kembali", function()
navigasiMaju = true
tampilkanStatistik()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogLevel = AlertDialog.Builder(ctx).setView(scroll).setCancelable(true).create()
dialogLevel.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
if not navigasiMaju then
mainkanEfek("tombol.nzr.mp3")
tampilkanStatistik()
end
end
}))
tampilkanDialog(dialogLevel)
end
tampilkanStatistik = function()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local lbl = buatTeks("STATISTIK")
lbl.setGravity(1)
lbl.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(lbl)
local lvl_nama, lvl_num = dapatkanLevel(player.total_kill)
layout.addView(buatTeks("Level: " .. lvl_num .. " (" .. lvl_nama .. ")"))
layout.addView(buatTeks("Total Kill: " .. player.total_kill))
layout.addView(buatTeks("\nRiwayat Kematian:"))
local ada_mati = false
local stat_teks = "Level: " .. lvl_num .. " (" .. lvl_nama .. ")\nTotal Kill: " .. player.total_kill .. "\nRiwayat Kematian:\n"
for k, v in pairs(riwayat_mati) do
layout.addView(buatTeks("Terbunuh oleh " .. k .. " : " .. v .. " kali"))
stat_teks = stat_teks .. "Terbunuh oleh " .. k .. " : " .. v .. " kali\n"
ada_mati = true
end
if not ada_mati then
layout.addView(buatTeks("Belum pernah terbunuh."))
stat_teks = stat_teks .. "Belum pernah terbunuh."
end
local navigasiMaju = false
layout.addView(buatTombol("Salin Statistik", function()
pcall(function()
local clipboard = ctx.getSystemService(Context.CLIPBOARD_SERVICE)
local clip = ClipData.newPlainText("Statistik", stat_teks)
clipboard.setPrimaryClip(clip)
bicaraCustom("Statistik disalin ke papan klip.")
end)
end))
layout.addView(buatTombol("Daftar Level", function()
navigasiMaju = true
tampilkanDaftarLevel()
end))
layout.addView(buatTombol("Kembali", function()
navigasiMaju = true
tutupSemuaDialog()
tampilkanMenuUtama()
end))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialogStatistik = AlertDialog.Builder(ctx).setView(scroll).setCancelable(true).create()
dialogStatistik.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function()
if not navigasiMaju then
mainkanEfek("tombol.nzr.mp3")
tampilkanMenuUtama()
end
end
}))
tampilkanDialog(dialogStatistik)
end
local function tampilkanPembaruan()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("PEMBARUAN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
local txtIsi = buatTeks("Sedang memuat artikel pembaruan...")
layout.addView(txtIsi)
luajava.newInstance("java.lang.Thread", luajava.createProxy("java.lang.Runnable", {
run = function()
local ok, res = pcall(function()
local url = luajava.newInstance("java.net.URL", url_pembaruan)
local conn = url.openConnection()
conn.setRequestProperty("User-Agent", "Mozilla/5.0")
conn.setConnectTimeout(10000)
conn.setReadTimeout(10000)
local is = conn.getInputStream()
local scanner = luajava.newInstance("java.util.Scanner", is).useDelimiter("\\A")
local text = scanner.hasNext() and scanner.next() or ""
scanner.close()
return text
end)
mainHandler.post(luajava.createProxy("java.lang.Runnable", {
run = function()
if ok and res and res ~= "" then
txtIsi.setText(res)
else
txtIsi.setText("Gagal memuat pembaruan.\nPastikan internet stabil dan URL tidak kedaluwarsa.")
end
end
}))
end
})).start()
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local dialog = AlertDialog.Builder(ctx).setView(scroll).create()
layout.addView(buatTombol("Kembali", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArena()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("ARENA")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks("Apakah Anda ingin masuk arena?"))
local chkArmorArena = luajava.newInstance("android.widget.Switch", ctx)
local armor_diaktifkan = pref.getBoolean("temp_armor_arena_checked", false)
if koper.armor > 0 then
chkArmorArena.setText("Body Armor (Stock: " .. koper.armor .. ")")
chkArmorArena.setEnabled(true)
chkArmorArena.setChecked(armor_diaktifkan)
else
chkArmorArena.setText("Body Armor (Stock: 0)")
chkArmorArena.setEnabled(false)
chkArmorArena.setChecked(false)
armor_diaktifkan = false
end
chkArmorArena.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
if koper.armor > 0 then
armor_diaktifkan = isChecked
pref.edit().putBoolean("temp_armor_arena_checked", armor_diaktifkan).commit()
else
btn.setChecked(false)
end
end
}))
chkArmorArena.setTextSize(16)
chkArmorArena.setPadding(14, 20, 14, 20)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(chkArmorArena)
layout.addView(buatTombol("Ya", function()
dialog.dismiss()
extState.in_turnamen = false
if pref.getBoolean("temp_armor_arena_checked", false) and koper.armor > 0 then
koper.armor = koper.armor - 1
body_armor_aktif = true
else
body_armor_aktif = false
end
pref.edit().putBoolean("temp_armor_arena_checked", false).commit()
simpanData()
cekPenangguhanDanMasuk(tampilkanArena)
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArenaTurnamen()
local hari = tonumber(os.date("%w"))
if hari ~= 0 and hari ~= 6 then
local nama_hari_ini = nama_hari_indonesia[hari] or "Senin"
local pesanTutup = "Turnamen hanya bisa dimainkan hari Sabtu dan Minggu. Hari ini adalah hari " .. nama_hari_ini .. "."
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("TURNAMEN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks(pesanTutup))
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Kembali", function() dialog.dismiss() end))
tampilkanDialog(dialog)
bicaraCustom(pesanTutup)
return
end
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("TURNAMEN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks("Kamu akan memasuki turnamen dengan empat pemain. Kamu harus bertahan dan membunuh semua orang di turnamen ini sampai tidak tersisa. Kamu akan memenangkan turnamen jika tidak ada musuh selama sepuluh menit. Bertahanlah selama mungkin dan jadilah yang terakhir berdiri."))
local chkArmorArena = luajava.newInstance("android.widget.Switch", ctx)
local armor_diaktifkan = pref.getBoolean("temp_armor_arena_checked", false)
if koper.armor > 0 then
chkArmorArena.setText("Body Armor (Stock: " .. koper.armor .. ")")
chkArmorArena.setEnabled(true)
chkArmorArena.setChecked(armor_diaktifkan)
else
chkArmorArena.setText("Body Armor (Stock: 0)")
chkArmorArena.setEnabled(false)
chkArmorArena.setChecked(false)
armor_diaktifkan = false
end
chkArmorArena.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(btn, isChecked)
mainkanEfek("tombol.nzr.mp3")
if koper.armor > 0 then
armor_diaktifkan = isChecked
pref.edit().putBoolean("temp_armor_arena_checked", armor_diaktifkan).commit()
else
btn.setChecked(false)
end
end
}))
chkArmorArena.setTextSize(16)
chkArmorArena.setPadding(14, 20, 14, 20)
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(chkArmorArena)
layout.addView(buatTombol("Ya", function()
dialog.dismiss()
extState.in_turnamen = true
if pref.getBoolean("temp_armor_arena_checked", false) and koper.armor > 0 then
koper.armor = koper.armor - 1
body_armor_aktif = true
else
body_armor_aktif = false
end
pref.edit().putBoolean("temp_armor_arena_checked", false).commit()
simpanData()
cekPenangguhanDanMasuk(tampilkanArena)
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArenaPertempuran()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("ARENA PERTARUNGAN")
judul.setGravity(1)
judul.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judul)
layout.addView(buatTeks("Apakah kamu ingin memasuki arena pertarungan? Di arena pertarungan, Anda tidak boleh menggunakan senjata apapun dan bom juga tidak boleh."))
local dialog = AlertDialog.Builder(ctx).setView(layout).create()
layout.addView(buatTombol("Ya", function()
dialog.dismiss()
cekPenangguhanDanMasuk(tampilkanArenaPertempuran)
end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
tampilkanDialog(dialog)
end
tampilkanMenuUtama = function()
tutupSemuaDialog()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
layout.addView(buatTombol("Pembaruan", function() tampilkanPembaruan() end, "Tombolgame.rnz.mp3"))
local judulEkstensi = buatTeks("BATTLEFIELD FRONTLINE")
judulEkstensi.setGravity(1)
judulEkstensi.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(judulEkstensi)
layout.addView(buatTeks("Status: Uang Rp" .. player.uang .. " | Darah: " .. player.hp .. "/100 | Senjata: " .. senjata_dipakai))
layout.addView(buatTombol("Masuk Arena", function() tampilkanKonfirmasiArena() end))
layout.addView(buatTombol("Masuk Arena Turnamen", function() tampilkanKonfirmasiArenaTurnamen() end))
layout.addView(buatTombol("Masuk Arena Pertarungan", function() tampilkanKonfirmasiArenaPertempuran() end))
layout.addView(buatTombol("Aksi Militer", function() tampilkanMenuMisi() end))
layout.addView(buatTombol("Ransel Taktis", function() tampilkanKoper() end))
layout.addView(buatTombol("Statistik", function() tampilkanStatistik() end))
local txtMini = buatTeks("MINI GAME STATION")
txtMini.setGravity(1)
txtMini.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(txtMini)
layout.addView(buatTombol("Ninja Warriors", function() tampilkanNinjaWarriors() end))
layout.addView(buatTombol("Naruto Shippuden", function() bukaNarutoShippudenTerpisah() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Pusat Logistik", function() tampilkanPusatLogistikUI(nil) end))
layout.addView(buatTombol("Klaim Harian", function() tampilkanKlaimHarian() end))
local txtMore = buatTeks("ANY MORE")
txtMore.setGravity(1)
txtMore.setTypeface(Typeface.DEFAULT_BOLD)
layout.addView(txtMore)
layout.addView(buatTombol("Profil", function() tampilkanProfil() end))
layout.addView(buatTombol("Pengaturan", function() tampilkanPengaturan() end))
layout.addView(buatTombol("Pengembang", function() tampilkanPengembang() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Audio Database", function() tampilkanAudioDatabase() end, "Tombolgame.rnz.mp3"))
layout.addView(buatTombol("Restart Game", function() restartAplikasi() end, "Tombolgame.rnz.mp3"))
local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local mainDialog = AlertDialog.Builder(ctx).setView(scroll).create()
mainDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() keluarDariGame() end
}))
tampilkanDialog(mainDialog)
end
tampilkanDaftar = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 30, 30, 30)
local editUser = luajava.newInstance("android.widget.EditText", ctx)
editUser.setHint("Masukkan Username")
layout.addView(editUser)
local editEmail = luajava.newInstance("android.widget.EditText", ctx)
editEmail.setHint("Masukkan Email")
layout.addView(editEmail)
local editSandi = luajava.newInstance("android.widget.EditText", ctx)
editSandi.setHint("Masukkan Kata Sandi")
layout.addView(editSandi)
layout.addView(buatTombol("Daftar", function()
local u, e, s = editUser.getText().toString(), editEmail.getText().toString(), editSandi.getText().toString()
if u ~= "" and e ~= "" and s ~= "" then
player.nama = u
player.email = e
player.sandi = s
simpanData()
bicara("Pendaftaran berhasil. Selamat datang, " .. player.nama)
mainkanBGM("background1.nzr.mp3")
tutupSemuaDialog()
tampilkanMenuUtama()
else
bicara("Harap isi semua kolom pendaftaran.")
end
end))
layout.addView(buatTombol("Batal", function()
tutupSemuaDialog()
tampilkanLogin()
end))
layout.addView(buatTombol("Restart Game", function() restartAplikasi() end, "Tombolgame.rnz.mp3"))
local daftarDialog = AlertDialog.Builder(ctx).setView(layout).create()
daftarDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() keluarDariGame() end
}))
tampilkanDialog(daftarDialog)
end
tampilkanLogin = function()
local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(30, 30, 30, 30)
local editUser = luajava.newInstance("android.widget.EditText", ctx)
editUser.setHint("Masukkan Username")
layout.addView(editUser)
local editEmail = luajava.newInstance("android.widget.EditText", ctx)
editEmail.setHint("Masukkan Email")
layout.addView(editEmail)
local editSandi = luajava.newInstance("android.widget.EditText", ctx)
editSandi.setHint("Masukkan Kata Sandi")
layout.addView(editSandi)
layout.addView(buatTombol("Login", function()
local u, e, s = editUser.getText().toString(), editEmail.getText().toString(), editSandi.getText().toString()
if u == player.nama and e == player.email and s == player.sandi and u ~= "" and e ~= "" then
bicara("Login berhasil. Selamat datang kembali, " .. player.nama)
mainkanBGM("background1.nzr.mp3")
tutupSemuaDialog()
tampilkanMenuUtama()
else
bicara("Username, email, atau kata sandi salah, atau Anda belum mendaftar.")
end
end))
layout.addView(buatTombol("Daftar Akun Baru", function()
tutupSemuaDialog()
tampilkanDaftar()
end))
layout.addView(buatTombol("Restart Game", function() restartAplikasi() end, "Tombolgame.rnz.mp3"))
local loginDialog = AlertDialog.Builder(ctx).setView(layout).create()
loginDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
onCancel = function() keluarDariGame() end
}))
tampilkanDialog(loginDialog)
end
_G.muatData = muatData
_G.bicaraCustom = bicaraCustom
_G.hentikanBGM = hentikanBGM
_G.hentikanSemuaSuaraArena = hentikanSemuaSuaraArena
_G.tampilkanDialogAudioBelumTerunduh = tampilkanDialogAudioBelumTerunduh
_G.bukaAudioDatabase = tampilkanAudioDatabase
muatData()
if pref.getInt("versi_klaim_baru", 0) < 1 then
waktu_klaim_harian = 0
pref.edit().putInt("versi_klaim_baru", 1).putLong("waktu_klaim_harian", 0).commit()
end
if player.email ~= "" and player.sandi ~= "" and player.nama ~= "" then
mainkanBGM("background1.nzr.mp3")
tampilkanMenuUtama()
else
tampilkanLogin()
end