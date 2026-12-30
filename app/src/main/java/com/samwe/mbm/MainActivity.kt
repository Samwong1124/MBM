package com.samwe.mbm

import android.app.Activity
import android.os.Bundle
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class MainActivity : Activity() {
    private val requestWorldFolder = 4101
    private var statusText: TextView? = null
    private var folderUri: Uri? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        folderUri = savedInstanceState?.getString("folder")?.let(Uri::parse)
        render()
    }

    private fun render() {
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(28, 32, 28, 28)
        }
        val scroll = ScrollView(this)
        scroll.addView(content)
        content.addView(TextView(this).apply {
            text = "MBM Manager"
            textSize = 28f
            gravity = Gravity.CENTER_VERTICAL
        })
        content.addView(TextView(this).apply {
            text = "Minecraft Bedrock Manager · v1.0 starter"
            textSize = 14f
            setPadding(0, 4, 0, 24)
        })
        content.addView(TextView(this).apply {
            text = detectMinecraft()
            textSize = 16f
            setPadding(0, 0, 0, 18)
        })
        statusText = TextView(this).apply {
            textSize = 14f
            text = folderUri?.let { "已選擇世界資料位置：\n" + it } ?: "尚未選擇世界資料夾"
            setPadding(0, 0, 0, 18)
        }
        content.addView(statusText)
        content.addView(makeButton("選擇 Minecraft 世界資料夾") {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
            startActivityForResult(intent, requestWorldFolder)
        })
        content.addView(makeButton("重新檢查 Minecraft 版本") { render() })
        content.addView(TextView(this).apply {
            text = "\n功能狀態\n• Behavior Pack：請另外匯入 MBM_Behavior.mcpack\n• Root／LSPosed：本版本未安裝 Hook 或注入模組\n• 備份／還原：尚未啟用，請先使用 Minecraft 匯出世界\n• Android App 與遊戲即時通訊：尚未實作"
            textSize = 14f
        })
        setContentView(scroll)
    }

    private fun makeButton(label: String, action: () -> Unit): Button =
        Button(this).apply {
            text = label
            isAllCaps = false
            setOnClickListener { action() }
        }

    private fun detectMinecraft(): String {
        return try {
            val info = packageManager.getPackageInfo("com.mojang.minecraftpe", 0)
            "Minecraft：已安裝\n版本：" + (info.versionName ?: "未知") + " (versionCode " + info.longVersionCode + ")"
        } catch (_: PackageManager.NameNotFoundException) {
            "Minecraft：未找到 Google Play 正式版套件"
        } catch (e: Exception) {
            "Minecraft：檢查失敗（" + e.javaClass.simpleName + "）"
        }
    }

    @Deprecated("Use Activity Result API in a later revision")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == requestWorldFolder && resultCode == RESULT_OK) {
            val uri = data?.data ?: return
            contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            folderUri = uri
            statusText?.text = "已選擇資料夾：\n" + uri + "\n注意：Android 可能限制存取 Minecraft 私有目錄。"
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        folderUri?.let { outState.putString("folder", it.toString()) }
        super.onSaveInstanceState(outState)
    }
}
