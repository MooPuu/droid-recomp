package com.droidrecomp.droid_recomp_app

import android.app.Activity
import android.app.ActivityManager
import android.app.PendingIntent
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.opengl.EGL14
import android.opengl.EGLConfig
import android.opengl.GLES20
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.zip.CRC32
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.droidrecomp/launcher"
    private val REQ_VERIFY_ROM = 9101
    private val REQ_CONVERT_N64 = 9102
    private var pendingRomResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAppInstalled" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        try {
                            packageManager.getPackageInfo(packageName, 0)
                            result.success(true)
                        } catch (e: PackageManager.NameNotFoundException) {
                            result.success(false)
                        }
                    } else {
                        result.error("INVALID_ARG", "Package name is null", null)
                    }
                }

                "getInstalledAppDetails" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        try {
                            val info = packageManager.getPackageInfo(packageName, 0)
                            val verCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode else info.versionCode.toLong()
                            val label = info.applicationInfo?.loadLabel(packageManager)?.toString() ?: packageName
                            result.success(mapOf(
                                "installed" to true,
                                "packageName" to packageName,
                                "versionName" to (info.versionName ?: "1.0"),
                                "versionCode" to verCode,
                                "label" to label
                            ))
                        } catch (e: Exception) {
                            result.success(mapOf("installed" to false))
                        }
                    } else {
                        result.error("INVALID_ARG", "Package name is null", null)
                    }
                }

                "launchApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        try {
                            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
                            if (launchIntent != null) {
                                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(launchIntent)
                                result.success(true)
                            } else {
                                val intent = Intent(Intent.ACTION_MAIN, null).apply {
                                    addCategory(Intent.CATEGORY_LAUNCHER)
                                    `package` = packageName
                                }
                                val resolves = packageManager.queryIntentActivities(intent, 0)
                                if (resolves.isNotEmpty()) {
                                    val actInfo = resolves[0].activityInfo
                                    val explicitIntent = Intent().apply {
                                        setClassName(actInfo.packageName, actInfo.name)
                                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    }
                                    startActivity(explicitIntent)
                                    result.success(true)
                                } else {
                                    result.success(false)
                                }
                            }
                        } catch (e: Exception) {
                            result.error("LAUNCH_ERROR", e.message, null)
                        }
                    } else {
                        result.error("INVALID_ARG", "Package name is null", null)
                    }
                }

                "getInstalledPackages" -> {
                    try {
                        val packages = packageManager.getInstalledApplications(PackageManager.GET_META_DATA)
                        result.success(packages.map { it.packageName })
                    } catch (e: Exception) {
                        result.success(emptyList<String>())
                    }
                }

                "getInstalledApps" -> {
                    try {
                        val intent = Intent(Intent.ACTION_MAIN, null).apply {
                            addCategory(Intent.CATEGORY_LAUNCHER)
                        }
                        val resolveInfos = packageManager.queryIntentActivities(intent, 0)
                        val appList = mutableListOf<Map<String, String>>()
                        val myPackage = applicationContext.packageName
                        val seen = mutableSetOf<String>()

                        for (info in resolveInfos) {
                            val pkg = info.activityInfo.packageName
                            if (pkg != myPackage && !seen.contains(pkg)) {
                                seen.add(pkg)
                                val label = info.loadLabel(packageManager).toString()
                                val verName = try { packageManager.getPackageInfo(pkg, 0).versionName ?: "" } catch (_: Exception) { "" }
                                appList.add(mapOf("packageName" to pkg, "label" to label, "versionName" to verName))
                            }
                        }

                        if (appList.isEmpty()) {
                            val installed = packageManager.getInstalledApplications(PackageManager.GET_META_DATA)
                            for (app in installed) {
                                val pkg = app.packageName
                                if (pkg != myPackage && !seen.contains(pkg)) {
                                    if (packageManager.getLaunchIntentForPackage(pkg) != null) {
                                        seen.add(pkg)
                                        val label = app.loadLabel(packageManager).toString()
                                        val verName = try { packageManager.getPackageInfo(pkg, 0).versionName ?: "" } catch (_: Exception) { "" }
                                        appList.add(mapOf("packageName" to pkg, "label" to label, "versionName" to verName))
                                    }
                                }
                            }
                        }

                        appList.sortBy { it["label"]?.lowercase() ?: "" }
                        result.success(appList)
                    } catch (e: Exception) {
                        result.success(emptyList<Map<String, String>>())
                    }
                }

                "getDeviceHardwareInfo" -> {
                    try {
                        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                        val memInfo = ActivityManager.MemoryInfo()
                        am.getMemoryInfo(memInfo)
                        val totalRamMb = (memInfo.totalMem / (1024 * 1024)).toInt()
                        val availRamMb = (memInfo.availMem / (1024 * 1024)).toInt()
                        val soc = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) Build.SOC_MODEL else Build.HARDWARE
                        val gpuPair = queryGlRenderer()
                        result.success(mapOf(
                            "manufacturer" to Build.MANUFACTURER,
                            "model" to Build.MODEL,
                            "soc" to soc,
                            "gpuRenderer" to gpuPair.first,
                            "gpuVendor" to gpuPair.second,
                            "totalRamMb" to totalRamMb,
                            "availRamMb" to availRamMb,
                            "sdkInt" to Build.VERSION.SDK_INT,
                            "androidRelease" to Build.VERSION.RELEASE,
                            "abis" to Build.SUPPORTED_ABIS.toList()
                        ))
                    } catch (e: Exception) {
                        result.error("HW_ERROR", e.message, null)
                    }
                }

                "getLiveTelemetry" -> {
                    try {
                        val battIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                        val level = battIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
                        val scale = battIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
                        val pct = if (level >= 0 && scale > 0) (level * 100) / scale else 100
                        val tempTenths = battIntent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 320) ?: 320
                        val tempC = tempTenths / 10.0
                        val status = battIntent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
                        val charging = status == BatteryManager.BATTERY_STATUS_CHARGING || status == BatteryManager.BATTERY_STATUS_FULL

                        @Suppress("DEPRECATION")
                        val refreshHz = (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) display?.refreshRate else windowManager.defaultDisplay.refreshRate) ?: 60f

                        val stat = StatFs(Environment.getDataDirectory().path)
                        val freeGb = (stat.availableBlocksLong * stat.blockSizeLong).toDouble() / (1024.0 * 1024.0 * 1024.0)
                        val totalGb = (stat.blockCountLong * stat.blockSizeLong).toDouble() / (1024.0 * 1024.0 * 1024.0)

                        result.success(mapOf(
                            "batteryPct" to pct,
                            "tempC" to tempC,
                            "charging" to charging,
                            "refreshHz" to refreshHz.toInt(),
                            "freeStorageGb" to freeGb,
                            "totalStorageGb" to totalGb
                        ))
                    } catch (e: Exception) {
                        result.error("TELEMETRY_ERR", e.message, null)
                    }
                }

                "pinGameShortcut" -> {
                    val gameId = call.argument<String>("gameId") ?: "game"
                    val gameName = call.argument<String>("gameName") ?: "DroidRecomp Game"
                    val targetPkg = call.argument<String>("packageName") ?: ""
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val sm = getSystemService(ShortcutManager::class.java)
                            if (sm != null && sm.isRequestPinShortcutSupported) {
                                val launchIntent = if (targetPkg.isNotEmpty() && packageManager.getLaunchIntentForPackage(targetPkg) != null) {
                                    packageManager.getLaunchIntentForPackage(targetPkg)!!.apply {
                                        action = Intent.ACTION_MAIN
                                    }
                                } else {
                                    Intent(Intent.ACTION_VIEW, Uri.parse("https://moopuu.github.io/droid-recomp/#game/$gameId")).apply {
                                        setPackage(applicationContext.packageName)
                                    }
                                }
                                val shortcut = ShortcutInfo.Builder(this, "dr_pin_$gameId")
                                    .setShortLabel(gameName.take(18))
                                    .setLongLabel(gameName)
                                    .setIcon(Icon.createWithResource(this, R.mipmap.ic_launcher))
                                    .setIntent(launchIntent)
                                    .build()
                                val pinnedCallback = PendingIntent.getBroadcast(
                                    this, 0, sm.createShortcutResultIntent(shortcut),
                                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                                )
                                sm.requestPinShortcut(shortcut, pinnedCallback.intentSender)
                                result.success(true)
                                return@setMethodCallHandler
                            }
                        }
                        result.success(false)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "canInstallPackages" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        result.success(packageManager.canRequestPackageInstalls())
                    } else {
                        result.success(true)
                    }
                }

                "requestInstallPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val intent = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES).apply {
                            data = Uri.parse("package:$packageName")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } else {
                        result.success(true)
                    }
                }

                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath == null) {
                        result.error("INVALID_ARG", "filePath is null", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val apkFile = File(filePath)
                        if (!apkFile.exists()) {
                            result.error("NOT_FOUND", "APK file does not exist", null)
                            return@setMethodCallHandler
                        }
                        val uri = FileProvider.getUriForFile(this, "${applicationContext.packageName}.fileprovider", apkFile)
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, "application/vnd.android.package-archive")
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("INSTALL_ERR", e.message, null)
                    }
                }

                "openAppDataFolder" -> {
                    val pkg = call.argument<String>("packageName") ?: ""
                    try {
                        val encodedPath = Uri.encode("primary:Android/data/$pkg/files")
                        val docUri = Uri.parse("content://com.android.externalstorage.documents/document/$encodedPath")
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(docUri, DocumentsContract.Document.MIME_TYPE_DIR)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        try {
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            val fallback = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                    putExtra(DocumentsContract.EXTRA_INITIAL_URI, docUri)
                                }
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(fallback)
                            result.success(true)
                        }
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                "pickAndVerifyRom" -> {
                    if (pendingRomResult != null) {
                        result.error("BUSY", "Another file operation is active", null)
                        return@setMethodCallHandler
                    }
                    pendingRomResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                    }
                    startActivityForResult(intent, REQ_VERIFY_ROM)
                }

                "pickAndConvertN64Rom" -> {
                    if (pendingRomResult != null) {
                        result.error("BUSY", "Another file operation is active", null)
                        return@setMethodCallHandler
                    }
                    pendingRomResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                    }
                    startActivityForResult(intent, REQ_CONVERT_N64)
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_VERIFY_ROM && requestCode != REQ_CONVERT_N64) return
        val cb = pendingRomResult
        pendingRomResult = null
        if (cb == null) return

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            cb.success(null)
            return
        }

        if (requestCode == REQ_VERIFY_ROM) {
            thread {
                try {
                    val fileName = queryDisplayName(uri) ?: "rom_file"
                    val sha1 = MessageDigest.getInstance("SHA-1")
                    val md5 = MessageDigest.getInstance("MD5")
                    val crc = CRC32()
                    var totalBytes = 0L
                    val header = ByteArray(4)
                    var headerRead = 0

                    contentResolver.openInputStream(uri)?.use { stream ->
                        val buf = ByteArray(65536)
                        var n: Int
                        while (stream.read(buf).also { n = it } > 0) {
                            if (headerRead < 4) {
                                val toCopy = minOf(4 - headerRead, n)
                                System.arraycopy(buf, 0, header, headerRead, toCopy)
                                headerRead += toCopy
                            }
                            sha1.update(buf, 0, n)
                            md5.update(buf, 0, n)
                            crc.update(buf, 0, n)
                            totalBytes += n
                        }
                    }

                    val shaHex = sha1.digest().joinToString("") { "%02x".format(it) }
                    val md5Hex = md5.digest().joinToString("") { "%02x".format(it) }
                    val crcHex = "%08x".format(crc.value)
                    val magicHex = if (headerRead == 4) header.joinToString("") { "%02x".format(it) } else ""

                    runOnUiThread {
                        cb.success(mapOf(
                            "fileName" to fileName,
                            "sizeBytes" to totalBytes,
                            "sha1" to shaHex,
                            "md5" to md5Hex,
                            "crc32" to crcHex,
                            "magic" to magicHex
                        ))
                    }
                } catch (e: Exception) {
                    runOnUiThread { cb.error("HASH_ERR", e.message, null) }
                }
            }
        } else if (requestCode == REQ_CONVERT_N64) {
            thread {
                try {
                    val origName = queryDisplayName(uri) ?: "game.rom"
                    val rawBytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                    if (rawBytes == null || rawBytes.size < 4) {
                        runOnUiThread { cb.error("INVALID_ROM", "ROM file is empty or too small", null) }
                        return@thread
                    }
                    val magic = rawBytes.sliceArray(0 until 4).joinToString("") { "%02x".format(it) }
                    val outBytes = ByteArray(rawBytes.size)

                    when (magic) {
                        "80371240" -> System.arraycopy(rawBytes, 0, outBytes, 0, rawBytes.size)
                        "37804012" -> {
                            var i = 0
                            while (i < rawBytes.size) {
                                outBytes[i] = if (i + 1 < rawBytes.size) rawBytes[i + 1] else 0
                                if (i + 1 < rawBytes.size) outBytes[i + 1] = rawBytes[i]
                                i += 2
                            }
                        }
                        "40123780" -> {
                            var i = 0
                            while (i < rawBytes.size) {
                                outBytes[i] = if (i + 3 < rawBytes.size) rawBytes[i + 3] else 0
                                if (i + 1 < rawBytes.size) outBytes[i + 1] = if (i + 2 < rawBytes.size) rawBytes[i + 2] else 0
                                if (i + 2 < rawBytes.size) outBytes[i + 2] = if (i + 1 < rawBytes.size) rawBytes[i + 1] else 0
                                if (i + 3 < rawBytes.size) outBytes[i + 3] = rawBytes[i]
                                i += 4
                            }
                        }
                        else -> {
                            runOnUiThread { cb.error("UNKNOWN_HEADER", "Unrecognized N64 header: $magic", null) }
                            return@thread
                        }
                    }

                    val shaHex = MessageDigest.getInstance("SHA-1").digest(outBytes).joinToString("") { "%02x".format(it) }
                    val baseName = origName.replace(Regex("\\.(v64|n64|z64|rom)$", RegexOption.IGNORE_CASE), "")
                    val outFileName = "$baseName.z64"
                    var savedLocation = ""

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        val values = ContentValues().apply {
                            put(MediaStore.Downloads.DISPLAY_NAME, outFileName)
                            put(MediaStore.Downloads.MIME_TYPE, "application/octet-stream")
                            put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                        }
                        val outUri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                        if (outUri != null) {
                            contentResolver.openOutputStream(outUri)?.use { it.write(outBytes) }
                            savedLocation = "Downloads/$outFileName"
                        }
                    }
                    if (savedLocation.isEmpty()) {
                        val dlDir = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir
                        val outFile = File(dlDir, outFileName)
                        outFile.writeBytes(outBytes)
                        savedLocation = outFile.absolutePath
                    }

                    runOnUiThread {
                        cb.success(mapOf(
                            "outName" to outFileName,
                            "savedLocation" to savedLocation,
                            "origMagic" to magic,
                            "sha1" to shaHex
                        ))
                    }
                } catch (e: Exception) {
                    runOnUiThread { cb.error("CONVERT_ERR", e.message, null) }
                }
            }
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        contentResolver.query(uri, arrayOf(android.provider.OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
            if (c.moveToFirst()) return c.getString(0)
        }
        return uri.lastPathSegment
    }

    private fun queryGlRenderer(): Pair<String, String> {
        var renderer = "Unknown GPU"
        var vendor = "Unknown"
        try {
            val dpy = EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY)
            val vers = IntArray(2)
            EGL14.eglInitialize(dpy, vers, 0, vers, 1)
            val cfgAttr = intArrayOf(
                EGL14.EGL_COLOR_BUFFER_TYPE, EGL14.EGL_RGB_BUFFER,
                EGL14.EGL_LEVEL, 0,
                EGL14.EGL_RENDERABLE_TYPE, EGL14.EGL_OPENGL_ES2_BIT,
                EGL14.EGL_SURFACE_TYPE, EGL14.EGL_PBUFFER_BIT,
                EGL14.EGL_NONE
            )
            val configs = arrayOfNulls<EGLConfig>(1)
            val numCfg = IntArray(1)
            EGL14.eglChooseConfig(dpy, cfgAttr, 0, configs, 0, 1, numCfg, 0)
            if (numCfg[0] > 0) {
                val surfAttr = intArrayOf(EGL14.EGL_WIDTH, 1, EGL14.EGL_HEIGHT, 1, EGL14.EGL_NONE)
                val surf = EGL14.eglCreatePbufferSurface(dpy, configs[0], surfAttr, 0)
                val ctxAttr = intArrayOf(EGL14.EGL_CONTEXT_CLIENT_VERSION, 2, EGL14.EGL_NONE)
                val ctx = EGL14.eglCreateContext(dpy, configs[0], EGL14.EGL_NO_CONTEXT, ctxAttr, 0)
                EGL14.eglMakeCurrent(dpy, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_CONTEXT)
                EGL14.eglMakeCurrent(dpy, surf, surf, ctx)
                renderer = GLES20.glGetString(GLES20.GL_RENDERER) ?: renderer
                vendor = GLES20.glGetString(GLES20.GL_VENDOR) ?: vendor
                EGL14.eglMakeCurrent(dpy, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_CONTEXT)
                EGL14.eglDestroySurface(dpy, surf)
                EGL14.eglDestroyContext(dpy, ctx)
            }
            EGL14.eglTerminate(dpy)
        } catch (_: Exception) {}
        return Pair(renderer, vendor)
    }
}
