import { useState, useRef, useEffect } from "react";

// ─── POLICE ROBOTO (chargement dynamique) ────────────────────────────────────
if (!document.getElementById("zapps-roboto")) {
  const link = document.createElement("link");
  link.id = "zapps-roboto";
  link.rel = "stylesheet";
  link.href = "https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap";
  document.head.appendChild(link);
}

// ─── CONFIG AUTH ──────────────────────────────────────────────────────────────
const COUNTRY_PREFIX = "+237";
const isValidCMPhone = (digits) => /^[236789]\d{8}$/.test(digits);
const VALID_CODE = "123456";
const CALL_DURATION = 60; // secondes max

// ─── DONNÉES APP ─────────────────────────────────────────────────────────────
const INITIAL_FRIENDS = [
  { id: "u1", name: "Alice Martin", avatar: "A", online: true },
  { id: "u2", name: "Bob Dupont",   avatar: "B", online: false },
  { id: "u3", name: "Clara Ngo",    avatar: "C", online: true },
  { id: "u4", name: "David Koné",   avatar: "D", online: false },
];
const INITIAL_CONVERSATIONS = {
  u1: [
    { id: 1, from: "u1", text: "Salut ! Tu vas bien ?",   ts: Date.now() - 3600000, read: true },
    { id: 2, from: "me", text: "Oui et toi ?",             ts: Date.now() - 3500000, read: true },
    { id: 3, from: "u1", text: "Super merci 😄",           ts: Date.now() - 60000,   read: false },
  ],
  u2: [
    { id: 1, from: "u2", text: "T'as fini le TP ?", ts: Date.now() - 7200000, read: true },
    { id: 2, from: "me", text: "Presque…",           ts: Date.now() - 7000000, read: true },
  ],
  u3: [{ id: 1, from: "u3", text: "On se retrouve à 14h ?", ts: Date.now() - 86400000, read: false }],
  u4: [],
};
const INITIAL_STATUSES = [
  { id: "s1", userId: "u1", media: null, caption: "En révision 📚", createdAt: Date.now() - 3600000 * 10 },
  { id: "s2", userId: "u3", media: null, caption: "Nouveau projet 🚀", createdAt: Date.now() - 3600000 * 2 },
  { id: "s3", userId: "u2", media: null, caption: "Pause café ☕",    createdAt: Date.now() - 3600000 * 40 },
];
// Historique appels initial (pour demo)
const INITIAL_CALLS = [
  { id: "c1", friendId: "u1", type: "outgoing", duration: 42, ts: Date.now() - 3600000 * 3 },
  { id: "c2", friendId: "u3", type: "missed",   duration: 0,  ts: Date.now() - 3600000 * 8 },
  { id: "c3", friendId: "u2", type: "outgoing", duration: 60, ts: Date.now() - 86400000 },
];


// Groupes de discussion initiaux
const INITIAL_GROUPS = [];
// ─── UTILITAIRES ─────────────────────────────────────────────────────────────
const fmtTime    = (ts) => new Date(ts).toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit" });
const fmtDate    = (ts) => {
  const d = new Date(ts);
  const today = new Date();
  if (d.toDateString() === today.toDateString()) return "Aujourd'hui";
  const yest = new Date(today); yest.setDate(today.getDate()-1);
  if (d.toDateString() === yest.toDateString()) return "Hier";
  return d.toLocaleDateString("fr-FR", { day:"2-digit", month:"short" });
};
const fmtDuration = (s) => s < 60 ? `${s}s` : `${Math.floor(s/60)}m ${s%60}s`;
const hoursLeft  = (c) => Math.max(0, 48 - (Date.now()-c)/3600000).toFixed(1);
const pad2       = (n) => String(n).padStart(2,"0");

const COLORS = ["#00ff99","#ff6b6b","#ffd93d","#6c63ff","#ff9f43","#48dbfb"];
const EMOJIS = ["🌅","🌆","🎵","🏞️","🎨","🌙"];
const BGS    = ["#1a2a1a","#2a1a1a","#1a1a2a","#2a2a1a","#1a2a2a","#2a1a2a"];
const avatarColor      = (id) => COLORS[id.charCodeAt(id.length-1) % COLORS.length];
const placeholderEmoji = (id) => EMOJIS[id.charCodeAt(id.length-1) % EMOJIS.length];
const placeholderBg    = (id) => BGS[id.charCodeAt(0) % BGS.length];

// ─── ANIMATIONS CSS ───────────────────────────────────────────────────────────
const extraCSS = `
@keyframes shake {
  0%,100%{transform:translateX(0)} 20%{transform:translateX(-6px)}
  40%{transform:translateX(6px)} 60%{transform:translateX(-4px)} 80%{transform:translateX(4px)}
}
@keyframes pulse-ring {
  0%{transform:scale(1);opacity:.6} 100%{transform:scale(1.55);opacity:0}
}
@keyframes pulse-ring2 {
  0%{transform:scale(1);opacity:.4} 100%{transform:scale(1.9);opacity:0}
}`;
if (!document.getElementById("zapps-css")) {
  const st = document.createElement("style");
  st.id = "zapps-css"; st.textContent = extraCSS;
  document.head.appendChild(st);
}

// ─── ICÔNES SVG ───────────────────────────────────────────────────────────────
function GearIcon({ size=18, color="#555" }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none"
      stroke={color} strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <circle cx="12" cy="12" r="3"/>
      <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06
               a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09
               A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06
               a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15
               a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9
               a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06
               A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09
               a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06
               a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9
               a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>
    </svg>
  );
}
function PhoneIcon({ size=20, color="#fff" }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={color}>
      <path d="M6.6 10.8c1.4 2.8 3.8 5.1 6.6 6.6l2.2-2.2c.3-.3.7-.4 1-.2
               1.1.4 2.3.6 3.6.6.6 0 1 .4 1 1V20c0 .6-.4 1-1 1
               C9.6 21 3 14.4 3 6c0-.6.4-1 1-1h3.5c.6 0 1 .4 1 1
               0 1.3.2 2.5.6 3.6.1.3 0 .7-.2 1L6.6 10.8z"/>
    </svg>
  );
}
function PhoneOffIcon({ size=24, color="#fff" }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={color}>
      <path d="M10.68 13.31a16 16 0 0 0 3.41 2.6l1.27-1.27a2 2 0 0 1 2-.48
               1.96 1.96 0 0 0 .7.13c1.1 0 2-.9 2-2V9a2 2 0 0 0-2-2
               c-9.94 0-18 8.06-18 18a2 2 0 0 0 2 2h3.5a2 2 0 0 0 2-2
               c0-.25.04-.49.13-.7a2 2 0 0 1-.48-2l-1.27 1.27
               a16 16 0 0 0-2.6-3.41L2 22l1.41 1.41L21 5.83 19.59 4.41l-8.91 8.9z"/>
    </svg>
  );
}

// ═══════════════════════════════════════════════════════════════
//  STYLES
// ═══════════════════════════════════════════════════════════════
const BASE = { fontFamily:"Roboto, sans-serif", background:"#0d0d0d", color:"#e8e8e8", maxWidth:420, margin:"0 auto" };

const S = {
  root: { ...BASE, display:"flex", flexDirection:"column", height:"100vh", position:"relative", overflow:"hidden" },

  // ── Auth
  authPage:   { ...BASE, display:"flex", flexDirection:"column", alignItems:"center", justifyContent:"center", height:"100vh", padding:"0 28px", boxSizing:"border-box", gap:0 },
  authLogo:   { fontSize:48, marginBottom:8 },
  authAppName:{ fontSize:22, fontWeight:"bold", letterSpacing:2, color:"#00ff99", marginBottom:6 },
  authTagline:{ fontSize:11, color:"#444", letterSpacing:1, marginBottom:40, textAlign:"center" },
  authTitle:  { fontSize:15, fontWeight:"bold", marginBottom:6, alignSelf:"flex-start" },
  authSub:    { fontSize:12, color:"#555", marginBottom:24, alignSelf:"flex-start", lineHeight:1.6 },

  // ── Splash
  splashRoot: { ...BASE, display:"flex", flexDirection:"column", alignItems:"center", justifyContent:"center", height:"100vh", gap:12 },
  splashLogo: { fontSize:64 },
  splashName: { fontSize:26, fontWeight:"bold", letterSpacing:3, color:"#00ff99" },
  splashBar:  { width:160, height:2, background:"#1a1a1a", borderRadius:2, marginTop:32, overflow:"hidden" },
  splashFill: (p) => ({ height:"100%", width:`${p}%`, background:"#00ff99", transition:"width 0.05s linear", borderRadius:2 }),

  // ── Phone
  phoneRow:   { display:"flex", width:"100%", borderBottom:"2px solid #333", marginBottom:6, alignItems:"center", gap:8 },
  phonePrefix:{ color:"#00ff99", fontWeight:"bold", fontSize:18, flexShrink:0 },
  phoneInput: { flex:1, background:"none", border:"none", outline:"none", color:"#e8e8e8", fontFamily:"Roboto, sans-serif", fontSize:18, padding:"8px 0", letterSpacing:2 },
  authError:  { color:"#ff4444", fontSize:12, marginTop:4, alignSelf:"flex-start" },
  authBtn:    (ok) => ({ width:"100%", padding:"13px", marginTop:28, background:ok?"#00ff99":"#1a1a1a", border:"none", borderRadius:10, color:ok?"#0d0d0d":"#444", fontFamily:"Roboto, sans-serif", fontSize:14, fontWeight:"bold", cursor:ok?"pointer":"default", transition:"all 0.2s" }),
  authLink:   { marginTop:18, fontSize:12, color:"#555", cursor:"pointer", textDecoration:"underline", textUnderlineOffset:3 },

  // ── OTP
  otpRow: { display:"flex", gap:10, marginBottom:6 },
  otpBox: (filled, shake, err) => ({ width:44, height:54, borderRadius:8, border:`2px solid ${err?"#ff4444":filled?"#00ff99":"#333"}`, background:"#111", display:"flex", alignItems:"center", justifyContent:"center", fontSize:22, fontWeight:"bold", color:"#e8e8e8", animation:shake?"shake 0.4s ease":"none", transition:"border-color 0.15s" }),

  // ── App shell
  header:      { padding:"14px 18px 10px", borderBottom:"1px solid #222", display:"flex", alignItems:"center", justifyContent:"space-between", background:"#111", flexShrink:0 },
  headerTitle: { fontSize:16, fontWeight:"bold", letterSpacing:1 },
  gearBtn:     { background:"none", border:"none", cursor:"pointer", padding:6, borderRadius:8, display:"flex", alignItems:"center", transition:"background 0.15s" },
  body:        { flex:1, overflowY:"auto", padding:0, position:"relative" },
  nav:         { display:"flex", borderTop:"1px solid #222", background:"#111", flexShrink:0 },
  navBtn:      (active) => ({ flex:1, padding:"12px 0", border:"none", background:"none", color:active?"#00ff99":"#555", fontSize:12, cursor:"pointer", fontFamily:"inherit", fontWeight:active?"bold":"normal", borderTop:active?"2px solid #00ff99":"2px solid transparent", transition:"all 0.15s" }),

  // ── Messages list
  listItem:  (u) => ({ display:"flex", alignItems:"center", padding:"12px 16px", borderBottom:"1px solid #1a1a1a", cursor:"pointer", gap:12, background:u?"#111a14":"transparent", transition:"background 0.1s" }),
  avatar:    (color,size=42) => ({ width:size, height:size, borderRadius:"50%", background:color, display:"flex", alignItems:"center", justifyContent:"center", fontSize:size>30?16:10, fontWeight:"bold", flexShrink:0, color:"#0d0d0d" }),
  dot:       (online) => ({ width:9, height:9, borderRadius:"50%", background:online?"#00ff99":"#444", border:"2px solid #0d0d0d", position:"absolute", bottom:0, right:0 }),
  avatarWrap:{ position:"relative", flexShrink:0 },
  name:      { fontWeight:"bold", fontSize:14 },
  preview:   { color:"#666", fontSize:12, marginTop:2, whiteSpace:"nowrap", overflow:"hidden", textOverflow:"ellipsis", maxWidth:200 },
  badge:     { marginLeft:"auto", background:"#00ff99", color:"#0d0d0d", borderRadius:10, padding:"2px 7px", fontSize:11, fontWeight:"bold" },

  // ── Chat
  chatHeader: { display:"flex", alignItems:"center", padding:"12px 16px", borderBottom:"1px solid #222", background:"#111", gap:10, flexShrink:0 },
  backBtn:    { background:"none", border:"none", color:"#00ff99", fontSize:18, cursor:"pointer", padding:0 },
  callBtn:    { marginLeft:"auto", background:"none", border:"none", cursor:"pointer", padding:"6px 8px", borderRadius:8, display:"flex", alignItems:"center", justifyContent:"center", transition:"background 0.15s" },
  msgList:    { padding:"12px 14px", display:"flex", flexDirection:"column", gap:8 },
  bubble:    (fromMe) => ({ maxWidth:"70%", padding:"8px 12px", borderRadius:fromMe?"14px 14px 4px 14px":"14px 14px 14px 4px", background:fromMe?"#00ff99":"#1e1e1e", color:fromMe?"#0d0d0d":"#e8e8e8", alignSelf:fromMe?"flex-end":"flex-start", fontSize:13, lineHeight:1.4 }),
  bubbleMeta:(fromMe) => ({ fontSize:10, color:fromMe?"#0d0d0d99":"#555", textAlign:fromMe?"right":"left", marginTop:2 }),
  inputRow:  { display:"flex", padding:"10px 12px", borderTop:"1px solid #222", background:"#111", gap:8, flexShrink:0 },
  input:     { flex:1, background:"#1e1e1e", border:"1px solid #333", borderRadius:20, padding:"8px 14px", color:"#e8e8e8", fontFamily:"inherit", fontSize:13, outline:"none" },
  sendBtn:   { background:"#00ff99", border:"none", borderRadius:"50%", width:38, height:38, cursor:"pointer", fontSize:16, display:"flex", alignItems:"center", justifyContent:"center", color:"#0d0d0d", flexShrink:0 },

  // ── Écran appel
  callScreen: {
    position:"absolute", inset:0, zIndex:50,
    background:"linear-gradient(180deg,#0a1a0a 0%,#0d0d0d 100%)",
    display:"flex", flexDirection:"column", alignItems:"center", justifyContent:"space-between",
    padding:"60px 30px 70px",
  },
  callTop: { display:"flex", flexDirection:"column", alignItems:"center", gap:18 },
  callAvatarWrap: { position:"relative", width:110, height:110 },
  callAvatarRing1: (color) => ({
    position:"absolute", inset:-18, borderRadius:"50%",
    border:`3px solid ${color}`, opacity:0.5,
    animation:"pulse-ring 2s ease-out infinite",
  }),
  callAvatarRing2: (color) => ({
    position:"absolute", inset:-34, borderRadius:"50%",
    border:`2px solid ${color}`, opacity:0.3,
    animation:"pulse-ring2 2s ease-out infinite 0.4s",
  }),
  callAvatar: (color) => ({
    width:110, height:110, borderRadius:"50%", background:color,
    display:"flex", alignItems:"center", justifyContent:"center",
    fontSize:40, fontWeight:"bold", color:"#0d0d0d",
    position:"relative", zIndex:1,
  }),
  callName:   { fontSize:26, fontWeight:"bold", letterSpacing:0.5 },
  callStatus: { fontSize:14, color:"#888", letterSpacing:1 },
  callTimer:  { fontSize:32, fontWeight:"700", color:"#00ff99", letterSpacing:4, fontVariantNumeric:"tabular-nums" },
  callBottom: { display:"flex", flexDirection:"column", alignItems:"center", gap:16 },
  hangupBtn:  {
    width:72, height:72, borderRadius:"50%", background:"#ff3b30",
    border:"none", cursor:"pointer", display:"flex", alignItems:"center",
    justifyContent:"center", boxShadow:"0 6px 24px #ff3b3066",
    transition:"transform 0.1s",
  },
  hangupLabel:{ fontSize:12, color:"#888", marginTop:4 },

  // ── Statuts
  statusGrid:       { display:"grid", gridTemplateColumns:"1fr 1fr", gap:10, padding:12, paddingBottom:80 },
  statusCard:  (s) => ({ borderRadius:10, overflow:"hidden", background:"#1a1a1a", cursor:"pointer", outline:s?"2px solid #ff4444":"2px solid transparent", transition:"outline 0.15s", position:"relative" }),
  statusMedia:      { width:"100%", aspectRatio:"9/16", objectFit:"cover", display:"block" },
  statusPlaceholder:(bg)=>({ width:"100%", aspectRatio:"9/16", background:bg, display:"flex", alignItems:"center", justifyContent:"center", fontSize:32 }),
  statusFooter:     { padding:"6px 8px" },
  statusCaption:    { fontSize:11, color:"#ccc", whiteSpace:"nowrap", overflow:"hidden", textOverflow:"ellipsis" },
  statusTimeMeta:   { fontSize:10, color:"#555", marginTop:2 },
  selBadge:         { position:"absolute", top:6, right:6, background:"#ff4444", borderRadius:"50%", width:20, height:20, display:"flex", alignItems:"center", justifyContent:"center", fontSize:12, color:"#fff" },

  // ── Amis
  friendItem:(sel)=>({ display:"flex", alignItems:"center", padding:"12px 16px", borderBottom:"1px solid #1a1a1a", gap:12, cursor:"pointer", background:sel?"#1a0e0e":"transparent", outline:sel?"1px solid #ff444433":"none", transition:"background 0.1s" }),

  // ── Historique appels
  callItem:  { display:"flex", alignItems:"center", padding:"12px 16px", borderBottom:"1px solid #1a1a1a", gap:12 },
  callIcon:  (type) => ({ width:36, height:36, borderRadius:"50%", background:type==="missed"?"#2a1010":"#0f1f0f", display:"flex", alignItems:"center", justifyContent:"center", flexShrink:0, fontSize:16 }),
  callMeta:  { fontSize:11, color:"#555", marginTop:2 },


  // ── Groupes
  groupAvatar: (color) => ({ width:42, height:42, borderRadius:14, background:color, display:"flex", alignItems:"center", justifyContent:"center", fontSize:16, fontWeight:"bold", flexShrink:0, color:"#0d0d0d", border:"2px solid #00ff9933" }),
  groupBadge:  { fontSize:10, background:"#00ff9922", color:"#00ff99", border:"1px solid #00ff9944", borderRadius:6, padding:"1px 5px", marginTop:2, display:"inline-block" },
  fabGroup: {
    position:"absolute", bottom:16, left:18, width:50, height:50,
    borderRadius:"50%", background:"#1a1a2a", color:"#6c63ff", border:"2px solid #6c63ff55",
    fontSize:18, fontWeight:"bold", cursor:"pointer",
    display:"flex", alignItems:"center", justifyContent:"center",
    boxShadow:"0 4px 14px #6c63ff33", zIndex:10, fontFamily:"Roboto, sans-serif",
  },
  checkItem: (checked) => ({ display:"flex", alignItems:"center", padding:"10px 16px", borderBottom:"1px solid #1a1a1a", cursor:"pointer", gap:12, background:checked?"#111a2a":"transparent", transition:"background 0.1s" }),
  checkBox:  (checked) => ({ width:22, height:22, borderRadius:6, border:`2px solid ${checked?"#00ff99":"#444"}`, background:checked?"#00ff99":"transparent", display:"flex", alignItems:"center", justifyContent:"center", flexShrink:0, fontSize:13, color:"#0d0d0d", transition:"all 0.15s" }),
  groupInfoPanel: { position:"absolute", inset:0, background:"#0d0d0d", zIndex:20, display:"flex", flexDirection:"column" },
  memberRow: { display:"flex", alignItems:"center", padding:"10px 16px", borderBottom:"1px solid #1a1a1a", gap:12 },
  // ── FAB
  fab: { position:"absolute", bottom:16, right:18, width:50, height:50, borderRadius:"50%", background:"#00ff99", color:"#0d0d0d", border:"none", fontSize:28, cursor:"pointer", fontWeight:"bold", display:"flex", alignItems:"center", justifyContent:"center", boxShadow:"0 4px 14px #00ff9955", zIndex:10 },
  deleteBtn: { background:"#ff4444", border:"none", borderRadius:8, padding:"5px 12px", color:"#fff", fontSize:12, cursor:"pointer", fontFamily:"inherit", fontWeight:"bold" },

  // ── Modal
  modal:       { position:"absolute", inset:0, background:"#000000bb", display:"flex", alignItems:"flex-end", zIndex:30 },
  modalBox:    { background:"#151515", borderRadius:"16px 16px 0 0", padding:"20px 18px 32px", width:"100%", display:"flex", flexDirection:"column", gap:12, boxSizing:"border-box" },
  modalTitle:  { fontWeight:"bold", fontSize:15 },
  modalInput:  { background:"#1e1e1e", border:"1px solid #333", borderRadius:8, padding:"10px 14px", color:"#e8e8e8", fontFamily:"inherit", fontSize:13, outline:"none", width:"100%", boxSizing:"border-box" },
  modalConfirm:{ background:"#00ff99", border:"none", borderRadius:8, padding:"10px", color:"#0d0d0d", fontSize:14, fontWeight:"bold", cursor:"pointer", fontFamily:"inherit" },
  modalCancel: { background:"none", border:"1px solid #333", borderRadius:8, padding:"10px", color:"#888", fontSize:13, cursor:"pointer", fontFamily:"inherit" },

  // ── Paramètres
  settingsPage:    { display:"flex", flexDirection:"column", height:"100%" },
  settingsTop:     { flex:1, display:"flex", flexDirection:"column", alignItems:"center", justifyContent:"center", background:"linear-gradient(180deg,#111 0%,#0d0d0d 100%)", borderBottom:"1px solid #222", padding:"30px 20px", gap:14 },
  profilePhotoBig: (color) => ({ width:100, height:100, borderRadius:"50%", background:color, display:"flex", alignItems:"center", justifyContent:"center", fontSize:34, fontWeight:"bold", color:"#0d0d0d", border:"3px solid #00ff9966", overflow:"hidden", flexShrink:0, cursor:"pointer", position:"relative" }),
  profilePhotoImg: { width:"100%", height:"100%", objectFit:"cover", borderRadius:"50%" },
  profileName:     { fontSize:20, fontWeight:"bold", letterSpacing:1 },
  profilePhone:    { fontSize:13, color:"#555", letterSpacing:1 },
  editOverlay:     { position:"absolute", inset:0, borderRadius:"50%", background:"#00000088", display:"flex", alignItems:"center", justifyContent:"center", fontSize:22 },
  settingsBottom:  { flex:1, display:"flex", flexDirection:"column", justifyContent:"center", padding:"10px 0" },
  settingsOption:  (danger) => ({ display:"flex", alignItems:"center", gap:14, padding:"18px 24px", cursor:"pointer", borderBottom:"1px solid #1a1a1a", color:danger?"#ff4444":"#e8e8e8", transition:"background 0.1s" }),
  settingsIcon:    { fontSize:20, width:28, textAlign:"center" },
  settingsLabel:   { fontSize:14 },
  settingsChevron: { marginLeft:"auto", color:"#444", fontSize:16 },

  empty: { color:"#444", textAlign:"center", padding:"40px 20px", fontSize:13, lineHeight:1.8 },
};

// ─── HOOK long press ─────────────────────────────────────────────────────────
function useLongPress(cb, delay=600) {
  const timer=useRef(null);
  const start=(e)=>{ e.preventDefault(); timer.current=setTimeout(()=>cb(),delay); };
  const cancel=()=>clearTimeout(timer.current);
  return { onMouseDown:start, onMouseUp:cancel, onMouseLeave:cancel, onTouchStart:start, onTouchEnd:cancel, onTouchCancel:cancel };
}

// ─── Avatar ───────────────────────────────────────────────────────────────────
function AvatarComp({ user, showDot=false, size=42 }) {
  return (
    <div style={S.avatarWrap}>
      <div style={S.avatar(avatarColor(user.id), size)}>
        {user.photo
          ? <img src={user.photo} alt="" style={{width:"100%",height:"100%",objectFit:"cover",borderRadius:"50%"}}/>
          : user.avatar}
      </div>
      {showDot && size>30 && <div style={S.dot(user.online)}/>}
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  SPLASH
// ═══════════════════════════════════════════════════════════════
function SplashScreen({ onDone }) {
  const [pct,setPct]=useState(0);
  useEffect(()=>{
    const start=Date.now(); const duration=1600;
    const tick=()=>{ const p=Math.min(100,((Date.now()-start)/duration)*100); setPct(p); if(p<100) requestAnimationFrame(tick); else setTimeout(onDone,100); };
    requestAnimationFrame(tick);
  },[]);
  return (
    <div style={S.splashRoot}>
      <div style={S.splashLogo}>⚡</div>
      <div style={S.splashName}>ZAPPS</div>
      <div style={S.splashBar}><div style={S.splashFill(pct)}/></div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  AUTH : NUMÉRO
// ═══════════════════════════════════════════════════════════════
function PhoneScreen({ onNext }) {
  const [digits,setDigits]=useState(""); const [error,setError]=useState("");
  const handleChange=(e)=>{ setDigits(e.target.value.replace(/\D/g,"").slice(0,9)); setError(""); };
  const handleSubmit=()=>{ if(!isValidCMPhone(digits)){ setError("Numéro invalide. Format : 6XXXXXXXX (9 chiffres)"); return; } onNext(COUNTRY_PREFIX+digits); };
  const valid=isValidCMPhone(digits);
  return (
    <div style={S.authPage}>
      <div style={S.authLogo}>⚡</div>
      <div style={S.authAppName}>ZAPPS</div>
      <div style={S.authTagline}>Messagerie instantanée</div>
      <div style={S.authTitle}>Votre numéro</div>
      <div style={S.authSub}>Entrez votre numéro camerounais.<br/>Un code de vérification vous sera envoyé.</div>
      <div style={S.phoneRow}>
        <span style={S.phonePrefix}>{COUNTRY_PREFIX}</span>
        <input style={S.phoneInput} type="tel" inputMode="numeric" placeholder="6XXXXXXXX" value={digits} onChange={handleChange} onKeyDown={e=>e.key==="Enter"&&handleSubmit()} autoFocus/>
      </div>
      {error && <div style={S.authError}>{error}</div>}
      <button style={S.authBtn(valid)} onClick={handleSubmit} disabled={!valid}>Continuer →</button>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  AUTH : OTP
// ═══════════════════════════════════════════════════════════════
function OtpScreen({ phone, onSuccess, onBack }) {
  const [code,setCode]=useState(["","","","","",""]);
  const [error,setError]=useState(""); const [shake,setShake]=useState(false); const [resent,setResent]=useState(false);
  const inputs=useRef([]);
  const handleChange=(i,val)=>{ const d=val.replace(/\D/g,"").slice(-1); const next=[...code]; next[i]=d; setCode(next); setError(""); if(d&&i<5)inputs.current[i+1]?.focus(); if(d&&i===5){ const full=[...next.slice(0,5),d].join(""); if(full.length===6)setTimeout(()=>verify([...next.slice(0,5),d]),80); }};
  const handleKeyDown=(i,e)=>{ if(e.key==="Backspace"&&!code[i]&&i>0)inputs.current[i-1]?.focus(); };
  const verify=(c)=>{ const entered=(c||code).join(""); if(entered.length<6){setError("Veuillez saisir les 6 chiffres.");return;} if(entered===VALID_CODE){onSuccess(phone);}else{setShake(true);setError("Code incorrect. Veuillez réessayer.");setCode(["","","","","",""]);setTimeout(()=>{setShake(false);inputs.current[0]?.focus();},500);}};
  const resend=()=>{ setCode(["","","","","",""]); setError(""); setResent(true); inputs.current[0]?.focus(); setTimeout(()=>setResent(false),3000); };
  return (
    <div style={S.authPage}>
      <div style={S.authLogo}>⚡</div>
      <div style={S.authAppName}>ZAPPS</div>
      <div style={S.authTagline}>Messagerie instantanée</div>
      <div style={S.authTitle}>Code de vérification</div>
      <div style={S.authSub}>Code envoyé au <span style={{color:"#00ff99"}}>{phone}</span>.<br/>Saisissez les 6 chiffres reçus.</div>
      <div style={S.otpRow}>
        {code.map((d,i)=>(
          <div key={i} style={S.otpBox(!!d,shake,!!error)}>
            <input ref={el=>inputs.current[i]=el} type="tel" inputMode="numeric" maxLength={1} value={d}
              onChange={e=>handleChange(i,e.target.value)} onKeyDown={e=>handleKeyDown(i,e)}
              style={{width:"100%",height:"100%",background:"none",border:"none",outline:"none",textAlign:"center",fontSize:22,fontWeight:"bold",color:"#e8e8e8",fontFamily:"Roboto, sans-serif",cursor:"text"}}
              autoFocus={i===0}/>
          </div>
        ))}
      </div>
      {error  && <div style={S.authError}>{error}</div>}
      {resent && <div style={{...S.authError,color:"#00ff99"}}>✓ Code renvoyé !</div>}
      <button style={S.authBtn(code.every(d=>d))} onClick={()=>verify(null)}>Vérifier</button>
      <div style={{display:"flex",gap:24,marginTop:14}}>
        <span style={S.authLink} onClick={onBack}>← Changer de numéro</span>
        <span style={S.authLink} onClick={resend}>Renvoyer le code</span>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  ÉCRAN D'APPEL
// ═══════════════════════════════════════════════════════════════
function CallScreen({ friend, onHangup }) {
  const [elapsed, setElapsed] = useState(0);
  const timerRef = useRef(null);

  useEffect(() => {
    timerRef.current = setInterval(() => {
      setElapsed(prev => {
        if (prev + 1 >= CALL_DURATION) {
          clearInterval(timerRef.current);
          // auto-raccrocher après 1 minute
          setTimeout(() => onHangup(CALL_DURATION, "outgoing"), 300);
          return CALL_DURATION;
        }
        return prev + 1;
      });
    }, 1000);
    return () => clearInterval(timerRef.current);
  }, []);

  const color = avatarColor(friend.id);
  const mins  = Math.floor(elapsed / 60);
  const secs  = elapsed % 60;

  return (
    <div style={S.callScreen}>
      {/* Haut : avatar + nom + état */}
      <div style={S.callTop}>
        <div style={S.callAvatarWrap}>
          <div style={S.callAvatarRing1(color)}/>
          <div style={S.callAvatarRing2(color)}/>
          <div style={S.callAvatar(color)}>
            {friend.photo
              ? <img src={friend.photo} alt="" style={{width:"100%",height:"100%",objectFit:"cover",borderRadius:"50%"}}/>
              : friend.avatar}
          </div>
        </div>
        <div style={S.callName}>{friend.name}</div>
        <div style={S.callStatus}>Appel audio en cours…</div>
      </div>

      {/* Milieu : timer */}
      <div style={S.callTimer}>{pad2(mins)}:{pad2(secs)}</div>

      {/* Bas : bouton raccrocher */}
      <div style={S.callBottom}>
        <button style={S.hangupBtn}
          onClick={() => { clearInterval(timerRef.current); onHangup(elapsed, "outgoing"); }}
          onMouseEnter={e=>e.currentTarget.style.transform="scale(1.08)"}
          onMouseLeave={e=>e.currentTarget.style.transform="scale(1)"}>
          <PhoneOffIcon size={30} color="#fff"/>
        </button>
        <span style={S.hangupLabel}>Raccrocher</span>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  ONGLET HISTORIQUE APPELS
// ═══════════════════════════════════════════════════════════════
function CallsTab({ calls, friends }) {
  const getFriend = (id) => friends.find(f=>f.id===id) || { id, name:"Inconnu", avatar:"?", online:false };
  return (
    <div>
      {calls.length===0 && <p style={S.empty}>Aucun appel pour le moment.</p>}
      {calls.map(c=>{
        const f = getFriend(c.friendId);
        const isMissed = c.type==="missed";
        return (
          <div key={c.id} style={S.callItem}>
            {/* Icône type */}
            <div style={S.callIcon(c.type)}>
              {isMissed ? "📵" : "📞"}
            </div>
            {/* Avatar */}
            <AvatarComp user={f} size={42}/>
            {/* Infos */}
            <div style={{flex:1, minWidth:0}}>
              <div style={{...S.name, color:isMissed?"#ff6b6b":"#e8e8e8"}}>{f.name}</div>
              <div style={S.callMeta}>
                {isMissed ? "Appel manqué" : `Appel sortant · ${fmtDuration(c.duration)}`}
                {" · "}{fmtDate(c.ts)} {fmtTime(c.ts)}
              </div>
            </div>
            {/* Rappeler */}
            <div style={{color:"#00ff99", fontSize:11, cursor:"pointer", flexShrink:0}}>
              <PhoneIcon size={16} color="#00ff99"/>
            </div>
          </div>
        );
      })}
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  CHAT SCREEN
// ═══════════════════════════════════════════════════════════════
function ChatScreen({ friend, messages, onSend, onBack, onCall }) {
  const [text,setText]=useState("");
  const bottomRef=useRef(null);
  useEffect(()=>{ bottomRef.current?.scrollIntoView({behavior:"smooth"}); },[messages]);
  const handleSend=()=>{ const t=text.trim(); if(!t)return; onSend(t); setText(""); };
  return (
    <div style={{display:"flex",flexDirection:"column",height:"100%"}}>
      <div style={S.chatHeader}>
        <button style={S.backBtn} onClick={onBack}>←</button>
        <AvatarComp user={friend} showDot/>
        <div style={{flex:1}}>
          <div style={S.name}>{friend.name}</div>
          <div style={{fontSize:11,color:friend.online?"#00ff99":"#555"}}>{friend.online?"En ligne":"Hors ligne"}</div>
        </div>
        {/* Bouton appel audio */}
        <button style={S.callBtn} onClick={onCall} title="Appel audio"
          onMouseEnter={e=>e.currentTarget.style.background="#1a1a1a"}
          onMouseLeave={e=>e.currentTarget.style.background="none"}>
          <PhoneIcon size={20} color="#00ff99"/>
        </button>
      </div>
      <div style={{...S.body,...S.msgList}}>
        {messages.length===0 && <p style={S.empty}>Démarrez la conversation !</p>}
        {messages.map(m=>{
          const fromMe=m.from==="me";
          return (
            <div key={m.id} style={{alignSelf:fromMe?"flex-end":"flex-start",maxWidth:"75%"}}>
              <div style={S.bubble(fromMe)}>{m.text}</div>
              <div style={S.bubbleMeta(fromMe)}>{fmtTime(m.ts)}{fromMe&&" · Lu ✓✓"}</div>
            </div>
          );
        })}
        <div ref={bottomRef}/>
      </div>
      <div style={S.inputRow}>
        <input style={S.input} value={text} placeholder="Message…"
          onChange={e=>setText(e.target.value)} onKeyDown={e=>e.key==="Enter"&&handleSend()}/>
        <button style={S.sendBtn} onClick={handleSend}>➤</button>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  AUTRES ONGLETS
// ═══════════════════════════════════════════════════════════════
function MessagesTab({ friends, conversations, groups, onOpenChat, onOpenGroup }) {
  const allItems = [
    ...friends.map(f=>({type:"friend",data:f,key:f.id})),
    ...groups.map(g=>({type:"group",data:g,key:g.id})),
  ];
  const isEmpty = allItems.length===0;
  return (
    <div>
      {isEmpty && <p style={S.empty}>Aucune conversation.<br/>Ajoutez des amis ou créez un groupe.</p>}
      {allItems.map(item=>{
        if(item.type==="friend"){
          const f=item.data;
          const msgs=conversations[f.id]||[];
          const unread=msgs.filter(m=>m.from!=="me"&&!m.read).length;
          const last=msgs[msgs.length-1];
          return (
            <div key={f.id} style={S.listItem(unread>0)} onClick={()=>onOpenChat(f)}>
              <AvatarComp user={f} showDot/>
              <div style={{flex:1,minWidth:0}}>
                <div style={S.name}>{f.name}</div>
                <div style={S.preview}>{last?last.text:"Aucun message"}</div>
              </div>
              {unread>0 && <div style={S.badge}>{unread}</div>}
              {last && <div style={{color:"#444",fontSize:11,marginLeft:unread>0?4:"auto"}}>{fmtTime(last.ts)}</div>}
            </div>
          );
        } else {
          const g=item.data;
          const msgs=conversations[g.id]||[];
          const unread=msgs.filter(m=>m.from!=="me"&&!m.read).length;
          const last=msgs[msgs.length-1];
          const color=avatarColor(g.id);
          return (
            <div key={g.id} style={S.listItem(unread>0)} onClick={()=>onOpenGroup(g)}>
              <div style={S.avatarWrap}>
                <div style={S.groupAvatar(color)}>{g.name.slice(0,2).toUpperCase()}</div>
              </div>
              <div style={{flex:1,minWidth:0}}>
                <div style={{display:"flex",alignItems:"center",gap:6}}>
                  <div style={S.name}>{g.name}</div>
                  <span style={S.groupBadge}>👥 {g.members.length+1}</span>
                </div>
                <div style={S.preview}>{last?last.text:"Groupe créé"}</div>
              </div>
              {unread>0 && <div style={S.badge}>{unread}</div>}
            </div>
          );
        }
      })}
    </div>
  );
}

function StatusesTab({ me, friends, statuses, setStatuses, selected, setSelected }) {
  const fileRef=useRef(null);
  const allUsers=[me,...friends];
  const active=statuses.filter(s=>hoursLeft(s.createdAt)>0);
  const toggleSelect=(id)=>setSelected(prev=>prev.includes(id)?prev.filter(x=>x!==id):[...prev,id]);
  return (
    <div style={{position:"relative"}}>
      <input ref={fileRef} type="file" accept="image/*,video/*" style={{display:"none"}}
        onChange={e=>{ const f=e.target.files[0]; if(!f)return; const url=URL.createObjectURL(f); const type=f.type.startsWith("video")?"video":"image"; setStatuses(prev=>[{id:"s"+Date.now(),userId:"me",media:{url,type},caption:f.name,createdAt:Date.now()},...prev]); e.target.value=""; }}/>
      {active.length===0 && <p style={S.empty}>Aucun statut actif.<br/>Appuyez sur <b style={{color:"#00ff99"}}>+</b> pour publier.</p>}
      <div style={S.statusGrid}>
        {active.map(s=>{
          const user=allUsers.find(u=>u.id===s.userId); if(!user)return null;
          const isSel=selected.includes(s.id);
          const lp=useLongPress(()=>toggleSelect(s.id)); // eslint-disable-line
          return (
            <div key={s.id} style={S.statusCard(isSel)} {...lp}>
              {s.media?(s.media.type==="video"?<video src={s.media.url} style={S.statusMedia} muted playsInline/>:<img src={s.media.url} alt="" style={S.statusMedia}/>):<div style={S.statusPlaceholder(placeholderBg(s.id))}>{placeholderEmoji(s.id)}</div>}
              <div style={S.statusFooter}>
                <div style={{display:"flex",alignItems:"center",gap:5,marginBottom:3}}>
                  <div style={S.avatar(avatarColor(user.id),20)}>{user.avatar}</div>
                  <span style={{fontSize:11,fontWeight:"bold",color:"#bbb",overflow:"hidden",textOverflow:"ellipsis",whiteSpace:"nowrap",maxWidth:90}}>{user.name}</span>
                </div>
                {s.caption&&<div style={S.statusCaption}>{s.caption}</div>}
                <div style={S.statusTimeMeta}>⏳ {hoursLeft(s.createdAt)}h</div>
              </div>
              {isSel&&<div style={S.selBadge}>✓</div>}
            </div>
          );
        })}
      </div>
      <button style={S.fab} onClick={()=>fileRef.current.click()}>+</button>
    </div>
  );
}

function FriendsTab({ friends, setFriends, setConversations, selected, setSelected, showModal, setShowModal, groups, setGroups, onOpenGroup }) {
  const [query,setQuery]=useState("");
  const [showGroupModal,setShowGroupModal]=useState(false);
  const [groupName,setGroupName]=useState("");
  const [groupMembers,setGroupMembers]=useState([]);

  const addFriend=()=>{ const name=query.trim(); if(!name)return; const id="u"+Date.now(); const initials=name.split(" ").map(w=>w[0].toUpperCase()).join("").slice(0,2); setFriends(prev=>[...prev,{id,name,avatar:initials,online:false}]); setConversations(prev=>({...prev,[id]:[]})); setQuery(""); setShowModal(false); };
  const toggleSelect=(id)=>setSelected(prev=>prev.includes(id)?prev.filter(x=>x!==id):[...prev,id]);
  const toggleGroupMember=(id)=>setGroupMembers(prev=>prev.includes(id)?prev.filter(x=>x!==id):[...prev,id]);

  const createGroup=()=>{
    const name=groupName.trim(); if(!name||groupMembers.length===0)return;
    const id="g"+Date.now();
    setGroups(prev=>[...prev,{ id, name, adminId:"me", members:groupMembers, createdAt:Date.now() }]);
    setConversations(prev=>({...prev,[id]:[]}));
    setGroupName(""); setGroupMembers([]); setShowGroupModal(false);
  };

  return (
    <div style={{position:"relative",paddingBottom:70}}>
      {friends.length===0&&<p style={S.empty}>Aucun ami.<br/>Appuyez sur <b style={{color:"#00ff99"}}>+</b> pour en ajouter.</p>}
      {friends.map(f=>{ const isSel=selected.includes(f.id); const lp=useLongPress(()=>toggleSelect(f.id)); // eslint-disable-line
        return (
          <div key={f.id} style={S.friendItem(isSel)} {...lp}>
            <AvatarComp user={f} showDot/>
            <div style={{flex:1}}><div style={S.name}>{f.name}</div><div style={{fontSize:11,color:f.online?"#00ff99":"#555"}}>{f.online?"En ligne":"Hors ligne"}</div></div>
            {isSel&&<div style={{color:"#ff4444",fontSize:18}}>✓</div>}
          </div>
        );
      })}

      {/* Groupes existants */}
      {groups.length>0&&(
        <>
          <div style={{padding:"8px 16px 4px",fontSize:11,color:"#555",letterSpacing:1,borderBottom:"1px solid #1a1a1a"}}>GROUPES</div>
          {groups.map(g=>(
            <div key={g.id} style={{...S.friendItem(false),cursor:"pointer"}} onClick={()=>onOpenGroup(g)}>
              <div style={S.groupAvatar(avatarColor(g.id))}>{g.name.slice(0,2).toUpperCase()}</div>
              <div style={{flex:1}}>
                <div style={S.name}>{g.name}</div>
                <div style={{fontSize:11,color:"#555"}}>👥 {g.members.length+1} membres · {g.adminId==="me"?"Admin":"Membre"}</div>
              </div>
            </div>
          ))}
        </>
      )}

      {/* Bouton G — bas gauche */}
      <button style={S.fabGroup} onClick={()=>setShowGroupModal(true)} title="Créer un groupe">G</button>
      {/* Bouton + — bas droite */}
      <button style={S.fab} onClick={()=>setShowModal(true)}>+</button>

      {/* Modal ajouter ami */}
      {showModal&&(
        <div style={S.modal} onClick={e=>e.target===e.currentTarget&&setShowModal(false)}>
          <div style={S.modalBox}>
            <div style={S.modalTitle}>Ajouter un ami</div>
            <input style={S.modalInput} value={query} placeholder="Nom complet…" onChange={e=>setQuery(e.target.value)} onKeyDown={e=>e.key==="Enter"&&addFriend()} autoFocus/>
            <button style={S.modalConfirm} onClick={addFriend}>Ajouter</button>
            <button style={S.modalCancel} onClick={()=>setShowModal(false)}>Annuler</button>
          </div>
        </div>
      )}

      {/* Modal créer groupe */}
      {showGroupModal&&(
        <div style={S.modal} onClick={e=>e.target===e.currentTarget&&setShowGroupModal(false)}>
          <div style={{...S.modalBox,maxHeight:"80vh",overflow:"hidden",display:"flex",flexDirection:"column"}}>
            <div style={S.modalTitle}>Nouveau groupe</div>
            <input style={S.modalInput} value={groupName} placeholder="Nom du groupe…"
              onChange={e=>setGroupName(e.target.value)} autoFocus/>
            <div style={{fontSize:12,color:"#555",margin:"4px 0 6px"}}>Sélectionner des membres ({groupMembers.length} choisi{groupMembers.length>1?"s":""})</div>
            {friends.length===0&&<div style={{color:"#555",fontSize:12,padding:"8px 0"}}>Aucun ami disponible.</div>}
            <div style={{overflowY:"auto",flex:1,marginBottom:4}}>
              {friends.map(f=>{
                const checked=groupMembers.includes(f.id);
                return (
                  <div key={f.id} style={S.checkItem(checked)} onClick={()=>toggleGroupMember(f.id)}>
                    <div style={S.checkBox(checked)}>{checked?"✓":""}</div>
                    <AvatarComp user={f} size={34}/>
                    <div style={S.name}>{f.name}</div>
                  </div>
                );
              })}
            </div>
            <button style={S.modalConfirm} onClick={createGroup}
              disabled={!groupName.trim()||groupMembers.length===0}>
              Créer le groupe
            </button>
            <button style={S.modalCancel} onClick={()=>{ setShowGroupModal(false); setGroupName(""); setGroupMembers([]); }}>Annuler</button>
          </div>
        </div>
      )}
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  PARAMÈTRES
// ═══════════════════════════════════════════════════════════════
function SettingsPage({ me, setMe, friends, setFriends, onBack, onLogout }) {
  const [editMode,setEditMode]=useState(false); const [editName,setEditName]=useState(me.name); const [editPhone,setEditPhone]=useState(me.phone); const [manageFriends,setManageFriends]=useState(false); const photoRef=useRef(null);
  const saveProfile=()=>{ const name=editName.trim()||me.name; const initials=name.split(" ").map(w=>w[0].toUpperCase()).join("").slice(0,2); setMe(prev=>({...prev,name,avatar:initials,phone:editPhone.trim()||prev.phone})); setEditMode(false); };
  const handlePhotoChange=(e)=>{ const file=e.target.files[0]; if(!file)return; setMe(prev=>({...prev,photo:URL.createObjectURL(file)})); e.target.value=""; };
  const removeFriend=(id)=>setFriends(prev=>prev.filter(f=>f.id!==id));
  return (
    <div style={S.settingsPage}>
      <div style={S.header}>
        <button style={S.backBtn} onClick={onBack}>←</button>
        <span style={{fontWeight:"bold",fontSize:15,letterSpacing:1}}>Paramètres</span>
        {editMode?<button style={{...S.modalConfirm,padding:"5px 14px",fontSize:12}} onClick={saveProfile}>Sauvegarder</button>:<span style={{width:80}}/>}
      </div>
      <div style={S.settingsTop}>
        <input ref={photoRef} type="file" accept="image/*" style={{display:"none"}} onChange={handlePhotoChange}/>
        <div style={S.profilePhotoBig(avatarColor(me.id))} onClick={()=>photoRef.current.click()}>
          {me.photo?<img src={me.photo} alt="" style={S.profilePhotoImg}/>:<span>{me.avatar}</span>}
          <div style={S.editOverlay}>📷</div>
        </div>
        {editMode?(
          <div style={{display:"flex",flexDirection:"column",gap:10,width:"100%",maxWidth:280}}>
            <input style={S.modalInput} value={editName} placeholder="Nom complet" onChange={e=>setEditName(e.target.value)} autoFocus/>
            <input style={S.modalInput} value={editPhone} placeholder="Numéro" onChange={e=>setEditPhone(e.target.value)}/>
          </div>
        ):(<><div style={S.profileName}>{me.name}</div><div style={S.profilePhone}>{me.phone}</div></>)}
      </div>
      <div style={S.settingsBottom}>
        {!manageFriends?(
          <>
            <div style={S.settingsOption(false)} onClick={()=>setEditMode(v=>!v)}>
              <span style={S.settingsIcon}>✏️</span><span style={S.settingsLabel}>{editMode?"Annuler":"Modifier le profil"}</span><span style={S.settingsChevron}>›</span>
            </div>
            <div style={S.settingsOption(false)} onClick={()=>setManageFriends(true)}>
              <span style={S.settingsIcon}>👥</span><span style={S.settingsLabel}>Gérer les amis</span>
              <span style={S.settingsChevron}><span style={{color:"#555",fontSize:11,marginRight:6}}>{friends.length}</span>›</span>
            </div>
            <div style={S.settingsOption(true)} onClick={onLogout}>
              <span style={S.settingsIcon}>🚪</span><span style={S.settingsLabel}>Se déconnecter</span><span style={S.settingsChevron}>›</span>
            </div>
          </>
        ):(
          <div style={{display:"flex",flexDirection:"column",height:"100%"}}>
            <div style={{display:"flex",alignItems:"center",padding:"12px 16px",borderBottom:"1px solid #222",gap:10}}>
              <button style={S.backBtn} onClick={()=>setManageFriends(false)}>←</button>
              <span style={{fontWeight:"bold"}}>Mes amis ({friends.length})</span>
            </div>
            <div style={{overflowY:"auto",flex:1}}>
              {friends.length===0&&<p style={S.empty}>Aucun ami.</p>}
              {friends.map(f=>(
                <div key={f.id} style={{...S.friendItem(false),cursor:"default"}}>
                  <AvatarComp user={f} showDot size={38}/>
                  <div style={{flex:1}}><div style={S.name}>{f.name}</div><div style={{fontSize:11,color:f.online?"#00ff99":"#555"}}>{f.online?"En ligne":"Hors ligne"}</div></div>
                  <button style={{background:"none",border:"1px solid #2a1a1a",borderRadius:6,padding:"4px 10px",color:"#ff4444",cursor:"pointer",fontFamily:"inherit",fontSize:12}} onClick={()=>removeFriend(f.id)}>Retirer</button>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}


// ═══════════════════════════════════════════════════════════════
//  CHAT DE GROUPE
// ═══════════════════════════════════════════════════════════════
function GroupChatScreen({ group, messages, friends, onSend, onBack, onUpdateGroup }) {
  const [text,setText]=useState("");
  const [showInfo,setShowInfo]=useState(false);
  const [addMemberSel,setAddMemberSel]=useState([]);
  const bottomRef=useRef(null);
  const isAdmin = group.adminId==="me";
  useEffect(()=>{ bottomRef.current?.scrollIntoView({behavior:"smooth"}); },[messages]);
  const handleSend=()=>{ const t=text.trim(); if(!t)return; onSend(t); setText(""); };

  // Membres actuels (objets complets)
  const allMemberIds=[...group.members,"me"];
  const getMemberName=(id)=>{ if(id==="me")return "Moi"; const f=friends.find(x=>x.id===id); return f?f.name:"Inconnu"; };
  const getMemberAvatar=(id)=>{ if(id==="me")return {id:"me",avatar:"M",online:true}; return friends.find(x=>x.id===id)||{id,avatar:"?",online:false}; };

  // Amis non membres (pour ajout)
  const nonMembers=friends.filter(f=>!group.members.includes(f.id));
  const toggleAdd=(id)=>setAddMemberSel(prev=>prev.includes(id)?prev.filter(x=>x!==id):[...prev,id]);
  const confirmAdd=()=>{ if(addMemberSel.length===0)return; onUpdateGroup({...group,members:[...group.members,...addMemberSel]}); setAddMemberSel([]); };
  const removeMember=(id)=>onUpdateGroup({...group,members:group.members.filter(m=>m!==id)});

  return (
    <div style={{display:"flex",flexDirection:"column",height:"100%"}}>
      {/* Header */}
      <div style={S.chatHeader}>
        <button style={S.backBtn} onClick={onBack}>←</button>
        <div style={S.groupAvatar(avatarColor(group.id))} onClick={()=>setShowInfo(v=>!v)}>
          {group.name.slice(0,2).toUpperCase()}
        </div>
        <div style={{flex:1,cursor:"pointer"}} onClick={()=>setShowInfo(v=>!v)}>
          <div style={S.name}>{group.name}</div>
          <div style={{fontSize:11,color:"#555"}}>👥 {allMemberIds.length} membres</div>
        </div>
        {isAdmin&&(
          <button style={{...S.callBtn,color:"#00ff99",fontSize:14}} onClick={()=>setShowInfo(v=>!v)} title="Gérer le groupe">⚙️</button>
        )}
      </div>

      {/* Panneau info/gestion */}
      {showInfo&&(
        <div style={S.groupInfoPanel}>
          <div style={{...S.chatHeader,borderBottom:"1px solid #222"}}>
            <button style={S.backBtn} onClick={()=>setShowInfo(false)}>←</button>
            <span style={{fontWeight:"bold",fontSize:15,flex:1}}>{group.name}</span>
            {isAdmin&&<span style={{fontSize:11,background:"#00ff9922",color:"#00ff99",border:"1px solid #00ff9944",borderRadius:6,padding:"2px 8px"}}>Admin</span>}
          </div>
          <div style={{overflowY:"auto",flex:1}}>
            <div style={{padding:"10px 16px 4px",fontSize:11,color:"#555",letterSpacing:1}}>MEMBRES ({allMemberIds.length})</div>
            {allMemberIds.map(id=>{
              const u=getMemberAvatar(id);
              return (
                <div key={id} style={S.memberRow}>
                  <AvatarComp user={u} size={38}/>
                  <div style={{flex:1}}>
                    <div style={S.name}>{getMemberName(id)}</div>
                    {id===group.adminId&&<div style={{fontSize:10,color:"#00ff99"}}>Administrateur</div>}
                  </div>
                  {isAdmin&&id!=="me"&&(
                    <button style={{background:"none",border:"1px solid #2a1a1a",borderRadius:6,padding:"3px 8px",color:"#ff4444",cursor:"pointer",fontFamily:"inherit",fontSize:11}}
                      onClick={()=>removeMember(id)}>Retirer</button>
                  )}
                </div>
              );
            })}

            {/* Ajouter des membres (admin seulement) */}
            {isAdmin&&nonMembers.length>0&&(
              <>
                <div style={{padding:"10px 16px 4px",fontSize:11,color:"#555",letterSpacing:1,borderTop:"1px solid #1a1a1a",marginTop:8}}>AJOUTER DES MEMBRES</div>
                {nonMembers.map(f=>{
                  const checked=addMemberSel.includes(f.id);
                  return (
                    <div key={f.id} style={S.checkItem(checked)} onClick={()=>toggleAdd(f.id)}>
                      <div style={S.checkBox(checked)}>{checked?"✓":""}</div>
                      <AvatarComp user={f} size={34}/>
                      <div style={S.name}>{f.name}</div>
                    </div>
                  );
                })}
                {addMemberSel.length>0&&(
                  <div style={{padding:"12px 16px"}}>
                    <button style={S.modalConfirm} onClick={confirmAdd}>
                      Ajouter {addMemberSel.length} membre{addMemberSel.length>1?"s":""}
                    </button>
                  </div>
                )}
              </>
            )}
          </div>
        </div>
      )}

      {/* Messages */}
      <div style={{...S.body,...S.msgList}}>
        {messages.length===0&&<p style={S.empty}>Démarrez la discussion de groupe !</p>}
        {messages.map(m=>{
          const fromMe=m.from==="me";
          return (
            <div key={m.id} style={{alignSelf:fromMe?"flex-end":"flex-start",maxWidth:"75%"}}>
              {!fromMe&&<div style={{fontSize:10,color:"#555",marginBottom:2,marginLeft:2}}>{getMemberName(m.from)}</div>}
              <div style={S.bubble(fromMe)}>{m.text}</div>
              <div style={S.bubbleMeta(fromMe)}>{fmtTime(m.ts)}{fromMe&&" · Lu ✓✓"}</div>
            </div>
          );
        })}
        <div ref={bottomRef}/>
      </div>

      {/* Input */}
      <div style={S.inputRow}>
        <input style={S.input} value={text} placeholder="Message au groupe…"
          onChange={e=>setText(e.target.value)} onKeyDown={e=>e.key==="Enter"&&handleSend()}/>
        <button style={S.sendBtn} onClick={handleSend}>➤</button>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════
//  APP PRINCIPALE
// ═══════════════════════════════════════════════════════════════
export default function App() {
  const [screen, setScreen]       = useState("splash");  // splash|phone|otp|app
  const [authPhone, setAuthPhone] = useState("");

  const [me, setMe]               = useState({ id:"me", name:"", avatar:"", phone:"", photo:null });
  const [tab, setTab]             = useState("messages");
  const [friends, setFriends]     = useState(INITIAL_FRIENDS);
  const [conversations, setConversations] = useState(INITIAL_CONVERSATIONS);
  const [statuses, setStatuses]   = useState(INITIAL_STATUSES);
  const [calls, setCalls]         = useState(INITIAL_CALLS);
  const [groups, setGroups]       = useState(INITIAL_GROUPS);

  const [openChat, setOpenChat]   = useState(null);    // ami en cours de chat
  const [openGroup, setOpenGroup] = useState(null);    // groupe en cours de chat
  const [activeCall, setActiveCall] = useState(null);  // ami en cours d'appel
  const [showSettings, setShowSettings] = useState(false);
  const [selectedFriends, setSelectedFriends]   = useState([]);
  const [selectedStatuses, setSelectedStatuses] = useState([]);
  const [showFriendModal, setShowFriendModal]   = useState(false);

  const handleAuthSuccess = (phone) => {
    const initials = phone.slice(-4,-2);
    setMe({ id:"me", name:"Mon Compte", avatar:initials, phone, photo:null });
    setScreen("app");
  };
  const handleLogout = () => {
    setScreen("phone"); setAuthPhone(""); setMe({ id:"me", name:"", avatar:"", phone:"", photo:null });
    setShowSettings(false); setOpenChat(null); setActiveCall(null); setOpenGroup(null);
  };

  // Lancer un appel depuis le chat
  const handleStartCall = (friend) => { setActiveCall(friend); };

  // Fin d'appel (raccroché ou auto-timeout)
  const handleHangup = (duration, type) => {
    if (activeCall) {
      setCalls(prev => [{
        id: "c"+Date.now(), friendId: activeCall.id,
        type, duration, ts: Date.now(),
      }, ...prev]);
    }
    setActiveCall(null);
  };

  // ── Écrans auth / splash
  if (screen==="splash") return <div style={S.root}><SplashScreen onDone={()=>setScreen("phone")}/></div>;
  if (screen==="phone")  return <div style={S.root}><PhoneScreen onNext={p=>{ setAuthPhone(p); setScreen("otp"); }}/></div>;
  if (screen==="otp")    return <div style={S.root}><OtpScreen phone={authPhone} onSuccess={handleAuthSuccess} onBack={()=>setScreen("phone")}/></div>;
  if (showSettings)      return <div style={S.root}><SettingsPage me={me} setMe={setMe} friends={friends} setFriends={setFriends} onBack={()=>setShowSettings(false)} onLogout={handleLogout}/></div>;

  // ── App
  const handleOpenChat = (friend) => {
    setConversations(prev=>({...prev,[friend.id]:(prev[friend.id]||[]).map(m=>({...m,read:true}))}));
    setOpenChat(friend);
  };
  const handleSend = (text) => {
    setConversations(prev=>({...prev,[openChat.id]:[...(prev[openChat.id]||[]),{id:Date.now(),from:"me",text,ts:Date.now(),read:true}]}));
  };
  const handleGroupSend = (text) => {
    if(!openGroup)return;
    setConversations(prev=>({...prev,[openGroup.id]:[...(prev[openGroup.id]||[]),{id:Date.now(),from:"me",text,ts:Date.now(),read:true}]}));
  };
  const handleUpdateGroup = (updatedGroup) => {
    setGroups(prev=>prev.map(g=>g.id===updatedGroup.id?updatedGroup:g));
    setOpenGroup(updatedGroup);
  };
  const deleteSelected = () => {
    if(tab==="friends"&&selectedFriends.length>0){ setFriends(prev=>prev.filter(f=>!selectedFriends.includes(f.id))); setSelectedFriends([]); }
    if(tab==="statuses"&&selectedStatuses.length>0){ setStatuses(prev=>prev.filter(s=>!selectedStatuses.includes(s.id))); setSelectedStatuses([]); }
  };
  const selCount = tab==="friends" ? selectedFriends.length : selectedStatuses.length;
  const hasSelection = !openChat && !openGroup && selCount>0;
  const totalUnread = friends.reduce((acc,f)=>{ const msgs=conversations[f.id]||[]; return acc+msgs.filter(m=>m.from!=="me"&&!m.read).length; },0);
  const switchTab = (id)=>{ setTab(id); setSelectedFriends([]); setSelectedStatuses([]); };

  const tabs = [
    { id:"messages", label:`💬${totalUnread>0?` (${totalUnread})`:""}` },
    { id:"statuses",  label:"📸 Statuts" },
    { id:"friends",   label:"👥 Amis" },
    { id:"calls",     label:`📞 Appels` },
  ];

  // ── Swipe horizontal entre onglets ────────────────────────────
  const tabIds = tabs.map(t=>t.id);
  const tabIndex = tabIds.indexOf(tab);
  const swipeRef = useRef(null);
  const touchStartX = useRef(null);
  const touchStartY = useRef(null);
  const isDragging  = useRef(false);
  const [swipeDelta, setSwipeDelta] = useState(0); // px décalage en cours

  const onTouchStart = (e) => {
    if(openChat||openGroup||activeCall) return;
    touchStartX.current = e.touches[0].clientX;
    touchStartY.current = e.touches[0].clientY;
    isDragging.current = false;
  };

  const onTouchMove = (e) => {
    if(openChat||openGroup||activeCall) return;
    if(touchStartX.current===null) return;
    const dx = e.touches[0].clientX - touchStartX.current;
    const dy = e.touches[0].clientY - touchStartY.current;
    // Détecter swipe horizontal vs scroll vertical
    if(!isDragging.current && Math.abs(dx) < Math.abs(dy)) return; // scroll vertical prioritaire
    if(Math.abs(dx) > 8) isDragging.current = true;
    if(!isDragging.current) return;
    // Résistance aux bords
    const atStart = tabIndex===0 && dx>0;
    const atEnd   = tabIndex===tabIds.length-1 && dx<0;
    const factor  = (atStart||atEnd) ? 0.25 : 1;
    setSwipeDelta(dx * factor);
    e.preventDefault();
  };

  const onTouchEnd = (e) => {
    if(!isDragging.current){ touchStartX.current=null; return; }
    const dx = swipeDelta;
    const threshold = 60; // px minimum pour changer d'onglet
    if(dx < -threshold && tabIndex < tabIds.length-1){
      switchTab(tabIds[tabIndex+1]);
    } else if(dx > threshold && tabIndex > 0){
      switchTab(tabIds[tabIndex-1]);
    }
    setSwipeDelta(0);
    touchStartX.current=null;
    isDragging.current=false;
  };

  // Largeur viewport pour calcul offset
  const vw = typeof window!=="undefined" ? window.innerWidth : 420;
  const clampedVw = Math.min(vw, 420);

  return (
    <div style={S.root}>
      {/* HEADER */}
      <div style={S.header}>
        <span style={S.headerTitle}>⚡ Zapps</span>
        <div style={{display:"flex",alignItems:"center",gap:8}}>
          {hasSelection ? (
            <button style={S.deleteBtn} onClick={deleteSelected}>🗑️ Supprimer ({selCount})</button>
          ) : (
            <button style={S.gearBtn} onClick={()=>setShowSettings(true)} title="Paramètres"
              onMouseEnter={e=>e.currentTarget.style.background="#1a1a1a"}
              onMouseLeave={e=>e.currentTarget.style.background="none"}>
              <GearIcon size={20} color="#666"/>
            </button>
          )}
        </div>
      </div>

      {/* BODY */}
      <div
        ref={swipeRef}
        onTouchStart={onTouchStart}
        onTouchMove={onTouchMove}
        onTouchEnd={onTouchEnd}
        style={{...S.body, overflow:(openChat||openGroup)?"auto":"hidden"}}
      >
        {/* Écran d'appel */}
        {activeCall && <CallScreen friend={activeCall} onHangup={handleHangup}/>}

        {/* Vue chat individuel */}
        {openChat && (
          <ChatScreen
            friend={openChat}
            messages={conversations[openChat.id]||[]}
            onSend={handleSend}
            onBack={()=>setOpenChat(null)}
            onCall={()=>handleStartCall(openChat)}
          />
        )}

        {/* Vue chat groupe */}
        {openGroup && (
          <GroupChatScreen
            group={openGroup}
            messages={conversations[openGroup.id]||[]}
            friends={friends}
            onSend={handleGroupSend}
            onBack={()=>setOpenGroup(null)}
            onUpdateGroup={handleUpdateGroup}
          />
        )}

        {/* Carrousel des onglets (visible seulement hors chat) */}
        {!openChat && !openGroup && (
          <div style={{
            display:"flex",
            width:`${tabIds.length * 100}%`,
            height:"100%",
            transform:`translateX(calc(${-tabIndex * (100 / tabIds.length)}% + ${swipeDelta}px))`,
            transition: swipeDelta===0 ? "transform 0.28s cubic-bezier(0.25,0.46,0.45,0.94)" : "none",
            willChange:"transform",
          }}>
            {/* Messages */}
            <div style={{width:`${100/tabIds.length}%`,flexShrink:0,overflowY:"auto",height:"100%"}}>
              <MessagesTab friends={friends} conversations={conversations} groups={groups} onOpenChat={handleOpenChat} onOpenGroup={setOpenGroup}/>
            </div>
            {/* Statuts */}
            <div style={{width:`${100/tabIds.length}%`,flexShrink:0,overflowY:"auto",height:"100%"}}>
              <StatusesTab me={me} friends={friends} statuses={statuses} setStatuses={setStatuses} selected={selectedStatuses} setSelected={setSelectedStatuses}/>
            </div>
            {/* Amis */}
            <div style={{width:`${100/tabIds.length}%`,flexShrink:0,overflowY:"auto",height:"100%"}}>
              <FriendsTab friends={friends} setFriends={setFriends} setConversations={setConversations} selected={selectedFriends} setSelected={setSelectedFriends} showModal={showFriendModal} setShowModal={setShowFriendModal} groups={groups} setGroups={setGroups} onOpenGroup={setOpenGroup}/>
            </div>
            {/* Appels */}
            <div style={{width:`${100/tabIds.length}%`,flexShrink:0,overflowY:"auto",height:"100%"}}>
              <CallsTab calls={calls} friends={friends}/>
            </div>
          </div>
        )}
      </div>

      {/* Indicateurs de position swipe */}
      {!openChat && !openGroup && !activeCall && swipeDelta!==0 && (
        <div style={{display:"flex",justifyContent:"center",gap:5,padding:"4px 0",background:"#0d0d0d",flexShrink:0}}>
          {tabIds.map((id,i)=>(
            <div key={id} style={{
              width: i===tabIndex?20:6, height:6, borderRadius:3,
              background: i===tabIndex?"#00ff99":"#333",
              transition:"all 0.2s",
            }}/>
          ))}
        </div>
      )}
      {/* NAV */}
      {!openChat && !openGroup && !activeCall && (
        <div style={S.nav}>
          {tabs.map((t,i)=>(
            <button key={t.id} style={S.navBtn(tab===t.id)} onClick={()=>switchTab(t.id)}>
              {t.label}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
