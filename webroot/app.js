"use strict";
var CTL = "/data/adb/modules/hyperos_cn_to_ru/common/ctl.sh";
var OVERLAYS = [];
var cbId = 0;

function $(s) { return document.querySelector(s); }
function shQ(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }
function fromB64(text) {
  var m = /^b64:([A-Za-z0-9+\/]*={0,2})$/.exec(String(text || "").replace(/\s+/g, ""));
  if (!m) return null;
  var bin = atob(m[1]), bytes = new Uint8Array(bin.length);
  for (var i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return new TextDecoder("utf-8").decode(bytes);
}
function exec(args) {
  return new Promise(function (resolve, reject) {
    if (typeof ksu === "undefined" || !ksu.exec) { reject(new Error("no bridge")); return; }
    var cb = "cn2ru_" + Date.now() + "_" + (cbId++);
    window[cb] = function (errno, out, err) {
      delete window[cb];
      resolve({ errno: errno, stdout: fromB64(out) || out || "", stderr: fromB64(err) || err || "" });
    };
    ksu.exec(CTL + " " + ["--b64"].concat(args).map(shQ).join(" "), "{}", cb);
  });
}
async function callJSON() {
  var r = await exec(Array.prototype.slice.call(arguments));
  try { return JSON.parse(r.stdout.trim()); } catch (e) { return { ok: false, message: r.stdout || r.stderr || "Parse error" }; }
}
var toastT = null;
function toast(msg) {
  var el = $("#toast");
  el.textContent = msg;
  el.classList.remove("hidden");
  if (toastT) clearTimeout(toastT);
  toastT = setTimeout(function () { el.classList.add("hidden"); }, 3500);
}
function renderList() {
  var q = ($("#search").value || "").trim().toLowerCase();
  var list = $("#ovr-list");
  list.innerHTML = "";
  var shown = OVERLAYS.filter(function (o) {
    return !q || o.pkg.toLowerCase().indexOf(q) !== -1 || o.target.toLowerCase().indexOf(q) !== -1;
  });
  $("#ovr-count").textContent = shown.length + "/" + OVERLAYS.length;
  shown.forEach(function (o) {
    var row = document.createElement("div");
    row.className = "ovr-row";
    var info = document.createElement("div");
    info.className = "ovr-info";
    var tgt = document.createElement("div");
    tgt.className = "ovr-target";
    tgt.textContent = o.target || o.pkg;
    var pk = document.createElement("div");
    pk.className = "ovr-pkg";
    pk.textContent = o.pkg;
    info.appendChild(tgt); info.appendChild(pk);
    var tag = document.createElement("span");
    tag.className = "state-tag st-" + o.state;
    tag.textContent = o.state === "enabled" ? "Активен" : (o.state === "disabled" ? "Выкл" : "Нет пакета");
    row.appendChild(info); row.appendChild(tag);
    list.appendChild(row);
  });
}
async function refresh() {
  try {
    var d = await callJSON("status");
    if (!d.ok) { toast(d.message || "Ошибка статуса"); return; }
    $("#ver-badge").textContent = d.version || "v1.0";
    $("#sub-meta").textContent = (d.device || "HyperOS") + " · Android " + (d.android || "?");
    $("#st-locale").textContent = d.sys_locale || d.prop_locale || "—";
    $("#st-overlays").textContent = d.active + " / " + d.total;
    OVERLAYS = d.overlays || [];
    renderList();
  } catch (e) {
    toast("Откройте WebUI из KernelSU / APatch");
  }
}
document.addEventListener("DOMContentLoaded", function () {
  $("#search").addEventListener("input", renderList);
  $("#btn-ru").addEventListener("click", async function () { var r = await callJSON("set-locale", "ru-RU"); toast(r.message || "OK"); refresh(); });
  $("#btn-en").addEventListener("click", async function () { var r = await callJSON("set-locale", "en-US"); toast(r.message || "OK"); refresh(); });
  $("#btn-enable").addEventListener("click", async function () { var r = await callJSON("enable-all"); toast(r.message || "OK"); refresh(); });
  var reb = $("#btn-reboot"), armed = false, rt = null;
  reb.addEventListener("click", function () {
    if (!armed) { armed = true; reb.classList.add("armed"); reb.textContent = "Точно ребут?"; rt = setTimeout(function () { armed = false; reb.classList.remove("armed"); reb.textContent = "Перезагрузка"; }, 3000); return; }
    if (rt) clearTimeout(rt);
    toast("Перезагрузка…"); exec(["reboot"]);
  });
  refresh();
});
