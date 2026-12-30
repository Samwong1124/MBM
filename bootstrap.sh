#!/usr/bin/env bash
set -euo pipefail

mkdir -p app/src/main/java/com/samwe/mbm app/src/main BehaviorPack/scripts

cat > settings.gradle.kts <<'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS); repositories { google(); mavenCentral() } }
rootProject.name = "MBM"
include(":app")
EOF

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
EOF

cat > .gitignore <<'EOF'
.gradle/
.idea/
local.properties
build/
**/build/
*.iml
EOF

cat > app/build.gradle.kts <<'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.samwe.mbm"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.samwe.mbm"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <queries><package android:name="com.mojang.minecraftpe" /></queries>
    <application android:allowBackup="true" android:label="MBM"
        android:theme="@android:style/Theme.Material.Light.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > app/src/main/java/com/samwe/mbm/MainActivity.kt <<'EOF'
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
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or
                Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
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
            "Minecraft：已安裝\n版本：" + (info.versionName ?: "未知") +
                " (versionCode " + info.longVersionCode + ")"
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
            contentResolver.takePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
            )
            folderUri = uri
            statusText?.text = "已選擇資料夾：\n" + uri +
                "\n注意：Android 可能限制存取 Minecraft 私有目錄。"
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        folderUri?.let { outState.putString("folder", it.toString()) }
        super.onSaveInstanceState(outState)
    }
}
EOF

cat > BehaviorPack/manifest.json <<'EOF'
{
  "format_version": 2,
  "header": {
    "name": "MBM Manager v1.0",
    "description": "Local world administration helpers for worlds you own.",
    "uuid": "1dbb0cc5-6f0e-4c62-a54f-1a0e1a77b601",
    "version": [1, 0, 0],
    "min_engine_version": [1, 21, 0]
  },
  "modules": [{
    "type": "script",
    "language": "javascript",
    "uuid": "c1c6b89f-1d4d-4cc6-9e4a-8caa9d7b9b02",
    "version": [1, 0, 0],
    "entry": "scripts/main.js"
  }],
  "dependencies": [
    { "module_name": "@minecraft/server", "version": "2.11.0" },
    { "module_name": "@minecraft/server-ui", "version": "2.4.0" }
  ]
}
EOF

cat > BehaviorPack/scripts/config.js <<'EOF'
// Replace this with the exact in-game name of the world owner/admin.
export const ADMIN_NAMES = ["CHANGE_ME_TO_YOUR_PLAYER_NAME"];
EOF

cat > BehaviorPack/scripts/main.js <<'EOF'
import { world } from "@minecraft/server";
import { ActionFormData } from "@minecraft/server-ui";
import { ADMIN_NAMES } from "./config.js";

const PREFIX = "§b[MBM]§r ";

function isAdmin(player) {
  return ADMIN_NAMES.includes(player.name);
}
function tell(player, message) {
  player.sendMessage(PREFIX + message);
}
function showInventory(player) {
  try {
    const component = player.getComponent("minecraft:inventory");
    const container = component && component.container;
    if (!container) {
      tell(player, "目前 API 未提供背包資料。");
      return;
    }
    const lines = [];
    for (let i = 0; i < container.size; i++) {
      const item = container.getItem(i);
      if (item) lines.push("#" + (i + 1) + " " + item.typeId + " ×" + item.amount);
    }
    tell(player, lines.length ? "背包（唯讀）：\n" + lines.join("\n") : "背包目前沒有物品。");
  } catch (error) {
    tell(player, "讀取背包失敗：" + String(error));
  }
}
function showPlayers(player) {
  const players = world.getAllPlayers();
  if (!players.length) {
    tell(player, "目前沒有在線玩家。");
    return;
  }
  const lines = players.map(p => {
    const l = p.location;
    return p.name + " — " + p.dimension.id + " (" +
      Math.floor(l.x) + ", " + Math.floor(l.y) + ", " + Math.floor(l.z) + ")";
  });
  tell(player, "在線玩家：\n" + lines.join("\n"));
}
function showCoordinates(player) {
  const p = player.location;
  tell(player, "目前座標：X " + p.x.toFixed(1) + ", Y " + p.y.toFixed(1) +
    ", Z " + p.z.toFixed(1) + "\n維度：" + player.dimension.id);
}
function runPreset(player, command, successText) {
  try {
    player.dimension.runCommand(command);
    tell(player, successText);
  } catch (error) {
    tell(player, "指令失敗：" + String(error));
  }
}
function showWorldMenu(player) {
  new ActionFormData()
    .title("MBM 世界控制")
    .body("只供世界擁有者／管理員使用。請先備份世界。")
    .button("玩家資料")
    .button("查看背包（唯讀）")
    .button("我的座標")
    .button("時間：白天")
    .button("時間：夜晚")
    .button("天氣：晴朗")
    .button("天氣：下雨")
    .button("天氣：雷雨")
    .show(player)
    .then(response => {
      if (response.canceled) return;
      switch (response.selection) {
        case 0: showPlayers(player); break;
        case 1: showInventory(player); break;
        case 2: showCoordinates(player); break;
        case 3: runPreset(player, "time set day", "已設定白天。"); break;
        case 4: runPreset(player, "time set night", "已設定夜晚。"); break;
        case 5: runPreset(player, "weather clear", "已設定晴朗天氣。"); break;
        case 6: runPreset(player, "weather rain", "已設定下雨。"); break;
        case 7: runPreset(player, "weather thunder", "已設定雷雨。"); break;
      }
    })
    .catch(error => tell(player, "無法開啟選單：" + String(error)));
}
world.afterEvents.itemUse.subscribe(event => {
  const player = event.source;
  if (!player || player.typeId !== "minecraft:player") return;
  if (event.itemStack.typeId !== "minecraft:compass") return;
  if (!isAdmin(player)) {
    tell(player, "你未被列入 MBM 管理員名單，請世界擁有者修改 config.js。");
    return;
  }
  showWorldMenu(player);
});
world.afterEvents.playerSpawn.subscribe(event => {
  if (!event.initialSpawn) return;
  if (isAdmin(event.player)) tell(event.player, "MBM 已載入。手持指南針開啟管理選單。");
});
EOF

cat > BehaviorPack/README.md <<'EOF'
# MBM Behavior Pack
1. Edit scripts/config.js and replace CHANGE_ME_TO_YOUR_PLAYER_NAME with your in-game name.
2. Import MBM_Behavior.mcpack into Minecraft.
3. Activate the pack in a world you own.
4. Hold a compass and use it to open the menu.

This starter provides read-only inventory inspection. It does not modify player NBT or game memory.
EOF

cat > README.md <<'EOF'
# MBM v1.0 — Minecraft Bedrock Manager

Starter project for Android and Minecraft Bedrock worlds you own.

Included:
- Android Kotlin app shell with installed Minecraft package/version detection.
- SAF folder picker for user-selected world storage.
- Behavior Pack with player list, coordinates, read-only inventory inspection, time and weather presets.
- GitHub Actions build for a debug APK and Behavior Pack.

Compatibility:
- Behavior Pack currently targets @minecraft/server 2.11.0 and @minecraft/server-ui 2.4.0. Confirm that your installed Minecraft release supports these stable modules before enabling the pack.
- Android app does not bypass Android storage restrictions or directly edit Minecraft's private database.
- Root and LSPosed are reserved as optional future integration points; no injection module is included.
- Inventory mutation, map rendering, automatic backup/restore and app-to-game live bridge are not implemented in this starter.

Build artifacts are uploaded by the Build MBM workflow.
EOF

echo "MBM source files generated."
