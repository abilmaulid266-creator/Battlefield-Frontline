require "import"
import "com.androlua.Http"
import "cjson"
import "com.androlua.LuaDialog"
import "android.widget.*"
import "android.view.*"
import "android.content.Context"
import "android.content.Intent"
import "android.net.Uri"
import "android.media.MediaPlayer"
import "android.util.Base64"
import "android.os.*"
import "android.graphics.Typeface"
import "java.io.*"

local context = activity or service
local mainHandler = Handler(Looper.getMainLooper())
local mainDialog = nil

pcall(function()
    Http.setConnTimeout(60000)
    Http.setReadTimeout(60000)
end)

-- 30 Suara Default Resmi Gemini
local VOICE_LIST = {
    "Puck", "Kore", "Charon", "Zephyr", "Fenrir", "Leda",
    "Orus", "Aoede", "Callirrhoe", "Autonoe", "Enceladus", "Iapetus",
    "Umbriel", "Algieba", "Despina", "Erinome", "Algenib", "Rasalgethi",
    "Laomedeia", "Achernar", "Alnilam", "Schedar", "Gacrux", "Pulcherrima",
    "Titania", "Oberon", "Ariel", "Miranda", "Triton", "Nereid"
}

-- LINK DATABASE VOICE LIBRARY (Ganti dengan link JSON aslimu yang berisi daftar suara buatan orang)
-- Format JSON yang dibutuhkan: [{"name": "NamaSuara", "lang": "Indonesia", "gender": "Pria"}, ...]
local VOICE_LIBRARY_URL = "https://raw.githubusercontent.com/contoh/database/main/voices.json"

local MODELS = {"gemini-2.5-flash-preview-tts", "gemini-3.1-flash-tts-preview"}
local FORMATS = {"WAV", "MP3", "FLAC", "OGG", "MP4"}
local CHUNK_SIZE = 500

local selectedVoice = "Puck"
local selectedModel = "gemini-2.5-flash-preview-tts"
local selectedFormat = "WAV"
local userText = ""
local userFileName = "" 
local generatedAudioPath = nil
local mediaPlayer = nil
local isPlaying = false
local googleApiKey = ""
local hasGenerated = false

local activeHttpRequest = nil
local retryCount = 0
local MAX_RETRY = 3

local PREFS_NAME = "Gemini_TTS_Pro"
local prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

function runOnUi(callback)
    mainHandler.post(Runnable({ run = callback }))
end

function delay(ms, callback)
    local handler = Handler(Looper.getMainLooper())
    handler.postDelayed(Runnable({ run = callback }), ms)
end

function showToast(msg)
    runOnUi(function()
        Toast.makeText(context, msg, Toast.LENGTH_SHORT).show()
    end)
end

function saveSettings()
    local editor = prefs.edit()
    editor.putString("voice", selectedVoice)
    editor.putString("model", selectedModel)
    editor.putString("format", selectedFormat)
    editor.putString("apikey", googleApiKey)
    editor.putString("filename", userFileName)
    editor.apply()
end

function loadSettings()
    selectedVoice = prefs.getString("voice", "Puck")
    selectedModel = prefs.getString("model", "gemini-2.5-flash-preview-tts")
    selectedFormat = prefs.getString("format", "WAV")
    googleApiKey = prefs.getString("apikey", "")
    userFileName = prefs.getString("filename", "")
end

function initMediaPlayer(playBtnRef)
    if mediaPlayer ~= nil then
        if isPlaying then
            pcall(function() mediaPlayer.stop() end)
            isPlaying = false
        end
        pcall(function() mediaPlayer.release() end)
    end
    mediaPlayer = MediaPlayer()
    
    mediaPlayer.setOnCompletionListener(MediaPlayer.OnCompletionListener{
        onCompletion = function(mp)
            isPlaying = false
            if playBtnRef then
                runOnUi(function()
                    playBtnRef.setText("PUTAR")
                end)
            end
        end
    })
end

function togglePlayPause(playBtn)
    if mediaPlayer == nil then
        showToast("Audio belum dimuat")
        return false
    end
    
    if isPlaying then
        pcall(function() mediaPlayer.pause() end)
        isPlaying = false
        runOnUi(function() playBtn.setText("PUTAR") end)
    else
        pcall(function() 
            mediaPlayer.start() 
            isPlaying = true
            runOnUi(function() playBtn.setText("BERHENTI") end)
        end)
    end
    return true
end

function deleteOldAudioFile()
    if generatedAudioPath then
        pcall(function()
            local oldFile = File(generatedAudioPath)
            if oldFile.exists() then
                oldFile.delete()
            end
        end)
        generatedAudioPath = nil
    end
end

function writeWavHeader(outStream, totalAudioLen)
    local sampleRate = 24000
    local channels = 1
    local bitsPerSample = 16
    local byteRate = sampleRate * channels * (bitsPerSample / 8)
    local blockAlign = channels * (bitsPerSample / 8)
    
    local totalDataLen = totalAudioLen
    local totalSize = totalDataLen + 36
    
    local function getBytes(val)
        return {
            val & 0xff, (val >> 8) & 0xff, (val >> 16) & 0xff, (val >> 24) & 0xff
        }
    end
    
    local totalSizeB = getBytes(totalSize)
    local sampleRateB = getBytes(sampleRate)
    local byteRateB = getBytes(byteRate)
    local dataLenB = getBytes(totalDataLen)
    
    local header = {
        0x52, 0x49, 0x46, 0x46,
        totalSizeB[1], totalSizeB[2], totalSizeB[3], totalSizeB[4],
        0x57, 0x41, 0x56, 0x45,
        0x66, 0x6d, 0x74, 0x20,
        0x10, 0x00, 0x00, 0x00,
        0x01, 0x00,
        channels & 0xff, (channels >> 8) & 0xff,
        sampleRateB[1], sampleRateB[2], sampleRateB[3], sampleRateB[4],
        byteRateB[1], byteRateB[2], byteRateB[3], byteRateB[4],
        blockAlign & 0xff, (blockAlign >> 8) & 0xff,
        bitsPerSample & 0xff, (bitsPerSample >> 8) & 0xff,
        0x64, 0x61, 0x74, 0x61,
        dataLenB[1], dataLenB[2], dataLenB[3], dataLenB[4]
    }
    
    for i = 1, #header do
        outStream.write(header[i])
    end
end

function splitTextIntoChunks(text)
    local chunks = {}
    local len = #text
    for i = 1, len, CHUNK_SIZE do
        local chunk = text:sub(i, math.min(i + CHUNK_SIZE - 1, len))
        table.insert(chunks, chunk)
    end
    return chunks
end

function generateSimpleAudio(text, voice, apikey, model, generateBtn, playBtn, resultLayout, statusText)
    if activeHttpRequest ~= nil then
        pcall(function() if activeHttpRequest.cancel then activeHttpRequest.cancel() end end)
        activeHttpRequest = nil
    end
    
    retryCount = 0
    local apiUrl = "https://generativelanguage.googleapis.com/v1beta/models/" .. model .. ":generateContent?key=" .. apikey
    
    local requestBody = {
        contents = { { parts = { { text = text } } } },
        generationConfig = {
            responseModalities = {"AUDIO"},
            speechConfig = { voiceConfig = { prebuiltVoiceConfig = { voiceName = voice } } }
        }
    }
    
    local headers = HashMap()
    headers.put("Content-Type", "application/json")
    
    local function makeRequest()
        activeHttpRequest = Http.post(apiUrl, cjson.encode(requestBody), headers, function(code, content)
            activeHttpRequest = nil
            if code == 200 then
                local ok, data = pcall(cjson.decode, content)
                if ok and data.candidates and #data.candidates > 0 then
                    local candidate = data.candidates[1]
                    local base64Audio = nil
                    if candidate.content and candidate.content.parts then
                        for i = 1, #candidate.content.parts do
                            if candidate.content.parts[i].inlineData then
                                base64Audio = candidate.content.parts[i].inlineData.data
                                break
                            end
                        end
                    end
                    if base64Audio then
                        local audioBytes = Base64.decode(base64Audio, Base64.NO_WRAP)
                        local tempPath = context.getCacheDir().getPath() .. "/tts_" .. os.time() .. ".wav"
                        local file = File(tempPath)
                        local fos = FileOutputStream(file)
                        writeWavHeader(fos, #audioBytes)
                        fos.write(audioBytes)
                        fos.close()
                        generatedAudioPath = tempPath
                        
                        runOnUi(function()
                            resultLayout.setVisibility(View.VISIBLE)
                            initMediaPlayer(playBtn)
                            mediaPlayer.setDataSource(generatedAudioPath)
                            mediaPlayer.prepare()
                            playBtn.setEnabled(true)
                            playBtn.setText("PUTAR")
                            generateBtn.setEnabled(true)
                            generateBtn.setText("GENERATE VOICE")
                            statusText.setVisibility(View.VISIBLE)
                            statusText.setText("Berhasil")
                            statusText.setTextColor(0xFF4CAF50)
                        end)
                        return
                    end
                end
                runOnUi(function()
                    generateBtn.setEnabled(true)
                    generateBtn.setText("GENERATE VOICE")
                    statusText.setVisibility(View.VISIBLE)
                    statusText.setText("Error: Gagal memproses data audio")
                    statusText.setTextColor(0xFFD32F2F)
                end)
            elseif code == 429 then
                retryCount = retryCount + 1
                if retryCount <= MAX_RETRY then
                    runOnUi(function()
                        statusText.setVisibility(View.VISIBLE)
                        statusText.setText("Error: Limit API! Mengulang " .. retryCount .. "/" .. MAX_RETRY .. "...")
                        statusText.setTextColor(0xFFFF9800)
                    end)
                    delay(5000, function() makeRequest() end)
                else
                    runOnUi(function()
                        generateBtn.setEnabled(true)
                        generateBtn.setText("GENERATE VOICE")
                        statusText.setVisibility(View.VISIBLE)
                        statusText.setText("Error: Terlalu banyak permintaan (Limit API).")
                        statusText.setTextColor(0xFFD32F2F)
                    end)
                end
            elseif code == 403 then
                runOnUi(function()
                    generateBtn.setEnabled(true)
                    generateBtn.setText("GENERATE VOICE")
                    statusText.setVisibility(View.VISIBLE)
                    statusText.setText("Error: Kunci API tidak valid!")
                    statusText.setTextColor(0xFFD32F2F)
                end)
            else
                runOnUi(function()
                    generateBtn.setEnabled(true)
                    generateBtn.setText("GENERATE VOICE")
                    statusText.setVisibility(View.VISIBLE)
                    statusText.setText("Error HTTP: " .. code)
                    statusText.setTextColor(0xFFD32F2F)
                end)
            end
        end)
    end
    
    makeRequest()
end

function generateLongAudio(text, voice, apikey, model, generateBtn, playBtn, resultLayout, statusText)
    if activeHttpRequest ~= nil then
        pcall(function() if activeHttpRequest.cancel then activeHttpRequest.cancel() end end)
        activeHttpRequest = nil
    end
    
    local chunks = splitTextIntoChunks(text)
    local totalChunks = #chunks
    local allAudioData = {}
    local completedChunks = 0
    local hasError = false
    
    local function processChunk(index)
        if hasError then
            runOnUi(function()
                generateBtn.setEnabled(true)
                generateBtn.setText("GENERATE VOICE")
            end)
            return
        end
        if index > totalChunks then
            if #allAudioData == 0 then
                runOnUi(function()
                    generateBtn.setEnabled(true)
                    generateBtn.setText("GENERATE VOICE")
                    statusText.setVisibility(View.VISIBLE)
                    statusText.setText("Error: Tidak ada audio yang dihasilkan")
                    statusText.setTextColor(0xFFD32F2F)
                end)
                return
            end
            local totalLen = 0
            for i = 1, #allAudioData do totalLen = totalLen + #allAudioData[i] end
            
            deleteOldAudioFile()
            local tempPath = context.getCacheDir().getPath() .. "/tts_" .. os.time() .. ".wav"
            local file = File(tempPath)
            local fos = FileOutputStream(file)
            writeWavHeader(fos, totalLen)
            
            for i = 1, #allAudioData do fos.write(allAudioData[i]) end
            fos.close()
            generatedAudioPath = tempPath
            
            runOnUi(function()
                resultLayout.setVisibility(View.VISIBLE)
                initMediaPlayer(playBtn)
                mediaPlayer.setDataSource(generatedAudioPath)
                mediaPlayer.prepare()
                playBtn.setEnabled(true)
                playBtn.setText("PUTAR")
                generateBtn.setEnabled(true)
                generateBtn.setText("GENERATE VOICE")
                statusText.setVisibility(View.VISIBLE)
                statusText.setText("Berhasil (Dihasilkan dari " .. totalChunks .. " bagian teks)")
                statusText.setTextColor(0xFF4CAF50)
            end)
            return
        end
        
        local apiUrl = "https://generativelanguage.googleapis.com/v1beta/models/" .. model .. ":generateContent?key=" .. apikey
        local requestBody = {
            contents = { { parts = { { text = chunks[index] } } } },
            generationConfig = {
                responseModalities = {"AUDIO"},
                speechConfig = { voiceConfig = { prebuiltVoiceConfig = { voiceName = voice } } }
            }
        }
        local headers = HashMap()
        headers.put("Content-Type", "application/json")
        
        activeHttpRequest = Http.post(apiUrl, cjson.encode(requestBody), headers, function(code, content)
            activeHttpRequest = nil
            if code == 200 then
                local ok, data = pcall(cjson.decode, content)
                if ok and data.candidates and #data.candidates > 0 then
                    local candidate = data.candidates[1]
                    local base64Audio = nil
                    if candidate.content and candidate.content.parts then
                        for i = 1, #candidate.content.parts do
                            if candidate.content.parts[i].inlineData then
                                base64Audio = candidate.content.parts[i].inlineData.data
                                break
                            end
                        end
                    end
                    if base64Audio then
                        table.insert(allAudioData, Base64.decode(base64Audio, Base64.NO_WRAP))
                        completedChunks = completedChunks + 1
                        runOnUi(function()
                            statusText.setVisibility(View.VISIBLE)
                            statusText.setText("Memproses bagian " .. index .. "/" .. totalChunks .. "...")
                            statusText.setTextColor(0xFFFF9800)
                        end)
                        delay(1000, function() processChunk(index + 1) end)
                    else
                        hasError = true
                        runOnUi(function()
                            generateBtn.setEnabled(true)
                            generateBtn.setText("GENERATE VOICE")
                            statusText.setVisibility(View.VISIBLE)
                            statusText.setText("Error: Gagal memproses bagian " .. index)
                            statusText.setTextColor(0xFFD32F2F)
                        end)
                    end
                else
                    hasError = true
                    runOnUi(function()
                        generateBtn.setEnabled(true)
                        generateBtn.setText("GENERATE VOICE")
                        statusText.setVisibility(View.VISIBLE)
                        statusText.setText("Error parsing respons API pada bagian " .. index)
                        statusText.setTextColor(0xFFD32F2F)
                    end)
                end
            elseif code == 429 then
                runOnUi(function()
                    statusText.setVisibility(View.VISIBLE)
                    statusText.setText("Limit API! Menunggu 5 detik sebelum melanjutkan...")
                    statusText.setTextColor(0xFFFF9800)
                end)
                delay(5000, function() processChunk(index) end)
            else
                hasError = true
                runOnUi(function()
                    generateBtn.setEnabled(true)
                    generateBtn.setText("GENERATE VOICE")
                    statusText.setVisibility(View.VISIBLE)
                    statusText.setText("Error HTTP (" .. code .. ") pada bagian " .. index)
                    statusText.setTextColor(0xFFD32F2F)
                end)
            end
        end)
    end
    processChunk(1)
end

function downloadAudioToInternalStorage()
    if not generatedAudioPath then
        showToast("Buat audio terlebih dahulu!")
        return false
    end
    local sourceFile = File(generatedAudioPath)
    if not sourceFile.exists() then
        showToast("File audio tidak ditemukan")
        return false
    end
    
    local namaFinal = userFileName
    if namaFinal == nil or namaFinal == "" then 
        namaFinal = "Audio_TTS_" .. os.time() 
    end
    local fileName = namaFinal .. "." .. string.lower(selectedFormat)
    
    local downloadDir = File(Environment.getExternalStorageDirectory(), "Gemini TTS Generator")
    if not downloadDir.exists() then
        downloadDir.mkdirs()
    end
    
    local destFile = File(downloadDir, fileName)
    local success = false
    
    pcall(function()
        local input = FileInputStream(sourceFile)
        local output = FileOutputStream(destFile)
        local buffer = byte[8192]
        local len
        while true do
            len = input.read(buffer)
            if len == -1 then break end
            output.write(buffer, 0, len)
        end
        output.close()
        input.close()
        success = true
    end)
    
    if success then
        showToast("Berhasil disimpan di folder: Gemini TTS Generator")
        local intent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
        intent.setData(Uri.fromFile(destFile))
        context.sendBroadcast(intent)
        return true
    else
        showToast("Error: Download gagal")
        return false
    end
end

-- ==================== VOICE LIBRARY MENUS ====================

function showVoiceListMenu(btnUpdate, parentDlgSelector, parentDlgLib, langFilt, genFilt, fetchedLibraryData)
    local rawDisplayList = {}
    local actualNamesList = {}
    
    -- Memproses data yang di-fetch secara live dari internet
    for i, v in ipairs(fetchedLibraryData) do
        local voiceLang = v.lang or "Tidak Diketahui"
        local voiceGender = v.gender or "Netral"
        
        local langMatch = (langFilt == "Semua Bahasa" or voiceLang == langFilt)
        local genMatch = (genFilt == "Semua Jenis Kelamin" or voiceGender == genFilt)
        
        if langMatch and genMatch then
            table.insert(rawDisplayList, v.name .. " (" .. voiceLang .. ", " .. voiceGender .. ")")
            table.insert(actualNamesList, v.name)
        end
    end
    
    if #rawDisplayList == 0 then
        showToast("Tidak ada suara buatan komunitas yang cocok dengan filter.")
        return
    end

    local currentDisplay = {}
    local currentNames = {}
    for i, v in ipairs(rawDisplayList) do table.insert(currentDisplay, v) end
    for i, v in ipairs(actualNamesList) do table.insert(currentNames, v) end

    local views = {}
    local layout = {
        LinearLayout,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "fill",
        backgroundColor = "#FFFFFF",
        {
            TextView,
            text = "Daftar suara",
            textSize = 18,
            textColor = "#2196F3",
            gravity = "center",
            padding = "15dp",
            typeface = Typeface.DEFAULT_BOLD
        },
        {
            EditText,
            id = "searchBox",
            hint = "Cari suara...",
            layout_width = "fill",
            layout_height = "wrap",
            padding = "15dp",
            backgroundColor = "#F5F5F5",
            textColor = "#333333"
        },
        {
            ListView,
            id = "voiceList",
            layout_width = "fill",
            layout_weight = "1"
        },
        {
            Button,
            id = "btnKembali",
            text = "Kembali",
            layout_width = "fill",
            backgroundColor = "#9E9E9E",
            textColor = "#FFFFFF",
            padding = "15dp"
        }
    }
    
    local dlg = LuaDialog(context)
    dlg.setView(loadlayout(layout, views))
    
    local adapter = ArrayAdapter(context, android.R.layout.simple_list_item_1, String(currentDisplay))
    views.voiceList.setAdapter(adapter)
    
    views.searchBox.addTextChangedListener({
        onTextChanged = function(text)
            currentDisplay = {}
            currentNames = {}
            local q = tostring(text):lower()
            for i, v in ipairs(rawDisplayList) do
                if v:lower():find(q) then
                    table.insert(currentDisplay, v)
                    table.insert(currentNames, actualNamesList[i])
                end
            end
            adapter = ArrayAdapter(context, android.R.layout.simple_list_item_1, String(currentDisplay))
            views.voiceList.setAdapter(adapter)
        end
    })
    
    views.voiceList.onItemClick = function(parent, view, position, id)
        selectedVoice = currentNames[position + 1]
        btnUpdate.setText(selectedVoice)
        saveSettings()
        showToast("Suara " .. selectedVoice .. " berhasil digunakan!")
        dlg.dismiss()
        if parentDlgLib then parentDlgLib.dismiss() end
        if parentDlgSelector then parentDlgSelector.dismiss() end
    end
    
    views.btnKembali.onClick = function()
        dlg.dismiss()
    end
    
    dlg.show()
end

function showLanguageMenu(btnRef, callback)
    local langs = {"Semua Bahasa", "Indonesia", "Inggris", "Jepang", "Korea", "Spanyol", "Prancis", "Jerman", "Arab", "Rusia"}
    local views = {}
    local layout = {
        LinearLayout,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "fill",
        backgroundColor = "#FFFFFF",
        {
            ListView,
            id = "langList",
            layout_width = "fill",
            layout_weight = "1"
        },
        {
            Button,
            id = "btnKembali",
            text = "Kembali",
            layout_width = "fill",
            backgroundColor = "#9E9E9E",
            textColor = "#FFFFFF",
            padding = "15dp"
        }
    }
    local dlg = LuaDialog(context)
    dlg.setTitle("Pilih Bahasa")
    dlg.setView(loadlayout(layout, views))
    
    local adapter = ArrayAdapter(context, android.R.layout.simple_list_item_1, String(langs))
    views.langList.setAdapter(adapter)
    
    views.langList.onItemClick = function(parent, view, position, id)
        local sel = langs[position + 1]
        btnRef.setText("Bahasa: " .. sel)
        callback(sel)
        dlg.dismiss()
    end
    
    views.btnKembali.onClick = function()
        dlg.dismiss()
    end
    
    dlg.show()
end

function showGenderMenu(btnRef, callback)
    local genders = {"Semua Jenis Kelamin", "Pria", "Wanita", "Netral"}
    local views = {}
    local layout = {
        LinearLayout,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "fill",
        backgroundColor = "#FFFFFF",
        {
            ListView,
            id = "genderList",
            layout_width = "fill",
            layout_weight = "1"
        },
        {
            Button,
            id = "btnBatal",
            text = "Batal",
            layout_width = "fill",
            backgroundColor = "#9E9E9E",
            textColor = "#FFFFFF",
            padding = "15dp"
        }
    }
    local dlg = LuaDialog(context)
    dlg.setTitle("Pilih Jenis Kelamin")
    dlg.setView(loadlayout(layout, views))
    
    local adapter = ArrayAdapter(context, android.R.layout.simple_list_item_1, String(genders))
    views.genderList.setAdapter(adapter)
    
    views.genderList.onItemClick = function(parent, view, position, id)
        local sel = genders[position + 1]
        btnRef.setText("Jenis Kelamin: " .. sel)
        callback(sel)
        dlg.dismiss()
    end
    
    views.btnBatal.onClick = function()
        dlg.dismiss()
    end
    
    dlg.show()
end

function showVoiceLibrary(btnUpdate, parentDlgSelector)
    local libSelectedLang = "Semua Bahasa"
    local libSelectedGender = "Semua Jenis Kelamin"

    local views = {}
    local layout = {
        LinearLayout,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "fill",
        backgroundColor = "#FFFFFF",
        padding = "15dp",
        {
            Button,
            id = "btnBahasa",
            text = "Bahasa: Semua Bahasa",
            layout_width = "fill",
            backgroundColor = "#E0E0E0",
            textColor = "#000000",
            padding = "15dp",
            layout_marginBottom = "15dp"
        },
        {
            Button,
            id = "btnGender",
            text = "Jenis Kelamin: Semua Jenis Kelamin",
            layout_width = "fill",
            backgroundColor = "#E0E0E0",
            textColor = "#000000",
            padding = "15dp",
            layout_marginBottom = "25dp"
        },
        {
            Button,
            id = "btnDaftarSuara",
            text = "Daftar Suara",
            layout_width = "fill",
            backgroundColor = "#4CAF50",
            textColor = "#FFFFFF",
            padding = "15dp",
            layout_marginBottom = "10dp"
        },
        {
            Button,
            id = "btnKembali",
            text = "Kembali",
            layout_width = "fill",
            backgroundColor = "#9E9E9E",
            textColor = "#FFFFFF",
            padding = "15dp"
        }
    }
    
    local dlg = LuaDialog(context)
    dlg.setTitle("Voice Library")
    dlg.setView(loadlayout(layout, views))

    views.btnBahasa.onClick = function()
        showLanguageMenu(views.btnBahasa, function(sel) libSelectedLang = sel end)
    end

    views.btnGender.onClick = function()
        showGenderMenu(views.btnGender, function(sel) libSelectedGender = sel end)
    end

    views.btnDaftarSuara.onClick = function()
        if googleApiKey == nil or googleApiKey == "" then
            showToast("Error: Kunci API belum diatur! Silakan atur terlebih dahulu.")
            return
        end
        
        -- Proses Fetching / Mengambil data JSON secara Live (Bukan Simulasi)
        views.btnDaftarSuara.setText("Mengambil Data dari Server...")
        views.btnDaftarSuara.setEnabled(false)
        
        Http.get(VOICE_LIBRARY_URL, function(code, content)
            runOnUi(function()
                views.btnDaftarSuara.setText("Daftar Suara")
                views.btnDaftarSuara.setEnabled(true)
                
                if code == 200 then
                    local ok, data = pcall(cjson.decode, content)
                    if ok and type(data) == "table" then
                        showVoiceListMenu(btnUpdate, parentDlgSelector, dlg, libSelectedLang, libSelectedGender, data)
                    else
                        showToast("Error: Gagal memproses data Library. Format JSON tidak valid.")
                    end
                else
                    showToast("Error: Gagal terhubung ke Database Voice Library. (Error Code: " .. tostring(code) .. ")")
                end
            end)
        end)
    end

    views.btnKembali.onClick = function()
        dlg.dismiss()
    end

    dlg.show()
end

-- ==============================================================

function showVoiceSelector(btnUpdate)
    local filterVoices = {}
    for i, v in ipairs(VOICE_LIST) do table.insert(filterVoices, v) end
    
    local views = {}
    local layout = {
        LinearLayout,
        orientation = "vertical",
        layout_width = "fill",
        layout_height = "fill",
        backgroundColor = "#FFFFFF",
        {
            EditText,
            id = "searchBox",
            hint = "Cari suara...",
            layout_width = "fill",
            layout_height = "wrap",
            padding = "15dp",
            backgroundColor = "#F5F5F5",
            textColor = "#333333"
        },
        {
            Button,
            id = "btnVoiceLibrary",
            text = "Voice Library",
            layout_width = "fill",
            backgroundColor = "#2196F3",
            textColor = "#FFFFFF",
            padding = "15dp",
            layout_marginBottom = "5dp"
        },
        {
            ListView,
            id = "voiceList",
            layout_width = "fill",
            layout_weight = "1"
        },
        {
            Button,
            id = "btnKembali",
            text = "Kembali",
            layout_width = "fill",
            backgroundColor = "#9E9E9E",
            textColor = "#FFFFFF",
            padding = "15dp"
        }
    }
    
    local dlg = LuaDialog(context)
    dlg.setTitle("Pilih Suara")
    dlg.setView(loadlayout(layout, views))
    
    local adapter = ArrayAdapter(context, android.R.layout.simple_list_item_1, String(filterVoices))
    views.voiceList.setAdapter(adapter)
    
    views.searchBox.addTextChangedListener({
        onTextChanged = function(text)
            filterVoices = {}
            local q = tostring(text):lower()
            for i, v in ipairs(VOICE_LIST) do
                if v:lower():find(q) then
                    table.insert(filterVoices, v)
                end
            end
            adapter = ArrayAdapter(context, android.R.layout.simple_list_item_1, String(filterVoices))
            views.voiceList.setAdapter(adapter)
        end
    })
    
    views.btnVoiceLibrary.onClick = function()
        showVoiceLibrary(btnUpdate, dlg)
    end
    
    views.voiceList.onItemClick = function(parent, view, position, id)
        selectedVoice = filterVoices[position + 1]
        btnUpdate.setText(selectedVoice)
        saveSettings()
        dlg.dismiss()
    end
    
    views.btnKembali.onClick = function()
        dlg.dismiss()
    end
    
    dlg.show()
end

function showApiSettings()
    local views = {}
    local layout = {
        LinearLayout,
        orientation = "vertical",
        padding = "24dp",
        layout_width = "fill",
        layout_height = "wrap",
        {
            TextView,
            text = "PENGATURAN API",
            textSize = 18,
            textColor = "#2196F3",
            gravity = "center",
            paddingBottom = "20dp",
            typeface = Typeface.DEFAULT_BOLD
        },
        {
            TextView,
            text = "Masukkan kunci API:",
            textSize = 14,
            textColor = "#333333",
            paddingBottom = "8dp"
        },
        {
            EditText,
            id = "apiInput",
            hint = "Kunci API Gemini",
            layout_width = "fill",
            layout_height = "wrap",
            backgroundColor = "#F5F5F5",
            padding = "12dp"
        },
        {
            LinearLayout,
            orientation = "horizontal",
            layout_width = "fill",
            layout_height = "wrap",
            layout_marginTop = "15dp",
            {
                Button,
                id = "testBtn",
                text = "TES VALIDASI",
                layout_width = "0dp",
                layout_weight = "1",
                backgroundColor = "#FF9800",
                textColor = "#FFFFFF",
                padding = "12dp",
                layout_marginRight = "5dp"
            },
            {
                Button,
                id = "saveBtn",
                text = "SIMPAN",
                layout_width = "0dp",
                layout_weight = "1",
                backgroundColor = "#4CAF50",
                textColor = "#FFFFFF",
                padding = "12dp",
                layout_marginLeft = "5dp"
            },
            {
                Button,
                id = "closeBtn",
                text = "BATAL",
                layout_width = "0dp",
                layout_weight = "1",
                backgroundColor = "#9E9E9E",
                textColor = "#FFFFFF",
                padding = "12dp",
                layout_marginLeft = "5dp"
            }
        }
    }
    
    local dlg = LuaDialog(context)
    dlg.setTitle("Pengaturan API")
    dlg.setView(loadlayout(layout, views))
    dlg.setCancelable(true)
    
    views.apiInput.setText(googleApiKey)
    
    views.testBtn.onClick = function()
        local key = views.apiInput.getText().toString()
        if key == "" then
            showToast("Masukkan kunci API terlebih dahulu")
            return
        end
        views.testBtn.setText("Menguji...")
        views.testBtn.setEnabled(false)
        local testUrl = "https://generativelanguage.googleapis.com/v1beta/models?key=" .. key
        Http.get(testUrl, nil, function(code, content)
            runOnUi(function()
                views.testBtn.setText("TES VALIDASI")
                views.testBtn.setEnabled(true)
                if code == 200 then
                    showToast("API Key Valid/Berhasil!")
                else
                    showToast("API Key Salah/Error: " .. code)
                end
            end)
        end)
    end
    
    views.saveBtn.onClick = function()
        local apikey = views.apiInput.getText().toString()
        if apikey == "" then
            showToast("Kunci API tidak boleh kosong")
            return
        end
        googleApiKey = apikey
        saveSettings()
        showToast("Tersimpan!")
        dlg.dismiss()
    end
    
    views.closeBtn.onClick = function()
        dlg.dismiss()
    end
    
    dlg.show()
end

function showMain()
    loadSettings()
    initMediaPlayer(nil)
    hasGenerated = false
    
    local views = {}
    local scrollLayout = {
        ScrollView,
        layout_width = "fill",
        layout_height = "fill",
        {
            LinearLayout,
            orientation = "vertical",
            padding = "30dp",
            layout_width = "fill",
            layout_height = "wrap",
            {
                TextView,
                text = "Gemini TTS generator",
                textSize = 22,
                textColor = "#2E7D32",
                gravity = "center",
                paddingBottom = "25dp",
                typeface = Typeface.DEFAULT_BOLD
            },
            {
                TextView,
                text = "Pilih suara",
                textSize = 14,
                textColor = "#333333",
                paddingBottom = "5dp"
            },
            {
                Button,
                id = "voiceBtn",
                text = selectedVoice,
                layout_width = "fill",
                layout_height = "wrap",
                backgroundColor = "#E0E0E0",
                textColor = "#000000",
                padding = "15dp",
                layout_marginBottom = "15dp"
            },
            {
                TextView,
                text = "Pilih model",
                textSize = 14,
                textColor = "#333333",
                paddingBottom = "5dp"
            },
            {
                Spinner,
                id = "modelSpin",
                layout_width = "fill",
                layout_height = "wrap",
                backgroundColor = "#F5F5F5",
                layout_marginBottom = "15dp"
            },
            {
                EditText,
                id = "textInput",
                hint = "Masukkan teks...",
                layout_width = "fill",
                layout_height = "150dp",
                backgroundColor = "#F5F5F5",
                padding = "15dp",
                gravity = Gravity.TOP,
                textSize = 14,
                layout_marginBottom = "10dp"
            },
            {
                TextView,
                text = "Nama file opsional",
                textSize = 14,
                textColor = "#333333",
                paddingBottom = "5dp"
            },
            {
                EditText,
                id = "fileNameInput",
                layout_width = "fill",
                layout_height = "wrap",
                backgroundColor = "#F5F5F5",
                padding = "12dp",
                layout_marginBottom = "15dp"
            },
            {
                TextView,
                text = "Pilih format",
                textSize = 14,
                textColor = "#333333",
                paddingBottom = "5dp"
            },
            {
                Spinner,
                id = "formatSpin",
                layout_width = "fill",
                layout_height = "wrap",
                backgroundColor = "#F5F5F5",
                layout_marginBottom = "20dp"
            },
            {
                Button,
                id = "generateBtn",
                text = "GENERATE VOICE",
                layout_width = "fill",
                layout_height = "wrap",
                backgroundColor = "#2196F3",
                textColor = "#FFFFFF",
                padding = "16dp",
                textSize = 16,
                layout_marginBottom = "10dp"
            },
            {
                TextView,
                id = "statusText",
                text = "",
                textSize = 14,
                gravity = "center",
                layout_marginBottom = "10dp",
                visibility = View.GONE
            },
            {
                LinearLayout,
                id = "resultLayout",
                orientation = "horizontal",
                layout_width = "fill",
                layout_height = "wrap",
                visibility = View.GONE,
                layout_marginBottom = "15dp",
                {
                    Button,
                    id = "playBtn",
                    text = "PUTAR",
                    layout_width = "0dp",
                    layout_weight = "1",
                    backgroundColor = "#4CAF50",
                    textColor = "#FFFFFF",
                    padding = "12dp",
                    layout_marginRight = "5dp"
                },
                {
                    Button,
                    id = "downloadBtn",
                    text = "DOWNLOAD",
                    layout_width = "0dp",
                    layout_weight = "1",
                    backgroundColor = "#FF9800",
                    textColor = "#FFFFFF",
                    padding = "12dp",
                    layout_marginLeft = "5dp"
                }
            },
            {
                LinearLayout,
                orientation = "horizontal",
                layout_width = "fill",
                layout_height = "wrap",
                {
                    Button,
                    id = "apiBtn",
                    text = "Pengaturan API",
                    layout_width = "0dp",
                    layout_weight = "1",
                    backgroundColor = "#9C27B0",
                    textColor = "#FFFFFF",
                    padding = "12dp",
                    layout_marginRight = "5dp"
                },
                {
                    Button,
                    id = "exitBtn",
                    text = "Keluar",
                    layout_width = "0dp",
                    layout_weight = "1",
                    backgroundColor = "#D32F2F",
                    textColor = "#FFFFFF",
                    padding = "12dp",
                    layout_marginLeft = "5dp"
                }
            }
        }
    }
    
    local dlg = LuaDialog(context)
    dlg.setCancelable(false)
    dlg.setView(loadlayout(scrollLayout, views))
    mainDialog = dlg
    
    local modelAdapter = ArrayAdapter(context, android.R.layout.simple_spinner_item, String(MODELS))
    modelAdapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
    views.modelSpin.setAdapter(modelAdapter)
    for i, v in ipairs(MODELS) do
        if v == selectedModel then views.modelSpin.setSelection(i - 1); break end
    end
    views.modelSpin.onItemSelectedListener = {
        onItemSelected = function(p, v, pos)
            selectedModel = MODELS[pos + 1]
            saveSettings()
        end
    }
    
    local formatAdapter = ArrayAdapter(context, android.R.layout.simple_spinner_item, String(FORMATS))
    formatAdapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
    views.formatSpin.setAdapter(formatAdapter)
    for i, v in ipairs(FORMATS) do
        if v == selectedFormat then views.formatSpin.setSelection(i - 1); break end
    end
    views.formatSpin.onItemSelectedListener = {
        onItemSelected = function(p, v, pos)
            selectedFormat = FORMATS[pos + 1]
            saveSettings()
        end
    }
    
    views.textInput.setText("")
    views.fileNameInput.setText(userFileName)
    
    views.textInput.addTextChangedListener({
        afterTextChanged = function(editable) userText = editable.toString() end
    })
    
    views.fileNameInput.addTextChangedListener({
        afterTextChanged = function(editable)
            userFileName = editable.toString()
            saveSettings()
        end
    })
    
    views.voiceBtn.onClick = function()
        showVoiceSelector(views.voiceBtn)
    end
    
    views.playBtn.onClick = function()
        if not generatedAudioPath then
            showToast("Buat audio terlebih dahulu")
            return
        end
        if mediaPlayer == nil then
            initMediaPlayer(views.playBtn)
            pcall(function()
                mediaPlayer.setDataSource(generatedAudioPath)
                mediaPlayer.prepare()
            end)
        end
        togglePlayPause(views.playBtn)
    end
    
    views.downloadBtn.onClick = function()
        downloadAudioToInternalStorage()
    end
    
    views.generateBtn.onClick = function()
        local currentText = views.textInput.getText().toString()
        if currentText == "" then
            showToast("Teks belum dimasukkan!")
            return
        end
        
        if googleApiKey == "" then
            showToast("Atur Kunci API terlebih dahulu!")
            showApiSettings()
            return
        end
        
        userText = currentText
        
        if mediaPlayer ~= nil then
            if isPlaying then pcall(function() mediaPlayer.stop() end); isPlaying = false end
            pcall(function() mediaPlayer.release() end)
            mediaPlayer = nil
        end
        
        deleteOldAudioFile()
        
        views.playBtn.setEnabled(false)
        views.playBtn.setText("PUTAR")
        views.resultLayout.setVisibility(View.GONE)
        
        views.statusText.setVisibility(View.GONE)
        views.statusText.setText("")
        
        isPlaying = false
        hasGenerated = false
        
        views.generateBtn.setEnabled(false)
        views.generateBtn.setText("MEMPROSES...")
        
        local textLength = #userText
        
        if textLength <= CHUNK_SIZE then
            generateSimpleAudio(userText, selectedVoice, googleApiKey, selectedModel, views.generateBtn, views.playBtn, views.resultLayout, views.statusText)
        else
            generateLongAudio(userText, selectedVoice, googleApiKey, selectedModel, views.generateBtn, views.playBtn, views.resultLayout, views.statusText)
        end
    end
    
    views.apiBtn.onClick = function()
        showApiSettings()
    end
    
    views.exitBtn.onClick = function()
        if activeHttpRequest ~= nil then
            pcall(function() if activeHttpRequest.cancel then activeHttpRequest.cancel() end end)
            activeHttpRequest = nil
        end
        if mediaPlayer ~= nil then
            pcall(function() mediaPlayer.release() end)
            mediaPlayer = nil
        end
        deleteOldAudioFile()
        dlg.dismiss()
    end
    
    dlg.show()
end

loadSettings()
if googleApiKey == "" then
    showToast("Silakan atur Kunci API Anda")
    showApiSettings()
else
    showMain()
end