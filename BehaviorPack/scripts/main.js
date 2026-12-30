import { world } from "@minecraft/server";
import { ActionFormData } from "@minecraft/server-ui";
import { ADMIN_NAMES } from "./config.js";

const PREFIX = "§b[MBM]§r ";
function isAdmin(player) { return ADMIN_NAMES.includes(player.name); }
function tell(player, message) { player.sendMessage(PREFIX + message); }

function showInventory(player) {
  try {
    const container = player.getComponent("minecraft:inventory")?.container;
    if (!container) return tell(player, "讀取背包失敗：目前 API 未提供 inventory container。");
    const lines = [];
    for (let i = 0; i < container.size; i++) {
      const item = container.getItem(i);
      if (item) lines.push(`#${i + 1} ${item.typeId} ×${item.amount}`);
    }
    tell(player, lines.length ? "背包（唯讀）：\n" + lines.join("\n") : "背包目前沒有物品。");
  } catch (error) { tell(player, `讀取背包失敗：${String(error)}`); }
}
function showPlayers(player) {
  const players = world.getAllPlayers();
  if (!players.length) return tell(player, "目前沒有在線玩家。");
  tell(player, "在線玩家：\n" + players.map(p => {
    const l = p.location;
    return `${p.name} — ${p.dimension.id} (${Math.floor(l.x)}, ${Math.floor(l.y)}, ${Math.floor(l.z)})`;
  }).join("\n"));
}
function showCoordinates(player) {
  const p = player.location;
  tell(player, `目前座標：X ${p.x.toFixed(1)}, Y ${p.y.toFixed(1)}, Z ${p.z.toFixed(1)}\n維度：${player.dimension.id}`);
}
function runPreset(player, command, successText) {
  try { player.dimension.runCommand(command); tell(player, successText); }
  catch (error) { tell(player, `指令失敗：${String(error)}`); }
}
function showWorldMenu(player) {
  new ActionFormData().title("MBM 世界控制")
    .body("只供世界擁有者／管理員使用。請先備份世界。")
    .button("玩家資料").button("查看背包（唯讀）").button("我的座標")
    .button("時間：白天").button("時間：夜晚")
    .button("天氣：晴朗").button("天氣：下雨").button("天氣：雷雨")
    .show(player).then(response => {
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
    }).catch(error => tell(player, `無法開啟選單：${String(error)}`));
}
world.afterEvents.itemUse.subscribe(event => {
  const player = event.source;
  if (!player || player.typeId !== "minecraft:player" || event.itemStack.typeId !== "minecraft:compass") return;
  if (!isAdmin(player)) return tell(player, "你未被列入 MBM 管理員名單。請世界擁有者修改 scripts/config.js。");
  showWorldMenu(player);
});
world.afterEvents.playerSpawn.subscribe(event => {
  if (event.initialSpawn && isAdmin(event.player)) tell(event.player, "MBM 已載入。手持指南針開啟管理選單。");
});
