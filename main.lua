require "import"
local AlertDialog = luajava.bindClass("android.app.AlertDialog")
local LinearLayout = luajava.bindClass("android.widget.LinearLayout")
local ScrollView = luajava.bindClass("android.widget.ScrollView")
local Button = luajava.bindClass("android.widget.Button")
local EditText = luajava.bindClass("android.widget.EditText")
local TextView = luajava.bindClass("android.widget.TextView")
local SeekBar = luajava.bindClass("android.widget.SeekBar")
local CheckBox = luajava.bindClass("android.widget.CheckBox")
local Switch = luajava.bindClass("android.widget.Switch")
local Spinner = luajava.bindClass("android.widget.Spinner")
local ArrayAdapter = luajava.bindClass("android.widget.ArrayAdapter")
local ArrayList = luajava.bindClass("java.util.ArrayList")
local Context = luajava.bindClass("android.content.Context")
local Handler = luajava.bindClass("android.os.Handler")
local Looper = luajava.bindClass("android.os.Looper")
local MediaPlayer = luajava.bindClass("android.media.MediaPlayer")
local AccountManager = luajava.bindClass("android.accounts.AccountManager")
local TextToSpeech = luajava.bindClass("android.speech.tts.TextToSpeech")
local Intent = luajava.bindClass("android.content.Intent")
local Uri = luajava.bindClass("android.net.Uri")
local File = luajava.bindClass("java.io.File")
local ClipData = luajava.bindClass("android.content.ClipData")
local Base64 = luajava.bindClass("android.util.Base64")
local System = luajava.bindClass("java.lang.System")
local Typeface = luajava.bindClass("android.graphics.Typeface")
local FileOutputStream = luajava.bindClass("java.io.FileOutputStream")
local ctx = activity or service
local current_version = "1.3"
math.randomseed(os.time())

-- [DIPERBARUI] Jalur folder audio
local folder_audio = "/sdcard/Download/project/Battlefield Frontline/Asset/Audio/"
local f_audio = luajava.newInstance("java.io.File", folder_audio)
if not f_audio.exists() then f_audio.mkdirs() end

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
        myTTS.setSpeechRate(tts_speed)
        myTTS.setPitch(tts_pitch)
        setTTSVoice(tts_voice)
      end
    end
})
local function inisialisasiTTS()
  if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
  if tts_engine == "" then
    myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener)
  else
    pcall(function() myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener, tts_engine) end)
    if myTTS == nil then myTTS = luajava.newInstance("android.speech.tts.TextToSpeech", ctx, ttsListener) end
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
  if service and service.speak then pcall(function() service.speak(teks) end) else bicaraCustom(teks) end
end
local player = { nama = "", email = "", sandi = "", gender = "Pria", hp = 100, uang = 200000, total_kill = 0 }
local riwayat_mati = {}
local koper = { bom = 0, darah = 0, armor = 0, senjata = {} }
local senjata_dipakai = "Pistol Pemula"
local waktu_klaim_harian = pref.getLong("waktu_klaim_harian", 0)
local chapter_sekarang = pref.getInt("chapter_sekarang", 1)
local chapter_misi_aktif = 1
local body_armor_aktif = false
local in_tank = false
local in_helicopter = false
local waktu_radar_terakhir = 0
local arah_terakhir = "Utara"
local auto_gerak_aktif = false
local auto_gerak_runnable = nil
local daftar_level = {
  {nama = "Rekrut", kill = 0}, {nama = "Prajurit Junior", kill = 25}, {nama = "Prajurit Senior", kill = 75},
  {nama = "Kopral Junior", kill = 150}, {nama = "Kopral Senior", kill = 300}, {nama = "Sersan Junior", kill = 500},
  {nama = "Sersan Senior", kill = 800}, {nama = "Letnan Junior", kill = 1200}, {nama = "Letnan Senior", kill = 1800},
  {nama = "Kapten Junior", kill = 2600}, {nama = "Kapten Senior", kill = 3600}, {nama = "Mayor Junior", kill = 5000},
  {nama = "Mayor Senior", kill = 7000}, {nama = "Letnan Kolonel", kill = 10000}, {nama = "Kolonel", kill = 14000},
  {nama = "Jenderal Brigadir", kill = 19000}, {nama = "Jenderal Mayor", kill = 25000}, {nama = "Jenderal Letnan", kill = 32000},
  {nama = "Jenderal", kill = 40000}, {nama = "Jenderal Senior", kill = 50000}, {nama = "Pensiun", kill = 65000}
}
local function dapatkanLevel(total_kill)
  local sisa_kill = total_kill % 65000
  local current_lvl = 1
  for i = #daftar_level, 1, -1 do
    if sisa_kill >= daftar_level[i].kill then current_lvl = i break end
  end
  return daftar_level[current_lvl].nama, current_lvl
end
local data_senjata = { ["Pisau Tempur"] = { min = 30, max = 50 }, ["AK-47"] = { min = 60, max = 120 } }
local hadiah_chapter_list = {100000, 250000, 500000, 750000, 1000000, 1500000, 2000000, 2500000, 3000000, 4000000, 5000000, 6000000, 7000000, 8000000, 9500000}
local musuh_list = {
  {nama = "Bandit Hutan", hp = 100, max_hp = 100, armor_hp = 100, jarak = 90, arah = "Utara", senjata = "Pistol", d_min = 5, d_max = 12, armor = false},
  {nama = "Sniper Elit", hp = 100, max_hp = 100, armor_hp = 100, jarak = 80, arah = "Barat", senjata = "Sniper", d_min = 25, d_max = 45, armor = true},
  {nama = "Bos Mafia", hp = 100, max_hp = 100, armor_hp = 100, jarak = 100, arah = "Selatan", senjata = "Bom", d_min = 0, d_max = 0, armor = false},
  {nama = "Pasukan Bayaran", hp = 100, max_hp = 100, armor_hp = 100, jarak = 70, arah = "Timur", senjata = "AK-47", d_min = 10, d_max = 60, armor = true},
  {nama = "Ninja Bayangan", hp = 100, max_hp = 100, armor_hp = 100, jarak = 60, arah = "Utara", senjata = "Pistol", d_min = 8, d_max = 15, armor = false},
  {nama = "Cyborg Pembunuh", hp = 100, max_hp = 100, armor_hp = 100, jarak = 110, arah = "Barat", senjata = "Sniper", d_min = 30, d_max = 60, armor = true},
  {nama = "Mutan Ganas", hp = 100, max_hp = 100, armor_hp = 100, jarak = 85, arah = "Timur", senjata = "Pistol", d_min = 15, d_max = 30, armor = false},
  {nama = "Penembak Jitu", hp = 100, max_hp = 100, armor_hp = 100, jarak = 95, arah = "Selatan", senjata = "Sniper", d_min = 20, d_max = 40, armor = false},
  {nama = "Robot Petarung", hp = 100, max_hp = 100, armor_hp = 100, jarak = 75, arah = "Barat", senjata = "Bom", d_min = 0, d_max = 0, armor = true},
  {nama = "Raja Preman", hp = 100, max_hp = 100, armor_hp = 100, jarak = 105, arah = "Utara", senjata = "AK-47", d_min = 15, d_max = 70, armor = false},
  {nama = "Pasukan Khusus", hp = 100, max_hp = 100, armor_hp = 100, jarak = 120, arah = "Timur", senjata = "Killer 7 Magnum", d_min = 30, d_max = 50, armor = true},
  {nama = "Pemberontak", hp = 100, max_hp = 100, armor_hp = 100, jarak = 90, arah = "Barat", senjata = "AK-47", d_min = 15, d_max = 60, armor = false},
  {nama = "Juggernaut", hp = 100, max_hp = 100, armor_hp = 100, jarak = 60, arah = "Utara", senjata = "Bazooka", d_min = 70, d_max = 99, armor = true},
  {nama = "Agen Rahasia", hp = 100, max_hp = 100, armor_hp = 100, jarak = 100, arah = "Selatan", senjata = "Pistol", d_min = 10, d_max = 20, armor = false},
  {nama = "Pemburu Hadiah", hp = 100, max_hp = 100, armor_hp = 100, jarak = 80, arah = "Timur", senjata = "Killer 7 Magnum", d_min = 25, d_max = 45, armor = true},
  {nama = "Penghancur", hp = 100, max_hp = 100, armor_hp = 100, jarak = 150, arah = "Barat", senjata = "Bazooka", d_min = 60, d_max = 90, armor = true}
}
local target_terkunci = nil
local mainHandler = luajava.newInstance("android.os.Handler", Looper.getMainLooper())
local function splitString(inputstr, sep)
  local t = {}
  for str in string.gmatch(inputstr, "([^"..sep.."]+)") do table.insert(t, str) end
  return t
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
  for k, v in pairs(riwayat_mati) do table.insert(temp_mati, k .. "=" .. v) end
  editor.putString("riwayat_mati", table.concat(temp_mati, ","))
  editor.putInt("bom", koper.bom)
  editor.putInt("darah", koper.darah)
  editor.putInt("armor", koper.armor)
  editor.putString("senjata_dipakai", senjata_dipakai)
  if #koper.senjata > 0 then editor.putString("senjata_list", table.concat(koper.senjata, ",")) else editor.putString("senjata_list", "Pistol Pemula") end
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
  if riwayat_str ~= "" then for k, v in string.gmatch(riwayat_str, "([^,]+)=([^,]+)") do riwayat_mati[k] = tonumber(v) end end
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
  local new_senjata = {}
  for _, w in ipairs(koper.senjata) do if w ~= "Killer Magnum" then table.insert(new_senjata, w) end end
  koper.senjata = new_senjata
  if senjata_dipakai == "Killer Magnum" then senjata_dipakai = "Pistol Pemula" end
  simpanData()
end
local function catatKematian(nama_musuh)
  local nama_bersih = string.gsub(nama_musuh, " %d+$", "")
  if not riwayat_mati[nama_bersih] then riwayat_mati[nama_bersih] = 0 end
  riwayat_mati[nama_bersih] = riwayat_mati[nama_bersih] + 1
  simpanData()
end
local bgmPlayer, heliPlayer, medanPerangPlayer, tankPlayer, radarPlayer = nil, nil, nil, nil, nil
local arenaPlayers = {}
local peringatan_audio_ditampilkan = false
local isBotAmbientPlaying = false
local in_ninja_warriors = false
local ninja_expected_action = ""
local nw_running_player, nw_lari_runnable, ninja_timer_runnable, ninja_command_runnable = nil, nil, nil, nil
local nw_meter = 0
local nw_uang = 0
local isPlayerRunning = false
local lari_position = 0
local lariPlayer = nil
local tampilkanMenuUtama, tampilkanLogin, tampilkanDaftar, tampilkanKoperUI, tampilkanKoper
local tampilkanMenuMisi, tampilkanPusatLogistikUI, tampilkanJualItemUI, mulaiAksiMiliter
local gerakMisi, gerakKeArah, tampilkanStatistik, tampilkanDaftarLevel, tampilkanPengaturan
local tampilkanPengaturanUmum, tampilkanPengaturanTTS, tampilkanPengaturanAudio, tampilkanPilihSuara
local autoShootRunnable, randomBattleRunnable, autoShootMisiRunnable
local in_arena = false
local in_misi = false
local nama_negara_chapter = {"Australia", "Malaysia", "Singapura", "Filipina", "Thailand", "Vietnam", "India", "Korea Selatan", "Jepang", "Mesir", "Inggris", "Prancis", "Jerman", "Rusia", "Amerika Serikat"}
local sisa_musuh_misi = 100
local total_musuh_chapter = 100
local musuh_misi_list = {}
local function cekFileAudioAda(nama_file)
  local pathLengkap = folder_audio .. nama_file
  if not luajava.newInstance("java.io.File", pathLengkap).exists() then
    if not peringatan_audio_ditampilkan then
      bicara("Peringatan: File audio " .. nama_file .. " tidak ditemukan di folder " .. folder_audio)
      peringatan_audio_ditampilkan = true
    end
    return false
  end
  return true
end
local function mainkanBGM(nama_file)
  if bgmPlayer ~= nil then pcall(function() bgmPlayer.stop() bgmPlayer.release() end) bgmPlayer = nil end
  if not set_bgm or not cekFileAudioAda(nama_file) then return end
  pcall(function()
      bgmPlayer = luajava.newInstance("android.media.MediaPlayer")
      bgmPlayer.setDataSource(folder_audio .. nama_file)
      bgmPlayer.setLooping(true)
      bgmPlayer.setVolume(volMusik, volMusik)
      bgmPlayer.prepare()
      bgmPlayer.start()
  end)
end
local function hentikanBGM()
  if bgmPlayer ~= nil then pcall(function() bgmPlayer.stop() bgmPlayer.release() end) bgmPlayer = nil end
end
local function mainkanEfek(nama_file)
  if not set_sfx or not cekFileAudioAda(nama_file) then return end
  pcall(function()
      local mp = luajava.newInstance("android.media.MediaPlayer")
      mp.setDataSource(folder_audio .. nama_file)
      mp.setVolume(volEfek, volEfek)
      mp.prepare()
      mp.start()
      mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", { onCompletion = function(m) m.release() end }))
  end)
end
local function mainkanEfekPertempuran(nama_file)
  if not set_sfx or not cekFileAudioAda(nama_file) then return end
  pcall(function()
      local mp = luajava.newInstance("android.media.MediaPlayer")
      mp.setDataSource(folder_audio .. nama_file)
      mp.setVolume(volEfek, volEfek)
      mp.prepare()
      mp.start()
      mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", { onCompletion = function(m) m.release() end }))
  end)
end
local function mainkanSuaraLariPemain()
  if not set_sfx or isPlayerRunning then return end
  local file_suara = "running.mp3"
  if not cekFileAudioAda(file_suara) then return end
  pcall(function()
      if lariPlayer == nil then
        lariPlayer = luajava.newInstance("android.media.MediaPlayer")
        lariPlayer.setDataSource(folder_audio .. file_suara)
        lariPlayer.setVolume(volEfek, volEfek)
        lariPlayer.prepare()
        lariPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
              onCompletion = function(m) lari_position = 0; isPlayerRunning = false end
        }))
      end
      lariPlayer.seekTo(lari_position)
      lariPlayer.start()
      isPlayerRunning = true
      local cut_time = math.random(2000, 6000)
      mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
            run = function()
              if isPlayerRunning and lariPlayer ~= nil then
                pcall(function() lariPlayer.pause(); lari_position = lariPlayer.getCurrentPosition() end)
                isPlayerRunning = false
              end
            end
        }), cut_time)
  end)
end
local function hentikanAutoGerak()
  auto_gerak_aktif = false
  if auto_gerak_runnable ~= nil then mainHandler.removeCallbacks(auto_gerak_runnable); auto_gerak_runnable = nil end
end
local function mulaiAutoGerak(arah, mode)
  auto_gerak_aktif = true
  arah_terakhir = arah
  local tick_speed = 400
  if in_tank then tick_speed = 300 elseif in_helicopter then tick_speed = 500 end
  if auto_gerak_runnable ~= nil then mainHandler.removeCallbacks(auto_gerak_runnable) end
  auto_gerak_runnable = luajava.createProxy("java.lang.Runnable", {
      run = function()
        if not auto_gerak_aktif or not (in_tank or in_helicopter) then return end
        local ada_musuh = false
        if mode == "arena" then ada_musuh = gerakKeArah(arah_terakhir, true) else ada_musuh = gerakMisi(arah_terakhir, true) end
        if ada_musuh then hentikanAutoGerak() else mainHandler.postDelayed(auto_gerak_runnable, tick_speed) end
      end
  })
  mainHandler.postDelayed(auto_gerak_runnable, tick_speed)
end
local function mainkanSuaraTank()
  if not set_sfx or tankPlayer ~= nil then return end
  local file_tank = folder_audio .. "Tank.ogg"
  if luajava.newInstance("java.io.File", file_tank).exists() then
    pcall(function()
        tankPlayer = luajava.newInstance("android.media.MediaPlayer")
        tankPlayer.setDataSource(file_tank)
        tankPlayer.setLooping(true)
        tankPlayer.setVolume(0.1, 0.1)
        tankPlayer.prepare()
        tankPlayer.start()
    end)
  end
end
local function hentikanSuaraTank()
  if tankPlayer ~= nil then pcall(function() tankPlayer.stop() tankPlayer.release() end) tankPlayer = nil end
end
local function stopHeli()
  if heliPlayer ~= nil then pcall(function() heliPlayer.stop(); heliPlayer.release() end) heliPlayer = nil end
end
local function playRadar()
  if not set_sfx then return end
  if radarPlayer ~= nil then pcall(function() radarPlayer.stop(); radarPlayer.release() end) radarPlayer = nil end
  local file_radar = folder_audio .. "radar.mp3"
  if not luajava.newInstance("java.io.File", file_radar).exists() then return end
  pcall(function()
      radarPlayer = luajava.newInstance("android.media.MediaPlayer")
      radarPlayer.setDataSource(file_radar)
      radarPlayer.setVolume(volEfek, volEfek)
      radarPlayer.prepare()
      radarPlayer.start()
      radarPlayer.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", { onCompletion = function(m) m.release(); radarPlayer = nil end }))
  end)
end
local function stopRadar()
  if radarPlayer ~= nil then pcall(function() radarPlayer.stop(); radarPlayer.release() end) radarPlayer = nil end
end
local function playMedanPerang()
  if not set_sfx or not set_medan_perang or medanPerangPlayer ~= nil then return end
  local file = folder_audio .. "perang.mp3"
  if not luajava.newInstance("java.io.File", file).exists() then return end
  pcall(function()
      medanPerangPlayer = luajava.newInstance("android.media.MediaPlayer")
      medanPerangPlayer.setDataSource(file)
      medanPerangPlayer.setLooping(true)
      medanPerangPlayer.setVolume(volEfek, volEfek)
      medanPerangPlayer.prepare()
      medanPerangPlayer.start()
  end)
end
local function stopMedanPerang()
  if medanPerangPlayer ~= nil then pcall(function() medanPerangPlayer.stop(); medanPerangPlayer.release() end) medanPerangPlayer = nil end
end
local function hentikanSemuaSuaraArena()
  hentikanAutoGerak()
  stopHeli()
  stopMedanPerang()
  hentikanSuaraTank()
  stopRadar()
  if lariPlayer ~= nil then pcall(function() lariPlayer.stop(); lariPlayer.release() end) lariPlayer = nil end
  lari_position = 0
  isPlayerRunning = false
  isBotAmbientPlaying = false
  for _, mp in ipairs(arenaPlayers) do pcall(function() if mp ~= nil then mp.stop(); mp.release() end end) end
  arenaPlayers = {}
end
local function playHeli(custom_vol)
  if not set_sfx then return end
  local v = custom_vol or volEfek
  if heliPlayer ~= nil then pcall(function() heliPlayer.setVolume(v, v) end) return end
  local file_heli = folder_audio .. "Helikopter.mp3"
  if not luajava.newInstance("java.io.File", file_heli).exists() then return end
  pcall(function()
      heliPlayer = luajava.newInstance("android.media.MediaPlayer")
      heliPlayer.setDataSource(file_heli)
      heliPlayer.setLooping(true)
      heliPlayer.setVolume(v, v)
      heliPlayer.prepare()
      heliPlayer.start()
  end)
end
local function getar(ms)
  if not set_getar then return end
  local vibrator = ctx.getSystemService(Context.VIBRATOR_SERVICE)
  if vibrator then vibrator.vibrate(ms) end
end
local function getarPanjang() getar(1200) end
local dialogStack = {}
local function tampilkanDialog(dialog)
  if service then dialog.getWindow().setType(2032) end
  dialog.show()
  table.insert(dialogStack, dialog)
  return dialog
end
local function tutupDialog(dialog)
  if dialog ~= nil then pcall(function() dialog.dismiss() end) end
end
local function tutupSemuaDialog()
  for i, d in ipairs(dialogStack) do tutupDialog(d) end
  dialogStack = {}
end
local function keluarDariGame()
  tutupSemuaDialog()
  hentikanBGM()
  hentikanSemuaSuaraArena()
  if auto_gerak_runnable ~= nil then mainHandler.removeCallbacks(auto_gerak_runnable) end
  if autoShootMisiRunnable ~= nil then mainHandler.removeCallbacks(autoShootMisiRunnable) end
  if autoShootRunnable ~= nil then mainHandler.removeCallbacks(autoShootRunnable) end
  if randomBattleRunnable ~= nil then mainHandler.removeCallbacks(randomBattleRunnable) end
  if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
  if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
  if nw_lari_runnable ~= nil then mainHandler.removeCallbacks(nw_lari_runnable) end
  if nw_running_player ~= nil then pcall(function() nw_running_player.stop(); nw_running_player.release() end) end
  if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
  if activity then pcall(function() activity.finish() end) end
end

-- [DIPERBARUI] Fungsi Restart Game
local function restartAplikasi()
  tutupSemuaDialog()
  hentikanBGM()
  hentikanSemuaSuaraArena()
  if auto_gerak_runnable ~= nil then mainHandler.removeCallbacks(auto_gerak_runnable) end
  if autoShootMisiRunnable ~= nil then mainHandler.removeCallbacks(autoShootMisiRunnable) end
  if autoShootRunnable ~= nil then mainHandler.removeCallbacks(autoShootRunnable) end
  if randomBattleRunnable ~= nil then mainHandler.removeCallbacks(randomBattleRunnable) end
  if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
  if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
  if nw_lari_runnable ~= nil then mainHandler.removeCallbacks(nw_lari_runnable) end
  if nw_running_player ~= nil then pcall(function() nw_running_player.stop(); nw_running_player.release() end) end
  if myTTS ~= nil then pcall(function() myTTS.shutdown() end) end
  pcall(function()
      local intent = ctx.getPackageManager().getLaunchIntentForPackage(ctx.getPackageName())
      intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
      ctx.startActivity(intent)
      if activity then activity.finish() end
      System.exit(0)
  end)
end

local function buatTombol(teks, aksi, soundOverride)
  local btn = luajava.newInstance("android.widget.Button", ctx)
  btn.setAllCaps(false)
  btn.setText(teks)
  btn.setTextSize(16)
  btn.setPadding(25, 25, 25, 25)
  btn.setFocusable(true)
  btn.setClickable(true)
  btn.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
        onClick = function(v)
          if soundOverride then
            mainkanEfek(soundOverride)
          elseif teks ~= "Tembak" and teks ~= "Utara" and teks ~= "Selatan" and teks ~= "Timur" and teks ~= "Barat" then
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
  tv.setPadding(10, 10, 10, 10)
  return tv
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
  local d = AlertDialog.Builder(ctx).setView(layout).setCancelable(false).create()
  tampilkanDialog(d)
end
local function hitungDamagePemain(target_max_hp)
  local damageKita = 10
  local isCrit = false
  if in_helicopter then
    damageKita = 4
    if math.random(1, 100) <= 2 then damageKita = damageKita * 3; isCrit = true end
  elseif in_tank then
    damageKita = math.random(math.floor(target_max_hp * 0.07), math.floor(target_max_hp * 0.12))
  elseif senjata_dipakai == "Bazooka" then
    damageKita = 99999
  elseif senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then
    damageKita = math.random(math.floor(target_max_hp * 0.10), math.floor(target_max_hp * 0.15))
  elseif senjata_dipakai == "Killer 7 Magnum" then
    damageKita = math.random(math.floor(target_max_hp * 0.20), math.floor(target_max_hp * 0.25))
    if math.random(1, 100) <= 15 then damageKita = damageKita * 3; isCrit = true end
  elseif senjata_dipakai == "Pistol Pemula" or string.find(senjata_dipakai, "Pistol") then
    damageKita = math.random(10, 25)
  else
    local ds = data_senjata[senjata_dipakai]
    if ds then damageKita = math.random(ds.min, ds.max) end
  end
  if damageKita < 1 then damageKita = 1 end
  return damageKita, isCrit
end
autoShootMisiRunnable = luajava.createProxy("java.lang.Runnable", {
    run = function()
      if in_misi and player.hp > 0 then
        local max_jarak = 60
        if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
        local diserang = false
        for _, musuh in ipairs(musuh_misi_list) do
          if musuh.hp > 0 and musuh.jarak <= max_jarak then
            if body_armor_aktif then
              getar(100)
              mainkanEfekPertempuran((player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3")
              bicaraCustom(musuh.nama .. " menembak, tapi peluru ditahan Body Armor!")
              diserang = true
              break
            else
              getar(300)
              mainkanEfekPertempuran((player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3")
              player.hp = player.hp - math.random(musuh.d_min, musuh.d_max)
              bicaraCustom(musuh.nama .. " menyerang! Darah sisa " .. player.hp)
              diserang = true
              if player.hp <= 0 then catatKematian(musuh.nama) end
              break
            end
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
  if not in_helicopter and not in_tank then mainkanSuaraLariPemain() end
  local max_jarak = 60
  if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
  if in_tank then max_jarak = 200 end
  local radarDimainkan = false
  local enemy_in_range = false
  for _, m in ipairs(musuh_misi_list) do
    if m.hp > 0 and m.arah == arah_tujuan then
      m.jarak = m.jarak - 15
      if m.jarak <= max_jarak then
        enemy_in_range = true
        if m.jarak > (max_jarak - 15) then
          if not radarDimainkan then
            local now = System.currentTimeMillis()
            if now - waktu_radar_terakhir > 1500 then
              playRadar()
              bicaraCustom("Musuh masuk di jangkauan radar!")
              waktu_radar_terakhir = now
            end
            radarDimainkan = true
          end
        end
      end
    end
  end
  return enemy_in_range
end
tampilkanAksiMiliterUI = function()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local idx_negara = (chapter_misi_aktif - 1) % 15 + 1
  local nama_negara = nama_negara_chapter[idx_negara] or "Negara Asing"
  local labelJudul = buatTeks("--- AKSI MILITER CHAPTER " .. chapter_misi_aktif .. " ---")
  labelJudul.setGravity(1)
  labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
  labelJudul.setTextSize(18)
  layout.addView(labelJudul)
  local teksStatus = luajava.newInstance("android.widget.TextView", ctx)
  teksStatus.setTextSize(16)
  teksStatus.setPadding(10, 10, 10, 20)
  local function updateStatusUI()
    local status_hp = body_armor_aktif and "[Body Armor Aktif]" or ("Darah: " .. player.hp)
    teksStatus.setText("Target: " .. nama_negara .. "\nSisa Tentara: " .. sisa_musuh_misi .. "\nStatus: " .. status_hp)
  end
  updateStatusUI()
  layout.addView(teksStatus)
  layout.addView(buatTeks("Senjata Aktif: " .. senjata_dipakai))
  layout.addView(buatTombol("Barat", function() if in_tank or in_helicopter then mulaiAutoGerak("Barat", "misi") else gerakMisi("Barat", false) end end))
  layout.addView(buatTombol("Timur", function() if in_tank or in_helicopter then mulaiAutoGerak("Timur", "misi") else gerakMisi("Timur", false) end end))
  layout.addView(buatTombol("Utara", function() if in_tank or in_helicopter then mulaiAutoGerak("Utara", "misi") else gerakMisi("Utara", false) end end))
  layout.addView(buatTombol("Selatan", function() if in_tank or in_helicopter then mulaiAutoGerak("Selatan", "misi") else gerakMisi("Selatan", false) end end))
  layout.addView(buatTombol("Tembak", function()
        getar(200)
        if in_tank then mainkanEfek("roket.mp3")
        elseif in_helicopter then mainkanEfek("senjatamusuh2.nzr.mp3")
        else
          if senjata_dipakai == "Bazooka" then mainkanEfek("Bazook.mp3")
          elseif senjata_dipakai == "Killer 7 Magnum" then mainkanEfek("killer 7 Magnum.mp3")
          elseif senjata_dipakai == "Sniper Rifle" or senjata_dipakai == "Sniper" then mainkanEfek("sniper rifle sound effect.mp3")
          elseif senjata_dipakai == "AK-47" then mainkanEfek("AK 47.mp3")
          else mainkanEfek("senjatasaya4.nzr.mp3") end
        end
        local max_jarak = 60
        if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
        if in_tank then max_jarak = 200 end
        for _, m in ipairs(musuh_misi_list) do
          if m.hp > 0 and m.jarak <= max_jarak and m.arah == arah_terakhir then
            local damageKita, isCrit = hitungDamagePemain(m.max_hp)
            m.hp = m.hp - damageKita
            if m.hp <= 0 then
              mainkanEfek("musuhmati.nzr.mp3")
              if isCrit then bicaraCustom("Kritikal mematikan! Berhasil membunuh " .. m.nama) else bicaraCustom("Berhasil membunuh " .. m.nama) end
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
                if chapter_misi_aktif == chapter_sekarang and chapter_sekarang < 40 then chapter_sekarang = chapter_sekarang + 1 end
                simpanData()
                tutupSemuaDialog()
                hentikanSemuaSuaraArena()
                local layoutSelesai = luajava.newInstance("android.widget.LinearLayout", ctx)
                layoutSelesai.setOrientation(1)
                layoutSelesai.setPadding(30, 30, 30, 30)
                local txtSelesai = buatTeks("--- Chapter Selesai ---\nKamu mendapatkan uang Rp" .. reward)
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
                return
              end
            else
              mainkanEfek("musuhmenjerit.nzr.mp3")
              if isCrit then bicaraCustom("Serangan Kritikal! Sisa darah musuh " .. m.hp) else bicaraCustom("Kena! Sisa darah musuh " .. m.hp) end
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
        if ada_musuh then bicaraCustom("Radar Peta: " .. teks) else bicaraCustom("Peta bersih.") end
  end))
  layout.addView(buatTombol("Tindakan", function()
        local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
        layoutTindakan.setOrientation(1)
        layoutTindakan.setPadding(20, 20, 20, 20)
        local labelTindakan = buatTeks("--- TINDAKAN ---")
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
                          bicaraCustom("Bom meledak di area 150 meter! " .. kill_count .. " tentara hancur lebur.")
                          updateStatusUI()
                          if sisa_musuh_misi <= 0 then
                            in_misi = false
                            body_armor_aktif = false
                            in_tank = false
                            in_helicopter = false
                            local reward = hadiah_chapter_list[chapter_misi_aktif] or (chapter_misi_aktif * 1000000)
                            player.uang = player.uang + reward
                            if chapter_misi_aktif == chapter_sekarang and chapter_sekarang < 40 then chapter_sekarang = chapter_sekarang + 1 end
                            simpanData()
                            tutupSemuaDialog()
                            hentikanSemuaSuaraArena()
                            local layoutSelesai = luajava.newInstance("android.widget.LinearLayout", ctx)
                            layoutSelesai.setOrientation(1)
                            layoutSelesai.setPadding(30, 30, 30, 30)
                            local txtSelesai = buatTeks("--- Chapter Selesai ---\nKamu mendapatkan uang Rp" .. reward)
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
                            return
                          end
                        else
                          bicaraCustom("Bom meledak di area 150 meter, tapi tidak ada musuh di dalam jangkauan.")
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
                  player.hp = player.hp + 30
                  if player.hp > 100 then player.hp = 100 end
                  simpanData()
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
        layoutTindakan.addView(buatTombol("Rudal (Beta)", function() bicaraCustom("Fitur rudal masih beta. Tunggu di kemudian hari.") end))
        layoutTindakan.addView(buatTombol("Koper", function() dialogTindakan.dismiss(); tampilkanKoper() end))
        layoutTindakan.addView(buatTombol("Mundur dari Misi", function()
              local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
              layKonf.setOrientation(1)
              layKonf.setPadding(20, 20, 20, 20)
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
                    tampilkanMenuUtama()
              end))
              layKonf.addView(buatTombol("Tidak", function() dKonf.dismiss() end))
              tampilkanDialog(dKonf)
        end))
        layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end))
        tampilkanDialog(dialogTindakan)
  end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  local dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
  dialogBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
        onCancel = function(d)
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
  total_musuh_chapter = 100 + ((chapter_misi_aktif - 1) * 20)
  sisa_musuh_misi = total_musuh_chapter
  musuh_misi_list = {}
  in_tank = false
  in_helicopter = false
  local idx_negara = (chapter_misi_aktif - 1) % 15 + 1
  local negara = nama_negara_chapter[idx_negara] or "Negara Asing"
  local arah_opsi = {"Utara", "Selatan", "Timur", "Barat"}
  local base_hp = chapter_misi_aktif * 3
  if base_hp >= 100 then base_hp = 99 end
  for i = 1, total_musuh_chapter do
    local is_general = (i == total_musuh_chapter)
    local cur_hp = is_general and 100 or base_hp
    local nama_musuh = is_general and ("Jenderal " .. negara) or ("Tentara " .. negara .. " " .. i)
    table.insert(musuh_misi_list, {
        nama = nama_musuh, hp = cur_hp, max_hp = cur_hp, jarak = math.random(50, 400),
        arah = arah_opsi[math.random(1, 4)], d_min = 5 + chapter_misi_aktif, d_max = 15 + chapter_misi_aktif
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
  layout.setPadding(20, 20, 20, 20)
  local lbl = buatTeks("--- MISI ---")
  lbl.setGravity(1)
  lbl.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(lbl)
  local ch = chapter_sekarang
  if ch > 40 then ch = 40 end
  local idx_negara = (ch - 1) % 15 + 1
  local nama_negara = nama_negara_chapter[idx_negara] or "Negara Asing"
  layout.addView(buatTombol("Chapter " .. ch .. " " .. nama_negara, function()
        if pref.getBoolean("temp_armor_checked", false) then
          if koper.armor > 0 then koper.armor = koper.armor - 1; body_armor_aktif = true else body_armor_aktif = false end
        else body_armor_aktif = false end
        pref.edit().putBoolean("temp_armor_checked", false).commit()
        simpanData()
        tutupSemuaDialog()
        chapter_misi_aktif = ch
        mulaiAksiMiliter()
  end))
  local chkArmorMisi = luajava.newInstance("android.widget.Switch", ctx)
  local armor_diaktifkan = pref.getBoolean("temp_armor_checked", false)
  local function updateChkArmorMisi()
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
  end
  updateChkArmorMisi()
  chkArmorMisi.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
        onCheckedChanged = function(btn, isChecked)
          if koper.armor > 0 then armor_diaktifkan = isChecked; pref.edit().putBoolean("temp_armor_checked", armor_diaktifkan).commit() else btn.setChecked(false) end
        end
  }))
  chkArmorMisi.setTextSize(16)
  chkArmorMisi.setPadding(10, 20, 10, 20)
  layout.addView(chkArmorMisi)
  layout.addView(buatTombol("Kembali", function() body_armor_aktif = false; tutupSemuaDialog(); tampilkanMenuUtama() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
tampilkanKoperUI = function(dialogLama)
  if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) end
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local labelKoper = buatTeks("--- KOPER ---")
  labelKoper.setGravity(1)
  labelKoper.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelKoper)
  local status_text = ""
  if player.hp >= 100 then status_text = "Penuh" elseif player.hp >= 80 then status_text = "Cukup Penuh"
  elseif player.hp >= 60 then status_text = "Sedang" elseif player.hp >= 40 then status_text = "Cukup Sedang"
  elseif player.hp >= 20 then status_text = "Kritis" else status_text = "Sangat Kritis" end
  layout.addView(buatTeks("Status Darah: " .. status_text .. " (" .. player.hp .. "/100)"))
  layout.addView(buatTeks("Keperluan Umum:"))
  local dialogBaru
  layout.addView(buatTombol("Gunakan Transfusi Darah +30", function()
        if koper.darah > 0 then
          if player.hp >= 100 then
            bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
          else
            koper.darah = koper.darah - 1
            player.hp = player.hp + 30
            if player.hp > 100 then player.hp = 100 end
            simpanData()
            bicaraCustom("Transfusi dipakai. Darah: " .. player.hp .. "/100")
            tampilkanKoperUI(dialogBaru)
          end
        else bicaraCustom("Tidak ada transfusi darah.") end
  end))
  layout.addView(buatTeks("Senjata:"))
  local checkBoxes = {}
  for i, senjata in ipairs(koper.senjata) do
    local cb = luajava.newInstance("android.widget.CheckBox", ctx)
    cb.setText(senjata)
    cb.setTextSize(16)
    if senjata == senjata_dipakai then cb.setChecked(true) end
    cb.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
          onCheckedChanged = function(btn, isChecked)
            if isChecked then
              senjata_dipakai = senjata
              simpanData()
              bicaraCustom(senjata .. " sekarang digunakan.")
              for _, otherCb in ipairs(checkBoxes) do if otherCb ~= btn then otherCb.setChecked(false) end end
            elseif senjata_dipakai == senjata then
              btn.setChecked(true)
            end
          end
    }))
    table.insert(checkBoxes, cb)
    layout.addView(cb)
  end
  layout.addView(buatTombol("Kembali", function()
        if dialogBaru ~= nil then pcall(function() dialogBaru.dismiss() end) end
        if not in_arena and not in_misi then tutupSemuaDialog(); tampilkanMenuUtama() end
  end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
  tampilkanDialog(dialogBaru)
end
tampilkanKoper = function()
  bicara("Menu koper dibuka.")
  tampilkanKoperUI(nil)
end
tampilkanJualItemUI = function(dialogLama)
  if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) end
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local lbl = buatTeks("--- JUAL ITEM ---")
  lbl.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(lbl)
  layout.addView(buatTeks("Uang Anda: Rp" .. player.uang))
  local dBaru
  local weapon_prices = { ["Pisau Tempur"] = 25000, ["Sniper Rifle"] = 0, ["AK-47"] = 1250000, ["Sniper"] = 2500000, ["Killer 7 Magnum"] = 50000000, ["Bazooka"] = 500000000 }
  layout.addView(buatTeks("Senjata (Klik untuk jual):"))
  for i, s in ipairs(koper.senjata) do
    if s ~= "Pistol Pemula" then
      layout.addView(buatTombol(s .. " (Harga Jual: Rp" .. (weapon_prices[s] or 0) .. ")", function()
            local layKonf = luajava.newInstance("android.widget.LinearLayout", ctx)
            layKonf.setOrientation(1)
            layKonf.setPadding(20, 20, 20, 20)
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
    lay.setPadding(20, 20, 20, 20)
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
            else bicaraCustom("Jumlah tidak valid atau melebihi stock.") end
          else bicaraCustom("Masukkan jumlah.") end
    end))
    lay.addView(buatTombol("Batal", function() d.dismiss() end))
    tampilkanDialog(d)
  end
  local btnDarah = buatTombol("Transfusi Darah (Stock: " .. koper.darah .. " | Harga Jual: Rp100)", function()
      if koper.darah > 0 then dialogJual("Transfusi Darah", 100, koper.darah, function(j) koper.darah = koper.darah - j end) end
  end)
  if koper.darah <= 0 then btnDarah.setEnabled(false) end
  layout.addView(btnDarah)
  local btnBom = buatTombol("Bom (Stock: " .. koper.bom .. " | Harga Jual: Rp150.000)", function()
      if koper.bom > 0 then dialogJual("Bom", 150000, koper.bom, function(j) koper.bom = koper.bom - j end) end
  end)
  if koper.bom <= 0 then btnBom.setEnabled(false) end
  layout.addView(btnBom)
  local btnArmor = buatTombol("Body Armor (Stock: " .. koper.armor .. " | Harga Jual: Rp10.000.000)", function()
      if koper.armor > 0 then dialogJual("Body Armor", 10000000, koper.armor, function(j) koper.armor = koper.armor - j end) end
  end)
  if koper.armor <= 0 then btnArmor.setEnabled(false) end
  layout.addView(btnArmor)
  layout.addView(buatTombol("Kembali", function()
        if dBaru ~= nil then pcall(function() dBaru.dismiss() end) end
        tampilkanPusatLogistikUI(nil)
  end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  dBaru = AlertDialog.Builder(ctx).setView(scroll).create()
  dBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", { onCancel = function(d) tampilkanPusatLogistikUI(nil) end }))
  tampilkanDialog(dBaru)
end
tampilkanPusatLogistikUI = function(dialogLama)
  if dialogLama ~= nil then pcall(function() dialogLama.dismiss() end) else mainkanBGM("background3.nzr.mp3") end
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local labelToko = buatTeks("--- PUSAT LOGISTIK ---")
  labelToko.setGravity(1)
  labelToko.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelToko)
  layout.addView(buatTeks("Uang Anda: Rp" .. player.uang))
  layout.addView(buatTeks("Senjata yang dibeli: " .. table.concat(koper.senjata, ", ")))
  local dialogBaru
  layout.addView(buatTombol("Jual Item", function() tampilkanJualItemUI(dialogBaru) end))
  local daftarBeli = {
    {"Pisau Tempur", 50000, "Senjata tajam jarak dekat."}, {"Sniper Rifle", 0, "Senapan presisi jarak jauh (Gratis)."},
    {"AK-47", 2500000, "Senapan serbu otomatis andalan."}, {"Sniper", 5000000, "Senapan runduk kelas atas yang mematikan."},
    {"Killer 7 Magnum", 100000000, "Senjata legendaris dengan daya tembak luar biasa mematikan."},
    {"Bazooka", 1000000000, "Satu tembakan langsung mematikan."}
  }
  for i, item in ipairs(daftarBeli) do
    local btnBeli = buatTombol("Beli " .. item[1] .. " (Rp" .. item[2] .. ")\n- " .. item[3], function()
        local harga = tonumber(item[2])
        if player.uang >= harga then
          player.uang = player.uang - harga
          table.insert(koper.senjata, item[1])
          simpanData()
          mainkanEfek("dapat uang.ogg")
          bicaraCustom(item[1] .. " dibeli.")
          tampilkanPusatLogistikUI(dialogBaru)
        else bicaraCustom("Uang tidak cukup.") end
    end)
    local punya = false
    for _, s in ipairs(koper.senjata) do if s == item[1] then punya = true end end
    if punya then btnBeli.setEnabled(false); btnBeli.setText(item[1] .. " [SUDAH DIBELI]") end
    layout.addView(btnBeli)
  end
  layout.addView(buatTombol("Beli Transfusi Darah (Rp2.000 / 10 Item)\n- Memulihkan darah saat darurat.", function()
        if player.uang >= 2000 then
          player.uang = player.uang - 2000; koper.darah = koper.darah + 10; simpanData()
          mainkanEfek("dapat uang.ogg"); bicaraCustom("10 Transfusi Darah berhasil dibeli."); tampilkanPusatLogistikUI(dialogBaru)
        else bicaraCustom("Uang tidak cukup.") end
  end))
  layout.addView(buatTombol("Beli Bom (Rp300.000 / 1 Item)\n- Menghancurkan musuh dalam jangkauan luas.", function()
        if player.uang >= 300000 then
          player.uang = player.uang - 300000; koper.bom = koper.bom + 1; simpanData()
          mainkanEfek("dapat uang.ogg"); bicaraCustom("Bom berhasil dibeli."); tampilkanPusatLogistikUI(dialogBaru)
        else bicaraCustom("Uang tidak cukup.") end
  end))
  layout.addView(buatTombol("Beli Body Armor (Rp20.000.000 / 1 Item)\n- Menahan serangan peluru biasa.", function()
        if player.uang >= 20000000 then
          player.uang = player.uang - 20000000; koper.armor = koper.armor + 1; simpanData()
          mainkanEfek("dapat uang.ogg"); bicaraCustom("Body Armor berhasil dibeli."); tampilkanPusatLogistikUI(dialogBaru)
        else bicaraCustom("Uang tidak cukup.") end
  end))
  layout.addView(buatTombol("Kembali", function()
        if dialogBaru ~= nil then pcall(function() dialogBaru.dismiss() end) end
        if in_arena then
          if set_lagu_copyright then mainkanBGM("The Reason (256kbps).mp3")
          else local bgmArena = {"Free Hybrid Noir Music Justify the Lie Royalty Free (320kbps).mp3", "Ultra by Savfk [CC-BY royalty free music - intense epic sci-fi] (320kbps).mp3", "background3.nzr.mp3"}
            mainkanBGM(bgmArena[math.random(1, #bgmArena)]) end
        elseif in_misi then mainkanBGM("Signal to Noise (320kbps).mp3")
        else mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama() end
  end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  dialogBaru = AlertDialog.Builder(ctx).setView(scroll).create()
  dialogBaru.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
        onCancel = function(d)
          if in_arena then
            if set_lagu_copyright then mainkanBGM("The Reason (256kbps).mp3")
            else local bgmArena = {"Free Hybrid Noir Music Justify the Lie Royalty Free (320kbps).mp3", "Ultra by Savfk [CC-BY royalty free music - intense epic sci-fi] (320kbps).mp3", "background3.nzr.mp3"}
              mainkanBGM(bgmArena[math.random(1, #bgmArena)]) end
          elseif in_misi then mainkanBGM("Signal to Noise (320kbps).mp3")
          else mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama() end
        end
  }))
  tampilkanDialog(dialogBaru)
end

-- [DIPERBARUI] Jalur file backup
local folder_backup = "/sdcard/Download/project/Battlefield Frontline/Backup/"
local f_backup = luajava.newInstance("java.io.File", folder_backup)
if not f_backup.exists() then f_backup.mkdirs() end
local file_backup = folder_backup .. "backup_battle.txt"

local function tampilkanPencadanganPemulihan()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  layout.addView(buatTeks("--- CADANGKAN & PULIHKAN ---"))
  layout.addView(buatTeks("Pencadangan akan disimpan dalam file:\n" .. file_backup))
  layout.addView(buatTombol("Cadangkan Data", function()
        local confLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
        confLayout.setOrientation(1); confLayout.setPadding(20, 20, 20, 20)
        confLayout.addView(buatTeks("Apakah Anda ingin mencadangkan data ke file?"))
        local dialogConf = AlertDialog.Builder(ctx).setView(confLayout).create()
        confLayout.addView(buatTombol("Cadangkan", function()
              dialogConf.dismiss()
              pcall(function()
                  local saved_senjata = table.concat(koper.senjata, ",")
                  local temp_mati = {}
                  for k, v in pairs(riwayat_mati) do table.insert(temp_mati, k .. "=" .. v) end
                  local formatTeks = string.format("email:%s\nnama:%s\nsandi:%s\ngender:%s\nhp:%d\nuang:%d\nbom:%d\ndarah:%d\nsenjata_dipakai:%s\nsenjata_list:%s\nset_getar:%s\nset_sfx:%s\nset_bgm:%s\nvolMusik:%f\nvolEfek:%f\nwaktu_klaim_harian:%s\ntts_engine:%s\ntts_voice:%s\ntts_speed:%f\ntts_pitch:%f\nchapter_sekarang:%d\narmor:%d\nset_lagu_copyright:%s\nset_medan_perang:%s\ntotal_kill:%d\nriwayat_mati:%s",
                    player.email, player.nama, player.sandi, player.gender, player.hp, player.uang, koper.bom, koper.darah, senjata_dipakai, saved_senjata, tostring(set_getar), tostring(set_sfx), tostring(set_bgm), volMusik, volEfek, tostring(waktu_klaim_harian), tts_engine, tts_voice, tts_speed, tts_pitch, chapter_sekarang, koper.armor, tostring(set_lagu_copyright), tostring(set_medan_perang), player.total_kill, table.concat(temp_mati, ","))
                  local bytes = luajava.newInstance("java.lang.String", formatTeks).getBytes()
                  local encrypted = Base64.encodeToString(bytes, 0)
                  local io_file = io.open(file_backup, "w")
                  if io_file then io_file:write(encrypted); io_file:close(); bicaraCustom("Data berhasil dicadangkan ke " .. file_backup)
                  else bicaraCustom("Gagal menyimpan file cadangan.") end
              end)
        end))
        confLayout.addView(buatTombol("Batal", function() dialogConf.dismiss() end))
        tampilkanDialog(dialogConf)
  end))
  layout.addView(buatTombol("Pulihkan Data", function()
        local confLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
        confLayout.setOrientation(1); confLayout.setPadding(20, 20, 20, 20)
        confLayout.addView(buatTeks("Apakah Anda ingin memulihkan data dari file? File lama akan ditimpa jika mencadangkan lagi."))
        local dialogConf = AlertDialog.Builder(ctx).setView(confLayout).create()
        confLayout.addView(buatTombol("Pulihkan", function()
              dialogConf.dismiss()
              pcall(function()
                  local f = io.open(file_backup, "r")
                  if not f then bicaraCustom("File cadangan tidak ditemukan di folder perangkat."); return end
                  local teksBck = f:read("*a"); f:close()
                  if teksBck == nil or teksBck == "" then bicaraCustom("File cadangan kosong atau tidak valid."); return end
                  local bytes = Base64.decode(teksBck, 0)
                  local decrypted = luajava.newInstance("java.lang.String", bytes).toString()
                  local dataCadangan = {}
                  for baris in string.gmatch(decrypted, "[^\r\n]+") do
                    local k, v = string.match(baris, "([^:]+):(.*)")
                    if k then dataCadangan[k] = v end
                  end
                  if dataCadangan["email"] ~= player.email then bicaraCustom("Gagal memulihkan, akun berbeda."); return end
                  player.nama = dataCadangan["nama"] or player.nama
                  player.gender = dataCadangan["gender"] or player.gender
                  player.hp = tonumber(dataCadangan["hp"]) or player.hp
                  player.uang = tonumber(dataCadangan["uang"]) or player.uang
                  player.total_kill = tonumber(dataCadangan["total_kill"]) or player.total_kill
                  if dataCadangan["riwayat_mati"] and dataCadangan["riwayat_mati"] ~= "" then
                    riwayat_mati = {}
                    for mk, mv in string.gmatch(dataCadangan["riwayat_mati"], "([^,]+)=([^,]+)") do riwayat_mati[mk] = tonumber(mv) end
                  end
                  koper.bom = tonumber(dataCadangan["bom"]) or koper.bom
                  koper.darah = tonumber(dataCadangan["darah"]) or koper.darah
                  koper.armor = tonumber(dataCadangan["armor"]) or koper.armor
                  senjata_dipakai = dataCadangan["senjata_dipakai"] or senjata_dipakai
                  if dataCadangan["senjata_list"] and dataCadangan["senjata_list"] ~= "" then koper.senjata = splitString(dataCadangan["senjata_list"], ",") end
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
                  if dataCadangan["set_lagu_copyright"] ~= nil then set_lagu_copyright = (dataCadangan["set_lagu_copyright"] == "true") end
                  if dataCadangan["set_medan_perang"] ~= nil then set_medan_perang = (dataCadangan["set_medan_perang"] == "true") end
                  simpanData(); inisialisasiTTS(); bicaraCustom("Statistik berhasil dipulihkan dari file.")
              end)
        end))
        confLayout.addView(buatTombol("Batal", function() dialogConf.dismiss() end))
        tampilkanDialog(dialogConf)
  end))
  local dialogMenu = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(buatTombol("Kembali", function() dialogMenu.dismiss(); tampilkanPengaturan() end))
  tampilkanDialog(dialogMenu)
end
local function tampilkanTentangDeveloper()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local title = buatTeks("--- TENTANG DEVELOPER ---")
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
  end))
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(buatTombol("Kembali", function() dialog.dismiss() end))
  tampilkanDialog(dialog)
end
tampilkanPengaturanUmum = function()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local labelJudul = buatTeks("--- PENGATURAN UMUM ---")
  labelJudul.setGravity(1)
  labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelJudul)
  local chkGetar = luajava.newInstance("android.widget.Switch", ctx)
  chkGetar.setText("Aktifkan Getaran")
  chkGetar.setTextSize(16)
  chkGetar.setChecked(set_getar)
  chkGetar.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", { onCheckedChanged = function(btn, isChecked) set_getar = isChecked; simpanData() end }))
  layout.addView(chkGetar)
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(buatTombol("Kembali", function() dialog.dismiss(); tampilkanPengaturan() end))
  tampilkanDialog(dialog)
end
tampilkanPilihSuara = function()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local labelJudul = buatTeks("--- PILIH SUARA ---")
  labelJudul.setGravity(1)
  labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelJudul)
  local editCari = luajava.newInstance("android.widget.EditText", ctx)
  editCari.setHint("Cari Suara...")
  layout.addView(editCari)
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  local listLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
  listLayout.setOrientation(1)
  scroll.addView(listLayout)
  local allVoices = {}
  if myTTS ~= nil then
    pcall(function()
        local voices = myTTS.getVoices()
        if voices ~= nil then
          local iter = voices.iterator()
          while iter.hasNext() do local v = iter.next(); table.insert(allVoices, {name = v.getName(), locale = v.getLocale().toString()}) end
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
              tts_voice = v.name; simpanData(); setTTSVoice(tts_voice); bicaraCustom("Suara berhasil dipilih."); renderVoices(keyword)
        end))
        count = count + 1
      end
    end
    if count == 0 then listLayout.addView(buatTeks("Tidak ada suara yang ditemukan.")) end
  end
  layout.addView(buatTombol("Cari Suara", function() renderVoices(editCari.getText().toString()) end))
  layout.addView(buatTombol("Kembali", function() if dialog then dialog.dismiss() end; tampilkanPengaturanTTS() end))
  layout.addView(scroll)
  renderVoices("")
  dialog = AlertDialog.Builder(ctx).setView(layout).create()
  tampilkanDialog(dialog)
end
tampilkanPengaturanTTS = function()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local labelJudul = buatTeks("--- PENGATURAN NARATOR TTS ---")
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
        for i = 0, size - 1 do local info = engines.get(i); listEngines.add(info.label .. " (" .. info.name .. ")"); table.insert(enginePackages, info.name) end
    end)
  end
  local adapter = luajava.newInstance("android.widget.ArrayAdapter", ctx, 17367048, listEngines)
  adapter.setDropDownViewResource(17367049)
  spinnerTTS.setAdapter(adapter)
  local currentSelection = 0
  for idx, pkg in ipairs(enginePackages) do if pkg == tts_engine then currentSelection = idx - 1; break end end
  spinnerTTS.setSelection(currentSelection)
  local dialog
  spinnerTTS.setOnItemSelectedListener(luajava.createProxy("android.widget.AdapterView$OnItemSelectedListener", {
        onItemSelected = function(parent, view, position, id)
          local selectedPkg = enginePackages[position + 1]
          if tts_engine ~= selectedPkg then tts_engine = selectedPkg; tts_voice = ""; simpanData(); inisialisasiTTS() end
        end,
        onNothingSelected = function(parent) end
  }))
  layout.addView(spinnerTTS)
  layout.addView(buatTombol("Pilih Suara", function() dialog.dismiss(); tampilkanPilihSuara() end))
  layout.addView(buatTeks("Kecepatan (10-200%):"))
  local sliderSpeed = luajava.newInstance("android.widget.SeekBar", ctx)
  sliderSpeed.setMax(200)
  sliderSpeed.setProgress(math.floor(tts_speed * 100))
  sliderSpeed.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
        onProgressChanged = function(sb, prog)
          tts_speed = prog / 100
          if tts_speed < 0.1 then tts_speed = 0.1 end
          pref.edit().putFloat("tts_speed", tts_speed).commit()
          if myTTS ~= nil then pcall(function() myTTS.setSpeechRate(tts_speed) end) end
        end,
        onStartTrackingTouch = function(sb) end, onStopTrackingTouch = function(sb) end
  }))
  layout.addView(sliderSpeed)
  layout.addView(buatTeks("Nada (10-200%):"))
  local sliderPitch = luajava.newInstance("android.widget.SeekBar", ctx)
  sliderPitch.setMax(200)
  sliderPitch.setProgress(math.floor(tts_pitch * 100))
  sliderPitch.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
        onProgressChanged = function(sb, prog)
          tts_pitch = prog / 100
          if tts_pitch < 0.1 then tts_pitch = 0.1 end
          pref.edit().putFloat("tts_pitch", tts_pitch).commit()
          if myTTS ~= nil then pcall(function() myTTS.setPitch(tts_pitch) end) end
        end,
        onStartTrackingTouch = function(sb) end, onStopTrackingTouch = function(sb) end
  }))
  layout.addView(sliderPitch)
  layout.addView(buatTombol("Putar Contoh", function() bicaraCustom("Ini adalah contoh TTS dari game Battlefield Frontline") end))
  layout.addView(buatTombol("Kembali", function() dialog.dismiss(); tampilkanPengaturan() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  dialog = AlertDialog.Builder(ctx).setView(scroll).create()
  tampilkanDialog(dialog)
end
tampilkanPengaturanAudio = function()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local labelJudul = buatTeks("--- PENGATURAN AUDIO ---")
  labelJudul.setGravity(1)
  labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelJudul)
  local chkBgm = luajava.newInstance("android.widget.Switch", ctx)
  chkBgm.setText("Aktifkan Background Musik")
  chkBgm.setTextSize(16)
  chkBgm.setChecked(set_bgm)
  chkBgm.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
        onCheckedChanged = function(btn, isChecked)
          set_bgm = isChecked; simpanData()
          if not set_bgm then hentikanBGM() else mainkanBGM("background1.nzr.mp3") end
        end
  }))
  layout.addView(chkBgm)
  local chkSfx = luajava.newInstance("android.widget.Switch", ctx)
  chkSfx.setText("Aktifkan Sound Effects")
  chkSfx.setTextSize(16)
  chkSfx.setChecked(set_sfx)
  chkSfx.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", { onCheckedChanged = function(btn, isChecked) set_sfx = isChecked; simpanData() end }))
  layout.addView(chkSfx)
  local chkMedanPerang = luajava.newInstance("android.widget.Switch", ctx)
  chkMedanPerang.setText("Aktifkan Suara Medan Perang")
  chkMedanPerang.setTextSize(16)
  chkMedanPerang.setChecked(set_medan_perang)
  chkMedanPerang.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
        onCheckedChanged = function(btn, isChecked)
          set_medan_perang = isChecked; simpanData()
          if not set_medan_perang then stopMedanPerang() else if in_arena or in_misi then playMedanPerang() end end
        end
  }))
  layout.addView(chkMedanPerang)
  local chkLaguCopy = luajava.newInstance("android.widget.Switch", ctx)
  chkLaguCopy.setText("Aktifkan Lagu Copyright (Arena)")
  chkLaguCopy.setTextSize(16)
  chkLaguCopy.setChecked(set_lagu_copyright)
  chkLaguCopy.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
        onCheckedChanged = function(btn, isChecked)
          set_lagu_copyright = isChecked; simpanData()
          if in_arena then
            if set_lagu_copyright then mainkanBGM("The Reason (256kbps).mp3")
            else local bgmArena = {"Free Hybrid Noir Music Justify the Lie Royalty Free (320kbps).mp3", "Ultra by Savfk [CC-BY royalty free music - intense epic sci-fi] (320kbps).mp3", "background3.nzr.mp3"}
              mainkanBGM(bgmArena[math.random(1, #bgmArena)]) end
          end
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
          volMusik = prog / 100; pref.edit().putFloat("volMusik", volMusik).commit()
          if bgmPlayer ~= nil then bgmPlayer.setVolume(volMusik, volMusik) end
        end,
        onStartTrackingTouch = function(sb) end, onStopTrackingTouch = function(sb) end
  }))
  layout.addView(sliderBGM)
  layout.addView(buatTeks("Volume Sound Effects (0-100%):"))
  local sliderSFX = luajava.newInstance("android.widget.SeekBar", ctx)
  sliderSFX.setMax(100)
  sliderSFX.setProgress(math.floor(volEfek * 100))
  sliderSFX.setOnSeekBarChangeListener(luajava.createProxy("android.widget.SeekBar$OnSeekBarChangeListener", {
        onProgressChanged = function(sb, prog)
          volEfek = prog / 100; pref.edit().putFloat("volEfek", volEfek).commit()
          if heliPlayer ~= nil then heliPlayer.setVolume(volEfek, volEfek) end
          if tankPlayer ~= nil then tankPlayer.setVolume(0.1, 0.1) end
          if nw_running_player ~= nil then nw_running_player.setVolume(volEfek, volEfek) end
          if medanPerangPlayer ~= nil then medanPerangPlayer.setVolume(volEfek, volEfek) end
        end,
        onStartTrackingTouch = function(sb) end, onStopTrackingTouch = function(sb) end
  }))
  layout.addView(sliderSFX)
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(buatTombol("Kembali", function() dialog.dismiss(); tampilkanPengaturan() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  dialog.setView(scroll)
  tampilkanDialog(dialog)
end
tampilkanPengaturan = function()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(40, 40, 40, 40)
  local labelJudul = buatTeks("--- PENGATURAN ---")
  labelJudul.setGravity(1)
  labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelJudul)
  local dialogMenu = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(buatTombol("Pengaturan Umum", function() dialogMenu.dismiss(); tampilkanPengaturanUmum() end))
  layout.addView(buatTombol("Pengaturan Narator TTS", function() dialogMenu.dismiss(); tampilkanPengaturanTTS() end))
  layout.addView(buatTombol("Pengaturan Audio", function() dialogMenu.dismiss(); tampilkanPengaturanAudio() end))
  layout.addView(buatTombol("Pencadangan dan Pemulihan", function() dialogMenu.dismiss(); tampilkanPencadanganPemulihan() end))
  layout.addView(buatTombol("Kembali", function() dialogMenu.dismiss(); tampilkanMenuUtama() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  dialogMenu.setView(scroll)
  tampilkanDialog(dialogMenu)
end
local function tampilkanKlaimHarian()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(30, 40, 30, 40)
  local labelJudul = buatTeks("--- KLAIM HARIAN ---")
  labelJudul.setGravity(1)
  labelJudul.setTextSize(22)
  labelJudul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(labelJudul)
  local sekarang = os.time()
  local selisih = sekarang - waktu_klaim_harian
  local sisa_detik = 86400 - selisih
  local btnKlaim = luajava.newInstance("android.widget.Button", ctx)
  btnKlaim.setAllCaps(false)
  btnKlaim.setTextSize(18)
  btnKlaim.setPadding(25, 25, 25, 25)
  btnKlaim.setFocusable(true)
  btnKlaim.setClickable(true)
  if selisih >= 86400 then
    btnKlaim.setText("Klaim Rp500.000")
    btnKlaim.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
          onClick = function(v)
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
  scroll.addView(layout)
  tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanProfil()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local lblProfil = buatTeks("--- PROFIL ---")
  lblProfil.setGravity(1)
  lblProfil.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(lblProfil)
  layout.addView(buatTeks("Nama: " .. player.nama))
  layout.addView(buatTeks("Email: " .. player.email))
  layout.addView(buatTeks("Gender:"))
  local spinnerGender = luajava.newInstance("android.widget.Spinner", ctx)
  local listGender = luajava.newInstance("java.util.ArrayList")
  listGender.add("Pria"); listGender.add("Wanita")
  local adapter = luajava.newInstance("android.widget.ArrayAdapter", ctx, 17367048, listGender)
  adapter.setDropDownViewResource(17367049)
  spinnerGender.setAdapter(adapter)
  if player.gender == "Wanita" then spinnerGender.setSelection(1) else spinnerGender.setSelection(0) end
  spinnerGender.setOnItemSelectedListener(luajava.createProxy("android.widget.AdapterView$OnItemSelectedListener", {
        onItemSelected = function(parent, view, position, id)
          if position == 0 then player.gender = "Pria" else player.gender = "Wanita" end
          simpanData()
        end,
        onNothingSelected = function(parent) end
  }))
  layout.addView(spinnerGender)
  layout.addView(buatTombol("Log Out (Keluar Akun)", function()
        bicara("Apakah Anda ingin keluar dari akun?")
        local konfLayout = luajava.newInstance("android.widget.LinearLayout", ctx)
        konfLayout.setOrientation(1)
        konfLayout.setPadding(20, 20, 20, 20)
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
local function prosesMusuhMati(musuh)
  musuh.hp = 0; player.uang = player.uang + 100000; player.total_kill = player.total_kill + 1; simpanData()
  mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", { run = function() musuh.hp = musuh.max_hp; musuh.armor_hp = 100; musuh.armor = (math.random(1, 2) == 1) end }), 60000)
end
autoShootRunnable = luajava.createProxy("java.lang.Runnable", {
    run = function()
      if target_terkunci ~= nil and target_terkunci.hp > 0 and player.hp > 0 and in_arena then
        getar(300)
        local file_kena = (player.gender == "Wanita") and "terkena peluru perempuan.mp3" or "saya terkena peluru.mp3"
        if target_terkunci.senjata == "Bom" then
          local r = math.random(1, 4)
          if r == 1 then
            mainkanEfekPertempuran("bom.nzr.mp3")
            bicaraCustom(target_terkunci.nama .. " melempar BOM!")
            player.hp = 0
          else
            mainkanEfekPertempuran(file_kena)
            if body_armor_aktif then bicaraCustom(target_terkunci.nama .. " menembak, tapi peluru ditahan Body Armor!")
            else player.hp = player.hp - math.random(target_terkunci.d_min, target_terkunci.d_max); bicaraCustom(target_terkunci.nama .. " menembak! Darah sisa " .. player.hp) end
          end
        else
          mainkanEfekPertempuran(file_kena)
          if body_armor_aktif then bicaraCustom("Tembakan " .. target_terkunci.nama .. " ditahan Body Armor!")
          else player.hp = player.hp - math.random(target_terkunci.d_min, target_terkunci.d_max); bicaraCustom(target_terkunci.nama .. " menembak! Darah sisa " .. player.hp) end
        end
        simpanData()
        if player.hp <= 0 then
          catatKematian(target_terkunci.nama)
          getarPanjang()
          local file_mati = (player.gender == "Wanita") and "mati perempuan.mp3" or "KO.nzr.mp3"
          mainkanEfek(file_mati)
          bicaraCustom("Kamu dibunuh oleh " .. target_terkunci.nama .. ".")
          in_arena = false; target_terkunci = nil; in_helicopter = false; in_tank = false; body_armor_aktif = false
          hentikanSemuaSuaraArena()
          pref.edit().putLong("waktu_mati", os.time()).commit()
          player.hp = 100; simpanData()
          mainkanBGM("background1.nzr.mp3")
          tampilkanMenuUtama()
        else mainHandler.postDelayed(autoShootRunnable, 2500) end
      end
    end
})
randomBattleRunnable = luajava.createProxy("java.lang.Runnable", {
    run = function()
      if in_arena then
        local arah_acak = {"Utara", "Selatan", "Timur", "Barat"}
        for i, m in ipairs(musuh_list) do if m.hp > 0 and math.random(1, 100) <= 45 then m.arah = arah_acak[math.random(1, 4)]; m.jarak = math.random(40, 160) end end
        local hidup = {}
        for i, m in ipairs(musuh_list) do if m.hp > 0 then table.insert(hidup, m) end end
        if #hidup >= 2 and math.random(1, 3) == 1 then
          local p1 = hidup[math.random(1, #hidup)]
          local p2 = hidup[math.random(1, #hidup)]
          if p1 ~= p2 then p2.hp = p2.hp - math.random(10, 30); if p2.hp <= 0 then p2.hp = 0; mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", { run = function() p2.hp = p2.max_hp end }), 60000) end end
        end
        mainHandler.postDelayed(randomBattleRunnable, 7000)
      end
    end
})
gerakKeArah = function(arah_tujuan, is_auto)
  arah_terakhir = arah_tujuan
  if not in_helicopter and not in_tank then mainkanSuaraLariPemain() end
  local max_jarak = 60
  if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
  if in_tank then max_jarak = 200 end
  local radarDimainkan = false
  local enemy_in_range = false
  for i, musuh in ipairs(musuh_list) do
    if musuh.hp > 0 and musuh.arah == arah_tujuan then
      musuh.jarak = musuh.jarak - 10
      if musuh.jarak <= max_jarak then
        enemy_in_range = true
        if musuh.jarak > (max_jarak - 10) then
          if not radarDimainkan then
            local now = System.currentTimeMillis()
            if now - waktu_radar_terakhir > 1500 then
              bicaraCustom(musuh.nama .. " masuk di jangkauan radar!")
              playRadar()
              waktu_radar_terakhir = now
            end
            radarDimainkan = true
          end
        end
      end
    end
  end
  return enemy_in_range
end
local function bukaRadar()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  local ada_musuh = false
  local max_jarak = 60
  if senjata_dipakai == "Sniper" or senjata_dipakai == "Sniper Rifle" then max_jarak = 150 end
  if in_tank then max_jarak = 200 end
  for i, musuh in ipairs(musuh_list) do
    if musuh.hp > 0 and musuh.jarak <= max_jarak then
      ada_musuh = true
      layout.addView(buatTombol(musuh.nama .. " - Jarak: " .. musuh.jarak .. "m", function()
            target_terkunci = musuh
            bicaraCustom(musuh.nama .. " terkunci. Bersiap!")
            dialog.dismiss()
            mainHandler.postDelayed(autoShootRunnable, 1500)
      end))
    end
  end
  if not ada_musuh then layout.addView(buatTeks("Tidak ada musuh di radar.")) end
  layout.addView(buatTombol("Batal", function() dialog.dismiss() end))
  tampilkanDialog(dialog)
end
local function tampilkanArena()
  in_arena = true
  arah_terakhir = "Utara"
  target_terkunci = nil
  in_helicopter = false
  in_tank = false
  hentikanSemuaSuaraArena()
  if set_lagu_copyright then mainkanBGM("The Reason (256kbps).mp3")
  else local bgmArena = {"Free Hybrid Noir Music Justify the Lie Royalty Free (320kbps).mp3", "Ultra by Savfk [CC-BY royalty free music - intense epic sci-fi] (320kbps).mp3", "background3.nzr.mp3"}
    mainkanBGM(bgmArena[math.random(1, #bgmArena)]) end
  playMedanPerang()
  playHeli(0.1)
  mainHandler.postDelayed(randomBattleRunnable, 3000)
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  layout.addView(buatTeks("Senjata Aktif: " .. senjata_dipakai))
  layout.addView(buatTombol("Barat", function() if in_tank or in_helicopter then mulaiAutoGerak("Barat", "arena") else gerakKeArah("Barat", false) end end))
  layout.addView(buatTombol("Timur", function() if in_tank or in_helicopter then mulaiAutoGerak("Timur", "arena") else gerakKeArah("Timur", false) end end))
  layout.addView(buatTombol("Utara", function() if in_tank or in_helicopter then mulaiAutoGerak("Utara", "arena") else gerakKeArah("Utara", false) end end))
  layout.addView(buatTombol("Selatan", function() if in_tank or in_helicopter then mulaiAutoGerak("Selatan", "arena") else gerakKeArah("Selatan", false) end end))
  layout.addView(buatTombol("Tembak", function()
        getar(200)
        if target_terkunci == nil then bicaraCustom("Kunci musuh di radar terlebih dahulu.") else
          if in_tank then mainkanEfek("roket.mp3")
          elseif in_helicopter then mainkanEfek("senjatamusuh2.nzr.mp3")
          else
            if senjata_dipakai == "Bazooka" then mainkanEfek("Bazook.mp3")
            elseif senjata_dipakai == "Killer 7 Magnum" then mainkanEfek("killer 7 Magnum.mp3")
            elseif senjata_dipakai == "Sniper Rifle" or senjata_dipakai == "Sniper" then mainkanEfek("sniper rifle sound effect.mp3")
            elseif senjata_dipakai == "AK-47" then mainkanEfek("AK 47.mp3")
            else mainkanEfek("senjatasaya4.nzr.mp3") end
          end
          if target_terkunci.armor then
            if senjata_dipakai == "Bazooka" or senjata_dipakai == "Killer 7 Magnum" or in_tank then
              local armor_dmg = 0
              if senjata_dipakai == "Bazooka" or in_tank then armor_dmg = math.random(10, 16) else armor_dmg = math.random(6, 10) end
              target_terkunci.armor_hp = target_terkunci.armor_hp - armor_dmg
              if target_terkunci.armor_hp <= 0 then
                target_terkunci.armor = false; target_terkunci.hp = 0; local musuh_mati = target_terkunci; target_terkunci = nil
                bicaraCustom("Body armor hancur dan musuh berhasil dibunuh!")
                mainkanEfek("dapat uang.ogg"); prosesMusuhMati(musuh_mati); return
              else bicaraCustom("Serangan mengenai Body Armor musuh!"); return end
            else bicaraCustom("Serangan ditahan oleh Body Armor " .. target_terkunci.nama .. "! Gunakan Killer 7 Magnum atau Bazooka."); return end
          end
          local damageKita, isCrit = hitungDamagePemain(target_terkunci.max_hp)
          target_terkunci.hp = target_terkunci.hp - damageKita
          if target_terkunci.hp <= 0 then
            local musuh_mati = target_terkunci; target_terkunci = nil
            if isCrit then bicaraCustom("Serangan kritikal mematikan!") end
            mainkanEfek("dapat uang.ogg"); prosesMusuhMati(musuh_mati)
          else
            if isCrit then bicaraCustom("Serangan Kritikal! Sisa darah musuh " .. target_terkunci.hp)
            else bicaraCustom("Kena! Sisa darah musuh " .. target_terkunci.hp) end
          end
        end
  end))
  layout.addView(buatTombol("Radar", function() bukaRadar() end))
  layout.addView(buatTombol("Peta", function()
        local teks = ""
        local arah_cek = {"Utara", "Selatan", "Timur", "Barat"}
        local ada_musuh = false
        for _, arah in ipairs(arah_cek) do
          for _, musuh in ipairs(musuh_list) do
            if musuh.hp > 0 and musuh.arah == arah then
              teks = teks .. "Di " .. arah .. " ada " .. musuh.nama .. " berjarak " .. musuh.jarak .. " meter. "
              ada_musuh = true
            end
          end
        end
        if ada_musuh then bicaraCustom(teks) else bicaraCustom("Peta bersih dari musuh.") end
  end))
  layout.addView(buatTombol("Tindakan", function()
        local layoutTindakan = luajava.newInstance("android.widget.LinearLayout", ctx)
        layoutTindakan.setOrientation(1)
        layoutTindakan.setPadding(20, 20, 20, 20)
        local labelJudulTindakan = buatTeks("--- TINDAKAN ---")
        labelJudulTindakan.setGravity(1)
        labelJudulTindakan.setTypeface(Typeface.DEFAULT_BOLD)
        layoutTindakan.addView(labelJudulTindakan)
        local dialogTindakan = AlertDialog.Builder(ctx).setView(layoutTindakan).create()
        layoutTindakan.addView(buatTombol("Lempar Bom (Stock: " .. koper.bom .. ")", function()
              if koper.bom > 0 then
                koper.bom = koper.bom - 1; simpanData(); mainkanEfek("bom.nzr.mp3"); bicaraCustom("Bom dilemparkan!")
                target_terkunci = nil
                mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
                      run = function()
                        local kill_count = 0
                        for _, m in ipairs(musuh_list) do if m.hp > 0 and m.jarak <= 150 then kill_count = kill_count + 1; prosesMusuhMati(m) end end
                        if kill_count > 0 then
                          mainkanEfek("dapat uang.ogg")
                          local total_dapat = kill_count * 100000
                          bicaraCustom("Bom meledak di area 150 meter! " .. kill_count .. " musuh hancur lebur. Kamu mendapatkan Rp" .. total_dapat)
                        else bicaraCustom("Bom meledak, tapi tidak ada musuh di dalam jangkauan 150 meter.") end
                      end
                  }), 2000)
                dialogTindakan.dismiss()
              else bicaraCustom("Kamu tidak punya bom.") end
        end))
        layoutTindakan.addView(buatTombol("Gunakan Transfusi Darah (Stock: " .. koper.darah .. ")", function()
              if koper.darah > 0 then
                if player.hp >= 100 then bicaraCustom("Darah sudah penuh, tidak perlu transfusi.")
                else koper.darah = koper.darah - 1; player.hp = player.hp + 30; if player.hp > 100 then player.hp = 100 end
                  simpanData(); bicaraCustom("Transfusi dipakai. Darah sekarang: " .. player.hp .. "/100"); dialogTindakan.dismiss() end
              else bicaraCustom("Kamu tidak memiliki Transfusi Darah.") end
        end))
        layoutTindakan.addView(buatTombol("Pusat Logistik", function() dialogTindakan.dismiss(); tampilkanPusatLogistikUI(nil) end))
        if not in_tank then
          layoutTindakan.addView(buatTombol("Naik Tank", function()
                in_tank = true
                mainkanSuaraTank()
                bicaraCustom("kamu menaiki tank")
                dialogTindakan.dismiss()
          end))
        else
          layoutTindakan.addView(buatTombol("Turun dari Tank", function()
                in_tank = false; hentikanSuaraTank(); hentikanAutoGerak(); bicaraCustom("kamu turun dari tank"); dialogTindakan.dismiss()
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
                in_helicopter = false; playHeli(0.1); hentikanAutoGerak(); bicaraCustom("kamu turun dari helikopter"); dialogTindakan.dismiss()
          end))
        end
        layoutTindakan.addView(buatTombol("Rudal (Beta)", function() bicaraCustom("Fitur rudal masih beta. Tunggu di kemudian hari.") end))
        layoutTindakan.addView(buatTombol("Koper", function() dialogTindakan.dismiss(); tampilkanKoper() end))
        layoutTindakan.addView(buatTombol("Mundur dari Arena", function()
              local layConf = luajava.newInstance("android.widget.LinearLayout", ctx)
              layConf.setOrientation(1)
              layConf.setPadding(20, 20, 20, 20)
              layConf.addView(buatTeks("Apakah kamu ingin mundur dari arena?"))
              local dConf = AlertDialog.Builder(ctx).setView(layConf).create()
              layConf.addView(buatTombol("Ya", function()
                    dConf.dismiss()
                    in_arena = false; target_terkunci = nil; in_helicopter = false; in_tank = false; body_armor_aktif = false
                    hentikanSemuaSuaraArena(); mainkanBGM("background1.nzr.mp3"); dialogTindakan.dismiss(); tampilkanMenuUtama()
              end))
              layConf.addView(buatTombol("Tidak", function() dConf.dismiss() end))
              tampilkanDialog(dConf)
        end))
        layoutTindakan.addView(buatTombol("Batal", function() dialogTindakan.dismiss() end))
        tampilkanDialog(dialogTindakan)
  end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  local dialogArena = AlertDialog.Builder(ctx).setView(scroll).create()
  dialogArena.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
        onCancel = function(d)
          in_arena = false; target_terkunci = nil; in_helicopter = false; in_tank = false; body_armor_aktif = false
          hentikanSemuaSuaraArena(); mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama()
        end
  }))
  tampilkanDialog(dialogArena)
end
local function cekPenangguhanDanMasuk()
  local waktu_mati = pref.getLong("waktu_mati", 0)
  local selisih = os.time() - waktu_mati
  if selisih < 60 then
    local sisa = 60 - selisih
    bicaraCustom("Anda masih ditangguhkan.")
    local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
    layout.setOrientation(1)
    layout.setPadding(20, 20, 20, 20)
    local teksMundur = buatTeks("Ditangguhkan selama: " .. sisa .. " detik.")
    layout.addView(teksMundur)
    local dialog = AlertDialog.Builder(ctx).setView(layout).create()
    local btnTutup = buatTombol("Tutup", function() dialog.dismiss() end)
    layout.addView(btnTutup)
    tampilkanDialog(dialog)
    local tick
    tick = luajava.createProxy("java.lang.Runnable", {
        run = function()
          local sisa_waktu = 60 - (os.time() - waktu_mati)
          if sisa_waktu > 0 then teksMundur.setText("Ditangguhkan selama: " .. sisa_waktu .. " detik."); mainHandler.postDelayed(tick, 1000)
          else teksMundur.setText("Penangguhan selesai. Silakan tutup dan masuk."); bicaraCustom("Penangguhan selesai.") end
        end
    })
    mainHandler.postDelayed(tick, 1000)
  else tampilkanArena() end
end
local function tampilkanKonfirmasiArenaTurnamen()
  local hari = tonumber(os.date("%w"))
  if hari ~= 0 and hari ~= 6 then
    local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
    layout.setOrientation(1); layout.setPadding(20, 20, 20, 20)
    local judul = buatTeks("--- TURNAMEN ---"); judul.setGravity(1); judul.setTypeface(Typeface.DEFAULT_BOLD); layout.addView(judul)
    layout.addView(buatTeks("Turnamen tutup, tunggu di kemudian hari."))
    local dialog = AlertDialog.Builder(ctx).setView(layout).create()
    layout.addView(buatTombol("Kembali", function() dialog.dismiss() end))
    tampilkanDialog(dialog)
    return
  end
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1); layout.setPadding(20, 20, 20, 20)
  local judul = buatTeks("--- TURNAMEN ---"); judul.setGravity(1); judul.setTypeface(Typeface.DEFAULT_BOLD); layout.addView(judul)
  layout.addView(buatTeks("Kamu akan memasuki turnamen dengan empat pemain. Kamu harus bertahan dan membunuh semua orang di turnamen ini sampai tidak tersisa. Kamu akan memenangkan turnamen jika tidak ada musuh selama sepuluh menit. Bertahanlah selama mungkin dan jadilah yang terakhir berdiri."))
  local chkArmorArena = luajava.newInstance("android.widget.Switch", ctx)
  local armor_diaktifkan = pref.getBoolean("temp_armor_arena_checked", false)
  local function updateChkArmorArena()
    if koper.armor > 0 then chkArmorArena.setText("Body Armor (Stock: " .. koper.armor .. ")"); chkArmorArena.setEnabled(true); chkArmorArena.setChecked(armor_diaktifkan)
    else chkArmorArena.setText("Body Armor (Stock: 0)"); chkArmorArena.setEnabled(false); chkArmorArena.setChecked(false); armor_diaktifkan = false end
  end
  updateChkArmorArena()
  chkArmorArena.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
        onCheckedChanged = function(btn, isChecked)
          if koper.armor > 0 then armor_diaktifkan = isChecked; pref.edit().putBoolean("temp_armor_arena_checked", armor_diaktifkan).commit() else btn.setChecked(false) end
        end
  }))
  chkArmorArena.setTextSize(16); chkArmorArena.setPadding(10, 20, 10, 20)
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(chkArmorArena)
  layout.addView(buatTombol("Ya", function()
        dialog.dismiss()
        if pref.getBoolean("temp_armor_arena_checked", false) then
          if koper.armor > 0 then koper.armor = koper.armor - 1; body_armor_aktif = true else body_armor_aktif = false end
        else body_armor_aktif = false end
        pref.edit().putBoolean("temp_armor_arena_checked", false).commit(); simpanData(); cekPenangguhanDanMasuk()
      end, "Tombolgame.rnz.mp3"))
  layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
  tampilkanDialog(dialog)
end
local function stopNinjaWarriors()
  in_ninja_warriors = false
  if nw_running_player ~= nil then pcall(function() nw_running_player.stop(); nw_running_player.release() end) nw_running_player = nil end
  if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable); ninja_timer_runnable = nil end
  if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable); ninja_command_runnable = nil end
  if nw_lari_runnable ~= nil then mainHandler.removeCallbacks(nw_lari_runnable); nw_lari_runnable = nil end
end
local function failNinjaWarriors()
  if not in_ninja_warriors then return end
  mainkanEfek("game_over.mp3"); stopNinjaWarriors(); player.uang = player.uang + nw_uang; simpanData()
  mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", {
        run = function()
          bicaraCustom("Game over! Kamu berlari sejauh " .. nw_meter .. " meter dan mendapatkan uang Rp" .. nw_uang)
          tutupSemuaDialog(); mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama()
        end
    }), 4000)
end
local function nwNextCommand()
  if not in_ninja_warriors then return end
  local actions = {"Kiri", "Kanan", "Atas", "Bawah"}
  local commands = {"belok kiri", "belok kanan", "lompat", "dobrak"}
  local r = math.random(1, 4)
  ninja_expected_action = actions[r]
  bicaraCustom(commands[r])
  if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
  ninja_timer_runnable = luajava.createProxy("java.lang.Runnable", { run = function() if in_ninja_warriors then failNinjaWarriors() end end })
  mainHandler.postDelayed(ninja_timer_runnable, 10000)
end
local function loopNWLari()
  if not in_ninja_warriors or nw_running_player == nil then return end
  pcall(function() nw_running_player.start() end)
  local play_time = math.random(2000, 6000)
  nw_lari_runnable = luajava.createProxy("java.lang.Runnable", {
      run = function()
        if in_ninja_warriors and nw_running_player ~= nil then
          pcall(function() nw_running_player.pause() end)
          mainHandler.postDelayed(luajava.createProxy("java.lang.Runnable", { run = function() loopNWLari() end }), math.random(500, 1500))
        end
      end
  })
  mainHandler.postDelayed(nw_lari_runnable, play_time)
end
local function prosesUsapan(arah)
  if not in_ninja_warriors then return end
  if ninja_expected_action == "" then return end
  if arah == ninja_expected_action then
    nw_meter = nw_meter + 15; nw_uang = nw_uang + 500
    if arah == "Atas" then mainkanEfek("h01.mp3")
    elseif arah == "Bawah" then if math.random(1, 2) == 1 then mainkanEfek("kaca02.mp3") else mainkanEfek("open.mp3") end mainkanEfek("h01.mp3")
    elseif arah == "Kiri" then local r_left = math.random(1, 6); mainkanEfek("left_0" .. r_left .. ".wav")
    elseif arah == "Kanan" then mainkanEfek("right_01.wav") end
    ninja_expected_action = ""
    if ninja_timer_runnable ~= nil then mainHandler.removeCallbacks(ninja_timer_runnable) end
    if ninja_command_runnable ~= nil then mainHandler.removeCallbacks(ninja_command_runnable) end
    ninja_command_runnable = luajava.createProxy("java.lang.Runnable", { run = function() nwNextCommand() end })
    mainHandler.postDelayed(ninja_command_runnable, math.random(2000, 4000))
  else failNinjaWarriors() end
end
local function tampilkanNinjaWarriors()
  in_ninja_warriors = true; ninja_expected_action = ""; nw_meter = 0; nw_uang = 0
  hentikanBGM(); mainkanBGM("c1.mp3")
  if set_sfx then
    pcall(function()
        nw_running_player = luajava.newInstance("android.media.MediaPlayer")
        nw_running_player.setDataSource(folder_audio .. "dikejar.mp3"); nw_running_player.setLooping(true)
        nw_running_player.setVolume(volEfek, volEfek); nw_running_player.prepare(); loopNWLari()
    end)
  end
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  local petunjuk = buatTeks("")
  petunjuk.setMinimumHeight(1200)
  layout.addView(petunjuk)
  local startX, startY = 0, 0
  layout.setOnTouchListener(luajava.createProxy("android.view.View$OnTouchListener", {
        onTouch = function(v, event)
          local action = event.getAction()
          if action == 0 then startX = event.getX(); startY = event.getY(); return true
          elseif action == 1 then
            local endX = event.getX(); local endY = event.getY(); local dx = endX - startX; local dy = endY - startY
            if math.abs(dx) > 50 or math.abs(dy) > 50 then
              if math.abs(dx) > math.abs(dy) then if dx > 0 then prosesUsapan("Kanan") else prosesUsapan("Kiri") end
              else if dy > 0 then prosesUsapan("Bawah") else prosesUsapan("Atas") end end
            end
            return true
          end
          return true
        end
  }))
  local dialogNW = AlertDialog.Builder(ctx).setView(layout).setCancelable(true).create()
  dialogNW.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
        onCancel = function(d) stopNinjaWarriors(); mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama() end
  }))
  tampilkanDialog(dialogNW)
  ninja_command_runnable = luajava.createProxy("java.lang.Runnable", { run = function() nwNextCommand() end })
  mainHandler.postDelayed(ninja_command_runnable, 2000)
end
_G.kembaliKeMenuUtamaDariMiniGame = function() mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama() end
tampilkanDaftarLevel = function()
  tutupSemuaDialog()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local lbl = buatTeks("--- DAFTAR LEVEL ---")
  lbl.setGravity(1)
  lbl.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(lbl)
  for i, v in ipairs(daftar_level) do layout.addView(buatTeks("Level " .. i .. " " .. v.nama .. " " .. v.kill .. " kill")) end
  layout.addView(buatTombol("Kembali", function() tampilkanStatistik() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
tampilkanStatistik = function()
  tutupSemuaDialog()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local lbl = buatTeks("--- STATISTIK ---")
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
    stat_teks = stat_teks .. "- Terbunuh oleh " .. k .. " : " .. v .. " kali\n"
    ada_mati = true
  end
  if not ada_mati then
    layout.addView(buatTeks("Belum pernah terbunuh.")); stat_teks = stat_teks .. "Belum pernah terbunuh."
  end
  layout.addView(buatTombol("Salin Statistik", function()
        pcall(function()
            local clipboard = ctx.getSystemService(Context.CLIPBOARD_SERVICE)
            local clip = ClipData.newPlainText("Statistik", stat_teks)
            clipboard.setPrimaryClip(clip)
            bicaraCustom("Statistik disalin ke papan klip.")
        end)
  end))
  layout.addView(buatTombol("Daftar Level", function() tampilkanDaftarLevel() end))
  layout.addView(buatTombol("Kembali", function() tutupSemuaDialog(); tampilkanMenuUtama() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanPembaruan()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local judul = buatTeks("--- PEMBARUAN ---")
  judul.setGravity(1)
  judul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(judul)
  layout.addView(buatTeks("Apa yang baru?\n1. Mengganti tembakan suara helikopter dan suara pistol.\n2. Menambahkan backsound baru di menu utama game, alias diganti.\n\nSemoga dengan pembaruan ini bermanfaat dan penambahan arena turnamen.\nTerima kasih, selamat menggunakan game Battlefield Frontline."))
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(buatTombol("Kembali", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
  tampilkanDialog(dialog)
end
local function tampilkanKonfirmasiArena()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  local judul = buatTeks("--- ARENA ---")
  judul.setGravity(1)
  judul.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(judul)
  layout.addView(buatTeks("Apakah Anda ingin masuk arena?"))
  local chkArmorArena = luajava.newInstance("android.widget.Switch", ctx)
  local armor_diaktifkan = pref.getBoolean("temp_armor_arena_checked", false)
  local function updateChkArmorArena()
    if koper.armor > 0 then chkArmorArena.setText("Body Armor (Stock: " .. koper.armor .. ")"); chkArmorArena.setEnabled(true); chkArmorArena.setChecked(armor_diaktifkan)
    else chkArmorArena.setText("Body Armor (Stock: 0)"); chkArmorArena.setEnabled(false); chkArmorArena.setChecked(false); armor_diaktifkan = false end
  end
  updateChkArmorArena()
  chkArmorArena.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener", {
        onCheckedChanged = function(btn, isChecked)
          if koper.armor > 0 then armor_diaktifkan = isChecked; pref.edit().putBoolean("temp_armor_arena_checked", armor_diaktifkan).commit() else btn.setChecked(false) end
        end
  }))
  chkArmorArena.setTextSize(16)
  chkArmorArena.setPadding(10, 20, 10, 20)
  local dialog = AlertDialog.Builder(ctx).setView(layout).create()
  layout.addView(chkArmorArena)
  layout.addView(buatTombol("Ya", function()
        dialog.dismiss()
        if pref.getBoolean("temp_armor_arena_checked", false) then
          if koper.armor > 0 then koper.armor = koper.armor - 1; body_armor_aktif = true else body_armor_aktif = false end
        else body_armor_aktif = false end
        pref.edit().putBoolean("temp_armor_arena_checked", false).commit(); simpanData(); cekPenangguhanDanMasuk()
      end, "Tombolgame.rnz.mp3"))
  layout.addView(buatTombol("Tidak", function() dialog.dismiss() end, "Tombolgame.rnz.mp3"))
  tampilkanDialog(dialog)
end

-- [DIPERBARUI] Tombol Restart menggantikan Tombol Keluar pada Menu Utama
tampilkanMenuUtama = function()
  tutupSemuaDialog()
  local layout = luajava.newInstance("android.widget.LinearLayout", ctx)
  layout.setOrientation(1)
  layout.setPadding(20, 20, 20, 20)
  layout.addView(buatTombol("Pembaruan", function() tampilkanPembaruan() end, "Tombolgame.rnz.mp3"))
  local judulEkstensi = buatTeks("--- BATTLEFIELD FRONTLINE ---")
  judulEkstensi.setGravity(1)
  judulEkstensi.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(judulEkstensi)
  layout.addView(buatTeks("Status: Uang Rp" .. player.uang .. " | Darah: " .. player.hp .. "/100 | Senjata: " .. senjata_dipakai))
  layout.addView(buatTombol("Masuk Arena", function() tampilkanKonfirmasiArena() end))
  layout.addView(buatTombol("Masuk Arena Turnamen", function() tampilkanKonfirmasiArenaTurnamen() end))
  layout.addView(buatTombol("Aksi Militer", function() tampilkanMenuMisi() end))
  layout.addView(buatTombol("Koper", function() tampilkanKoper() end))
  layout.addView(buatTombol("Statistik", function() tampilkanStatistik() end))
  local txtMini = buatTeks("--- MINI GAME STATION ---")
  txtMini.setGravity(1)
  txtMini.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(txtMini)
  layout.addView(buatTombol("Ninja Warriors", function() tampilkanNinjaWarriors() end))
  layout.addView(buatTombol("Pusat Logistik", function() tampilkanPusatLogistikUI(nil) end))
  layout.addView(buatTombol("Klaim Harian", function() tampilkanKlaimHarian() end))
  local txtMore = buatTeks("--- ANY MORE ---")
  txtMore.setGravity(1)
  txtMore.setTypeface(Typeface.DEFAULT_BOLD)
  layout.addView(txtMore)
  layout.addView(buatTombol("Profil", function() tampilkanProfil() end))
  layout.addView(buatTombol("Pengaturan", function() tampilkanPengaturan() end))
  layout.addView(buatTombol("Tentang Developer", function() tampilkanTentangDeveloper() end))
  layout.addView(buatTombol("Restart Game", function() restartAplikasi() end))
  local scroll = luajava.newInstance("android.widget.ScrollView", ctx)
  scroll.addView(layout)
  local mainDialog = AlertDialog.Builder(ctx).setView(scroll).create()
  mainDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", { onCancel = function(d) keluarDariGame() end }))
  tampilkanDialog(mainDialog)
end

-- [DIPERBARUI] Tombol Restart menggantikan Tombol Keluar pada Daftar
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
        local u = editUser.getText().toString()
        local e = editEmail.getText().toString()
        local s = editSandi.getText().toString()
        if u ~= "" and e ~= "" and s ~= "" then
          player.nama = u; player.email = e; player.sandi = s; simpanData()
          bicara("Pendaftaran berhasil. Selamat datang, " .. player.nama)
          mainkanBGM("background1.nzr.mp3"); tutupSemuaDialog(); tampilkanMenuUtama()
        else bicara("Harap isi semua kolom pendaftaran.") end
  end))
  layout.addView(buatTombol("Batal", function() tutupSemuaDialog(); tampilkanLogin() end))
  layout.addView(buatTombol("Restart Game", function() restartAplikasi() end))
  local daftarDialog = AlertDialog.Builder(ctx).setView(layout).create()
  daftarDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", { onCancel = function(d) keluarDariGame() end }))
  tampilkanDialog(daftarDialog)
end

-- [DIPERBARUI] Tombol Restart menggantikan Tombol Keluar pada Login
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
        local u = editUser.getText().toString()
        local e = editEmail.getText().toString()
        local s = editSandi.getText().toString()
        if u == player.nama and e == player.email and s == player.sandi and u ~= "" and e ~= "" then
          bicara("Login berhasil. Selamat datang kembali, " .. player.nama)
          mainkanBGM("background1.nzr.mp3"); tutupSemuaDialog(); tampilkanMenuUtama()
        else bicara("Username, email, atau kata sandi salah, atau Anda belum mendaftar.") end
  end))
  layout.addView(buatTombol("Daftar Akun Baru", function() tutupSemuaDialog(); tampilkanDaftar() end))
  layout.addView(buatTombol("Restart Game", function() restartAplikasi() end))
  local loginDialog = AlertDialog.Builder(ctx).setView(layout).create()
  loginDialog.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", { onCancel = function(d) keluarDariGame() end }))
  tampilkanDialog(loginDialog)
end

muatData()
if pref.getInt("versi_klaim_baru", 0) < 1 then
  waktu_klaim_harian = 0; pref.edit().putInt("versi_klaim_baru", 1).putLong("waktu_klaim_harian", 0).commit()
end
if player.email ~= "" and player.sandi ~= "" and player.nama ~= "" then
  mainkanBGM("background1.nzr.mp3"); tampilkanMenuUtama()
else tampilkanLogin() end
