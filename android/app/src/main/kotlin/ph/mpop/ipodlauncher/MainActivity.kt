package ph.mpop.ipodlauncher

import android.content.ContentUris
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.MediaStore
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private val CHANNEL = "ph.mpop.ipodlauncher/apps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledApps" -> {
                    try {
                        val apps = getInstalledApps()
                        result.success(apps)
                    } catch (e: Exception) {
                        result.error("APPS_ERROR", e.message, null)
                    }
                }
                "launchApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName.isNullOrBlank()) {
                        result.error("INVALID_ARG", "packageName is required", null)
                    } else {
                        val launched = launchApp(packageName)
                        result.success(launched)
                    }
                }
                "getAudioFiles" -> {
                    try {
                        val audio = getAudioFiles()
                        result.success(audio)
                    } catch (e: Exception) {
                        result.error("AUDIO_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getInstalledApps(): List<Map<String, String>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).addCategory(Intent.CATEGORY_LAUNCHER)
        val activities = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }

        val myPackage = applicationContext.packageName
        val apps = activities.mapNotNull { ri ->
            val appInfo = ri.activityInfo?.applicationInfo ?: return@mapNotNull null
            val pkg = appInfo.packageName ?: return@mapNotNull null
            val label = pm.getApplicationLabel(appInfo)?.toString() ?: pkg
            mapOf(
                "name" to label,
                "packageName" to pkg,
                "isSelf" to (pkg == myPackage).toString()
            )
        }

        return apps
            .distinctBy { it["packageName"] }
            .sortedBy { (it["name"] ?: "").lowercase() }
    }

    private fun launchApp(packageName: String): Boolean {
        return try {
            val intent = packageManager.getLaunchIntentForPackage(packageName)
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                true
            } else {
                false
            }
        } catch (e: Exception) {
            false
        }
    }

    private fun getAudioFiles(): List<Map<String, String>> {
        val results = mutableListOf<Map<String, String>>()
        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }

        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.DATA
        )

        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"
        val sortOrder = "${MediaStore.Audio.Media.TITLE} ASC"

        contentResolver.query(collection, projection, selection, null, sortOrder)?.use { cursor ->
            val idCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            val nameCol = cursor.getColumnIndex(MediaStore.Audio.Media.DISPLAY_NAME)
            val titleCol = cursor.getColumnIndex(MediaStore.Audio.Media.TITLE)
            val artistCol = cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST)
            val dataCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATA)

            while (cursor.moveToNext()) {
                val id = cursor.getLong(idCol)
                val displayName = if (nameCol >= 0) cursor.getString(nameCol) ?: "" else ""
                val title = if (titleCol >= 0) cursor.getString(titleCol) ?: "" else ""
                val artist = if (artistCol >= 0) cursor.getString(artistCol) ?: "" else ""
                val data = if (dataCol >= 0) cursor.getString(dataCol) ?: "" else ""
                val contentUri = ContentUris.withAppendedId(collection, id).toString()

                val resolvedTitle = when {
                    title.isNotBlank() && title != "<unknown>" -> title
                    displayName.isNotBlank() -> displayName.substringBeforeLast('.')
                    data.isNotBlank() -> data.substringAfterLast('/').substringBeforeLast('.')
                    else -> "Unknown"
                }
                val resolvedArtist = if (artist.isNotBlank() && artist != "<unknown>") artist else "Unknown Artist"
                val path = if (data.isNotBlank()) data else contentUri

                results.add(
                    mapOf(
                        "id" to id.toString(),
                        "title" to resolvedTitle,
                        "artist" to resolvedArtist,
                        "path" to path,
                        "uri" to contentUri,
                        "displayName" to displayName
                    )
                )
            }
        }
        return results
    }
}
