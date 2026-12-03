require "import"
local bind, new, proxy = luajava.bindClass, luajava.newInstance, luajava.createProxy
local AlertDialog = bind("android.app.AlertDialog")
local Context = bind("android.content.Context")
local Looper = bind("android.os.Looper")
local Environment = bind("android.os.Environment")
local Typeface = bind("android.graphics.Typeface")
local AudioManager = bind("android.media.AudioManager")
local SoundPool = bind("android.media.SoundPool")
local MediaPlayer = bind("android.media.MediaPlayer")
local MediaMetadataRetriever = bind("android.media.MediaMetadataRetriever")
local AudioAttributes = bind("android.media.AudioAttributes")
local Equalizer = bind("android.media.audiofx.Equalizer")
local BassBoost = bind("android.media.audiofx.BassBoost")
local PresetReverb = bind("android.media.audiofx.PresetReverb")
local ctx = activity or service
local mainHandler = new("android.os.Handler", Looper.getMainLooper())
math.randomseed(os.time())
if _G.carSimCleanupGlobal then
pcall(_G.carSimCleanupGlobal)
end
local function tunda(ms, fn)
local r = proxy("java.lang.Runnable", {run = fn})
mainHandler.postDelayed(r, ms)
return r
end
local function batalTunda(r)
if r then
pcall(function() mainHandler.removeCallbacks(r) end)
end
end
local function lepasEfekAudio(fx)
if fx then
pcall(function()
fx.setEnabled(false)
fx.release()
end)
end
end
local base_audio_dir = "/sdcard/Download/project/Battlefield Frontline/Asset/Audio/"
local bus_audio_dir = base_audio_dir .. "bus simulator/"
local legacy_audio_dir = base_audio_dir .. "Mobil simulator/"
local function fileAda(path)
if not path or path == "" then return false end
local f = new("java.io.File", path)
return f.exists() and f.length() > 0
end
local function cariFileAudio(daftarKandidat, fallbackPath)
for _, p in ipairs(daftarKandidat) do
if fileAda(p) then return p end
end
return fallbackPath
end
local function audioBus(namaFile)
return cariFileAudio({
bus_audio_dir .. namaFile,
legacy_audio_dir .. namaFile,
base_audio_dir .. namaFile
}, bus_audio_dir .. namaFile)
end
local PATH_AUDIO = {
tombol_nzr = cariFileAudio({
base_audio_dir .. "tombol.nzrm.mp3",
base_audio_dir .. "tombol.nzr.mp3",
bus_audio_dir .. "tombol.nzrm.mp3",
bus_audio_dir .. "tombol.nzr.mp3"
}, base_audio_dir .. "tombol.nzr.mp3"),
notif_penumpang = base_audio_dir .. "BBM_Tone-8247c671-c519-3888-a93d-c9dd612fa69d.mp3",
sukses_penumpang = base_audio_dir .. "sukses.ogg",
beli_bis = base_audio_dir .. "dapat uang.ogg",
performa_uang = cariFileAudio({
base_audio_dir .. "performa.ogg",
base_audio_dir .. "Performa.ogg",
bus_audio_dir .. "performa.ogg",
legacy_audio_dir .. "performa.ogg"
}, base_audio_dir .. "sukses.ogg"),
bgm_menu = base_audio_dir .. "At the Threshold.ogg",
bgm_sampai = audioBus("Different Heaven - Safe And Sound House NCS - Copyright Free Music.mp3"),
amb_jalan = audioBus("Suara jalan raya di pagi hari.mp3"),
amb_malam = audioBus("malam.mp3"),
sein = audioBus("Sein.ogg"),
rem = audioBus("rem.mp3"),
ganti_gigi = audioBus("Ganti gigi.mp3"),
step_cepat = audioBus("Fast Car (Passing By) - Sound Effect for Editing.mp3"),
alarm_mundur = audioBus("Alarm mundur.ogg"),
kabin = audioBus("Kabin.mp3"),
klakson = audioBus("car horn.mp3"),
klakson_hino = audioBus("Bus horn01.ogg"),
starter = audioBus("starter.mp3"),
mesin_idle = audioBus("Mesin toyota hai AC.ogg"),
mesin_isuzu = audioBus("Isuzu.ogg"),
mesin_hino = audioBus("Hino.ogg"),
mesin_mercedes = audioBus("Mercedes Benz OH 1626 Jetbus high deck.ogg"),
mesin_scania = audioBus("Scania k410ib.ogg"),
mesin_volvo = audioBus("Folfo.ogg"),
saklar_mati = audioBus("saklar mobil.mp3"),
pencet = audioBus("pencet.mp3"),
pintu_buka = audioBus("Pintu dibuka.mp3"),
pintu_tutup = audioBus("Pintu ditutup.mp3"),
wiper = audioBus("wiper.mp3"),
hujan = audioBus("hujan.mp3"),
ac_nyala = audioBus("AC.ogg"),
ac_berhenti = audioBus("AC berhenti.ogg"),
solar = audioBus("bensin.mp3"),
tabrakan = audioBus("tabrakan.mp3"),
mentok_jalan = audioBus("mentok jalan.ogg"),
tahu_bulat = audioBus("tahu bulat.mp3"),
es_krim = audioBus("Backsound es krim Walls yang sering di pake Youtuber Exe.No copyright Link Download di Deskripsi.mp3"),
pengamen = audioBus("lirik lagu 27 bulan mei ayo dong bantai kami.mp3"),
sirine_polisi = audioBus("Suara Sirine Polisi Mobil Patroli shortvideo sirinepolisi shorts.mp3")
}
local DAFTAR_TELOLET = {
{
id = "stecu_stecu",
nama = "Stecu-Stecu",
path = audioBus("Telolet Basuri Stecu Stecu 12 Not Versi Pianika Basuri Pianika.mp3")
},
{
id = "tor_monitor_ketua",
nama = "Tor Monitor Ketua",
path = audioBus("Telolet BASURI TOR MONITOR KETUA 12 NOT SINYO KINGDOM.mp3")
},
{
id = "gadis_manis_kalimantan",
nama = "Gadis Manis Kalimantan",
path = audioBus("Telolet Basuri Gadis Manis Kalimantan 36 Not Versi Pianika Basuri Pianika.mp3")
},
{
id = "takbiran",
nama = "Takbiran",
path = audioBus("Telolet Basuri Takbiran 36 Not Versi Pianika Basuri Pianika.mp3")
}
}
local LIST_KENDARAAN_LEWAT = {
audioBus("Motorcycle Passing by Sound Effect Royalty free VideoAudio editing resources.mp3"),
audioBus("hal1.mp3"),
audioBus("hal2.mp3"),
audioBus("hal3.mp3"),
audioBus("Fast Car (Passing By) - Sound Effect for Editing.mp3"),
audioBus("Car Passing By - Sound Effect.mp3")
}
local KATALOG_BIS = {
{
id = "toyota_hiace",
nama = "Toyota HiAce",
harga = 0,
kursi = 19,
solar = 75,
kecepatan_maks = 120,
tarif_per_penumpang = 45000,
decel_multiplier = 0.15,
audio_mesin = PATH_AUDIO.mesin_idle,
audio_klakson = PATH_AUDIO.klakson,
spesifikasi_tts = "Toyota HiAce. Mesin 2.8L D-4D Turbo Diesel, transmisi manual 5 percepatan, Anti-Lock Braking System, Dual SRS Airbags, kapasitas 19 kursi penumpang, tangki bahan bakar 75 liter, kecepatan maksimal 120 kilometer per jam."
},
{
id = "isuzu_elf",
nama = "Isuzu Elf Microbus",
harga = 500000000,
kursi = 20,
solar = 100,
kecepatan_maks = 125,
tarif_per_penumpang = 65000,
decel_multiplier = 0.12,
audio_mesin = PATH_AUDIO.mesin_isuzu,
audio_klakson = PATH_AUDIO.klakson,
spesifikasi_tts = "Isuzu Elf Microbus. Mesin 4JB1-TC Turbo Intercooler, transmisi manual 5 percepatan, suspensi Heavy Duty Leaf Spring, rem hidrolik dengan Exhaust Brake, kamera parkir mundur, kapasitas 20 kursi penumpang plus 1 sopir, tangki bahan bakar 100 liter, kecepatan maksimal 125 kilometer per jam."
},
{
id = "hino_dutro",
nama = "Hino Dutro Medium Bis",
harga = 750000000,
kursi = 30,
solar = 100,
kecepatan_maks = 130,
tarif_per_penumpang = 85000,
decel_multiplier = 0.10,
audio_mesin = PATH_AUDIO.mesin_isuzu,
audio_klakson = PATH_AUDIO.klakson,
spesifikasi_tts = "Hino Dutro Medium Bis. Mesin W04D-TN Turbo Charge Intercooler, transmisi Synchromesh 5 percepatan, sistem rem hidrolik sirkuit ganda, stabilizer bar depan dan belakang, AC kabin ducting, kapasitas 30 kursi penumpang plus 1 sopir dan 1 kernet, tangki bahan bakar 100 liter, kecepatan maksimal 130 kilometer per jam."
},
{
id = "hino_rk8",
nama = "Hino R260 Legacy SR3 Single Glass",
harga = 1200000000,
kursi = 50,
solar = 250,
kecepatan_maks = 135,
tarif_per_penumpang = 110000,
decel_multiplier = 0.08,
audio_mesin = PATH_AUDIO.mesin_hino,
audio_klakson = PATH_AUDIO.klakson_hino,
spesifikasi_tts = "Hino R260 Legacy SR3 Single Glass. Mesin J08E-UF 6 silinder Turbo Intercooler 260 tenaga kuda, transmisi Overdrive 6 percepatan, Full Air Brake System, suspensi udara Wide Air Suspension, klakson telolet bus Hino, kapasitas 50 kursi penumpang, tangki bahan bakar 250 liter, kecepatan maksimal 135 kilometer per jam."
},
{
id = "mercedes_oh1626",
nama = "Mercedes-Benz OH 1626 Jetbus High Deck",
harga = 1500000000,
kursi = 45,
solar = 300,
kecepatan_maks = 140,
tarif_per_penumpang = 150000,
decel_multiplier = 0.08,
audio_mesin = PATH_AUDIO.mesin_mercedes,
audio_klakson = PATH_AUDIO.klakson,
spesifikasi_tts = "Mercedes-Benz OH 1626 Jetbus High Deck. Mesin OM 906 LA Euro 3 Turbo Intercooler, transmisi otomatis 6 percepatan, Air Suspension System, Anti-Lock Braking System, Electronic Stability Program, Cruise Control, kapasitas 45 kursi penumpang, tangki bahan bakar 300 liter, kecepatan maksimal 140 kilometer per jam."
},
{
id = "scania_k410ib",
nama = "Scania K410IB Double Decker",
harga = 3500000000,
kursi = 40,
solar = 400,
kecepatan_maks = 150,
tarif_per_penumpang = 250000,
decel_multiplier = 0.07,
audio_mesin = PATH_AUDIO.mesin_scania,
audio_klakson = PATH_AUDIO.klakson,
spesifikasi_tts = "Scania K410IB Double Decker. Mesin DC13 410 tenaga kuda 6 silinder segaris, transmisi otomatis Opticruise 12 percepatan, Electronic Braking System, Hydraulic Retarder, Full Air Suspension, Hill Hold Control, Adaptive Cruise Control, kapasitas 40 kursi penumpang, tangki bahan bakar 400 liter, kecepatan maksimal 150 kilometer per jam."
},
{
id = "volvo_b11r",
nama = "Volvo B11R Ultra Luxury First Class VIP Double Decker",
harga = 10000000000,
kursi = 20,
solar = 500,
kecepatan_maks = 215,
tarif_per_penumpang = 750000,
decel_multiplier = 0.07,
audio_mesin = PATH_AUDIO.mesin_volvo,
audio_klakson = PATH_AUDIO.klakson,
spesifikasi_tts = "Volvo B11R Ultra Luxury First Class VIP Double Decker. Mesin Volvo D11C 430 tenaga kuda Euro 5 Common Rail Twin Turbo, transmisi otomatis Volvo I-Shift 12 percepatan, Volvo Dynamic Steering, Electronic Stability Control, Collision Warning dengan Emergency Brake, radar 360 derajat, suspensi udara aktif terkontrol elektronik, kabin VIP dua tingkat dengan kursi sleeper first class, kapasitas 20 kursi penumpang, tangki bahan bakar 500 liter, kecepatan maksimal 215 kilometer per jam."
}
}
local RUTE_DEFAULT = {
asal_nama = "Terminal Tipe A Leuwipanjang",
asal_kota = "Bandung, Jawa Barat",
tujuan_nama = "Terminal Tipe A Guntur Melati",
tujuan_kota = "Garut, Jawa Barat",
total_meter = 71500,
jalan_keluar = "Jalan Soekarno Hatta Bandung",
jalan_masuk = "Jalan Guntur Melati Garut",
gerbang_tol = {
{id = "tol_1", nama = "Gerbang Tol Mohammad Toha (Ruas Tol Padaleunyi)", jarak = 6500, tarif = 6500, diumumkan_400 = false, diumumkan_120 = false, sudah_bayar = false, terlewati = false},
{id = "tol_2", nama = "Gerbang Tol Cileunyi (Keluar Tol Padaleunyi)", jarak = 21000, tarif = 10500, diumumkan_400 = false, diumumkan_120 = false, sudah_bayar = false, terlewati = false}
},
terminal_lewat = {
{nama = "Terminal Cileunyi", kota = "Kabupaten Bandung, Jawa Barat", koridor = "Jalan Raya Rancaekek - Nagreg", jarak = 25500, diumumkan_mendekat = false, diumumkan_lewat = false},
{nama = "Terminal Cicalengka", kota = "Kabupaten Bandung, Jawa Barat", koridor = "Jalan Raya Nagreg - Kadungora", jarak = 39000, diumumkan_mendekat = false, diumumkan_lewat = false},
{nama = "Terminal Leles", kota = "Kabupaten Garut, Jawa Barat", koridor = "Jalan Raya Leles - Tarogong", jarak = 56000, diumumkan_mendekat = false, diumumkan_lewat = false},
{nama = "Terminal Tarogong", kota = "Kabupaten Garut, Jawa Barat", koridor = "Jalan Raya Tarogong - Garut", jarak = 65500, diumumkan_mendekat = false, diumumkan_lewat = false}
}
}
local pref = ctx.getSharedPreferences("BattleExtData", 0)
local bfState = {
getar = true,
sfx = true,
bgm = true,
volMusik = 0.5,
volEfek = 0.5,
tts_engine = "",
tts_voice = "",
tts_speed = 1.0,
tts_pitch = 1.0,
uang = 200000
}
local function muatPengaturanDanSaldoBF()
bfState.getar = pref.getBoolean("set_getar", true)
bfState.sfx = pref.getBoolean("set_sfx", true)
bfState.bgm = pref.getBoolean("set_bgm", true)
bfState.volMusik = pref.getFloat("volMusik", 0.5)
bfState.volEfek = pref.getFloat("volEfek", 0.5)
bfState.tts_engine = pref.getString("tts_engine", "")
bfState.tts_voice = pref.getString("tts_voice", "")
bfState.tts_speed = pref.getFloat("tts_speed", 1.0)
bfState.tts_pitch = pref.getFloat("tts_pitch", 1.0)
local uangInt = pref.getInt("uang", 200000)
local uangExact = tonumber(pref.getString("uang_exact_str", ""))
bfState.uang = (uangExact and math.abs(uangExact - uangInt) > 2000000000) and uangExact or uangInt
end
local function simpanPengaturanGetarBF(aktifGetar)
bfState.getar = aktifGetar
pref.edit().putBoolean("set_getar", aktifGetar).commit()
if _G.set_getar ~= nil then _G.set_getar = aktifGetar end
if _G.muatData then pcall(_G.muatData) end
end
local function simpanSaldoBF(nominalBaru)
bfState.uang = math.max(0, math.floor(nominalBaru))
local ed = pref.edit()
ed.putInt("uang", math.min(2000000000, bfState.uang))
ed.putString("uang_exact_str", string.format("%.0f", bfState.uang))
ed.commit()
if _G.muatData then pcall(_G.muatData) end
end
local function apakahBisDimiliki(bisId)
return bisId == "toyota_hiace" or pref.getBoolean("carsim_owned_" .. bisId, false)
end
local function setBisDimiliki(bisId, statusMilik)
pref.edit().putBoolean("carsim_owned_" .. bisId, statusMilik).commit()
end
local function dapatkanIdBisAktif()
local idAktif = pref.getString("carsim_active_mobil", "toyota_hiace")
if not apakahBisDimiliki(idAktif) then
idAktif = "toyota_hiace"
pref.edit().putString("carsim_active_mobil", idAktif).commit()
end
return idAktif
end
local function setIdBisAktif(bisId)
pref.edit().putString("carsim_active_mobil", bisId).commit()
end
local function dapatkanDataBisAktif()
local idAktif = dapatkanIdBisAktif()
for _, m in ipairs(KATALOG_BIS) do
if m.id == idAktif then return m end
end
return KATALOG_BIS[1]
end
local function formatRupiah(angka)
local hasil = string.format("%.0f", math.floor(angka or 0)):reverse():gsub("(%d%d%d)", "%1."):reverse()
return (hasil:gsub("^%.", ""))
end
muatPengaturanDanSaldoBF()
local myTTS, activeScreenReaderView = nil, nil
local function setTTSVoice(voiceName)
if not myTTS or voiceName == "" then return end
pcall(function()
local voices = myTTS.getVoices()
if voices then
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
local ttsListener = proxy("android.speech.tts.TextToSpeech$OnInitListener", {
onInit = function(status)
if status == 0 and myTTS then
setTTSVoice(bfState.tts_voice)
myTTS.setSpeechRate(bfState.tts_speed)
myTTS.setPitch(bfState.tts_pitch)
end
end
})
local function initTTSBusSim()
if _G.bicaraCustom then return end
if bfState.tts_engine ~= "" then
pcall(function() myTTS = new("android.speech.tts.TextToSpeech", ctx, ttsListener, bfState.tts_engine) end)
end
if not myTTS then
myTTS = new("android.speech.tts.TextToSpeech", ctx, ttsListener)
end
end
initTTSBusSim()
local function bicara(teks)
if _G.bicaraCustom then
pcall(function() _G.bicaraCustom(teks) end)
elseif myTTS then
pcall(function() myTTS.speak(teks, 0, nil, nil) end)
end
end
local function bicaraPembacaLayar(teks)
pcall(function()
local target = activeScreenReaderView or (activity and activity.getWindow().getDecorView())
if target then target.announceForAccessibility(teks) end
end)
end
local cachedVibrator = nil
local function dapatkanVibrator()
if not cachedVibrator then
pcall(function() cachedVibrator = ctx.getSystemService(Context.VIBRATOR_SERVICE) end)
end
return cachedVibrator
end
local function getar(ms)
if not bfState.getar then return end
local vib = dapatkanVibrator()
if vib then pcall(function() vib.vibrate(ms) end) end
end
local function hentikanGetaran()
local vib = dapatkanVibrator()
if vib then pcall(function() vib.cancel() end) end
end
local function deteksiDurasiMs(path)
local dur = 0
if not fileAda(path) then return 0 end
pcall(function()
local mmr = MediaMetadataRetriever()
mmr.setDataSource(path)
dur = tonumber(mmr.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)) or 0
mmr.release()
end)
return dur
end
local function terapkanAtributAudioGame(mp, adalahMusik)
if not mp then return end
pcall(function()
local b = new("android.media.AudioAttributes$Builder")
b.setUsage(AudioAttributes.USAGE_GAME)
b.setContentType(adalahMusik and AudioAttributes.CONTENT_TYPE_MUSIC or AudioAttributes.CONTENT_TYPE_SONIFICATION)
mp.setAudioAttributes(b.build())
end)
end
local function terapkanPitchMediaPlayer(mp, pitchTarget)
if not mp then return false end
local val = math.max(0.50, math.min(2.00, pitchTarget or 1.0))
local ok = pcall(function()
local params = mp.getPlaybackParams()
params.setPitch(val)
params.setSpeed(val)
mp.setPlaybackParams(params)
end)
if not ok then
ok = pcall(function()
local params = new("android.media.PlaybackParams")
params.setPitch(val)
params.setSpeed(val)
mp.setPlaybackParams(params)
end)
end
return ok
end
local function aturEqualizerProfil(eqObj, profil)
if not eqObj then return end
pcall(function()
local numBands = eqObj.getNumberOfBands()
local levelRange = eqObj.getBandLevelRange()
if not numBands or numBands <= 0 or not levelRange then return end
local minLvl, maxLvl = levelRange[1], levelRange[2]
for b = 0, numBands - 1 do
local freq = eqObj.getCenterFreq(b) or 1000000
local targetLvl = 0
if profil == "luar_tertutup" then
targetLvl = (freq <= 150000) and math.floor(minLvl * 0.45) or ((freq <= 400000) and math.floor(minLvl * 0.85) or minLvl)
elseif profil == "musik_dalam_mobil" then
targetLvl = (freq <= 120000) and math.floor(maxLvl * 0.75) or ((freq <= 350000) and math.floor(minLvl * 0.20) or ((freq <= 3500000) and math.floor(maxLvl * 0.35) or math.floor(minLvl * 0.30)))
elseif profil == "kabin_getar" then
targetLvl = (freq <= 250000) and math.floor(maxLvl * 0.85) or ((freq <= 600000) and math.floor(maxLvl * 0.30) or ((freq <= 1500000) and 0 or math.floor(minLvl * 0.35)))
end
eqObj.setBandLevel(b, targetLvl)
end
eqObj.setEnabled(true)
end)
end
local spEngine, spSampleId, spReady, spDurasiMs = nil, {}, {}, {}
local function pastikanSoundPoolSiap()
if spEngine then return end
pcall(function()
local attrBuilder = new("android.media.AudioAttributes$Builder")
attrBuilder.setUsage(AudioAttributes.USAGE_GAME)
attrBuilder.setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
local spBuilder = new("android.media.SoundPool$Builder")
spBuilder.setMaxStreams(24)
spBuilder.setAudioAttributes(attrBuilder.build())
spEngine = spBuilder.build()
end)
if not spEngine then
pcall(function() spEngine = SoundPool(24, AudioManager.STREAM_MUSIC, 0) end)
end
if spEngine then
pcall(function()
spEngine.setOnLoadCompleteListener(proxy("android.media.SoundPool$OnLoadCompleteListener", {
onLoadComplete = function(_, sampleId, status)
if status == 0 then
for path, sid in pairs(spSampleId) do
if sid == sampleId then
spReady[path] = true
break
end
end
end
end
}))
end)
end
end
local function muatKeSoundPool(path, paksaMuat)
if not fileAda(path) then return false end
if spDurasiMs[path] == nil then spDurasiMs[path] = deteksiDurasiMs(path) end
local dur = spDurasiMs[path]
if not paksaMuat and (dur <= 0 or dur > 4500) then return false end
pastikanSoundPoolSiap()
if not spEngine then return false end
if not spSampleId[path] then
local okLoad, sid = pcall(function() return spEngine.load(path, 1) end)
if okLoad and sid and sid > 0 then
spSampleId[path] = sid
else
return false
end
end
return true
end
local function preloadSemuaAudioSoundPool()
local wajib = {
PATH_AUDIO.tombol_nzr, PATH_AUDIO.starter, PATH_AUDIO.alarm_mundur,
PATH_AUDIO.sein, PATH_AUDIO.wiper, PATH_AUDIO.ac_nyala,
PATH_AUDIO.beli_bis, PATH_AUDIO.performa_uang,
PATH_AUDIO.mesin_idle, PATH_AUDIO.mesin_isuzu, PATH_AUDIO.mesin_hino,
PATH_AUDIO.mesin_mercedes, PATH_AUDIO.mesin_scania, PATH_AUDIO.mesin_volvo
}
for _, p in ipairs(wajib) do muatKeSoundPool(p, true) end
end
preloadSemuaAudioSoundPool()
local function buatLoopMesinTunggal(filePath, volume, pitchVal)
if not fileAda(filePath) then return nil end
local curVol = volume or 0.65
local initPitch = math.max(0.50, math.min(2.00, pitchVal or 1.0))
local appliedPitch = -1.0
local stopped = false
local streamId = 0
muatKeSoundPool(filePath, true)
if spEngine and spSampleId[filePath] and spReady[filePath] then
local okPlay, sid = pcall(function() return spEngine.play(spSampleId[filePath], curVol, curVol, 10, -1, initPitch) end)
if okPlay and sid and sid > 0 then
streamId = sid
appliedPitch = initPitch
end
end
if streamId ~= 0 then
return {
setVolume = function(v)
if stopped then return end
curVol = v
pcall(function() spEngine.setVolume(streamId, v, v) end)
end,
pertahankanVolume = function()
if stopped then return end
pcall(function()
spEngine.setVolume(streamId, curVol, curVol)
if appliedPitch > 0 then spEngine.setRate(streamId, appliedPitch) end
end)
end,
setPitch = function(p)
if stopped then return end
local clamped = math.max(0.50, math.min(2.00, p))
if math.abs(clamped - appliedPitch) < 0.002 then return end
appliedPitch = clamped
pcall(function() spEngine.setRate(streamId, clamped) end)
end,
stop = function()
if stopped then return end
stopped = true
if streamId ~= 0 and spEngine then
pcall(function() spEngine.stop(streamId) end)
streamId = 0
end
end
}
end
local singlePlayer = nil
local tickSync = 0
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(filePath)
mp.setLooping(true)
mp.setVolume(curVol, curVol)
mp.prepare()
mp.start()
terapkanPitchMediaPlayer(mp, initPitch)
appliedPitch = initPitch
singlePlayer = mp
end)
return {
setVolume = function(v)
if stopped or not singlePlayer then return end
curVol = v
pcall(function() singlePlayer.setVolume(v, v) end)
end,
pertahankanVolume = function()
if stopped or not singlePlayer then return end
pcall(function()
singlePlayer.setVolume(curVol, curVol)
tickSync = tickSync + 1
if tickSync >= 3 and appliedPitch > 0 then
tickSync = 0
terapkanPitchMediaPlayer(singlePlayer, appliedPitch)
end
end)
end,
setPitch = function(p)
if stopped or not singlePlayer then return end
local clamped = math.max(0.50, math.min(2.00, p))
if math.abs(clamped - appliedPitch) < 0.002 then return end
appliedPitch = clamped
terapkanPitchMediaPlayer(singlePlayer, clamped)
end,
stop = function()
if stopped then return end
stopped = true
if singlePlayer then
local mp = singlePlayer
singlePlayer = nil
pcall(function()
mp.setLooping(false)
if mp.isPlaying() then mp.stop() end
mp.release()
end)
end
end
}
end
local function buatLoopTunggal(filePath, volume, pitchVal, gunakanMediaPlayerTunggal)
if not fileAda(filePath) then return nil end
local curVol, appliedPitch, stopped, streamId = volume or 0.5, pitchVal or 1.0, false, 0
if not gunakanMediaPlayerTunggal then
muatKeSoundPool(filePath, true)
if spEngine and spSampleId[filePath] and spReady[filePath] then
local okPlay, sid = pcall(function() return spEngine.play(spSampleId[filePath], curVol, curVol, 2, -1, appliedPitch) end)
if okPlay and sid and sid > 0 then streamId = sid end
end
end
if streamId ~= 0 then
return {
setVolume = function(v)
if stopped then return end
curVol = v
pcall(function() spEngine.setVolume(streamId, v, v) end)
end,
pertahankanVolume = function()
if not stopped then pcall(function() spEngine.setVolume(streamId, curVol, curVol) end) end
end,
setPitch = function(p)
if stopped or math.abs(p - appliedPitch) < 0.012 then return end
appliedPitch = p
pcall(function() spEngine.setRate(streamId, p) end)
end,
stop = function()
if stopped then return end
stopped = true
pcall(function() spEngine.stop(streamId) end)
streamId = 0
end
}
end
local singlePlayer = nil
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(filePath)
mp.setLooping(true)
mp.setVolume(curVol, curVol)
mp.prepare()
mp.start()
singlePlayer = mp
end)
return {
setVolume = function(v)
if stopped or not singlePlayer then return end
curVol = v
pcall(function() singlePlayer.setVolume(v, v) end)
end,
pertahankanVolume = function()
if not stopped and singlePlayer then pcall(function() singlePlayer.setVolume(curVol, curVol) end) end
end,
setPitch = function(_) end,
stop = function()
if stopped then return end
stopped = true
if singlePlayer then
local mp = singlePlayer
singlePlayer = nil
pcall(function()
mp.setLooping(false)
if mp.isPlaying() then mp.stop() end
mp.release()
end)
end
end
}
end
local function buatPemutarKabinBergetar(filePath, volume)
if not fileAda(filePath) then return nil end
local curVol, stopped, mpKabin, eqKabin, bassKabin = volume or 0.5, false, nil, nil, nil
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(filePath)
mp.setLooping(true)
mp.setVolume(curVol, curVol)
mp.prepare()
mpKabin = mp
local sessionId = mp.getAudioSessionId()
if sessionId and sessionId ~= 0 then
pcall(function()
local eq = Equalizer(0, sessionId)
aturEqualizerProfil(eq, "kabin_getar")
eqKabin = eq
end)
pcall(function()
local bb = BassBoost(0, sessionId)
if bb.getStrengthSupported() then bb.setStrength(850) end
bb.setEnabled(true)
bassKabin = bb
end)
end
end)
if not mpKabin then return nil end
return {
lanjutkan = function(volBaru)
if stopped or not mpKabin then return end
if volBaru ~= nil then curVol = volBaru end
pcall(function()
mpKabin.setVolume(curVol, curVol)
if not mpKabin.isPlaying() then
mpKabin.start()
end
end)
end,
jeda = function()
if stopped or not mpKabin then return end
pcall(function()
if mpKabin.isPlaying() then
mpKabin.pause()
end
end)
end,
sedangAktif = function()
if stopped or not mpKabin then return false end
local aktif = false
pcall(function() aktif = mpKabin.isPlaying() end)
return aktif
end,
setPitch = function(_) end,
setVolume = function(v)
if stopped or not mpKabin then return end
curVol = v
pcall(function() mpKabin.setVolume(v, v) end)
end,
pertahankanVolume = function()
if stopped or not mpKabin then return end
pcall(function() mpKabin.setVolume(curVol, curVol) end)
end,
stop = function()
if stopped then return end
stopped = true
lepasEfekAudio(eqKabin)
lepasEfekAudio(bassKabin)
eqKabin, bassKabin = nil, nil
if mpKabin then
local mp = mpKabin
mpKabin = nil
pcall(function()
mp.setLooping(false)
if mp.isPlaying() then mp.stop() end
mp.release()
end)
end
end
}
end
local function buatLoopMusikTanpaJeda(filePath, volume, profilEqAwal)
if not fileAda(filePath) then return nil end
local curVol, curProfilEq, stopped = volume or 0.5, profilEqAwal or "normal", false
local mpAktif, mpBerikutnya, eqAktif, eqBerikutnya, penjagaVolumeRunnable = nil, nil, nil, nil, nil
local function lepasPlayer(mp)
if not mp then return end
pcall(function()
mp.setOnCompletionListener(nil)
if mp.isPlaying() then mp.stop() end
mp.release()
end)
end
local function buatInstanceTerprepare()
local mp, eq = nil, nil
pcall(function()
local p = MediaPlayer()
terapkanAtributAudioGame(p, true)
p.setDataSource(filePath)
p.setLooping(false)
p.setVolume(curVol, curVol)
p.prepare()
mp = p
local sid = p.getAudioSessionId()
if sid and sid ~= 0 then
pcall(function()
local e = Equalizer(0, sid)
aturEqualizerProfil(e, curProfilEq)
eq = e
end)
end
end)
return mp, eq
end
local siapkanRantaiBerikutnya
siapkanRantaiBerikutnya = function(playerSaatIni)
if stopped or not playerSaatIni then return end
mpBerikutnya, eqBerikutnya = buatInstanceTerprepare()
if mpBerikutnya then
pcall(function() playerSaatIni.setNextMediaPlayer(mpBerikutnya) end)
end
pcall(function()
playerSaatIni.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(mpSelesai)
if stopped then
lepasEfekAudio(eqAktif)
lepasPlayer(mpSelesai)
return
end
local penerus, penerusEq = mpBerikutnya, eqBerikutnya
mpBerikutnya, eqBerikutnya = nil, nil
lepasEfekAudio(eqAktif)
lepasPlayer(mpSelesai)
if penerus then
mpAktif, eqAktif = penerus, penerusEq
else
mpAktif, eqAktif = buatInstanceTerprepare()
end
if mpAktif then
pcall(function()
mpAktif.setVolume(curVol, curVol)
if not mpAktif.isPlaying() then mpAktif.start() end
end)
siapkanRantaiBerikutnya(mpAktif)
end
end
}))
end)
end
mpAktif, eqAktif = buatInstanceTerprepare()
if not mpAktif then return nil end
pcall(function()
mpAktif.setVolume(curVol, curVol)
mpAktif.start()
end)
siapkanRantaiBerikutnya(mpAktif)
penjagaVolumeRunnable = proxy("java.lang.Runnable", {
run = function()
if stopped then return end
pcall(function()
if mpAktif then mpAktif.setVolume(curVol, curVol) end
if mpBerikutnya then mpBerikutnya.setVolume(curVol, curVol) end
end)
mainHandler.postDelayed(penjagaVolumeRunnable, 150)
end
})
mainHandler.postDelayed(penjagaVolumeRunnable, 150)
return {
setVolume = function(v)
if stopped then return end
curVol = v
pcall(function()
if mpAktif then mpAktif.setVolume(v, v) end
if mpBerikutnya then mpBerikutnya.setVolume(v, v) end
end)
end,
setProfilEq = function(profilBaru)
if stopped then return end
curProfilEq = profilBaru
aturEqualizerProfil(eqAktif, profilBaru)
aturEqualizerProfil(eqBerikutnya, profilBaru)
end,
pertahankanVolume = function()
if stopped then return end
pcall(function()
if mpAktif then mpAktif.setVolume(curVol, curVol) end
if mpBerikutnya then mpBerikutnya.setVolume(curVol, curVol) end
end)
end,
setPitch = function(_) end,
stop = function()
if stopped then return end
stopped = true
batalTunda(penjagaVolumeRunnable)
penjagaVolumeRunnable = nil
lepasEfekAudio(eqAktif)
lepasEfekAudio(eqBerikutnya)
lepasPlayer(mpAktif)
lepasPlayer(mpBerikutnya)
eqAktif, eqBerikutnya, mpAktif, mpBerikutnya = nil, nil, nil, nil
end
}
end
local snd = {
bgmMenu = nil, bgmSampai = nil, jalanRaya = nil, ambMalam = nil,
mesin = nil, kabin = nil, sein = nil, wiper = nil,
hujan = nil, ac = nil, tahuBulat = nil, esKrim = nil, pengamen = nil, telolet = nil, teloletId = nil
}
local musikPerangkat = {mp = nil, eq = nil, bb = nil, reverb = nil, vol = 0.70, sedangDiputar = false}
local aktifOneShot = {
klakson = {stream = 0, mp = nil},
alarmMundur = {stream = 0, mp = nil},
pintu = {stream = 0, mp = nil, timer = nil},
starter = {stream = 0, mp = nil, timer = nil, catchTimer = nil},
kendaraanLewat = {stream = 0, mp = nil, eq = nil},
gantiGigi = {stream = 0, mp = nil},
efekTunggal = {stream = 0, mp = nil}
}
local tilangPintuTimer, restAreaTimer = nil, nil
local function batalkanTimerTertunda()
batalTunda(tilangPintuTimer)
batalTunda(restAreaTimer)
tilangPintuTimer, restAreaTimer = nil, nil
end
local function hentikanHandleTunggal(slotName)
local h = aktifOneShot[slotName]
if not h then return end
batalTunda(h.timer)
batalTunda(h.catchTimer)
h.timer, h.catchTimer = nil, nil
lepasEfekAudio(h.eq)
h.eq = nil
if h.stream ~= 0 and spEngine then
pcall(function() spEngine.stop(h.stream) end)
h.stream = 0
end
if h.mp then
pcall(function()
if h.mp.isPlaying() then h.mp.stop() end
h.mp.release()
end)
h.mp = nil
end
end
local function stopLoopChannel(key)
if snd[key] then
pcall(function() snd[key].stop() end)
snd[key] = nil
end
if key == "telolet" then
snd.teloletId = nil
end
end
local function hentikanMusikPerangkat()
musikPerangkat.sedangDiputar = false
lepasEfekAudio(musikPerangkat.eq)
lepasEfekAudio(musikPerangkat.bb)
lepasEfekAudio(musikPerangkat.reverb)
musikPerangkat.eq, musikPerangkat.bb, musikPerangkat.reverb = nil, nil, nil
if musikPerangkat.mp then
local m = musikPerangkat.mp
musikPerangkat.mp = nil
pcall(function()
m.setOnCompletionListener(nil)
if m.isPlaying() then m.stop() end
m.release()
end)
end
end
local function hentikanSemuaAudioSimulasi()
batalkanTimerTertunda()
for k in pairs(snd) do
if k ~= "teloletId" then stopLoopChannel(k) end
end
hentikanMusikPerangkat()
for slotName in pairs(aktifOneShot) do hentikanHandleTunggal(slotName) end
hentikanGetaran()
end
local function mainkanKlikTombol(filePath, volOverride)
if not bfState.sfx or not fileAda(filePath) then return end
local v = volOverride or bfState.volEfek
muatKeSoundPool(filePath, false)
if spEngine and spSampleId[filePath] and spReady[filePath] then
pcall(function() spEngine.play(spSampleId[filePath], v, v, 1, 0, 1.0) end)
return
end
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(filePath)
mp.setVolume(v, v)
mp.prepare()
mp.start()
mp.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m) pcall(function() m.release() end) end
}))
end)
end
local function mainkanSuaraGantiGigi()
if not bfState.sfx or not fileAda(PATH_AUDIO.ganti_gigi) then return end
hentikanHandleTunggal("gantiGigi")
local v = bfState.volEfek
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(PATH_AUDIO.ganti_gigi)
mp.setVolume(v, v)
mp.prepare()
mp.start()
aktifOneShot.gantiGigi.mp = mp
mp.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
pcall(function() m.release() end)
if aktifOneShot.gantiGigi.mp == m then aktifOneShot.gantiGigi.mp = nil end
end
}))
end)
end
local function mainkanEfekTunggal(filePath, volOverride, slotName, onSelesai, durasiMaksMs)
if not bfState.sfx or not fileAda(filePath) then
if onSelesai then onSelesai() end
return
end
local slot = slotName or "efekTunggal"
hentikanHandleTunggal(slot)
local v = volOverride or bfState.volEfek
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(filePath)
mp.setVolume(v, v)
mp.prepare()
mp.start()
aktifOneShot[slot].mp = mp
if durasiMaksMs and durasiMaksMs > 0 then
aktifOneShot[slot].timer = tunda(durasiMaksMs, function()
aktifOneShot[slot].timer = nil
if aktifOneShot[slot].mp == mp then
hentikanHandleTunggal(slot)
if onSelesai then onSelesai() end
end
end)
end
mp.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
batalTunda(aktifOneShot[slot].timer)
aktifOneShot[slot].timer = nil
pcall(function() m.release() end)
if aktifOneShot[slot].mp == m then aktifOneShot[slot].mp = nil end
if onSelesai then onSelesai() end
end
}))
end)
end
local function mulaiBGMMenuBusSim()
stopLoopChannel("bgmSampai")
stopLoopChannel("jalanRaya")
if not bfState.bgm then
stopLoopChannel("bgmMenu")
return
end
if not snd.bgmMenu then
snd.bgmMenu = buatLoopMusikTanpaJeda(PATH_AUDIO.bgm_menu, bfState.volMusik * 0.75, "normal")
end
end
local function mulaiBGMSampaiTerminal()
stopLoopChannel("bgmMenu")
if not bfState.bgm then
stopLoopChannel("bgmSampai")
return
end
if not snd.bgmSampai then
snd.bgmSampai = buatLoopMusikTanpaJeda(PATH_AUDIO.bgm_sampai, bfState.volMusik * 0.75, "normal")
end
end
local bisAwalDefault = dapatkanDataBisAktif()
local sim = {
aktif = false,
fase = "parkir_asal",
total_jarak_rute = 71500,
jarak_tempuh = 0,
mundur_parkir = 0,
maju_mentok_asal = 0,
parkir_maju_1 = 0,
parkir_belok = false,
parkir_mundur = 0,
parkir_maju_2 = 0,
gerbang_tol = {},
terminal_lewat = {},
model = bisAwalDefault.nama,
kapasitas_maks = bisAwalDefault.kursi,
penumpang = 0,
total_pengguna_layanan = 0,
total_penumpang_turun = 0,
kapasitas_solar_maks = bisAwalDefault.solar,
bahan_bakar = bisAwalDefault.solar,
kecepatan_maks = bisAwalDefault.kecepatan_maks,
tarif_per_penumpang = bisAwalDefault.tarif_per_penumpang or 45000,
decel_multiplier = bisAwalDefault.decel_multiplier or 0.12,
audio_mesin = bisAwalDefault.audio_mesin or PATH_AUDIO.mesin_idle,
audio_klakson = bisAwalDefault.audio_klakson or PATH_AUDIO.klakson,
mesin_nyala = false,
starter_klik_sekarang = 0,
starter_target_klik = 0,
kecepatan = 0.0,
gigi = 0,
gigi_1_diumumkan = false,
pitch_mesin = 1.0,
timer_naik_nada = 0.0,
transisi_gigi_turun = false,
target_pitch_turun = 1.0,
gas_maju_tahan = false,
gas_maju_kunci = false,
gas_mundur_tahan = false,
gas_mundur_kunci = false,
rem_tahan = false,
timer_alarm_mundur = 0.0,
timer_getar_gas = 0.0,
pintu_terbuka = true,
lampu_utama = false,
sein_kiri = false,
sein_kanan = false,
wiper_aktif = false,
ac_aktif = false,
hujan_aktif = false,
mapping_otomatis = true,
segmen_rute_diumumkan = 0,
musik_perangkat_aktif = false,
musik_folder_aktif = "",
musik_daftar_lagu = {},
musik_indeks_lagu = 0,
musik_acak = false,
musik_ulangi = false,
waktu_sim_detik = 0,
hari_jadwal_hujan = 1,
jam_hujan_1 = 14,
jam_hujan_2 = -1,
lampu_merah_berikutnya = 3200,
lampu_merah_diumumkan = false,
status_lampu = "Hijau",
timer_lampu = 0,
ditilang_pause = false,
tilang_pintu_pending = false,
macet_aktif = false,
antrean_macet = {},
kendaraan_depan = "",
jarak_kendaraan_depan = 0,
timer_macet = 0,
interval_petugas_macet = 6.5,
cooldown_macet = 75.0,
salip_aktif = false,
salip_kendaraan = "",
salip_jarak = 0,
salip_arah_nyalip = "kanan",
salip_akan_belok = false,
salip_arah_belok = "kiri",
salip_sudah_belok = false,
cooldown_salip = 35.0,
tikungan_aktif = false,
tikungan_arah = "kanan",
tikungan_jarak = 0,
tikungan_cue_diumumkan = false,
cooldown_tikungan = 45.0,
tahu_bulat_aktif = false,
tahu_bulat_jarak = 0,
cooldown_tahu_bulat = 60.0,
es_krim_aktif = false,
es_krim_jarak = 0,
cooldown_es_krim = 65.0,
pengamen_aktif = false,
pengamen_jarak = 0,
cooldown_pengamen = 45.0,
pom_aktif = false,
pom_jarak = 0,
pom_arah = "kiri",
sedang_isi_solar = false,
cooldown_pom = 55.0,
rest_area_aktif = false,
rest_area_jarak = 0,
sedang_rest_area = false,
cooldown_rest_area = 80.0,
pnp_jalan_aktif = false,
pnp_jalan_tipe = "naik",
pnp_jalan_jarak = 0,
pnp_jalan_siap_belok = false,
sedang_proses_pnp_jalan = false,
cooldown_pnp_jalan = 110.0,
timer_cek_sein = 0,
timer_cek_lampu = 0,
timer_cek_wiper = 0,
timer_mapping_tts = 0,
timer_penumpang_naik = 0
}
local function pastikanSuaraMesinNyala()
if not sim.mesin_nyala or not bfState.sfx then return end
if not snd.mesin then
snd.mesin = buatLoopMesinTunggal(sim.audio_mesin, bfState.volEfek * 0.65, sim.pitch_mesin)
end
end
local function perbaruiLapisanSuaraMesin(pitchAktif)
if not sim.mesin_nyala or not bfState.sfx then return end
pastikanSuaraMesinNyala()
local p = math.max(0.50, math.min(2.00, pitchAktif or 1.0))
if snd.mesin then
snd.mesin.setPitch(p)
snd.mesin.setVolume(bfState.volEfek * 0.65)
end
end
local function resetGerakKendaraan(termasukMundur, resetNadaMesin)
sim.kecepatan = 0
sim.gigi = 0
sim.gigi_1_diumumkan = false
sim.pitch_mesin = 1.0
sim.timer_naik_nada = 0.0
sim.transisi_gigi_turun = false
sim.gas_maju_tahan = false
sim.gas_maju_kunci = false
sim.timer_getar_gas = 0.0
if termasukMundur then
sim.gas_mundur_tahan = false
sim.gas_mundur_kunci = false
sim.timer_alarm_mundur = 0.0
end
if snd.kabin then snd.kabin.jeda() end
if resetNadaMesin and sim.mesin_nyala then
perbaruiLapisanSuaraMesin(1.0)
end
end
local function mainkanKlaksonTunggal()
local fileKlakson = sim.audio_klakson or PATH_AUDIO.klakson
if not bfState.sfx or not fileAda(fileKlakson) then return end
hentikanHandleTunggal("klakson")
local v = bfState.volEfek * 0.85
muatKeSoundPool(fileKlakson, false)
if spEngine and spSampleId[fileKlakson] and spReady[fileKlakson] then
local ok, sid = pcall(function() return spEngine.play(spSampleId[fileKlakson], v, v, 2, 0, 1.0) end)
if ok and sid and sid > 0 then
aktifOneShot.klakson.stream = sid
return
end
end
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(fileKlakson)
mp.setVolume(v, v)
mp.prepare()
mp.start()
aktifOneShot.klakson.mp = mp
mp.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
pcall(function() m.release() end)
if aktifOneShot.klakson.mp == m then aktifOneShot.klakson.mp = nil end
end
}))
end)
end
local function perbaruiAkustikPintu()
local pintuTertutup = not sim.pintu_terbuka
if snd.jalanRaya then
snd.jalanRaya.setProfilEq(pintuTertutup and "luar_tertutup" or "normal")
snd.jalanRaya.setVolume(bfState.volMusik * (pintuTertutup and 0.12 or 0.55))
end
if aktifOneShot.kendaraanLewat.mp then
pcall(function()
local vLewat = bfState.volEfek * (pintuTertutup and 0.10 or 0.38)
aktifOneShot.kendaraanLewat.mp.setVolume(vLewat, vLewat)
if aktifOneShot.kendaraanLewat.eq then
aturEqualizerProfil(aktifOneShot.kendaraanLewat.eq, pintuTertutup and "luar_tertutup" or "normal")
end
end)
end
if musikPerangkat.mp then
pcall(function()
if musikPerangkat.eq then
aturEqualizerProfil(musikPerangkat.eq, pintuTertutup and "musik_dalam_mobil" or "normal")
end
if musikPerangkat.bb then
if pintuTertutup and musikPerangkat.bb.getStrengthSupported() then
musikPerangkat.bb.setStrength(550)
musikPerangkat.bb.setEnabled(true)
else
musikPerangkat.bb.setEnabled(false)
end
end
if musikPerangkat.reverb then
if pintuTertutup then
musikPerangkat.reverb.setPreset(PresetReverb.PRESET_SMALLROOM)
musikPerangkat.reverb.setEnabled(true)
else
musikPerangkat.reverb.setEnabled(false)
end
end
end)
end
end
local function mainkanKendaraanLewatDenganAkustik(filePath)
if not bfState.sfx or not fileAda(filePath) then return end
hentikanHandleTunggal("kendaraanLewat")
local pintuTertutup = not sim.pintu_terbuka
local v = bfState.volEfek * (pintuTertutup and 0.10 or 0.38)
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, false)
mp.setDataSource(filePath)
mp.setVolume(v, v)
mp.prepare()
mp.start()
aktifOneShot.kendaraanLewat.mp = mp
local sid = mp.getAudioSessionId()
if sid and sid ~= 0 then
pcall(function()
local eq = Equalizer(0, sid)
aturEqualizerProfil(eq, pintuTertutup and "luar_tertutup" or "normal")
aktifOneShot.kendaraanLewat.eq = eq
end)
end
mp.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function(m)
lepasEfekAudio(aktifOneShot.kendaraanLewat.eq)
aktifOneShot.kendaraanLewat.eq = nil
pcall(function() m.release() end)
if aktifOneShot.kendaraanLewat.mp == m then aktifOneShot.kendaraanLewat.mp = nil end
end
}))
end)
end
local putarLaguPadaIndeks
putarLaguPadaIndeks = function(idxBaru, posisiMsAwal)
local jmlLagu = #sim.musik_daftar_lagu
if jmlLagu == 0 then return end
if idxBaru < 1 then idxBaru = jmlLagu elseif idxBaru > jmlLagu then idxBaru = 1 end
local fileLagu = sim.musik_daftar_lagu[idxBaru]
if not fileAda(fileLagu) then return end
hentikanMusikPerangkat()
sim.musik_indeks_lagu = idxBaru
sim.musik_perangkat_aktif = true
pcall(function()
local mp = MediaPlayer()
terapkanAtributAudioGame(mp, true)
mp.setDataSource(fileLagu)
mp.setLooping(false)
mp.setVolume(musikPerangkat.vol, musikPerangkat.vol)
mp.prepare()
if posisiMsAwal and posisiMsAwal > 0 then
local dur = mp.getDuration() or 0
if dur <= 0 or posisiMsAwal < dur then mp.seekTo(posisiMsAwal) end
end
mp.start()
musikPerangkat.mp = mp
musikPerangkat.sedangDiputar = true
local sid = mp.getAudioSessionId()
if sid and sid ~= 0 then
pcall(function() musikPerangkat.eq = Equalizer(0, sid) end)
pcall(function() musikPerangkat.bb = BassBoost(0, sid) end)
pcall(function() musikPerangkat.reverb = PresetReverb(0, sid) end)
end
perbaruiAkustikPintu()
mp.setOnCompletionListener(proxy("android.media.MediaPlayer$OnCompletionListener", {
onCompletion = function()
local total = #sim.musik_daftar_lagu
if not sim.musik_perangkat_aktif or total == 0 then
hentikanMusikPerangkat()
return
end
if sim.musik_ulangi then
putarLaguPadaIndeks(sim.musik_indeks_lagu, 0)
elseif sim.musik_acak then
local nextAcak = math.random(1, total)
if total > 1 and nextAcak == sim.musik_indeks_lagu then
nextAcak = (sim.musik_indeks_lagu % total) + 1
end
putarLaguPadaIndeks(nextAcak, 0)
else
putarLaguPadaIndeks(sim.musik_indeks_lagu + 1, 0)
end
end
}))
end)
end
local tickSimRunnable, trafficAmbientRunnable, updateHUDCallback, updateMapPosisiCallback = nil, nil, nil, nil
local dialogStack = {}
local function tampilkanDialog(d)
if service then d.getWindow().setType(2032) end
d.show()
table.insert(dialogStack, d)
return d
end
local function tutupSemuaDialog()
for _, d in ipairs(dialogStack) do
pcall(function() d.dismiss() end)
end
dialogStack = {}
end
local function hentikanSemuaLoopSimulasi()
sim.aktif = false
batalTunda(tickSimRunnable)
batalTunda(trafficAmbientRunnable)
tickSimRunnable, trafficAmbientRunnable = nil, nil
hentikanSemuaAudioSimulasi()
end
local function lepasSoundPoolGlobal()
if spEngine then
pcall(function() spEngine.release() end)
spEngine, spSampleId, spReady = nil, {}, {}
end
end
_G.carSimCleanupGlobal = function()
hentikanSemuaLoopSimulasi()
tutupSemuaDialog()
lepasSoundPoolGlobal()
end
_G.CarSimulatorLogistik = {
dapatkanDaftarMobilDimiliki = function()
local daftar = {}
for _, m in ipairs(KATALOG_BIS) do
if apakahBisDimiliki(m.id) then
table.insert(daftar, {
id = m.id,
nama = m.nama,
harga_beli = m.harga,
harga_jual = math.floor(m.harga * 0.75),
bisa_dijual = (m.id ~= "toyota_hiace"),
kursi = m.kursi,
solar = m.solar
})
end
end
return daftar
end,
jualMobil = function(bisId)
if not bisId or bisId == "toyota_hiace" then
return false, 0, "Armada bawaan utama tidak dapat dijual."
end
if not apakahBisDimiliki(bisId) then
return false, 0, "Armada tidak ditemukan di garasi."
end
for _, m in ipairs(KATALOG_BIS) do
if m.id == bisId then
local hargaJual = math.floor(m.harga * 0.75)
setBisDimiliki(bisId, false)
if dapatkanIdBisAktif() == bisId then setIdBisAktif("toyota_hiace") end
muatPengaturanDanSaldoBF()
simpanSaldoBF(bfState.uang + hargaJual)
mainkanEfekTunggal(PATH_AUDIO.performa_uang, bfState.volEfek, "efekTunggal")
return true, hargaJual, "Berhasil menjual " .. m.nama .. " ke Pusat Logistik seharga " .. formatRupiah(hargaJual) .. " rupiah."
end
end
return false, 0, "Data armada tidak valid."
end
}
_G.jualMobilKePusatLogistik = _G.CarSimulatorLogistik.jualMobil
local nama_hari_id = {"Jumat", "Sabtu", "Minggu", "Senin", "Selasa", "Rabu", "Kamis"}
local bulan_id = {"Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"}
local hari_per_bulan = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
local function dapatkanWaktuGame()
local totalMenit = math.floor(math.floor(sim.waktu_sim_detik) / 60)
local totalJam = 6 + math.floor(totalMenit / 60)
local menit = totalMenit % 60
local tambahanHari = math.floor(totalJam / 24)
local jam = totalJam % 24
local namaHari = nama_hari_id[(tambahanHari % 7) + 1]
local tanggal, bulan, tahun = 1 + tambahanHari, 1, 2027
while tanggal > hari_per_bulan[bulan] do
tanggal = tanggal - hari_per_bulan[bulan]
bulan = bulan + 1
if bulan > 12 then
bulan = 1
tahun = tahun + 1
end
end
local ketWaktu = "Malam"
if jam >= 1 and jam < 4 then ketWaktu = "Dini Hari"
elseif jam >= 4 and jam < 11 then ketWaktu = "Pagi"
elseif jam >= 11 and jam < 15 then ketWaktu = "Siang"
elseif jam >= 15 and jam < 18 then ketWaktu = "Sore"
end
local teksRingkas = string.format("Hari %s Tanggal %d %s %d | Pukul %02d:%02d %s", namaHari, tanggal, bulan_id[bulan], tahun, jam, menit, ketWaktu)
local teksTTS = (menit == 0)
and string.format("Hari %s Tanggal %d %s %d, Pukul %d tepat %s.", namaHari, tanggal, bulan_id[bulan], tahun, jam, ketWaktu)
or string.format("Hari %s Tanggal %d %s %d, Pukul %d lewat %d menit %s.", namaHari, tanggal, bulan_id[bulan], tahun, jam, menit, ketWaktu)
return teksRingkas, teksTTS, jam, menit, (tambahanHari + 1)
end
local function apakahJamLampuMalam(jam) return jam >= 18 or jam < 6 end
local function apakahSuasanaSuaraMalam(jam) return jam >= 19 or jam < 1 end
local function formatKomaIndonesia(angkaFloat)
return (string.format("%.1f", angkaFloat):gsub("%.", ","):gsub(",0$", ""))
end
local function formatDuaDesimalKoma(angkaFloat)
return (string.format("%.2f", angkaFloat):gsub("%.", ","))
end
local function dapatkanGerbangTolTerdekat()
for _, gt in ipairs(sim.gerbang_tol) do
if not gt.terlewati then
local sisaM = gt.jarak - sim.jarak_tempuh
if sisaM >= -20 then return gt, sisaM end
end
end
return nil, 999999
end
local function dapatkanTerminalBerikutnya()
for _, term in ipairs(sim.terminal_lewat) do
if not term.diumumkan_lewat then return term end
end
return nil
end
local function dapatkanSegmenJalanAktif()
if sim.jarak_tempuh < 6500 then return "Jalan Soekarno Hatta Bandung"
elseif sim.jarak_tempuh < 21000 then return "Jalan Tol Padaleunyi"
end
local termNext = dapatkanTerminalBerikutnya()
return termNext and termNext.koridor or RUTE_DEFAULT.jalan_masuk
end
local function dapatkanTeksPosisiMap()
local baris1 = "Posisi kamu saat ini " .. formatDuaDesimalKoma(sim.jarak_tempuh / 1000.0) .. " km."
local baris2 = ""
if sim.fase == "parkir_asal" then
baris2 = "Berada di area parkir " .. RUTE_DEFAULT.asal_nama .. "."
elseif sim.fase == "sampai_terminal" or sim.fase == "menurunkan_penumpang" or sim.fase == "parkir_tujuan" then
baris2 = "Berada di " .. RUTE_DEFAULT.tujuan_nama .. "."
else
for _, term in ipairs(sim.terminal_lewat) do
local sisaTerm = term.jarak - sim.jarak_tempuh
if sisaTerm > 0 and sisaTerm <= 600 then
baris2 = "Mendekati " .. term.nama .. " (" .. math.floor(sisaTerm) .. " meter lagi)."
break
elseif sisaTerm <= 0 and sisaTerm >= -500 then
baris2 = "Melewati " .. term.nama .. "."
break
end
end
if baris2 == "" then
local gtAktif, sisaGt = dapatkanGerbangTolTerdekat()
if gtAktif and sisaGt > 0 and sisaGt <= 500 then
baris2 = "Mendekati " .. gtAktif.nama .. "."
end
end
if baris2 == "" then
local sisaTujuan = sim.total_jarak_rute - sim.jarak_tempuh
baris2 = (sisaTujuan <= 600 and sisaTujuan > 0)
and ("Mendekati " .. RUTE_DEFAULT.tujuan_nama .. ".")
or ("Melintas di " .. dapatkanSegmenJalanAktif() .. ".")
end
end
return baris1 .. "\n" .. baris2
end
local function formatNarasiMap()
local sisaAkhirM = math.max(10, math.floor(sim.total_jarak_rute - sim.jarak_tempuh))
local jalanAktif = dapatkanSegmenJalanAktif()
if sisaAkhirM <= 150 then
local puluhan = math.max(10, math.floor((sisaAkhirM + 5) / 10) * 10)
return "Dalam " .. puluhan .. " meter, belok kiri untuk masuk ke " .. RUTE_DEFAULT.tujuan_nama .. ". Tujuan Anda berada di sebelah kiri."
end
local termNext = dapatkanTerminalBerikutnya()
if termNext then
local sisaTermM = math.max(50, math.floor(termNext.jarak - sim.jarak_tempuh))
local jarakTeks = (sisaTermM < 1000)
and (math.max(100, math.floor((sisaTermM + 50) / 100) * 100) .. " meter")
or (formatKomaIndonesia(sisaTermM / 1000.0) .. " kilometer")
return "Tetap ikuti " .. jalanAktif .. " sejauh " .. jarakTeks .. " menuju " .. termNext.nama .. ", " .. termNext.kota .. ", sebelum melanjutkan ke " .. RUTE_DEFAULT.tujuan_nama .. "."
end
if sisaAkhirM < 1000 then
local ratusan = math.max(100, math.floor((sisaAkhirM + 50) / 100) * 100)
return "Tetap lurus di " .. jalanAktif .. " sekitar " .. ratusan .. " meter menuju " .. RUTE_DEFAULT.tujuan_nama .. "."
end
return "Terus ikuti " .. jalanAktif .. " sejauh " .. formatKomaIndonesia(sisaAkhirM / 1000.0) .. " kilometer menuju " .. RUTE_DEFAULT.tujuan_nama .. "."
end
local function buatIdPenumpangAcak(jumlah)
local daftar, dipakai = {}, {}
for _ = 1, jumlah do
local idBaru
repeat idBaru = math.random(101, 989) until not dipakai[idBaru]
dipakai[idBaru] = true
table.insert(daftar, "ID " .. idBaru)
end
return table.concat(daftar, ", ")
end
local function simpanWaktuPersistenBusSim()
pref.edit().putFloat("carsim_persistent_waktu_detik", sim.waktu_sim_detik).commit()
end
local function simpanPerjalananBusSim()
local posisiMusikMs, pathLaguAktif = 0, ""
if sim.musik_perangkat_aktif and sim.musik_indeks_lagu >= 1 and sim.musik_indeks_lagu <= #sim.musik_daftar_lagu then
pathLaguAktif = sim.musik_daftar_lagu[sim.musik_indeks_lagu] or ""
if musikPerangkat.mp then
pcall(function() posisiMusikMs = musikPerangkat.mp.getCurrentPosition() or 0 end)
end
end
local ed = pref.edit()
ed.putBoolean("carsim_has_save", true)
ed.putInt("carsim_total_jarak", math.floor(sim.total_jarak_rute))
ed.putFloat("carsim_tempuh_km", math.max(0, sim.jarak_tempuh / 1000.0))
ed.putInt("carsim_jarak_tempuh", math.floor(sim.jarak_tempuh))
ed.putInt("carsim_mundur_parkir", math.floor(sim.mundur_parkir))
ed.putString("carsim_fase", sim.fase)
ed.putInt("carsim_penumpang", sim.penumpang)
ed.putInt("carsim_total_layanan", sim.total_pengguna_layanan)
ed.putInt("carsim_total_turun", sim.total_penumpang_turun)
ed.putFloat("carsim_bbm", sim.bahan_bakar)
ed.putInt("carsim_waktu_detik", math.floor(sim.waktu_sim_detik))
ed.putFloat("carsim_waktu_detik_exact", sim.waktu_sim_detik)
ed.putFloat("carsim_persistent_waktu_detik", sim.waktu_sim_detik)
ed.putInt("carsim_lampu_berikutnya", sim.lampu_merah_berikutnya)
ed.putBoolean("carsim_mesin_nyala", sim.mesin_nyala)
ed.putBoolean("carsim_pintu_terbuka", sim.pintu_terbuka)
ed.putBoolean("carsim_lampu_utama", sim.lampu_utama)
ed.putBoolean("carsim_ac_aktif", sim.ac_aktif)
ed.putBoolean("carsim_wiper_aktif", sim.wiper_aktif)
ed.putBoolean("carsim_hujan_aktif", sim.hujan_aktif)
ed.putInt("carsim_hari_jadwal_hujan", sim.hari_jadwal_hujan)
ed.putInt("carsim_jam_hujan_1", sim.jam_hujan_1)
ed.putInt("carsim_jam_hujan_2", sim.jam_hujan_2)
ed.putBoolean("carsim_musik_aktif", sim.musik_perangkat_aktif)
ed.putString("carsim_musik_folder", sim.musik_folder_aktif or "")
ed.putString("carsim_musik_path", pathLaguAktif)
ed.putInt("carsim_musik_pos_ms", posisiMusikMs)
ed.putFloat("carsim_musik_vol", musikPerangkat.vol)
ed.putBoolean("carsim_musik_acak", sim.musik_acak)
ed.putBoolean("carsim_musik_ulangi", sim.musik_ulangi)
ed.commit()
end
local function hapusSimpananPerjalananBusSim()
local ed = pref.edit()
ed.putBoolean("carsim_has_save", false)
ed.putFloat("carsim_persistent_waktu_detik", sim.waktu_sim_detik)
ed.commit()
end
local function perbaruiSuaraSein()
if sim.sein_kiri or sim.sein_kanan then
if not snd.sein and bfState.sfx then
snd.sein = buatLoopTunggal(PATH_AUDIO.sein, bfState.volEfek * 0.80, 1.0, false)
end
else
stopLoopChannel("sein")
end
end
local function toggleSeinKiri(dariSwitch)
sim.sein_kiri = not sim.sein_kiri
if dariSwitch then mainkanKlikTombol(PATH_AUDIO.pencet) end
perbaruiSuaraSein()
bicara(sim.sein_kiri and "Sein kiri dinyalakan." or "Sein kiri dimatikan.")
end
local function toggleSeinKanan(dariSwitch)
sim.sein_kanan = not sim.sein_kanan
if dariSwitch then mainkanKlikTombol(PATH_AUDIO.pencet) end
perbaruiSuaraSein()
bicara(sim.sein_kanan and "Sein kanan dinyalakan." or "Sein kanan dimatikan.")
end
local function dapatkanPeringatanSeinBelok(arahBelok)
if sim.fase ~= "jalan_raya" then return "" end
if arahBelok == "kanan" and not sim.sein_kanan then
return " Bos, lain kali nyalakan sein kanan dulu sebelum belok."
elseif arahBelok == "kiri" and not sim.sein_kiri then
return " Bos, lain kali nyalakan sein kiri dulu sebelum belok."
end
return ""
end
local function matikanMesinHalus(denganSaklar, callbackSelesai, langsungBerhenti)
hentikanHandleTunggal("starter")
hentikanHandleTunggal("alarmMundur")
if denganSaklar then
mainkanEfekTunggal(PATH_AUDIO.saklar_mati, bfState.volEfek, "efekTunggal")
end
local pitchAwalMati = math.max(1.0, sim.pitch_mesin or 1.0)
sim.mesin_nyala = false
sim.starter_klik_sekarang = 0
sim.starter_target_klik = 0
sim.gas_maju_tahan = false
sim.gas_maju_kunci = false
sim.gas_mundur_tahan = false
sim.gas_mundur_kunci = false
sim.timer_alarm_mundur = 0.0
sim.timer_getar_gas = 0.0
sim.gigi = 0
sim.gigi_1_diumumkan = false
sim.pitch_mesin = 1.0
sim.timer_naik_nada = 0.0
sim.transisi_gigi_turun = false
if not snd.mesin then
if snd.kabin then snd.kabin.jeda() end
if callbackSelesai then callbackSelesai() end
return
end
if langsungBerhenti then
if snd.kabin then snd.kabin.jeda() end
stopLoopChannel("mesin")
if callbackSelesai then callbackSelesai() end
return
end
local volAwal = bfState.volEfek * 0.65
local pitchMati = pitchAwalMati
if snd.kabin then snd.kabin.jeda() end
if snd.mesin then
snd.mesin.setVolume(volAwal)
snd.mesin.setPitch(pitchMati)
end
local turunRunnable
turunRunnable = tunda(65, function()
if not snd.mesin then
if callbackSelesai then callbackSelesai() end
return
end
pitchMati = pitchMati - 0.045
if pitchMati > 0.50 then
snd.mesin.setPitch(pitchMati)
local faktorVol = (pitchMati < 0.65) and math.max(0.25, (pitchMati - 0.50) / 0.15) or 1.0
snd.mesin.setVolume(volAwal * faktorVol)
mainHandler.postDelayed(turunRunnable, 65)
else
stopLoopChannel("mesin")
if callbackSelesai then callbackSelesai() end
end
end)
end
local function picuTilangPolisi(alasanTTS)
sim.ditilang_pause = true
resetGerakKendaraan(true, false)
matikanMesinHalus(false, nil, false)
mainkanEfekTunggal(PATH_AUDIO.sirine_polisi, bfState.volEfek, "efekTunggal")
getar(500)
simpanSaldoBF(bfState.uang - 100000)
bicara(alasanTTS .. " Saldo Battlefield Frontline dikurangi 100.000 rupiah dan mesin dimatikan. Tunggu pemeriksaan selesai.")
tunda(12000, function()
if not sim.aktif then return end
sim.ditilang_pause = false
sim.status_lampu = "Hijau"
bicara("Pemeriksaan polisi selesai, Bos. Silakan starter mesin di Monitor Bus untuk melanjutkan perjalanan.")
if updateHUDCallback then updateHUDCallback() end
end)
end
local function togglePintu(otomatis)
if not sim.pintu_terbuka then
sim.pintu_terbuka = true
mainkanEfekTunggal(PATH_AUDIO.pintu_buka, bfState.volEfek, "pintu")
perbaruiAkustikPintu()
if not otomatis then
bicara("Pintu dibuka.")
if sim.fase == "jalan_raya" and sim.kecepatan >= 40 and not sim.ditilang_pause and not sim.tilang_pintu_pending then
sim.tilang_pintu_pending = true
tilangPintuTimer = tunda(math.random(8, 15) * 1000, function()
tilangPintuTimer = nil
sim.tilang_pintu_pending = false
if not sim.aktif or sim.ditilang_pause or sim.fase ~= "jalan_raya" or not sim.pintu_terbuka then return end
picuTilangPolisi("Kamu membuka pintu saat berjalan ngebut dan ditilang polisi!")
end)
end
end
else
sim.pintu_terbuka = false
if sim.tilang_pintu_pending or tilangPintuTimer then
batalTunda(tilangPintuTimer)
tilangPintuTimer = nil
sim.tilang_pintu_pending = false
end
mainkanEfekTunggal(PATH_AUDIO.pintu_tutup, bfState.volEfek, "pintu")
perbaruiAkustikPintu()
if not otomatis then bicara("Pintu ditutup.") end
end
if updateHUDCallback then updateHUDCallback() end
end
local tampilkanMenuUtamaBusSim
local function prosesTibaDiTerminal()
sim.fase = "sampai_terminal"
sim.jarak_tempuh = sim.total_jarak_rute
sim.kecepatan = 0
sim.gigi = 0
sim.pitch_mesin = 1.0
sim.gas_maju_tahan = false
sim.gas_maju_kunci = false
sim.timer_getar_gas = 0.0
stopLoopChannel("tahuBulat")
stopLoopChannel("esKrim")
stopLoopChannel("pengamen")
if snd.kabin then snd.kabin.jeda() end
perbaruiLapisanSuaraMesin(1.0)
simpanWaktuPersistenBusSim()
mulaiBGMSampaiTerminal()
bicara("Anda telah tiba di " .. RUTE_DEFAULT.tujuan_nama .. ". Tujuan Anda berada di sebelah kiri. Silakan buka pintu untuk menurunkan penumpang.")
if updateHUDCallback then updateHUDCallback() end
end
local function mulaiProsesPenurunanPenumpang()
if sim.fase ~= "sampai_terminal" then return end
sim.fase = "menurunkan_penumpang"
local jumlahTurun = sim.penumpang
bicara(jumlahTurun > 1 and "Penumpang sedang pada turun, Bos." or "Penumpang sedang turun, Bos.")
tunda(5000, function()
if not sim.aktif then return end
local tarifPerOrang = sim.tarif_per_penumpang or 45000
local ongkos = math.max(1, jumlahTurun) * tarifPerOrang
simpanSaldoBF(bfState.uang + ongkos)
sim.total_penumpang_turun = sim.total_penumpang_turun + jumlahTurun
sim.penumpang = 0
simpanWaktuPersistenBusSim()
togglePintu(true)
sim.fase = "parkir_tujuan"
sim.parkir_maju_1, sim.parkir_belok, sim.parkir_mundur, sim.parkir_maju_2 = 0, false, 0, 0
bicara("Semua penumpang sudah turun dan pintu dibuka. Ongkos " .. formatRupiah(ongkos) .. " rupiah masuk ke saldo Battlefield Frontline. Petugas parkir mengarahkan: maju perlahan 60 meter ke depan untuk mengambil ancang-ancang parkir.")
if updateHUDCallback then updateHUDCallback() end
end)
end
local function picuTabrakan(namaKendaraanOverride)
mainkanEfekTunggal(PATH_AUDIO.tabrakan, bfState.volEfek, "efekTunggal")
getar(700)
resetGerakKendaraan(false, true)
local namaObjek = namaKendaraanOverride or ((sim.kendaraan_depan ~= "") and sim.kendaraan_depan or "kendaraan di depan")
sim.macet_aktif = false
sim.antrean_macet = {}
sim.kendaraan_depan = ""
sim.cooldown_macet = 75.0
sim.salip_aktif = false
sim.salip_kendaraan = ""
sim.cooldown_salip = 35.0
simpanSaldoBF(bfState.uang - 200000)
bicara("Kamu menabrak " .. namaObjek .. ", korban ganti rugi sebanyak 200 ribu rupiah.")
if updateHUDCallback then updateHUDCallback() end
end
local function picuMentokPembatasJalan(pesanTTS)
mainkanEfekTunggal(PATH_AUDIO.mentok_jalan, bfState.volEfek, "efekTunggal")
hentikanHandleTunggal("alarmMundur")
getar(650)
resetGerakKendaraan(true, true)
bicara(pesanTTS)
if updateHUDCallback then updateHUDCallback() end
end
local function buatTeks(teks, ukuran, tebal)
local tv = new("android.widget.TextView", ctx)
tv.setText(teks)
tv.setTextSize(ukuran or 16)
tv.setPadding(14, 10, 14, 10)
if tebal then tv.setTypeface(Typeface.DEFAULT_BOLD) end
pcall(function() tv.setLayoutParams(new("android.widget.LinearLayout$LayoutParams", -1, -2)) end)
return tv
end
local function buatTombol(teks, aksi, tanpaSuaraKlik)
local btn = new("android.widget.Button", ctx)
btn.setAllCaps(false)
btn.setText(teks)
btn.setTextSize(16)
btn.setPadding(26, 22, 26, 22)
btn.setFocusable(true)
btn.setClickable(true)
pcall(function()
local lp = new("android.widget.LinearLayout$LayoutParams", -1, -2)
lp.setMargins(0, 5, 0, 5)
btn.setLayoutParams(lp)
end)
btn.setOnClickListener(proxy("android.view.View$OnClickListener", {
onClick = function(v)
if not tanpaSuaraKlik then mainkanKlikTombol(PATH_AUDIO.tombol_nzr) end
if aksi then aksi(v) end
end
}))
return btn
end
local function buatSwitch(teks, aktifAwal, onChange, padV)
local sw = new("android.widget.Switch", ctx)
sw.setText(teks)
sw.setTextSize(16)
sw.setPadding(14, padV or 16, 14, padV or 16)
sw.setChecked(aktifAwal)
sw.setOnCheckedChangeListener(proxy("android.widget.CompoundButton$OnCheckedChangeListener", {
onCheckedChanged = function(_, isChecked)
if onChange then onChange(isChecked) end
end
}))
return sw
end
local function buatDialogScroll(layout, cancelable, onCancel)
local scroll = new("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
scroll.addView(layout)
local builder = AlertDialog.Builder(ctx).setView(scroll)
if cancelable ~= nil then builder.setCancelable(cancelable) end
local dlg = builder.create()
if onCancel then
dlg.setOnCancelListener(proxy("android.content.DialogInterface$OnCancelListener", {onCancel = onCancel}))
end
return tampilkanDialog(dlg)
end
local function putarAtauToggleTeloletBasuri(itemTelolet)
if snd.telolet and snd.teloletId == itemTelolet.id then
stopLoopChannel("telolet")
return
end
if not bfState.sfx or not fileAda(itemTelolet.path) then
bicara("File suara telolet " .. itemTelolet.nama .. " tidak ditemukan.")
return
end
stopLoopChannel("telolet")
snd.telolet = buatLoopTunggal(itemTelolet.path, bfState.volEfek * 0.85, 1.0, false)
snd.teloletId = itemTelolet.id
end
local function hentikanTeloletBasuri()
stopLoopChannel("telolet")
end
local function tampilkanMenuTelolet()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Telolet", 19, true)
judul.setGravity(1)
layout.addView(judul)
local dialogTelolet
layout.addView(buatTombol("Mati", function()
hentikanTeloletBasuri()
if dialogTelolet then dialogTelolet.dismiss() end
end, true))
for _, item in ipairs(DAFTAR_TELOLET) do
layout.addView(buatTombol(item.nama, function()
putarAtauToggleTeloletBasuri(item)
if dialogTelolet then dialogTelolet.dismiss() end
end, true))
end
layout.addView(buatTombol("Kembali", function()
if dialogTelolet then dialogTelolet.dismiss() end
end, true))
dialogTelolet = buatDialogScroll(layout)
end
local function tampilkanMenuGerbangTol()
local gtAktif, sisaM = dapatkanGerbangTolTerdekat()
if not gtAktif or sisaM > 400 then return end
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Gerbang Tol", 19, true)
judul.setGravity(1)
layout.addView(judul)
local statusBayar = gtAktif.sudah_bayar and "Sudah dibayar (Palang terbuka)" or "Belum dibayar"
layout.addView(buatTeks(string.format(
"Lokasi: %s\nJarak ke Gerbang Tol: %d meter\nPembayaran Tol: Rp%s\nStatus: %s\nSaldo Battlefield Frontline: Rp%s",
gtAktif.nama, math.max(0, math.floor(sisaM)), formatRupiah(gtAktif.tarif), statusBayar, formatRupiah(bfState.uang)
), 15, false))
local dialogTol
layout.addView(buatTombol("Tap Kartu E-Toll", function()
local gtTarget, jarakGt = dapatkanGerbangTolTerdekat()
if not gtTarget or jarakGt > 400 then
bicara("Tidak ada gerbang tol di depan saat ini.")
return
end
if gtTarget.sudah_bayar then
bicara("Kartu e-toll sudah di-tap, palang pintu tol sudah terbuka.")
return
end
if bfState.uang < gtTarget.tarif then
bicara("Saldo Battlefield Frontline tidak cukup untuk membayar tol sebesar " .. gtTarget.tarif .. " rupiah.")
return
end
simpanSaldoBF(bfState.uang - gtTarget.tarif)
gtTarget.sudah_bayar = true
mainkanEfekTunggal(PATH_AUDIO.sukses_penumpang, bfState.volEfek, "efekTunggal")
bicara("Tap kartu e-toll berhasil, pembayaran " .. gtTarget.tarif .. " rupiah diterima. Palang gerbang tol terbuka, silakan jalan, Bos.")
if dialogTol then dialogTol.dismiss() end
if updateHUDCallback then updateHUDCallback() end
end))
layout.addView(buatTombol("Kembali", function()
if dialogTol then dialogTol.dismiss() end
end))
dialogTol = buatDialogScroll(layout)
end
local function tampilkanMenuPomSolar()
sim.pom_aktif = false
sim.cooldown_pom = 55.0
resetGerakKendaraan(false, true)
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Pom Solar (SPBU)", 19, true)
judul.setGravity(1)
layout.addView(judul)
local kmSekarang = sim.jarak_tempuh / 1000.0
local sisaKm = math.max(0, (sim.total_jarak_rute - sim.jarak_tempuh) / 1000.0)
local kapasitasMaksSolar = sim.kapasitas_solar_maks
local ruangKosong = math.max(0, kapasitasMaksSolar - sim.bahan_bakar)
layout.addView(buatTeks(string.format(
"Lokasi Pengisian: Kilometer %s (Sisa jarak tujuan: %s kilometer)\n\n" ..
"Deskripsi Tangki Solar (%s):\n" ..
"- Solar Terisi: %s liter\n" ..
"- Ruang Kosong: %s liter (Kapasitas Maksimal: %s liter)\n" ..
"- Harga Solar: Rp10.000 per 1 liter\n" ..
"- Saldo Battlefield Frontline: Rp%s",
formatKomaIndonesia(kmSekarang), formatKomaIndonesia(sisaKm), sim.model,
formatKomaIndonesia(sim.bahan_bakar), formatKomaIndonesia(ruangKosong),
formatKomaIndonesia(kapasitasMaksSolar), formatRupiah(bfState.uang)
), 15, false))
local dialogPom
local function prosesIsiSolar(jumlahLiter)
if sim.sedang_isi_solar then return end
local literAktual = math.min(jumlahLiter, math.max(0, kapasitasMaksSolar - sim.bahan_bakar))
if literAktual < 0.1 then
bicara("Tangki solar sudah penuh, Bos.")
return
end
local hargaTotal = math.floor(literAktual * 10000)
if bfState.uang < hargaTotal then
bicara("Saldo Battlefield Frontline tidak cukup untuk mengisi solar.")
return
end
sim.sedang_isi_solar = true
simpanSaldoBF(bfState.uang - hargaTotal)
if dialogPom then dialogPom.dismiss() end
matikanMesinHalus(true, function()
if not sim.pintu_terbuka then togglePintu(true) end
mainkanEfekTunggal(PATH_AUDIO.solar, bfState.volEfek, "efekTunggal")
bicara("Mesin dimatikan otomatis dan pintu dibuka. Mengisi solar " .. formatKomaIndonesia(literAktual) .. " liter.")
tunda(42000, function()
if not sim.aktif then return end
sim.bahan_bakar = math.min(kapasitasMaksSolar, sim.bahan_bakar + literAktual)
sim.sedang_isi_solar = false
bicara("Pengisian solar selesai. Tangki sekarang terisi " .. formatKomaIndonesia(sim.bahan_bakar) .. " liter.")
if updateHUDCallback then updateHUDCallback() end
end)
end, false)
end
for _, v in ipairs({5.0, 10.0, 20.0}) do
layout.addView(buatTombol(string.format("%d Liter (Rp%s)", v, formatRupiah(v * 10000)), function()
prosesIsiSolar(v)
end))
end
if ruangKosong >= 0.5 then
local hargaPenuh = math.floor(ruangKosong * 10000)
layout.addView(buatTombol("Isi Penuh Ruang Kosong (" .. formatKomaIndonesia(ruangKosong) .. " Liter - Rp" .. formatRupiah(hargaPenuh) .. ")", function()
prosesIsiSolar(ruangKosong)
end))
end
layout.addView(buatTombol("Kembali", function()
if dialogPom then dialogPom.dismiss() end
end))
dialogPom = buatDialogScroll(layout)
bicara("Kamu masuk ke area pengisian pom solar di kilometer " .. formatKomaIndonesia(kmSekarang) .. ".")
end
local function tampilkanMenuSolarDarurat(dialogMonitorParent)
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Solar Darurat", 19, true)
judul.setGravity(1)
layout.addView(judul)
layout.addView(buatTeks(string.format(
"Solar saat ini: %s liter dari %s liter\nTarif layanan solar darurat: Rp100.000 per 10 liter (Maksimal 30 liter)\nSaldo Battlefield Frontline: Rp%s",
formatKomaIndonesia(sim.bahan_bakar), formatKomaIndonesia(sim.kapasitas_solar_maks), formatRupiah(bfState.uang)
), 15, false))
local dialogDarurat
local function isiSolarDarurat(literPilihan, hargaPilihan)
muatPengaturanDanSaldoBF()
if bfState.uang < hargaPilihan then
bicara("Saldo Battlefield Frontline tidak cukup untuk membeli solar darurat " .. literPilihan .. " liter.")
return
end
local literMasuk = math.min(literPilihan, math.max(0, sim.kapasitas_solar_maks - sim.bahan_bakar))
if literMasuk <= 0 then
bicara("Tangki solar sudah penuh, Bos.")
return
end
simpanSaldoBF(bfState.uang - hargaPilihan)
sim.bahan_bakar = math.min(sim.kapasitas_solar_maks, sim.bahan_bakar + literMasuk)
mainkanEfekTunggal(PATH_AUDIO.solar, bfState.volEfek, "efekTunggal")
bicara("Solar darurat " .. formatKomaIndonesia(literMasuk) .. " liter berhasil diisi. Solar sekarang " .. formatKomaIndonesia(sim.bahan_bakar) .. " liter.")
if updateHUDCallback then updateHUDCallback() end
if dialogDarurat then dialogDarurat.dismiss() end
if dialogMonitorParent then dialogMonitorParent.dismiss() end
end
for _, opsi in ipairs({
{liter = 10, harga = 100000, label = "10 Liter (Rp100.000)"},
{liter = 20, harga = 200000, label = "20 Liter (Rp200.000)"},
{liter = 30, harga = 300000, label = "30 Liter (Rp300.000)"}
}) do
layout.addView(buatTombol(opsi.label, function()
isiSolarDarurat(opsi.liter, opsi.harga)
end))
end
layout.addView(buatTombol("Kembali", function()
if dialogDarurat then dialogDarurat.dismiss() end
end))
dialogDarurat = buatDialogScroll(layout)
end
local function eksekusiRestArea()
if sim.sedang_rest_area then return end
sim.sedang_rest_area = true
sim.rest_area_aktif = false
sim.cooldown_rest_area = 95.0
sim.rem_tahan = false
resetGerakKendaraan(true, false)
matikanMesinHalus(true, function()
if not sim.pintu_terbuka then togglePintu(true) end
local durasiRestDetik = math.random(60, 120)
bicara("Bus berhenti di Rest Area. Mesin dimatikan dan pintu dibuka. Silakan beristirahat.")
if updateHUDCallback then updateHUDCallback() end
restAreaTimer = tunda(durasiRestDetik * 1000, function()
restAreaTimer = nil
if not sim.aktif or not sim.sedang_rest_area then return end
sim.sedang_rest_area = false
bicara("Bos, silahkan melanjutkan perjalanannya lagi.")
if updateHUDCallback then updateHUDCallback() end
end)
end, false)
end
local function eksekusiMenepiKiriPenumpang(peringatanSein)
if not sim.pnp_jalan_aktif or sim.sedang_proses_pnp_jalan then return end
sim.sedang_proses_pnp_jalan = true
sim.pnp_jalan_aktif = false
sim.pnp_jalan_siap_belok = false
sim.cooldown_pnp_jalan = 110.0
resetGerakKendaraan(false, true)
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
if not sim.pintu_terbuka then togglePintu(true) end
local tipeAksi = sim.pnp_jalan_tipe
bicara((tipeAksi == "turun" and "Penumpang sedang turun, Bos." or "Penumpang sedang naik, Bos.") .. (peringatanSein or ""))
tunda(11000, function()
if not sim.aktif then return end
sim.sedang_proses_pnp_jalan = false
mainkanEfekTunggal(PATH_AUDIO.sukses_penumpang, bfState.volEfek, "efekTunggal")
if tipeAksi == "turun" and sim.penumpang > 0 then
sim.penumpang = math.max(0, sim.penumpang - 1)
sim.total_penumpang_turun = sim.total_penumpang_turun + 1
local ongkosTurunJalan = math.floor((sim.tarif_per_penumpang or 45000) * 0.55)
simpanSaldoBF(bfState.uang + ongkosTurunJalan)
bicara("1 penumpang selesai turun. Ongkos " .. formatRupiah(ongkosTurunJalan) .. " rupiah masuk ke saldo. Sisa penumpang " .. sim.penumpang .. ".")
else
if sim.penumpang < sim.kapasitas_maks then
sim.penumpang = sim.penumpang + 1
sim.total_pengguna_layanan = sim.total_pengguna_layanan + 1
end
local daftarId = buatIdPenumpangAcak(1)
bicara("1 penumpang dengan " .. daftarId .. " selesai naik. Total penumpang sekarang " .. sim.penumpang .. ".")
end
if updateHUDCallback then updateHUDCallback() end
end)
end
local PITCH_AWAL_GIGI = {1.0, 1.18, 1.28, 1.38, 1.48, 1.58}
local PITCH_PUNCAK_GIGI = {1.50, 1.60, 1.70, 1.80, 1.90, 2.00}
local BATAS_TURUN_GIGI_BASE = {0.0, 18.0, 38.0, 60.0, 82.0, 102.0}
local TARIKAN_GIGI = {0.40, 0.55, 0.55, 0.55, 0.50, 0.35}
local function dapatkanBatasTurunGigi(gigiIdx)
return BATAS_TURUN_GIGI_BASE[gigiIdx] * ((sim.kecepatan_maks or 120.0) / 120.0)
end
local function pertahankanSemuaVolumeAudio()
for _, ch in pairs(snd) do
if ch and ch.pertahankanVolume then ch.pertahankanVolume() end
end
if musikPerangkat.mp and musikPerangkat.sedangDiputar then
pcall(function() musikPerangkat.mp.setVolume(musikPerangkat.vol, musikPerangkat.vol) end)
end
end
local function mulaiLoopSimulasi()
batalTunda(tickSimRunnable)
tickSimRunnable = tunda(100, function()
if not sim.aktif then return end
local dt = 0.1
local skalaV = (sim.kecepatan_maks or 120.0) / 120.0
pertahankanSemuaVolumeAudio()
local skalaWaktu = sim.macet_aktif and 12.0 or (not sim.mesin_nyala and 4.0 or 5.0)
sim.waktu_sim_detik = sim.waktu_sim_detik + (dt * skalaWaktu)
local _, _, jamSekarang, _, hariKe = dapatkanWaktuGame()
local sedangMalam = apakahJamLampuMalam(jamSekarang)
if apakahSuasanaSuaraMalam(jamSekarang) then
if not snd.ambMalam and bfState.sfx then
snd.ambMalam = buatLoopTunggal(PATH_AUDIO.amb_malam, bfState.volEfek * 0.34, 1.0, true)
end
elseif snd.ambMalam then
stopLoopChannel("ambMalam")
end
if hariKe == sim.hari_jadwal_hujan then
local waktunyaHujan = (jamSekarang == sim.jam_hujan_1) or (sim.jam_hujan_2 >= 0 and jamSekarang == sim.jam_hujan_2)
if waktunyaHujan and not sim.hujan_aktif then
sim.hujan_aktif = true
sim.timer_cek_wiper = 0
if bfState.sfx and not snd.hujan then
snd.hujan = buatLoopTunggal(PATH_AUDIO.hujan, bfState.volEfek * 0.65, 1.0, true)
end
bicara("Hujan turun, Bos. Nyalakan wiper di Monitor Bus.")
elseif not waktunyaHujan and sim.hujan_aktif then
sim.hujan_aktif = false
sim.timer_cek_wiper = 0
stopLoopChannel("hujan")
bicara("Hujan sudah berhenti, Bos.")
end
elseif hariKe > sim.hari_jadwal_hujan then
if sim.hujan_aktif then
sim.hujan_aktif = false
sim.timer_cek_wiper = 0
stopLoopChannel("hujan")
bicara("Hujan sudah berhenti, Bos.")
end
sim.hari_jadwal_hujan = hariKe + math.random(2, 4)
sim.jam_hujan_1 = math.random(7, 16)
sim.jam_hujan_2 = (math.random(1, 100) <= 25) and math.min(21, sim.jam_hujan_1 + math.random(3, 5)) or -1
end
if sim.hujan_aktif and not sim.wiper_aktif then
sim.timer_cek_wiper = sim.timer_cek_wiper + dt
if sim.timer_cek_wiper >= 12.0 then
sim.timer_cek_wiper = 0
bicara("Hujan masih turun, Bos, kaca depan buram. Segera nyalakan wiper di Monitor Bus.")
end
else
sim.timer_cek_wiper = 0
end
if sim.fase == "parkir_asal" and sim.pintu_terbuka and sim.penumpang < sim.kapasitas_maks then
sim.timer_penumpang_naik = sim.timer_penumpang_naik + dt
if sim.timer_penumpang_naik >= 3.2 then
sim.timer_penumpang_naik = 0
local jmlAktual = math.min(sim.kapasitas_maks - sim.penumpang, math.random(2, 5))
sim.penumpang = sim.penumpang + jmlAktual
sim.total_pengguna_layanan = sim.total_pengguna_layanan + jmlAktual
bicara(jmlAktual > 1 and "Penumpang sedang pada naik, Bos." or "Penumpang sedang naik, Bos.")
end
end
if sim.mesin_nyala and sedangMalam and not sim.lampu_utama then
sim.timer_cek_lampu = sim.timer_cek_lampu + dt
if sim.timer_cek_lampu >= 24.0 then
sim.timer_cek_lampu = 0
bicara("Bos, sudah malam. Nyalakan lampu bus di Monitor Bus.")
end
else
sim.timer_cek_lampu = 0
end
if (sim.sein_kiri or sim.sein_kanan) and sim.kecepatan > 15 and not sim.macet_aktif and not sim.salip_aktif and not sim.tikungan_aktif and not sim.pom_aktif and not sim.pnp_jalan_aktif then
sim.timer_cek_sein = sim.timer_cek_sein + dt
if sim.timer_cek_sein >= 16.0 then
sim.timer_cek_sein = 0
if sim.sein_kiri and not sim.sein_kanan then bicara("Bos, matikan sein kiri.")
elseif sim.sein_kanan and not sim.sein_kiri then bicara("Bos, matikan sein kanan.")
end
end
else
sim.timer_cek_sein = 0
end
if sim.mesin_nyala and sim.bahan_bakar > 0 then
local konsumsi = (sim.kecepatan ~= 0) and (0.00009 + (math.abs(sim.kecepatan) / (sim.kecepatan_maks or 120.0)) * 0.00018) or 0.00003
sim.bahan_bakar = math.max(0, sim.bahan_bakar - konsumsi)
if sim.bahan_bakar <= 0 then
bicara("Solar habis, Bos! Mesin mati.")
matikanMesinHalus(false, nil, false)
end
end
if sim.mesin_nyala and bfState.sfx then
pastikanSuaraMesinNyala()
end
local bolehJalan = sim.mesin_nyala and not sim.ditilang_pause and not sim.sedang_isi_solar and not sim.sedang_rest_area and not sim.sedang_proses_pnp_jalan and sim.bahan_bakar > 0
local sedangGasMaju = (sim.gas_maju_tahan or sim.gas_maju_kunci) and bolehJalan
local sedangGasMundur = (sim.gas_mundur_tahan or sim.gas_mundur_kunci) and bolehJalan
if sim.rem_tahan then
sedangGasMaju, sedangGasMundur, sim.timer_getar_gas = false, false, 0.0
elseif sedangGasMaju or sedangGasMundur then
if sim.timer_getar_gas <= 0.0 then
getar(45)
sim.timer_getar_gas = 1.0
else
sim.timer_getar_gas = sim.timer_getar_gas - dt
end
else
sim.timer_getar_gas = 0.0
end
if sedangGasMundur and bfState.sfx then
if sim.timer_alarm_mundur <= 0.0 then
mainkanEfekTunggal(PATH_AUDIO.alarm_mundur, bfState.volEfek * 0.85, "alarmMundur")
sim.timer_alarm_mundur = 1.0
else
sim.timer_alarm_mundur = sim.timer_alarm_mundur - dt
end
elseif sim.timer_alarm_mundur > 0.0 then
sim.timer_alarm_mundur = 0.0
hentikanHandleTunggal("alarmMundur")
end
local sedangParkir = (sim.fase == "parkir_asal" or sim.fase == "parkir_tujuan")
if sim.rem_tahan then
if sim.kecepatan > 0 then
sim.kecepatan = math.max(0, sim.kecepatan - 6.5)
elseif sim.kecepatan < 0 then
sim.kecepatan = math.min(0, sim.kecepatan + 6.5)
end
if sim.kecepatan == 0 or sim.gigi <= 2 then
sim.kecepatan = 0
sim.gigi = 0
sim.gigi_1_diumumkan = false
else
local gigiBaru = 1
for g = 6, 2, -1 do
if sim.kecepatan > dapatkanBatasTurunGigi(g) then gigiBaru = g break end
end
if gigiBaru < sim.gigi then
sim.gigi = gigiBaru
bicaraPembacaLayar("Gigi " .. sim.gigi)
end
end
if sim.pitch_mesin > 1.0 then
sim.pitch_mesin = math.max(1.0, sim.pitch_mesin - 0.06)
else
sim.pitch_mesin = 1.0
end
sim.timer_naik_nada, sim.transisi_gigi_turun = 0.0, false
elseif sedangGasMaju then
if sim.gigi < 1 then sim.gigi = 1 end
if sedangParkir then sim.gigi = 1 end
if sim.gigi == 1 and not sim.gigi_1_diumumkan then
sim.gigi_1_diumumkan = true
bicaraPembacaLayar("Gigi 1")
end
if sim.transisi_gigi_turun and not sedangParkir then
sim.kecepatan = math.max(0, sim.kecepatan - 0.08)
sim.pitch_mesin = sim.pitch_mesin - 0.08
if sim.pitch_mesin <= sim.target_pitch_turun then
sim.pitch_mesin = sim.target_pitch_turun
sim.timer_naik_nada = 0.0
sim.transisi_gigi_turun = false
end
else
local puncakGigi = PITCH_PUNCAK_GIGI[sim.gigi]
local batasKecepatanAktif = sedangParkir and 24.0 or (sim.kecepatan_maks or 120.0)
local tarikanAktif = sedangParkir and 0.40 or (TARIKAN_GIGI[sim.gigi] * skalaV)
sim.kecepatan = math.min(batasKecepatanAktif, sim.kecepatan + tarikanAktif)
if sim.pitch_mesin < puncakGigi then
local lajuNaik = sedangParkir and 0.015 or 0.013
sim.pitch_mesin = math.min(puncakGigi, sim.pitch_mesin + lajuNaik)
sim.timer_naik_nada = 0.0
elseif not sedangParkir and sim.gigi < 6 then
sim.timer_naik_nada = sim.timer_naik_nada + dt
if sim.timer_naik_nada >= 0.25 then
sim.timer_naik_nada = 0.0
sim.gigi = sim.gigi + 1
sim.target_pitch_turun = PITCH_AWAL_GIGI[sim.gigi]
sim.transisi_gigi_turun = true
mainkanSuaraGantiGigi()
mainkanKendaraanLewatDenganAkustik(PATH_AUDIO.step_cepat)
bicaraPembacaLayar("Gigi " .. sim.gigi)
end
end
end
elseif sedangGasMundur then
sim.gigi = 0
sim.gigi_1_diumumkan = false
sim.timer_naik_nada, sim.transisi_gigi_turun = 0.0, false
sim.kecepatan = -15.0
if sim.pitch_mesin < 1.22 then
sim.pitch_mesin = math.min(1.22, sim.pitch_mesin + 0.025)
end
else
sim.timer_naik_nada, sim.transisi_gigi_turun = 0.0, false
if sim.kecepatan > 0 then
local hambatan = ((sim.gigi >= 4) and 0.65 or 0.85) * skalaV
sim.kecepatan = math.max(0, sim.kecepatan - hambatan)
if sim.kecepatan == 0 then
sim.gigi = 0
sim.gigi_1_diumumkan = false
else
local gigiTarget = 1
for g = 6, 2, -1 do
if sim.kecepatan > dapatkanBatasTurunGigi(g) then gigiTarget = g break end
end
if gigiTarget < sim.gigi then
sim.gigi = gigiTarget
mainkanSuaraGantiGigi()
bicaraPembacaLayar("Gigi " .. sim.gigi)
end
end
elseif sim.kecepatan < 0 then
sim.kecepatan = math.min(0, sim.kecepatan + 1.8)
sim.gigi = 0
else
sim.gigi = 0
sim.gigi_1_diumumkan = false
end
if sim.pitch_mesin > 1.0 then
local dropAmount = math.max(0.015, (sim.pitch_mesin - 1.0) * (sim.decel_multiplier or 0.12))
sim.pitch_mesin = math.max(1.0, sim.pitch_mesin - dropAmount)
else
sim.pitch_mesin = 1.0
end
end
if sim.mesin_nyala then
perbaruiLapisanSuaraMesin(sim.pitch_mesin)
end
if (sedangGasMaju or sedangGasMundur) and sim.mesin_nyala and bfState.sfx then
if not snd.kabin then
snd.kabin = buatPemutarKabinBergetar(PATH_AUDIO.kabin, bfState.volEfek * 0.72)
end
if snd.kabin then snd.kabin.lanjutkan(bfState.volEfek * 0.72) end
elseif snd.kabin then
snd.kabin.jeda()
end
local deltaMeter = (sim.kecepatan / 3.6) * dt
if sim.fase == "parkir_asal" then
if deltaMeter < 0 then
sim.maju_mentok_asal = 0
if sim.mundur_parkir >= 74.5 then
sim.mundur_parkir = 74.5
picuMentokPembatasJalan("Nabrak! Silakan belok kanan dan lurus dulu.")
else
sim.mundur_parkir = sim.mundur_parkir + math.abs(deltaMeter)
if sim.mundur_parkir >= 50 and sim.mundur_parkir - math.abs(deltaMeter) < 50 then
sim.gas_mundur_kunci, sim.kecepatan, sim.timer_getar_gas, sim.timer_alarm_mundur = false, 0, 0.0, 0.0
hentikanHandleTunggal("alarmMundur")
if snd.kabin then snd.kabin.jeda() end
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
bicara("Sudah mundur 50 meter keluar area " .. RUTE_DEFAULT.asal_nama .. ". Nyalakan sein kanan, tekan Belok Kanan untuk masuk ke " .. RUTE_DEFAULT.jalan_keluar .. ".")
elseif sim.mundur_parkir >= 75 then
sim.mundur_parkir = 74.5
picuMentokPembatasJalan("Nabrak! Silakan belok kanan dan lurus dulu.")
end
end
elseif deltaMeter > 0 then
if sim.mundur_parkir >= 50 then
sim.fase = "jalan_raya"
sim.jarak_tempuh = sim.jarak_tempuh + deltaMeter
sim.segmen_rute_diumumkan = 1
bicara("Belok kanan ke " .. RUTE_DEFAULT.jalan_keluar .. ". " .. formatNarasiMap())
else
sim.maju_mentok_asal = sim.maju_mentok_asal + deltaMeter
if sim.maju_mentok_asal >= 15 then
sim.maju_mentok_asal = 14.5
picuMentokPembatasJalan("Mentok! Mundur dulu 50 meter lalu belok kanan.")
end
end
end
elseif sim.fase == "jalan_raya" then
if deltaMeter > 0 then
sim.jarak_tempuh = sim.jarak_tempuh + deltaMeter
elseif deltaMeter < 0 then
if sim.jarak_tempuh <= 0 then
sim.jarak_tempuh, sim.kecepatan, sim.gas_mundur_kunci, sim.timer_getar_gas = 0, 0, false, 0.0
hentikanHandleTunggal("alarmMundur")
if snd.kabin then snd.kabin.jeda() end
else
sim.jarak_tempuh = math.max(0, sim.jarak_tempuh + deltaMeter)
end
end
for _, gt in ipairs(sim.gerbang_tol) do
if not gt.terlewati then
local sisaGt = gt.jarak - sim.jarak_tempuh
if sisaGt <= 400 and sisaGt > 120 and not gt.diumumkan_400 then
gt.diumumkan_400 = true
bicara("Bos, sekitar 400 meter lagi ada " .. gt.nama .. ", tarif " .. formatRupiah(gt.tarif) .. " rupiah. Kurangi kecepatan dan buka menu Gerbang Tol untuk tap kartu e-toll.")
elseif sisaGt <= 120 and sisaGt > 0 and not gt.diumumkan_120 and not gt.sudah_bayar then
gt.diumumkan_120 = true
bicara("Gerbang tol di depan, segera berhenti dan tap kartu e-toll di menu Gerbang Tol.")
elseif sisaGt <= 0 then
if gt.sudah_bayar then
gt.terlewati = true
bicara("Melewati " .. gt.nama .. ", silakan lanjutkan perjalanan, Bos.")
else
sim.jarak_tempuh = gt.jarak - 0.5
picuMentokPembatasJalan("Nabrak palang gerbang tol! Tap kartu e-toll dulu.")
end
end
end
end
for _, term in ipairs(sim.terminal_lewat) do
local sisaTerm = term.jarak - sim.jarak_tempuh
if sisaTerm <= 500 and sisaTerm > 0 and not term.diumumkan_mendekat then
term.diumumkan_mendekat = true
bicara("Sekitar 500 meter lagi melewati " .. term.nama .. ", " .. term.kota .. ".")
elseif sisaTerm <= 0 and not term.diumumkan_lewat then
term.diumumkan_lewat = true
local jmlTurunTerm = 0
if sim.penumpang > 2 and math.random(1, 100) <= 65 then
jmlTurunTerm = math.min(sim.penumpang - 1, math.random(1, 3))
sim.penumpang = sim.penumpang - jmlTurunTerm
sim.total_penumpang_turun = sim.total_penumpang_turun + jmlTurunTerm
local ongkosTerm = jmlTurunTerm * math.floor((sim.tarif_per_penumpang or 45000) * 0.55)
simpanSaldoBF(bfState.uang + ongkosTerm)
end
if jmlTurunTerm > 0 then
bicara("Melewati " .. term.nama .. ", " .. term.kota .. ". " .. jmlTurunTerm .. " penumpang turun. Sisa penumpang " .. sim.penumpang .. ". " .. formatNarasiMap())
else
bicara("Melewati " .. term.nama .. ", " .. term.kota .. ". " .. formatNarasiMap())
end
end
end
if (sim.total_jarak_rute - sim.jarak_tempuh) <= 120 and sim.segmen_rute_diumumkan < 5 then
sim.segmen_rute_diumumkan = 5
bicara("Dalam 100 meter, belok kiri untuk masuk ke " .. RUTE_DEFAULT.tujuan_nama .. ". Tujuan Anda berada di sebelah kiri.")
end
for _, k in ipairs({"cooldown_macet", "cooldown_salip", "cooldown_tikungan", "cooldown_tahu_bulat", "cooldown_es_krim", "cooldown_pengamen", "cooldown_pom", "cooldown_rest_area", "cooldown_pnp_jalan"}) do
if sim[k] > 0 then sim[k] = sim[k] - dt end
end
local sisaKeLampu = sim.lampu_merah_berikutnya - sim.jarak_tempuh
local sedangDiTol = (sim.jarak_tempuh > 6500 and sim.jarak_tempuh < 21000)
if not sedangDiTol and sisaKeLampu <= 500 and sisaKeLampu > 0 and not sim.lampu_merah_diumumkan and (sim.total_jarak_rute - sim.jarak_tempuh) > 400 then
sim.lampu_merah_diumumkan = true
sim.status_lampu = "Merah"
sim.timer_lampu = 0
bicara("Bos, sekitar 500 meter lagi ada lampu merah di persimpangan " .. dapatkanSegmenJalanAktif() .. ".")
end
if sim.lampu_merah_diumumkan and sisaKeLampu > -15 then
sim.timer_lampu = sim.timer_lampu + dt
if sim.status_lampu == "Merah" and sim.timer_lampu >= 25.0 then
sim.status_lampu, sim.timer_lampu = "Hijau", 0
if sisaKeLampu <= 160 then bicara("Lampu hijau, kita jalan.") end
elseif sim.status_lampu == "Hijau" and sim.timer_lampu >= 35.0 then
sim.status_lampu, sim.timer_lampu = "Kuning", 0
if sisaKeLampu <= 160 then bicara("Lampu kuning, pelan-pelan, Bos.") end
elseif sim.status_lampu == "Kuning" and sim.timer_lampu >= 5.0 then
sim.status_lampu, sim.timer_lampu = "Merah", 0
if sisaKeLampu <= 160 then bicara("Lampu merah, berhenti dulu.") end
end
if sisaKeLampu <= 0 then
sim.lampu_merah_diumumkan = false
sim.lampu_merah_berikutnya = sim.jarak_tempuh + math.random(4500, 7500)
if sim.status_lampu == "Merah" and sim.kecepatan > 5 then
picuTilangPolisi("Kamu menerobos lampu merah dan ditilang polisi!")
end
end
elseif sedangDiTol and sisaKeLampu <= 0 then
sim.lampu_merah_berikutnya = 22500 + math.random(2500, 4500)
end
if not sim.pengamen_aktif and pref.getBoolean("set_pengamen", true) and sim.cooldown_pengamen <= 0 and sim.kecepatan > 5 and math.random(1, 400) == 1 then
sim.pengamen_aktif, sim.pengamen_jarak = true, 180
if bfState.sfx and not snd.pengamen then
snd.pengamen = buatLoopTunggal(PATH_AUDIO.pengamen, bfState.volEfek * 0.12, 1.0, true)
end
end
if sim.pengamen_aktif then
if deltaMeter ~= 0 then sim.pengamen_jarak = sim.pengamen_jarak - deltaMeter end
if snd.pengamen then
local faktorDekat = math.max(0.0, 1.0 - (math.abs(sim.pengamen_jarak) / 180.0))
snd.pengamen.setVolume(bfState.volEfek * (0.05 + (faktorDekat * 0.75)))
end
if sim.pengamen_jarak <= -160 or sim.pengamen_jarak >= 280 or not pref.getBoolean("set_pengamen", true) then
sim.pengamen_aktif, sim.cooldown_pengamen = false, 55.0
stopLoopChannel("pengamen")
end
end
local jarakKeLampu = math.abs(sim.lampu_merah_berikutnya - sim.jarak_tempuh)
local peluangMacet = sedangMalam and 2400 or 750
if not sim.macet_aktif and not sim.salip_aktif and not sim.tikungan_aktif and sim.cooldown_macet <= 0 and sim.kecepatan > 25 and math.random(1, peluangMacet) == 1 and jarakKeLampu > 350 then
local daftarObjek = {"Mobil Elf", "Mobil Box", "Truk Tangki", "Bus Antar Kota", "Motor", "Tukang Ojol", "Mobil Pickup"}
local jumlahAntrean = sedangMalam and math.random(2, 3) or math.random(4, 6)
sim.antrean_macet = {}
for _ = 1, jumlahAntrean do
table.insert(sim.antrean_macet, daftarObjek[math.random(1, #daftarObjek)])
end
sim.macet_aktif = true
sim.kendaraan_depan = sim.antrean_macet[1]
sim.jarak_kendaraan_depan = (math.random(1, 100) <= 45) and ((math.random(1, 2) == 1) and 200 or 300) or math.random(120, 170)
sim.timer_macet = 0
sim.interval_petugas_macet = 6.5
sim.cooldown_macet = sedangMalam and 150.0 or 75.0
bicara("Hati-hati macet di depan sekitar " .. sim.jarak_kendaraan_depan .. " meter, Bos! Ada antrean " .. jumlahAntrean .. " kendaraan, paling depan " .. sim.kendaraan_depan .. ".")
end
if sim.macet_aktif then
sim.timer_macet = sim.timer_macet + dt
if deltaMeter > 0 then sim.jarak_kendaraan_depan = sim.jarak_kendaraan_depan - deltaMeter end
if sim.jarak_kendaraan_depan <= 0 then
picuTabrakan(sim.kendaraan_depan)
elseif sim.timer_macet >= sim.interval_petugas_macet then
sim.timer_macet = 0
sim.interval_petugas_macet = math.random(55, 75) / 10.0
if #sim.antrean_macet > 0 then
local kendSekarang = sim.antrean_macet[1]
local aksiPetugas = math.random(1, 3)
if aksiPetugas == 1 then
sim.jarak_kendaraan_depan = sim.jarak_kendaraan_depan + 28
bicara(kendSekarang .. " maju, Bos! Kita bisa maju perlahan.")
else
local arahBelok = (aksiPetugas == 2) and "kanan" or "kiri"
table.remove(sim.antrean_macet, 1)
sim.jarak_kendaraan_depan = sim.jarak_kendaraan_depan + 22
if #sim.antrean_macet > 0 then
sim.kendaraan_depan = sim.antrean_macet[1]
bicara(kendSekarang .. " belok ke " .. arahBelok .. ", Bos! Sekarang di depan tinggal " .. sim.kendaraan_depan .. ".")
else
sim.macet_aktif, sim.kendaraan_depan = false, ""
sim.cooldown_macet = sedangMalam and 150.0 or 75.0
bicara(kendSekarang .. " belok ke " .. arahBelok .. ", Bos! Jalan sudah kosong.")
end
end
else
sim.macet_aktif, sim.kendaraan_depan = false, ""
sim.cooldown_macet = sedangMalam and 150.0 or 75.0
bicara("Jalan sudah kosong, Bos! Kita boleh jalan lagi.")
end
end
end
if not sim.tikungan_aktif and not sim.macet_aktif and not sim.salip_aktif and sim.cooldown_tikungan <= 0 and sim.kecepatan > 25 and math.random(1, 320) == 1 and (sim.total_jarak_rute - sim.jarak_tempuh) > 500 then
sim.tikungan_aktif = true
sim.tikungan_arah = (math.random(1, 2) == 1) and "kiri" or "kanan"
sim.tikungan_jarak = 250
sim.tikungan_cue_diumumkan = false
bicara("Bos, sekitar 250 meter lagi ada tikungan ke " .. sim.tikungan_arah .. ".")
end
if sim.tikungan_aktif and deltaMeter > 0 then
sim.tikungan_jarak = sim.tikungan_jarak - deltaMeter
if sim.tikungan_jarak <= 75 and not sim.tikungan_cue_diumumkan then
sim.tikungan_cue_diumumkan = true
bicara("Tikungan ke " .. sim.tikungan_arah .. " sekarang, Bos! Tekan Belok " .. (sim.tikungan_arah == "kiri" and "Kiri" or "Kanan") .. ".")
elseif sim.tikungan_jarak <= 0 then
sim.tikungan_jarak = 0
picuMentokPembatasJalan("Mentok! Ada tikungan ke " .. sim.tikungan_arah .. ".")
end
end
local peluangSalip = sedangMalam and 1200 or 380
if not sim.salip_aktif and not sim.macet_aktif and not sim.tikungan_aktif and sim.cooldown_salip <= 0 and sim.kecepatan > 30 and math.random(1, peluangSalip) == 1 then
local daftarSalip = {"Motor", "Tukang Ojol", "Mobil Elf", "Mobil Box"}
sim.salip_aktif = true
sim.salip_kendaraan = daftarSalip[math.random(1, #daftarSalip)]
sim.salip_jarak = 300
sim.salip_arah_nyalip = (math.random(1, 2) == 1) and "kanan" or "kiri"
sim.salip_akan_belok = (math.random(1, 100) <= 35)
sim.salip_arah_belok = (sim.salip_arah_nyalip == "kanan") and "kiri" or "kanan"
sim.salip_sudah_belok = false
sim.cooldown_salip = sedangMalam and 85.0 or 35.0
bicara("Bos, di depan ada " .. sim.salip_kendaraan .. " sekitar 300 meter lagi, belok " .. sim.salip_arah_nyalip .. " untuk menyalip.")
end
if sim.salip_aktif and deltaMeter > 0 then
sim.salip_jarak = sim.salip_jarak - deltaMeter
if sim.salip_akan_belok and not sim.salip_sudah_belok and sim.salip_jarak <= 95 then
sim.salip_sudah_belok = true
local namaSalip, arah = sim.salip_kendaraan, sim.salip_arah_belok
sim.salip_aktif, sim.salip_kendaraan = false, ""
sim.cooldown_salip = sedangMalam and 85.0 or 35.0
bicara(namaSalip .. " di depan belok ke " .. arah .. ", jalan kosong, Bos.")
elseif sim.salip_jarak <= 0 then
picuTabrakan(sim.salip_kendaraan)
end
end
if not sim.tahu_bulat_aktif and not sedangDiTol and sim.cooldown_tahu_bulat <= 0 and jamSekarang >= 10 and jamSekarang < 15 and sim.kecepatan > 10 and math.random(1, 360) == 1 then
sim.tahu_bulat_aktif, sim.tahu_bulat_jarak = true, 220
if bfState.sfx and not snd.tahuBulat then
snd.tahuBulat = buatLoopTunggal(PATH_AUDIO.tahu_bulat, bfState.volEfek * 0.08, 1.0, true)
end
bicara("Di pinggir jalan depan ada mobil pedagang tahu bulat.")
end
if sim.tahu_bulat_aktif then
if deltaMeter ~= 0 then sim.tahu_bulat_jarak = sim.tahu_bulat_jarak - deltaMeter end
if snd.tahuBulat then
local faktorDekat = math.max(0.0, 1.0 - (math.abs(sim.tahu_bulat_jarak) / 220.0))
snd.tahuBulat.setVolume(bfState.volEfek * (0.05 + (faktorDekat * 0.85)))
end
if sim.tahu_bulat_jarak <= -180 or sim.tahu_bulat_jarak >= 320 then
sim.tahu_bulat_aktif, sim.cooldown_tahu_bulat = false, 75.0
stopLoopChannel("tahuBulat")
end
end
if not sim.es_krim_aktif and not sedangDiTol and sim.cooldown_es_krim <= 0 and jamSekarang >= 12 and jamSekarang < 14 and sim.kecepatan > 10 and math.random(1, 320) == 1 then
sim.es_krim_aktif, sim.es_krim_jarak = true, 220
if bfState.sfx and not snd.esKrim then
snd.esKrim = buatLoopTunggal(PATH_AUDIO.es_krim, bfState.volEfek * 0.08, 1.0, true)
end
bicara("Di pinggir jalan depan ada pedagang es krim.")
end
if sim.es_krim_aktif then
if deltaMeter ~= 0 then sim.es_krim_jarak = sim.es_krim_jarak - deltaMeter end
if snd.esKrim then
local faktorDekat = math.max(0.0, 1.0 - (math.abs(sim.es_krim_jarak) / 220.0))
snd.esKrim.setVolume(bfState.volEfek * (0.05 + (faktorDekat * 0.85)))
end
if sim.es_krim_jarak <= -180 or sim.es_krim_jarak >= 320 then
sim.es_krim_aktif, sim.cooldown_es_krim = false, 75.0
stopLoopChannel("esKrim")
end
end
if not sim.pom_aktif and not sedangDiTol and sim.cooldown_pom <= 0 and sim.kecepatan > 20 and math.random(1, 420) == 1 and (sim.total_jarak_rute - sim.jarak_tempuh) > 500 then
sim.pom_aktif, sim.pom_jarak = true, 350
sim.pom_arah = (math.random(1, 2) == 1) and "kiri" or "kanan"
bicara("Dalam 350 meter, terdapat SPBU di sebelah " .. sim.pom_arah .. ".")
end
if sim.pom_aktif and deltaMeter ~= 0 then
local jarakPomSebelumnya = sim.pom_jarak
sim.pom_jarak = sim.pom_jarak - deltaMeter
if deltaMeter < 0 and jarakPomSebelumnya < -90 and sim.pom_jarak >= -90 and sim.pom_jarak <= 160 then
bicara("Sudah mundur pas di depan SPBU sebelah " .. sim.pom_arah .. ", Bos! Tekan Belok " .. (sim.pom_arah == "kiri" and "Kiri" or "Kanan") .. " untuk masuk.")
elseif sim.pom_jarak < -350 or sim.pom_jarak > 450 then
sim.pom_aktif, sim.cooldown_pom = false, 55.0
end
end
if not sim.rest_area_aktif and not sim.sedang_rest_area and not sim.pom_aktif and sim.cooldown_rest_area <= 0 and sim.kecepatan > 20 and math.random(1, 460) == 1 and (sim.total_jarak_rute - sim.jarak_tempuh) > 650 then
sim.rest_area_aktif, sim.rest_area_jarak = true, 300
bicara("Dalam 300 meter terdapat Rest Area, Bos.")
end
if sim.rest_area_aktif and deltaMeter ~= 0 then
sim.rest_area_jarak = sim.rest_area_jarak - deltaMeter
if sim.rest_area_jarak < -300 or sim.rest_area_jarak > 420 then
sim.rest_area_aktif, sim.cooldown_rest_area = false, 95.0
end
end
if not sim.pnp_jalan_aktif and not sedangDiTol and not sim.sedang_proses_pnp_jalan and sim.cooldown_pnp_jalan <= 0 and sim.kecepatan > 20 and math.random(1, 850) == 1 and (sim.total_jarak_rute - sim.jarak_tempuh) > 600 then
sim.pnp_jalan_aktif, sim.pnp_jalan_jarak, sim.pnp_jalan_siap_belok = true, 300, false
mainkanEfekTunggal(PATH_AUDIO.notif_penumpang, bfState.volEfek, "efekTunggal")
if sim.penumpang > 4 and math.random(1, 3) == 1 then
sim.pnp_jalan_tipe = "turun"
bicara("Sekitar 300 meter di depan ada penumpang yang mau turun.")
else
sim.pnp_jalan_tipe = "naik"
bicara("Sekitar 300 meter di depan ada calon penumpang yang mau naik.")
end
end
if sim.pnp_jalan_aktif and deltaMeter ~= 0 then
local jarakSebelumnya = sim.pnp_jalan_jarak
sim.pnp_jalan_jarak = sim.pnp_jalan_jarak - deltaMeter
if deltaMeter > 0 and sim.pnp_jalan_jarak <= 45 and sim.pnp_jalan_jarak >= -45 and not sim.pnp_jalan_siap_belok then
sim.pnp_jalan_siap_belok = true
mainkanEfekTunggal(PATH_AUDIO.notif_penumpang, bfState.volEfek, "efekTunggal")
bicara("Kiri-kiri, Bos! Tekan Belok Kiri untuk menepi.")
elseif deltaMeter < 0 and jarakSebelumnya < -45 and sim.pnp_jalan_jarak >= -60 and sim.pnp_jalan_jarak <= 45 then
sim.pnp_jalan_siap_belok = true
mainkanEfekTunggal(PATH_AUDIO.notif_penumpang, bfState.volEfek, "efekTunggal")
bicara("Sudah mundur pas di titik penumpang, Bos! Tekan Belok Kiri untuk menepi.")
elseif sim.pnp_jalan_jarak < -450 or sim.pnp_jalan_jarak > 450 then
sim.pnp_jalan_aktif, sim.pnp_jalan_siap_belok, sim.cooldown_pnp_jalan = false, false, 110.0
end
end
if sim.mapping_otomatis and sim.kecepatan > 10 and not sim.macet_aktif then
sim.timer_mapping_tts = sim.timer_mapping_tts + dt
if sim.timer_mapping_tts >= 30.0 then
sim.timer_mapping_tts = 0
bicara(formatNarasiMap())
end
end
if sim.jarak_tempuh >= sim.total_jarak_rute then
prosesTibaDiTerminal()
end
elseif sim.fase == "parkir_tujuan" and deltaMeter ~= 0 then
if not sim.parkir_belok then
if deltaMeter > 0 then
sim.parkir_maju_1 = sim.parkir_maju_1 + deltaMeter
if sim.parkir_maju_1 >= 60 and sim.parkir_maju_1 - deltaMeter < 60 then
sim.gas_maju_kunci, sim.timer_getar_gas, sim.kecepatan, sim.gigi = false, 0.0, 0, 0
if snd.kabin then snd.kabin.jeda() end
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
bicara("Terus, cukup Bos! Stop dulu. Sekarang nyalakan sein kanan lalu tekan Belok Kanan.")
elseif sim.parkir_maju_1 >= 85 then
sim.parkir_maju_1 = 84.5
picuMentokPembatasJalan("Mentok pembatas parkir! Tekan Belok Kanan dulu.")
end
end
elseif sim.parkir_mundur < 40 then
if deltaMeter < 0 then
sim.parkir_mundur = sim.parkir_mundur + math.abs(deltaMeter)
if sim.parkir_mundur >= 40 and sim.parkir_mundur - math.abs(deltaMeter) < 40 then
sim.gas_mundur_kunci, sim.timer_getar_gas, sim.timer_alarm_mundur, sim.kecepatan, sim.gigi = false, 0.0, 0.0, 0, 0
hentikanHandleTunggal("alarmMundur")
if snd.kabin then snd.kabin.jeda() end
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
bicara("Oke stop, Bos! Mundur sudah pas. Sekarang maju perlahan 25 meter ke depan.")
elseif sim.parkir_mundur >= 60 then
sim.parkir_mundur = 59.5
picuMentokPembatasJalan("Awas mentok pembatas belakang! Maju 25 meter untuk meluruskan posisi.")
end
end
elseif sim.parkir_maju_2 < 25 then
if deltaMeter > 0 then
sim.parkir_maju_2 = sim.parkir_maju_2 + deltaMeter
if sim.parkir_maju_2 >= 25 then
sim.gas_maju_kunci, sim.timer_getar_gas, sim.kecepatan, sim.gigi = false, 0.0, 0, 0
if snd.kabin then snd.kabin.jeda() end
sim.fase = "selesai"
hapusSimpananPerjalananBusSim()
bicara("Sip, posisi bis sudah pas di jalur parkir! Mesin dimatikan otomatis.")
matikanMesinHalus(true, function()
tunda(1500, function()
hentikanSemuaLoopSimulasi()
tutupSemuaDialog()
tampilkanMenuUtamaBusSim()
end)
end, false)
end
end
end
end
if updateHUDCallback then pcall(updateHUDCallback) end
if updateMapPosisiCallback then pcall(updateMapPosisiCallback) end
mainHandler.postDelayed(tickSimRunnable, 100)
end)
end
local function mulaiAmbientKendaraanLewat()
batalTunda(trafficAmbientRunnable)
trafficAmbientRunnable = tunda(math.random(4000, 8000), function()
if not sim.aktif then return end
local _, _, jamSaatIni = dapatkanWaktuGame()
local sedangMalam = apakahJamLampuMalam(jamSaatIni)
if sim.fase == "jalan_raya" or sim.fase == "parkir_asal" then
if not sedangMalam or math.random(1, 3) == 1 then
mainkanKendaraanLewatDenganAkustik(LIST_KENDARAAN_LEWAT[math.random(1, #LIST_KENDARAAN_LEWAT)])
end
end
local jedaBerikutnya = sedangMalam
and math.random(18000, 32000)
or ((math.random(1, 100) <= 45) and math.random(5500, 9000) or math.random(11000, 17000))
mainHandler.postDelayed(trafficAmbientRunnable, jedaBerikutnya)
end)
end
local function tampilkanMenuShowroom(onUpdateMenuUtama)
muatPengaturanDanSaldoBF()
local dialogShowroom
local scroll = new("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
local rootContainer = new("android.widget.LinearLayout", ctx)
rootContainer.setOrientation(1)
rootContainer.setPadding(24, 24, 24, 24)
scroll.addView(rootContainer)
local function renderIsiShowroom()
rootContainer.removeAllViews()
muatPengaturanDanSaldoBF()
local bisAktif = dapatkanDataBisAktif()
local judul = buatTeks("Showroom", 20, true)
judul.setGravity(1)
rootContainer.addView(judul)
local daftarBelumMilik = {}
for _, m in ipairs(KATALOG_BIS) do
if apakahBisDimiliki(m.id) then
local sedangDipakai = (m.id == bisAktif.id)
local cbMilik = new("android.widget.CheckBox", ctx)
cbMilik.setText(m.nama)
cbMilik.setTextSize(16)
cbMilik.setPadding(14, 15, 14, 15)
cbMilik.setChecked(sedangDipakai)
cbMilik.setOnClickListener(proxy("android.view.View$OnClickListener", {
onClick = function(btnView)
mainkanKlikTombol(PATH_AUDIO.tombol_nzr)
if sedangDipakai then
btnView.setChecked(true)
else
setIdBisAktif(m.id)
if onUpdateMenuUtama then onUpdateMenuUtama() end
renderIsiShowroom()
end
end
}))
rootContainer.addView(cbMilik)
else
table.insert(daftarBelumMilik, m)
end
end
if #daftarBelumMilik > 0 then
rootContainer.addView(buatTeks("Bus yang belum kamu miliki", 17, true))
for _, m in ipairs(daftarBelumMilik) do
rootContainer.addView(buatTeks(m.nama .. " " .. formatRupiah(m.harga) .. " rupiah", 16, true))
rootContainer.addView(buatTombol("Spesifikasi", function() bicara(m.spesifikasi_tts) end))
local btnBeli = buatTombol("Beli", function()
muatPengaturanDanSaldoBF()
if bfState.uang < m.harga then
bicara("Saldo Battlefield Frontline tidak cukup untuk membeli " .. m.nama .. ". Harga " .. formatRupiah(m.harga) .. " rupiah, saldo kamu " .. formatRupiah(bfState.uang) .. " rupiah.")
return
end
simpanSaldoBF(bfState.uang - m.harga)
setBisDimiliki(m.id, true)
mainkanEfekTunggal(PATH_AUDIO.beli_bis, bfState.volEfek, "efekTunggal")
bicara("Berhasil membeli " .. m.nama .. " seharga " .. formatRupiah(m.harga) .. " rupiah.")
if onUpdateMenuUtama then onUpdateMenuUtama() end
renderIsiShowroom()
end, true)
btnBeli.setContentDescription("Beli")
rootContainer.addView(btnBeli)
end
end
rootContainer.addView(buatTombol("Kembali", function()
if onUpdateMenuUtama then onUpdateMenuUtama() end
if dialogShowroom then dialogShowroom.dismiss() end
end))
end
renderIsiShowroom()
dialogShowroom = tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanMenuPengaturanBusSim()
muatPengaturanDanSaldoBF()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Pengaturan", 19, true)
judul.setGravity(1)
layout.addView(judul)
layout.addView(buatSwitch("Umpan balik getaran", bfState.getar, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.tombol_nzr)
simpanPengaturanGetarBF(isChecked)
if isChecked then
getar(120)
bicara("Umpan balik getaran diaktifkan.")
else
hentikanGetaran()
bicara("Umpan balik getaran dinonaktifkan di pengaturan umum Battlefield Frontline.")
end
end, 18))
layout.addView(buatSwitch("Umpan balik pengamen", pref.getBoolean("set_pengamen", true), function(isChecked)
pref.edit().putBoolean("set_pengamen", isChecked).commit()
if not isChecked then
stopLoopChannel("pengamen")
sim.pengamen_aktif = false
end
end, 18))
layout.addView(buatSwitch("Simpan perjalanan otomatis", pref.getBoolean("carsim_auto_save", true), function(isChecked)
mainkanKlikTombol(PATH_AUDIO.tombol_nzr)
pref.edit().putBoolean("carsim_auto_save", isChecked).commit()
bicara(isChecked and "Simpan perjalanan otomatis diaktifkan." or "Simpan perjalanan otomatis dinonaktifkan.")
end, 18))
local dialogPengaturan
layout.addView(buatTombol("Kembali", function()
if dialogPengaturan then dialogPengaturan.dismiss() end
end))
dialogPengaturan = buatDialogScroll(layout)
end
local function tampilkanRuteLengkap()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Rute Lengkap", 18, true)
judul.setGravity(1)
layout.addView(judul)
layout.addView(buatTeks(
"Rute dari Terminal Leuwi Panjang Bandung, Jawa Barat ke Terminal Guntur Melati Garut, Jawa Barat.\n" ..
"Jarak sekitar 71,5 kilometer.\n\n" ..
"Jalur lengkap:\n" ..
"1. Berangkat dari Terminal Leuwi Panjang Bandung (KM 0).\n" ..
"2. Masuk Gerbang Tol Mohammad Toha - Ruas Tol Padaleunyi (KM 6,5).\n" ..
"3. Keluar Gerbang Tol Cileunyi (KM 21,0).\n" ..
"4. Melewati Terminal Cileunyi, Kabupaten Bandung (KM 25,5).\n" ..
"5. Melewati Terminal Cicalengka, Kabupaten Bandung (KM 39,0).\n" ..
"6. Melewati Terminal Leles, Kabupaten Garut (KM 56,0).\n" ..
"7. Melewati Terminal Tarogong, Kabupaten Garut (KM 65,5).\n" ..
"8. Sampai di tujuan, Terminal Guntur Melati Garut (KM 71,5).", 15, false
))
local dialogRute
layout.addView(buatTombol("Kembali", function()
if dialogRute then dialogRute.dismiss() end
end))
dialogRute = buatDialogScroll(layout)
end
local function tampilkanMenuMap()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Map", 18, true)
judul.setGravity(1)
layout.addView(judul)
local swMapping = buatSwitch("Mapping otomatis", sim.mapping_otomatis, function(isChecked)
sim.mapping_otomatis = isChecked
bicara(isChecked and ("Navigasi suara aktif. " .. formatNarasiMap()) or "Navigasi suara dimatikan.")
end, 14)
swMapping.setPadding(14, 14, 14, 12)
layout.addView(swMapping)
local lblPosisiSaatIni = buatTeks(dapatkanTeksPosisiMap(), 15, false)
layout.addView(lblPosisiSaatIni)
updateMapPosisiCallback = function() lblPosisiSaatIni.setText(dapatkanTeksPosisiMap()) end
layout.addView(buatTombol("Rute lengkap", function()
mainkanKlikTombol(PATH_AUDIO.tombol_nzr)
tampilkanRuteLengkap()
end, true))
local dialogMap
layout.addView(buatTombol("Kembali", function()
updateMapPosisiCallback = nil
if dialogMap then dialogMap.dismiss() end
end))
dialogMap = buatDialogScroll(layout)
dialogMap.setOnDismissListener(proxy("android.content.DialogInterface$OnDismissListener", {
onDismiss = function() updateMapPosisiCallback = nil end
}))
end
local EKSTENSI_AUDIO = {
mp3 = true, ogg = true, wav = true, m4a = true, aac = true,
flac = true, opus = true, wma = true, amr = true, ["3gp"] = true,
mid = true, midi = true, webm = true
}
local function apakahFileAudio(namaFile)
local ext = namaFile and namaFile:match("%.([^%.]+)$")
return ext ~= nil and EKSTENSI_AUDIO[ext:lower()] == true
end
local function dapatkanRootInternalStorage()
local rootPath = "/sdcard"
pcall(function()
local extDir = Environment.getExternalStorageDirectory()
if extDir and extDir.exists() then rootPath = extDir.getAbsolutePath() end
end)
return rootPath
end
local function bacaIsiFolderLangsung(folderPath)
local subFolders, audioFiles = {}, {}
pcall(function()
local dir = new("java.io.File", folderPath)
local files = (dir.exists() and dir.isDirectory()) and dir.listFiles() or nil
if files then
for i = 0, #files - 1 do
local f = files[i]
local nama = f and f.getName()
if nama and nama:sub(1, 1) ~= "." then
if f.isDirectory() and nama ~= "Android" then
table.insert(subFolders, {nama = nama, path = f.getAbsolutePath()})
elseif f.isFile() and apakahFileAudio(nama) then
table.insert(audioFiles, {nama = nama, path = f.getAbsolutePath()})
end
end
end
end
end)
local urut = function(a, b) return a.nama:lower() < b.nama:lower() end
table.sort(subFolders, urut)
table.sort(audioFiles, urut)
return subFolders, audioFiles
end
local function cariItemDiPenyimpanan(kataKunci, folderBasis)
local kunci = (kataKunci or ""):lower()
local hasilFolder, hasilAudio = {}, {}
if kunci == "" then return hasilFolder, hasilAudio end
local totalHasil, batasMaks = 0, 60
local function telusuri(dirPath, kedalaman)
if kedalaman > 3 or totalHasil >= batasMaks then return end
pcall(function()
local dir = new("java.io.File", dirPath)
local files = (dir.exists() and dir.isDirectory()) and dir.listFiles() or nil
if not files then return end
for i = 0, #files - 1 do
if totalHasil >= batasMaks then break end
local f = files[i]
local nama = f and f.getName()
if nama and nama:sub(1, 1) ~= "." and nama ~= "Android" then
local cocok = nama:lower():find(kunci, 1, true) ~= nil
if f.isDirectory() then
if cocok then
table.insert(hasilFolder, {nama = nama, path = f.getAbsolutePath()})
totalHasil = totalHasil + 1
end
telusuri(f.getAbsolutePath(), kedalaman + 1)
elseif f.isFile() and apakahFileAudio(nama) and cocok then
table.insert(hasilAudio, {nama = nama, path = f.getAbsolutePath(), folder = dirPath})
totalHasil = totalHasil + 1
end
end
end
end)
end
telusuri(folderBasis, 0)
return hasilFolder, hasilAudio
end
local function tampilkanDaftarMusikPerangkat(onLaguDipilih)
local dialogDaftar
local scroll = new("android.widget.ScrollView", ctx)
scroll.setFillViewport(true)
local container = new("android.widget.LinearLayout", ctx)
container.setOrientation(1)
container.setPadding(24, 24, 24, 24)
scroll.addView(container)
local rootInternal = dapatkanRootInternalStorage()
local pathSekarang = rootInternal
local bukaFolderBrowser, bukaDialogCari
local function pilihDanPutarAudio(folderAsalPath, pathAudioTerpilih)
local _, daftarAudioFolder = bacaIsiFolderLangsung(folderAsalPath)
local daftarPathSaja, idxPilihan = {}, 1
for i, item in ipairs(daftarAudioFolder) do
table.insert(daftarPathSaja, item.path)
if item.path == pathAudioTerpilih then idxPilihan = i end
end
if #daftarPathSaja == 0 then
daftarPathSaja, idxPilihan = {pathAudioTerpilih}, 1
end
sim.musik_folder_aktif = folderAsalPath
sim.musik_daftar_lagu = daftarPathSaja
putarLaguPadaIndeks(idxPilihan, 0)
if onLaguDipilih then onLaguDipilih() end
if dialogDaftar then dialogDaftar.dismiss() end
end
bukaDialogCari = function(folderBasisCari)
local layoutCari = new("android.widget.LinearLayout", ctx)
layoutCari.setOrientation(1)
layoutCari.setPadding(24, 24, 24, 24)
local judulCari = buatTeks("Cari Musik atau Folder", 18, true)
judulCari.setGravity(1)
layoutCari.addView(judulCari)
local inputCari = new("android.widget.EditText", ctx)
inputCari.setHint("Ketik nama lagu atau folder...")
inputCari.setTextSize(16)
inputCari.setPadding(16, 16, 16, 16)
layoutCari.addView(inputCari)
local dialogCari
layoutCari.addView(buatTombol("Cari", function()
local teksKata = tostring(inputCari.getText() or "")
if teksKata == "" then
bicara("Masukkan kata kunci pencarian.")
return
end
if dialogCari then dialogCari.dismiss() end
container.removeAllViews()
local judulHasil = buatTeks("Hasil Pencarian: " .. teksKata, 18, true)
judulHasil.setGravity(1)
container.addView(judulHasil)
container.addView(buatTombol("Kembali ke atas", function() bukaFolderBrowser(folderBasisCari) end))
container.addView(buatTombol("Cari", function() bukaDialogCari(folderBasisCari) end))
local hFolder, hAudio = cariItemDiPenyimpanan(teksKata, folderBasisCari)
if #hFolder == 0 and #hAudio == 0 then
container.addView(buatTeks("Tidak ditemukan.", 16, false))
else
for _, fld in ipairs(hFolder) do
container.addView(buatTombol(fld.nama, function() bukaFolderBrowser(fld.path) end))
end
for _, aud in ipairs(hAudio) do
container.addView(buatTombol(aud.nama, function() pilihDanPutarAudio(aud.folder, aud.path) end))
end
end
container.addView(buatTombol("Kembali", function() if dialogDaftar then dialogDaftar.dismiss() end end))
scroll.scrollTo(0, 0)
end))
layoutCari.addView(buatTombol("Kembali", function() if dialogCari then dialogCari.dismiss() end end))
dialogCari = tampilkanDialog(AlertDialog.Builder(ctx).setView(layoutCari).create())
end
bukaFolderBrowser = function(targetPath)
pathSekarang = targetPath
container.removeAllViews()
local subFolders, audioFiles = bacaIsiFolderLangsung(pathSekarang)
if pathSekarang == rootInternal then
local judul = buatTeks("Daftar Musik", 19, true)
judul.setGravity(1)
container.addView(judul)
container.addView(buatTombol("Cari", function() bukaDialogCari(rootInternal) end))
else
local fObj = new("java.io.File", pathSekarang)
local namaFolderIni = fObj.getName()
local parentPath = fObj.getParent()
if not parentPath or #parentPath < #rootInternal then parentPath = rootInternal end
container.addView(buatTombol(namaFolderIni, function() bicara("Folder " .. namaFolderIni) end))
container.addView(buatTombol("Kembali ke atas", function() bukaFolderBrowser(parentPath) end))
container.addView(buatTombol("Cari", function() bukaDialogCari(pathSekarang) end))
end
if #subFolders == 0 and #audioFiles == 0 then
container.addView(buatTeks("Folder kosong", 16, false))
else
for _, fld in ipairs(subFolders) do
container.addView(buatTombol(fld.nama, function() bukaFolderBrowser(fld.path) end))
end
for _, aud in ipairs(audioFiles) do
container.addView(buatTombol(aud.nama, function() pilihDanPutarAudio(pathSekarang, aud.path) end))
end
end
container.addView(buatTombol("Kembali", function() if dialogDaftar then dialogDaftar.dismiss() end end))
scroll.scrollTo(0, 0)
end
bukaFolderBrowser(rootInternal)
dialogDaftar = tampilkanDialog(AlertDialog.Builder(ctx).setView(scroll).create())
end
local function tampilkanMonitorBus()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
local judul = buatTeks("Monitor Bus", 18, true)
judul.setGravity(1)
layout.addView(judul)
layout.addView(buatTeks("Solar " .. formatKomaIndonesia(sim.bahan_bakar) .. " liter dari " .. formatKomaIndonesia(sim.kapasitas_solar_maks) .. " liter", 16, true))
layout.addView(buatTombol("Waktu", function()
local _, teksTTSBaru = dapatkanWaktuGame()
bicara(teksTTSBaru)
end))
layout.addView(buatTombol("Starter Mesin", function()
if sim.mesin_nyala then bicara("Mesin sudah menyala.") return end
if sim.sedang_rest_area then return end
if sim.sedang_isi_solar then bicara("Sedang mengisi solar, tunggu selesai dulu, Bos.") return end
if sim.starter_target_klik <= 0 then
local acak = math.random(1, 100)
sim.starter_target_klik = (acak <= 30) and 1 or ((acak <= 75) and 2 or 3)
sim.starter_klik_sekarang = 0
end
sim.starter_klik_sekarang = sim.starter_klik_sekarang + 1
hentikanHandleTunggal("starter")
if sim.bahan_bakar <= 0 then
mainkanEfekTunggal(PATH_AUDIO.starter, bfState.volEfek, "starter", nil, 2500)
return
end
local durStarter = deteksiDurasiMs(PATH_AUDIO.starter)
if durStarter <= 0 then durStarter = 2000 end
if sim.starter_klik_sekarang >= sim.starter_target_klik then
local overlapTime = math.max(300, math.min(1850, durStarter - 150))
mainkanEfekTunggal(PATH_AUDIO.starter, bfState.volEfek, "starter", nil, overlapTime + 150)
aktifOneShot.starter.catchTimer = tunda(overlapTime, function()
aktifOneShot.starter.catchTimer = nil
hentikanHandleTunggal("starter")
if not sim.aktif or sim.mesin_nyala or sim.bahan_bakar <= 0 then return end
sim.mesin_nyala, sim.pitch_mesin, sim.starter_klik_sekarang, sim.starter_target_klik = true, 1.0, 0, 0
perbaruiLapisanSuaraMesin(1.0)
bicara("Mesin menyala.")
if updateHUDCallback then updateHUDCallback() end
end)
else
mainkanEfekTunggal(PATH_AUDIO.starter, bfState.volEfek, "starter", nil, 2500)
end
end, true))
layout.addView(buatTombol("Matikan Mesin", function()
if not sim.mesin_nyala then
mainkanEfekTunggal(PATH_AUDIO.saklar_mati, bfState.volEfek, "efekTunggal")
bicara("Mesin sudah mati.")
return
end
matikanMesinHalus(true, function()
bicara("Mesin dimatikan.")
if updateHUDCallback then updateHUDCallback() end
end, false)
end, true))
layout.addView(buatSwitch("Lampu bus", sim.lampu_utama, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.pencet)
sim.lampu_utama = isChecked
bicara(isChecked and "Lampu bus dinyalakan." or "Lampu bus dimatikan.")
end))
layout.addView(buatSwitch("Sein kiri", sim.sein_kiri, function(isChecked)
if sim.sein_kiri ~= isChecked then toggleSeinKiri(true) end
end))
layout.addView(buatSwitch("Sein kanan", sim.sein_kanan, function(isChecked)
if sim.sein_kanan ~= isChecked then toggleSeinKanan(true) end
end))
layout.addView(buatSwitch("Wiper", sim.wiper_aktif, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.pencet)
sim.wiper_aktif = isChecked
sim.timer_cek_wiper = 0
if isChecked then
if bfState.sfx and not snd.wiper then
snd.wiper = buatLoopTunggal(PATH_AUDIO.wiper, bfState.volEfek * 0.65, 1.0, false)
end
bicara("Wiper dinyalakan.")
else
stopLoopChannel("wiper")
bicara("Wiper dimatikan.")
end
end))
layout.addView(buatSwitch("AC", sim.ac_aktif, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.pencet)
sim.ac_aktif = isChecked
if isChecked then
if bfState.sfx and not snd.ac then
snd.ac = buatLoopTunggal(PATH_AUDIO.ac_nyala, bfState.volEfek * 0.35, 1.0, false)
end
bicara("AC dinyalakan.")
else
stopLoopChannel("ac")
mainkanEfekTunggal(PATH_AUDIO.ac_berhenti, bfState.volEfek * 0.70, "efekTunggal")
bicara("AC dimatikan.")
end
end))
local swMusik
swMusik = buatSwitch("Musik", sim.musik_perangkat_aktif, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.pencet)
sim.musik_perangkat_aktif = isChecked
if isChecked then
if #sim.musik_daftar_lagu > 0 then
putarLaguPadaIndeks((sim.musik_indeks_lagu >= 1) and sim.musik_indeks_lagu or 1, 0)
else
tampilkanDaftarMusikPerangkat(function() swMusik.setChecked(sim.musik_perangkat_aktif) end)
end
else
hentikanMusikPerangkat()
end
end)
layout.addView(swMusik)
layout.addView(buatTombol("Daftar Musik", function()
tampilkanDaftarMusikPerangkat(function() swMusik.setChecked(sim.musik_perangkat_aktif) end)
end))
layout.addView(buatTombol("Musik Sebelumnya", function()
mainkanKlikTombol(PATH_AUDIO.pencet)
if #sim.musik_daftar_lagu > 0 then
swMusik.setChecked(true)
putarLaguPadaIndeks(sim.musik_indeks_lagu - 1, 0)
end
end, true))
layout.addView(buatTombol("Musik Selanjutnya", function()
mainkanKlikTombol(PATH_AUDIO.pencet)
local total = #sim.musik_daftar_lagu
if total > 0 then
swMusik.setChecked(true)
if sim.musik_acak and total > 1 then
local acakIdx = math.random(1, total)
if acakIdx == sim.musik_indeks_lagu then acakIdx = (sim.musik_indeks_lagu % total) + 1 end
putarLaguPadaIndeks(acakIdx, 0)
else
putarLaguPadaIndeks(sim.musik_indeks_lagu + 1, 0)
end
end
end, true))
local function ubahVolumeMusik(delta)
mainkanKlikTombol(PATH_AUDIO.pencet)
musikPerangkat.vol = math.max(0.05, math.min(1.0, math.floor((musikPerangkat.vol + delta) * 100 + 0.5) / 100))
if musikPerangkat.mp then
pcall(function() musikPerangkat.mp.setVolume(musikPerangkat.vol, musikPerangkat.vol) end)
end
end
layout.addView(buatTombol("Turunkan volume musik", function() ubahVolumeMusik(-0.10) end, true))
layout.addView(buatTombol("Naikkan volume musik", function() ubahVolumeMusik(0.10) end, true))
local swAcak
swAcak = buatSwitch("Putar lagu acak", sim.musik_acak, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.pencet)
sim.musik_acak = isChecked
if isChecked then sim.musik_ulangi = false end
end)
layout.addView(swAcak)
layout.addView(buatSwitch("Ulangi lagu", sim.musik_ulangi, function(isChecked)
mainkanKlikTombol(PATH_AUDIO.pencet)
sim.musik_ulangi = isChecked
if isChecked then
sim.musik_acak = false
swAcak.setChecked(false)
end
end))
local dialogMonitor
local btnSolarDarurat = buatTombol("Solar Darurat", function()
if sim.bahan_bakar > 5.0 then
bicara("Tidak bisa mengisi solar darurat, minimal solar 5 liter baru kamu bisa mengisi solar darurat.")
if dialogMonitor then dialogMonitor.dismiss() end
return
end
tampilkanMenuSolarDarurat(dialogMonitor)
end)
btnSolarDarurat.setContentDescription((sim.bahan_bakar > 5.0)
and "Solar Darurat, tidak tersedia, minimal solar 5 liter baru bisa mengisi solar darurat"
or "Solar Darurat, tersedia")
layout.addView(btnSolarDarurat)
layout.addView(buatTombol("Simpan Perjalanan", function()
simpanPerjalananBusSim()
bicara("Perjalanan berhasil disimpan di kilometer " .. formatKomaIndonesia(sim.jarak_tempuh / 1000.0) .. ". " .. formatNarasiMap())
end))
layout.addView(buatTombol("Keluar dari Bus Simulator", function()
if dialogMonitor then dialogMonitor.dismiss() end
simpanWaktuPersistenBusSim()
hentikanSemuaLoopSimulasi()
tutupSemuaDialog()
tampilkanMenuUtamaBusSim()
end))
layout.addView(buatTombol("Kembali", function()
if dialogMonitor then dialogMonitor.dismiss() end
end))
dialogMonitor = buatDialogScroll(layout)
end
local function inisialisasiDataRute()
sim.gerbang_tol, sim.terminal_lewat = {}, {}
for _, gt in ipairs(RUTE_DEFAULT.gerbang_tol) do
table.insert(sim.gerbang_tol, {
id = gt.id, nama = gt.nama, jarak = gt.jarak, tarif = gt.tarif,
diumumkan_400 = false, diumumkan_120 = false, sudah_bayar = false, terlewati = false
})
end
for _, t in ipairs(RUTE_DEFAULT.terminal_lewat) do
table.insert(sim.terminal_lewat, {
nama = t.nama, kota = t.kota, koridor = t.koridor, jarak = t.jarak,
diumumkan_mendekat = false, diumumkan_lewat = false
})
end
end
local function tampilkanKokpitBusSimulator(lanjutkanDariSimpanan)
hentikanSemuaLoopSimulasi()
muatPengaturanDanSaldoBF()
inisialisasiDataRute()
local bisAktif = dapatkanDataBisAktif()
sim.model = bisAktif.nama
sim.kapasitas_maks = bisAktif.kursi
sim.kapasitas_solar_maks = bisAktif.solar
sim.kecepatan_maks = bisAktif.kecepatan_maks
sim.tarif_per_penumpang = bisAktif.tarif_per_penumpang or 45000
sim.decel_multiplier = bisAktif.decel_multiplier or 0.12
sim.audio_mesin = bisAktif.audio_mesin or PATH_AUDIO.mesin_idle
sim.audio_klakson = bisAktif.audio_klakson or PATH_AUDIO.klakson
sim.total_jarak_rute = RUTE_DEFAULT.total_meter
local pulihkanMesinNyala, pulihkanMusikAktif, savedMusikFolder, savedMusikPath, savedMusikPosMs = false, false, "", "", 0
if lanjutkanDariSimpanan and pref.getBoolean("carsim_has_save", false) then
sim.fase = pref.getString("carsim_fase", "jalan_raya")
sim.jarak_tempuh = pref.getInt("carsim_jarak_tempuh", 200)
sim.mundur_parkir = pref.getInt("carsim_mundur_parkir", 50)
sim.penumpang = math.min(sim.kapasitas_maks, pref.getInt("carsim_penumpang", 12))
sim.total_pengguna_layanan = math.max(sim.penumpang, pref.getInt("carsim_total_layanan", sim.penumpang))
sim.total_penumpang_turun = math.max(0, pref.getInt("carsim_total_turun", 0))
sim.bahan_bakar = math.min(sim.kapasitas_solar_maks, pref.getFloat("carsim_bbm", sim.kapasitas_solar_maks))
sim.waktu_sim_detik = pref.getFloat("carsim_waktu_detik_exact", pref.getInt("carsim_waktu_detik", pref.getFloat("carsim_persistent_waktu_detik", 0)))
sim.lampu_merah_berikutnya = pref.getInt("carsim_lampu_berikutnya", 3200)
pulihkanMesinNyala = pref.getBoolean("carsim_mesin_nyala", false)
sim.pintu_terbuka = pref.getBoolean("carsim_pintu_terbuka", true)
sim.lampu_utama = pref.getBoolean("carsim_lampu_utama", false)
sim.ac_aktif = pref.getBoolean("carsim_ac_aktif", false)
sim.wiper_aktif = pref.getBoolean("carsim_wiper_aktif", false)
sim.hujan_aktif = pref.getBoolean("carsim_hujan_aktif", false)
sim.hari_jadwal_hujan = pref.getInt("carsim_hari_jadwal_hujan", 1)
sim.jam_hujan_1 = pref.getInt("carsim_jam_hujan_1", 14)
sim.jam_hujan_2 = pref.getInt("carsim_jam_hujan_2", -1)
pulihkanMusikAktif = pref.getBoolean("carsim_musik_aktif", false)
savedMusikFolder = pref.getString("carsim_musik_folder", "")
savedMusikPath = pref.getString("carsim_musik_path", "")
savedMusikPosMs = pref.getInt("carsim_musik_pos_ms", 0)
musikPerangkat.vol = pref.getFloat("carsim_musik_vol", 0.70)
sim.musik_acak = pref.getBoolean("carsim_musik_acak", false)
sim.musik_ulangi = pref.getBoolean("carsim_musik_ulangi", false)
for _, gt in ipairs(sim.gerbang_tol) do
if sim.jarak_tempuh >= gt.jarak then
gt.diumumkan_400, gt.diumumkan_120, gt.sudah_bayar, gt.terlewati = true, true, true, true
end
end
for _, t in ipairs(sim.terminal_lewat) do
if sim.jarak_tempuh >= t.jarak then
t.diumumkan_mendekat, t.diumumkan_lewat = true, true
end
end
if sim.hujan_aktif then
local _, _, jamResume, _, hariResume = dapatkanWaktuGame()
if sim.hari_jadwal_hujan ~= hariResume or (sim.jam_hujan_1 ~= jamResume and sim.jam_hujan_2 ~= jamResume) then
sim.hari_jadwal_hujan = hariResume
sim.jam_hujan_1 = jamResume
end
end
else
sim.fase = "parkir_asal"
sim.jarak_tempuh, sim.mundur_parkir, sim.maju_mentok_asal, sim.parkir_maju_1, sim.parkir_belok, sim.parkir_mundur, sim.parkir_maju_2 = 0, 0, 0, 0, false, 0, 0
local minAwal = math.max(5, math.floor(sim.kapasitas_maks * 0.55))
local maksAwal = math.max(minAwal, math.floor(sim.kapasitas_maks * 0.85))
sim.penumpang = math.random(minAwal, maksAwal)
sim.total_pengguna_layanan = sim.penumpang
sim.total_penumpang_turun = 0
sim.bahan_bakar = sim.kapasitas_solar_maks
sim.waktu_sim_detik = pref.getFloat("carsim_persistent_waktu_detik", 0)
local _, _, _, _, hariAwalBaru = dapatkanWaktuGame()
sim.lampu_merah_berikutnya = 3200
sim.pintu_terbuka, sim.lampu_utama, sim.ac_aktif, sim.wiper_aktif, sim.hujan_aktif = true, false, false, false, false
sim.hari_jadwal_hujan = hariAwalBaru + math.random(0, 1)
sim.jam_hujan_1 = math.random(9, 15)
sim.jam_hujan_2 = (math.random(1, 100) <= 25) and math.min(20, sim.jam_hujan_1 + 4) or -1
sim.musik_perangkat_aktif, sim.musik_folder_aktif, sim.musik_daftar_lagu, sim.musik_indeks_lagu = false, "", {}, 0
end
sim.aktif = true
sim.starter_klik_sekarang, sim.starter_target_klik, sim.pitch_mesin = 0, 0, 1.0
if pulihkanMesinNyala and sim.bahan_bakar > 0 then
sim.mesin_nyala = true
perbaruiLapisanSuaraMesin(1.0)
else
sim.mesin_nyala = false
end
if sim.ac_aktif and bfState.sfx and not snd.ac then
snd.ac = buatLoopTunggal(PATH_AUDIO.ac_nyala, bfState.volEfek * 0.35, 1.0, false)
end
if sim.wiper_aktif and bfState.sfx and not snd.wiper then
snd.wiper = buatLoopTunggal(PATH_AUDIO.wiper, bfState.volEfek * 0.65, 1.0, false)
end
if sim.hujan_aktif and bfState.sfx and not snd.hujan then
snd.hujan = buatLoopTunggal(PATH_AUDIO.hujan, bfState.volEfek * 0.65, 1.0, true)
end
if pulihkanMusikAktif and savedMusikPath ~= "" and fileAda(savedMusikPath) then
local daftarFolderLagu, idxKetemu = {}, 1
if savedMusikFolder ~= "" then
local _, audioDiFolder = bacaIsiFolderLangsung(savedMusikFolder)
for i, item in ipairs(audioDiFolder) do
table.insert(daftarFolderLagu, item.path)
if item.path == savedMusikPath then idxKetemu = i end
end
end
if #daftarFolderLagu == 0 then
daftarFolderLagu, idxKetemu = {savedMusikPath}, 1
end
sim.musik_folder_aktif = savedMusikFolder
sim.musik_daftar_lagu = daftarFolderLagu
putarLaguPadaIndeks(idxKetemu, savedMusikPosMs)
end
sim.kecepatan, sim.gigi, sim.gigi_1_diumumkan = 0, 0, false
sim.timer_naik_nada, sim.transisi_gigi_turun, sim.target_pitch_turun = 0.0, false, 1.0
sim.gas_maju_tahan, sim.gas_maju_kunci, sim.gas_mundur_tahan, sim.gas_mundur_kunci, sim.rem_tahan = false, false, false, false, false
sim.timer_alarm_mundur, sim.timer_getar_gas, sim.timer_cek_wiper = 0.0, 0.0, 0.0
sim.sein_kiri, sim.sein_kanan, sim.segmen_rute_diumumkan = false, false, 0
sim.lampu_merah_diumumkan, sim.status_lampu, sim.ditilang_pause, sim.tilang_pintu_pending = false, "Hijau", false, false
sim.macet_aktif, sim.antrean_macet, sim.kendaraan_depan, sim.cooldown_macet = false, {}, "", 75.0
sim.salip_aktif, sim.salip_kendaraan, sim.salip_arah_nyalip, sim.salip_akan_belok, sim.salip_sudah_belok, sim.cooldown_salip = false, "", "kanan", false, false, 35.0
sim.tikungan_aktif, sim.tikungan_cue_diumumkan, sim.cooldown_tikungan = false, false, 45.0
sim.tahu_bulat_aktif, sim.cooldown_tahu_bulat = false, 60.0
sim.es_krim_aktif, sim.cooldown_es_krim = false, 65.0
sim.pom_aktif, sim.sedang_isi_solar, sim.cooldown_pom = false, false, 55.0
sim.rest_area_aktif, sim.sedang_rest_area, sim.cooldown_rest_area = false, false, 80.0
sim.pnp_jalan_aktif, sim.pnp_jalan_siap_belok, sim.sedang_proses_pnp_jalan, sim.cooldown_pnp_jalan = false, false, false, 110.0
if bfState.bgm and not snd.jalanRaya then
snd.jalanRaya = buatLoopMusikTanpaJeda(
PATH_AUDIO.amb_jalan,
bfState.volMusik * (sim.pintu_terbuka and 0.55 or 0.12),
sim.pintu_terbuka and "normal" or "luar_tertutup"
)
end
perbaruiAkustikPintu()
mulaiLoopSimulasi()
mulaiAmbientKendaraanLewat()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(24, 24, 24, 24)
activeScreenReaderView = layout
local judul = buatTeks("Bus Simulator", 20, true)
judul.setGravity(1)
layout.addView(judul)
local btnKiri = buatTombol("Belok Kiri", function()
local peringatanSein = dapatkanPeringatanSeinBelok("kiri")
if sim.pnp_jalan_aktif and sim.pnp_jalan_jarak <= 80 and sim.pnp_jalan_jarak >= -60 then
eksekusiMenepiKiriPenumpang(peringatanSein)
elseif sim.pom_aktif and sim.pom_arah == "kiri" and sim.pom_jarak <= 160 and sim.pom_jarak >= -90 then
tampilkanMenuPomSolar()
elseif sim.tikungan_aktif and sim.tikungan_arah == "kiri" and sim.tikungan_jarak <= 95 then
sim.tikungan_aktif, sim.cooldown_tikungan = false, 45.0
bicara("Berhasil melewati tikungan ke kiri, Bos." .. peringatanSein)
elseif sim.salip_aktif and sim.salip_arah_nyalip == "kiri" then
local namaSalip = sim.salip_kendaraan
sim.salip_aktif, sim.salip_kendaraan, sim.cooldown_salip = false, "", 35.0
bicara("Belok kiri menyalip " .. namaSalip .. " berhasil, jalan kosong, Bos." .. peringatanSein)
end
end, true)
btnKiri.setOnLongClickListener(proxy("android.view.View$OnLongClickListener", {
onLongClick = function() toggleSeinKiri(false) return true end
}))
layout.addView(btnKiri)
local btnKanan = buatTombol("Belok Kanan", function()
local peringatanSein = dapatkanPeringatanSeinBelok("kanan")
if sim.pom_aktif and sim.pom_arah == "kanan" and sim.pom_jarak <= 160 and sim.pom_jarak >= -90 then
tampilkanMenuPomSolar()
elseif sim.fase == "parkir_asal" and sim.mundur_parkir >= 50 then
bicara("Belok kanan mengarah ke gerbang " .. RUTE_DEFAULT.asal_nama .. " menuju " .. RUTE_DEFAULT.jalan_keluar .. ". Silakan gas maju.")
elseif sim.fase == "parkir_tujuan" and sim.parkir_maju_1 >= 60 and not sim.parkir_belok then
sim.parkir_belok = true
bicara("Belok kanan pas, Bos! Petugas parkir mengarahkan: mundur perlahan 40 meter ke belakang untuk masuk ke jalur parkir.")
elseif sim.tikungan_aktif and sim.tikungan_arah == "kanan" and sim.tikungan_jarak <= 95 then
sim.tikungan_aktif, sim.cooldown_tikungan = false, 45.0
bicara("Berhasil melewati tikungan ke kanan, Bos." .. peringatanSein)
elseif sim.salip_aktif and sim.salip_arah_nyalip == "kanan" then
local namaSalip = sim.salip_kendaraan
sim.salip_aktif, sim.salip_kendaraan, sim.cooldown_salip = false, "", 35.0
bicara("Belok kanan menyalip " .. namaSalip .. " berhasil, jalan kosong, Bos." .. peringatanSein)
end
end, true)
btnKanan.setOnLongClickListener(proxy("android.view.View$OnLongClickListener", {
onLongClick = function() toggleSeinKanan(false) return true end
}))
layout.addView(btnKanan)
local holdGasMajuRunnable, isHoldingGasMaju = nil, false
local btnGasMaju = buatTombol("Pedal Gas Maju", function()
if isHoldingGasMaju then isHoldingGasMaju = false return end
if not sim.mesin_nyala then
bicara("Mesin belum menyala, tekan starter mesin di monitor bus")
return
end
sim.gas_maju_kunci = not sim.gas_maju_kunci
sim.timer_getar_gas = 0.0
if sim.gas_maju_kunci then
sim.gas_mundur_kunci = false
bicara("Gas maju dikunci.")
else
bicara("Kunci gas maju dilepas, kecepatan turun perlahan.")
end
end, true)
btnGasMaju.setOnTouchListener(proxy("android.view.View$OnTouchListener", {
onTouch = function(_, event)
local act = event.getAction()
if act == 0 then
isHoldingGasMaju = false
batalTunda(holdGasMajuRunnable)
holdGasMajuRunnable = tunda(280, function()
isHoldingGasMaju = true
if not sim.mesin_nyala then
bicara("Mesin belum menyala, tekan starter mesin di monitor bus")
else
sim.gas_maju_tahan, sim.gas_mundur_kunci, sim.timer_getar_gas = true, false, 0.0
end
end)
elseif act == 1 or act == 3 then
batalTunda(holdGasMajuRunnable)
holdGasMajuRunnable = nil
if sim.gas_maju_tahan then
sim.gas_maju_tahan, sim.timer_getar_gas = false, 0.0
end
end
return false
end
}))
layout.addView(btnGasMaju)
local holdRemRunnable = nil
local btnRem = buatTombol("Pedal Rem", nil, true)
btnRem.setOnTouchListener(proxy("android.view.View$OnTouchListener", {
onTouch = function(_, event)
local act = event.getAction()
if act == 0 then
batalTunda(holdRemRunnable)
holdRemRunnable = tunda(220, function()
sim.rem_tahan = true
getar(8000)
if sim.gas_maju_kunci then
sim.gas_maju_kunci = false
bicara("Gas maju tidak terkunci.")
elseif sim.gas_mundur_kunci then
sim.gas_mundur_kunci = false
bicara("Gas mundur tidak terkunci.")
end
end)
elseif act == 1 or act == 3 then
batalTunda(holdRemRunnable)
holdRemRunnable = nil
if sim.rem_tahan then
sim.rem_tahan = false
hentikanGetaran()
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
end
end
return false
end
}))
layout.addView(btnRem)
local holdGasMundurRunnable, isHoldingGasMundur = nil, false
local btnGasMundur = buatTombol("Pedal Gas Mundur", function()
if isHoldingGasMundur then isHoldingGasMundur = false return end
if not sim.mesin_nyala then
bicara("Mesin belum menyala, tekan starter mesin di monitor bus")
return
end
sim.gas_mundur_kunci = not sim.gas_mundur_kunci
if sim.gas_mundur_kunci then
sim.gas_maju_kunci, sim.timer_getar_gas = false, 0.0
bicara("Gas mundur dikunci.")
else
sim.kecepatan, sim.gigi, sim.pitch_mesin, sim.timer_alarm_mundur, sim.timer_getar_gas = 0, 0, 1.0, 0.0, 0.0
hentikanHandleTunggal("alarmMundur")
if snd.kabin then snd.kabin.jeda() end
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
bicara("Kunci gas mundur dilepas.")
end
end, true)
btnGasMundur.setOnTouchListener(proxy("android.view.View$OnTouchListener", {
onTouch = function(_, event)
local act = event.getAction()
if act == 0 then
isHoldingGasMundur = false
batalTunda(holdGasMundurRunnable)
holdGasMundurRunnable = tunda(280, function()
isHoldingGasMundur = true
if not sim.mesin_nyala then
bicara("Mesin belum menyala, tekan starter mesin di monitor bus")
else
sim.gas_mundur_tahan, sim.gas_maju_kunci, sim.timer_getar_gas = true, false, 0.0
end
end)
elseif act == 1 or act == 3 then
batalTunda(holdGasMundurRunnable)
holdGasMundurRunnable = nil
if sim.gas_mundur_tahan then
sim.gas_mundur_tahan, sim.kecepatan, sim.gigi, sim.pitch_mesin, sim.timer_alarm_mundur, sim.timer_getar_gas = false, 0, 0, 1.0, 0.0, 0.0
hentikanHandleTunggal("alarmMundur")
if snd.kabin then snd.kabin.jeda() end
mainkanEfekTunggal(PATH_AUDIO.rem, bfState.volEfek, "efekTunggal")
end
end
return false
end
}))
layout.addView(btnGasMundur)
local btnKlakson = buatTombol("Klakson", mainkanKlaksonTunggal, true)
btnKlakson.setOnLongClickListener(proxy("android.view.View$OnLongClickListener", {
onLongClick = function()
tampilkanMenuTelolet()
return true
end
}))
layout.addView(btnKlakson)
local btnMonitorBus = buatTombol("Monitor Bus", function()
mainkanKlikTombol(PATH_AUDIO.tombol_nzr)
tampilkanMonitorBus()
end, true)
btnMonitorBus.setOnLongClickListener(proxy("android.view.View$OnLongClickListener", {
onLongClick = function()
local terisi, maks = sim.penumpang, sim.kapasitas_maks
local tersisa = math.max(0, maks - terisi)
bicara((tersisa == 0)
and ("Total kursi yang terisi " .. terisi .. " dari " .. maks .. " kursi, sudah penuh.")
or ("Total kursi yang terisi " .. terisi .. " dari " .. maks .. " kursi, tersisa " .. tersisa .. " kursi lagi."))
return true
end
}))
layout.addView(btnMonitorBus)
local btnMap = buatTombol("Map", function()
mainkanKlikTombol(PATH_AUDIO.tombol_nzr)
tampilkanMenuMap()
end, true)
btnMap.setOnLongClickListener(proxy("android.view.View$OnLongClickListener", {
onLongClick = function()
local infoDepan = {}
local gtAktif, sisaGt = dapatkanGerbangTolTerdekat()
if gtAktif and sisaGt <= 600 then
table.insert(infoDepan, "sekitar " .. math.floor(sisaGt) .. " meter lagi ada " .. gtAktif.nama)
end
local sisaKeLampu = math.floor(sim.lampu_merah_berikutnya - sim.jarak_tempuh)
if sisaKeLampu > 0 and sisaKeLampu <= 600 then
table.insert(infoDepan, "sekitar " .. sisaKeLampu .. " meter lagi ada lampu merah")
end
if sim.tikungan_aktif and sim.tikungan_jarak > 0 then
table.insert(infoDepan, "sekitar " .. math.floor(sim.tikungan_jarak) .. " meter lagi ada tikungan ke " .. sim.tikungan_arah)
end
if sim.salip_aktif and sim.salip_jarak > 0 then
table.insert(infoDepan, "di depan ada " .. sim.salip_kendaraan .. " sekitar " .. math.floor(sim.salip_jarak) .. " meter, belok " .. sim.salip_arah_nyalip .. " untuk menyalip")
end
if sim.macet_aktif then
table.insert(infoDepan, "di depan macet ada antrean " .. #sim.antrean_macet .. " kendaraan, paling depan " .. sim.kendaraan_depan)
end
if sim.pom_aktif and sim.pom_jarak > 0 then
table.insert(infoDepan, "sekitar " .. math.floor(sim.pom_jarak) .. " meter ada pom solar di sebelah " .. sim.pom_arah)
end
if sim.rest_area_aktif and sim.rest_area_jarak > 0 then
table.insert(infoDepan, "sekitar " .. math.floor(sim.rest_area_jarak) .. " meter lagi ada rest area")
end
if sim.pnp_jalan_aktif and sim.pnp_jalan_jarak > 0 then
table.insert(infoDepan, "sekitar " .. math.floor(sim.pnp_jalan_jarak) .. " meter ada penumpang mau " .. sim.pnp_jalan_tipe)
end
bicara((#infoDepan > 0) and ("Info jalan di depan: " .. table.concat(infoDepan, ", dan ") .. ".") or "Di depan jalan kosong, Bos.")
return true
end
}))
layout.addView(btnMap)
local btnPintu = buatTombol("Pintu", function()
togglePintu(false)
if sim.fase == "sampai_terminal" and sim.pintu_terbuka then
mulaiProsesPenurunanPenumpang()
end
end, true)
btnPintu.setOnLongClickListener(proxy("android.view.View$OnLongClickListener", {
onLongClick = function()
bicara("Total yang menggunakan layanan " .. sim.total_pengguna_layanan .. " orang, sudah turun " .. sim.total_penumpang_turun .. " orang, masih di dalam bis " .. sim.penumpang .. " orang.")
return true
end
}))
layout.addView(btnPintu)
local btnRestArea = buatTombol("Rest Area", eksekusiRestArea, true)
btnRestArea.setVisibility(8)
layout.addView(btnRestArea)
local btnGerbangTol = buatTombol("Gerbang Tol", tampilkanMenuGerbangTol)
btnGerbangTol.setVisibility(8)
layout.addView(btnGerbangTol)
local lblHUD = buatTeks("Memuat instrumen " .. sim.model .. "...", 14, false)
layout.addView(lblHUD)
updateHUDCallback = function()
local wStr = dapatkanWaktuGame()
local tempuhKm = sim.jarak_tempuh / 1000.0
local sisaKm = math.max(0, (sim.total_jarak_rute - sim.jarak_tempuh) / 1000.0)
lblHUD.setText(string.format(
"%s\nArmada: %s | Kecepatan: %d km/jam | Gigi %d\nTempuh: %s km | Sisa: %s km\nPenumpang: %d/%d | Solar: %s liter | Saldo: Rp%s",
wStr, sim.model, math.floor(math.abs(sim.kecepatan)), sim.gigi,
formatKomaIndonesia(tempuhKm), formatKomaIndonesia(sisaKm),
sim.penumpang, sim.kapasitas_maks, formatKomaIndonesia(sim.bahan_bakar), formatRupiah(bfState.uang)
))
local visRest = (sim.fase == "jalan_raya" and sim.rest_area_aktif and not sim.sedang_rest_area and sim.rest_area_jarak <= 160 and sim.rest_area_jarak >= -100) and 0 or 8
if btnRestArea.getVisibility() ~= visRest then btnRestArea.setVisibility(visRest) end
local gtAktif, sisaGt = dapatkanGerbangTolTerdekat()
local visTol = (sim.fase == "jalan_raya" and gtAktif and not gtAktif.terlewati and sisaGt <= 400) and 0 or 8
if btnGerbangTol.getVisibility() ~= visTol then btnGerbangTol.setVisibility(visTol) end
end
updateHUDCallback()
buatDialogScroll(layout, true, function()
if pref.getBoolean("carsim_auto_save", true) and sim.aktif and sim.fase ~= "selesai" then
simpanPerjalananBusSim()
else
simpanWaktuPersistenBusSim()
end
hentikanSemuaLoopSimulasi()
tampilkanMenuUtamaBusSim()
end)
if lanjutkanDariSimpanan then
local infoCuacaAc = {}
if sim.hujan_aktif then table.insert(infoCuacaAc, "situasi masih hujan") end
if sim.ac_aktif then table.insert(infoCuacaAc, "AC tetap menyala") end
local teksTambahan = (#infoCuacaAc > 0) and (" (" .. table.concat(infoCuacaAc, ", ") .. ")") or ""
bicara("Melanjutkan perjalanan menggunakan " .. sim.model .. " dari kilometer " .. formatKomaIndonesia(sim.jarak_tempuh / 1000.0) .. " menuju " .. RUTE_DEFAULT.tujuan_nama .. teksTambahan .. ". " .. formatNarasiMap())
else
bicara("Tujuan perjalanan menggunakan " .. sim.model .. " dari " .. RUTE_DEFAULT.asal_nama .. " Bandung ke " .. RUTE_DEFAULT.tujuan_nama .. " Garut.")
end
end
tampilkanMenuUtamaBusSim = function()
tutupSemuaDialog()
hentikanSemuaLoopSimulasi()
muatPengaturanDanSaldoBF()
mulaiBGMMenuBusSim()
local layout = new("android.widget.LinearLayout", ctx)
layout.setOrientation(1)
layout.setPadding(28, 28, 28, 28)
activeScreenReaderView = layout
local judul = buatTeks("Bus Simulator", 22, true)
judul.setGravity(1)
layout.addView(judul)
local lblInfoArmada = buatTeks("", 15, false)
local function perbaruiInfoArmadaUtama()
local bisAktif = dapatkanDataBisAktif()
local teksKursi = bisAktif.kursi .. " penumpang"
if bisAktif.id == "isuzu_elf" then
teksKursi = "20 penumpang plus 1 sopir"
elseif bisAktif.id == "hino_dutro" then
teksKursi = "30 penumpang plus 1 sopir plus 1 kernet"
end
lblInfoArmada.setText(
"Model " .. bisAktif.nama .. "\n" ..
"Kapasitas kursi: " .. teksKursi .. "\n" ..
"Bahan bakar: " .. bisAktif.solar .. " liter\n" ..
"Performa: " .. bisAktif.kecepatan_maks .. " km per jam"
)
end
perbaruiInfoArmadaUtama()
layout.addView(lblInfoArmada)
layout.addView(buatTeks("Dalam tahap pengembangan", 15, true))
layout.addView(buatTeks(
"Rute dari Terminal Leuwi Panjang Bandung, Jawa Barat ke Terminal Guntur Melati Garut, Jawa Barat.\n" ..
"Jarak sekitar 71,5 kilometer.", 15, false
))
layout.addView(buatTombol("Masuk", function()
tutupSemuaDialog()
tampilkanKokpitBusSimulator(false)
end))
local teksLanjut = "Lanjutkan perjalanan"
if pref.getBoolean("carsim_has_save", false) then
local tempuhKm = pref.getFloat("carsim_tempuh_km", 0)
if tempuhKm >= 0.1 then
teksLanjut = "Lanjutkan perjalanan " .. formatKomaIndonesia(tempuhKm) .. " kilometer"
end
end
layout.addView(buatTombol(teksLanjut, function()
if not pref.getBoolean("carsim_has_save", false) then
bicara("Tidak ada perjalanan tersimpan.")
return
end
tutupSemuaDialog()
tampilkanKokpitBusSimulator(true)
end))
layout.addView(buatTombol("Showroom bis", function() tampilkanMenuShowroom(perbaruiInfoArmadaUtama) end))
layout.addView(buatTombol("Bengkel pusat terkunci", function() bicara("Bengkel pusat terkunci") end))
layout.addView(buatTombol("Pengaturan", tampilkanMenuPengaturanBusSim))
local function keluarKeHost()
hentikanSemuaLoopSimulasi()
lepasSoundPoolGlobal()
if _G.kembaliKeMenuUtamaDariMiniGame then
_G.kembaliKeMenuUtamaDariMiniGame()
elseif activity then
pcall(function() activity.finish() end)
end
end
layout.addView(buatTombol("Kembali", function()
tutupSemuaDialog()
keluarKeHost()
end))
buatDialogScroll(layout, true, function()
hentikanSemuaLoopSimulasi()
lepasSoundPoolGlobal()
if _G.kembaliKeMenuUtamaDariMiniGame then
_G.kembaliKeMenuUtamaDariMiniGame()
end
end)
end
tampilkanMenuUtamaBusSim()