import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const OpenWorldGameApp());
}

class OpenWorldGameApp extends StatelessWidget {
  const OpenWorldGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Street Rush 3D',
      home: GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enforceFullscreenLandscape();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B1020))
      ..loadHtmlString(_gameHtml);
  }

  void _enforceFullscreenLandscape() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _enforceFullscreenLandscape();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        bottom: false,
        left: false,
        right: false,
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}

const String _gameHtml = r'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
<title>Street Rush 3D</title>
<style>
  * {
    box-sizing: border-box;
    -webkit-tap-highlight-color: transparent;
    user-select: none;
    -webkit-user-select: none;
    touch-action: none;
  }
  html, body {
    margin: 0;
    padding: 0;
    width: 100%;
    height: 100%;
    overflow: hidden;
    background: #0b1020;
    font-family: 'Segoe UI', Roboto, Arial, sans-serif;
    color: #fff;
  }
  #glCanvas {
    position: fixed;
    inset: 0;
    width: 100%;
    height: 100%;
    display: block;
  }
  #uiLayer {
    position: fixed;
    inset: 0;
    pointer-events: none;
  }
  #minimapWrap {
    position: absolute;
    top: 12px;
    left: 14px;
    width: 108px;
    height: 108px;
    border-radius: 14px;
    border: 2px solid rgba(255,255,255,0.45);
    background: rgba(12, 16, 28, 0.72);
    overflow: hidden;
    box-shadow: 0 4px 16px rgba(0,0,0,0.45);
  }
  #minimap {
    width: 100%;
    height: 100%;
    display: block;
  }
  #hudRight {
    position: absolute;
    top: 12px;
    right: 14px;
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 6px;
  }
  .hudRow {
    display: flex;
    align-items: center;
    gap: 8px;
    background: rgba(10, 14, 24, 0.65);
    padding: 5px 10px;
    border-radius: 10px;
    border: 1px solid rgba(255,255,255,0.18);
    backdrop-filter: blur(4px);
  }
  #hpBarBg {
    width: 110px;
    height: 10px;
    background: rgba(255,255,255,0.18);
    border-radius: 5px;
    overflow: hidden;
  }
  #hpBarFill {
    width: 100%;
    height: 100%;
    background: linear-gradient(90deg, #ef4444, #22c55e);
    transition: width 0.1s linear;
  }
  #cashText {
    font-weight: 800;
    font-size: 14px;
    color: #4ade80;
    letter-spacing: 0.4px;
  }
  #starsText {
    font-size: 14px;
    color: #facc15;
    letter-spacing: 2px;
  }
  #weaponBadge {
    font-size: 12px;
    font-weight: 700;
    color: #93c5fd;
  }
  #fpsBadge {
    font-size: 11px;
    color: #cbd5e1;
    font-weight: 600;
  }
  #speedo {
    position: absolute;
    bottom: 14px;
    left: 50%;
    transform: translateX(-50%);
    background: rgba(10, 14, 24, 0.72);
    border: 1px solid rgba(255,255,255,0.22);
    padding: 5px 14px;
    border-radius: 14px;
    font-size: 14px;
    font-weight: 800;
    color: #38bdf8;
    display: none;
  }
  #joyBase {
    position: absolute;
    left: 28px;
    bottom: 24px;
    width: 124px;
    height: 124px;
    border-radius: 50%;
    background: rgba(255,255,255,0.10);
    border: 2px solid rgba(255,255,255,0.35);
    display: flex;
    align-items: center;
    justify-content: center;
  }
  #joyKnob {
    width: 52px;
    height: 52px;
    border-radius: 50%;
    background: radial-gradient(circle at 35% 35%, #ffffff, #94a3b8);
    box-shadow: 0 4px 12px rgba(0,0,0,0.45);
    transform: translate(0px, 0px);
  }
  #steerWrap {
    position: absolute;
    left: 22px;
    bottom: 24px;
    display: none;
    gap: 14px;
  }
  .steerBtn {
    width: 78px;
    height: 78px;
    border-radius: 18px;
    background: rgba(15, 23, 42, 0.65);
    border: 2px solid rgba(255,255,255,0.42);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 28px;
    font-weight: 900;
    color: #fff;
  }
  .steerBtn.active {
    background: rgba(56, 189, 248, 0.55);
    border-color: #38bdf8;
    transform: scale(0.95);
  }
  .actBtn {
    position: absolute;
    border-radius: 50%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    font-weight: 800;
    color: #fff;
    border: 2px solid rgba(255,255,255,0.45);
    box-shadow: 0 4px 14px rgba(0,0,0,0.45);
    text-align: center;
    line-height: 1.05;
  }
  .actBtn.active {
    transform: scale(0.93);
    filter: brightness(1.25);
  }
  #btnFire {
    right: 26px;
    bottom: 24px;
    width: 86px;
    height: 86px;
    background: radial-gradient(circle, rgba(239,68,68,0.85), rgba(185,28,28,0.85));
    font-size: 15px;
  }
  #btnJumpBrake {
    right: 126px;
    bottom: 26px;
    width: 68px;
    height: 68px;
    background: rgba(30, 41, 59, 0.78);
    font-size: 12px;
  }
  #btnGas {
    right: 126px;
    bottom: 106px;
    width: 68px;
    height: 68px;
    background: rgba(22, 163, 74, 0.82);
    font-size: 13px;
    display: none;
  }
  #btnWeapon {
    right: 34px;
    bottom: 124px;
    width: 62px;
    height: 62px;
    background: rgba(37, 99, 235, 0.78);
    font-size: 11px;
  }
  #btnCar {
    right: 206px;
    bottom: 32px;
    width: 72px;
    height: 72px;
    background: linear-gradient(135deg, rgba(250,204,21,0.92), rgba(234,88,12,0.92));
    color: #111827;
    font-size: 12px;
    display: none;
  }
  #crosshair {
    position: absolute;
    left: 50%;
    top: 45%;
    width: 14px;
    height: 14px;
    margin-left: -7px;
    margin-top: -7px;
    border: 2px solid rgba(255,255,255,0.65);
    border-radius: 50%;
  }
  #crosshair::after {
    content: '';
    position: absolute;
    left: 50%;
    top: 50%;
    width: 3px;
    height: 3px;
    margin: -1.5px 0 0 -1.5px;
    background: #ef4444;
    border-radius: 50%;
  }
  #toast {
    position: absolute;
    top: 58px;
    left: 50%;
    transform: translateX(-50%);
    background: rgba(0,0,0,0.72);
    padding: 6px 14px;
    border-radius: 12px;
    font-size: 13px;
    font-weight: 700;
    color: #fde047;
    opacity: 0;
    transition: opacity 0.25s;
  }
</style>
</head>
<body>
<canvas id="glCanvas"></canvas>

<div id="uiLayer">
  <div id="minimapWrap"><canvas id="minimap" width="120" height="120"></canvas></div>
  <div id="crosshair"></div>
  <div id="toast"></div>

  <div id="hudRight">
    <div class="hudRow">
      <div id="hpBarBg"><div id="hpBarFill"></div></div>
      <span id="cashText">$0</span>
      <span id="fpsBadge">60 FPS</span>
    </div>
    <div class="hudRow">
      <span id="starsText">☆☆☆☆☆</span>
      <span id="weaponBadge">PISTOL</span>
    </div>
  </div>

  <div id="speedo">0 KM/H</div>

  <div id="joyBase"><div id="joyKnob"></div></div>

  <div id="steerWrap">
    <div class="steerBtn" id="btnLeft">◀</div>
    <div class="steerBtn" id="btnRight">▶</div>
  </div>

  <div class="actBtn" id="btnFire">FIRE</div>
  <div class="actBtn" id="btnJumpBrake">JUMP</div>
  <div class="actBtn" id="btnGas">GAS</div>
  <div class="actBtn" id="btnWeapon">WEAPON</div>
  <div class="actBtn" id="btnCar">ENTER<br>CAR</div>
</div>

<script>
(() => {
  'use strict';

  const canvas = document.getElementById('glCanvas');
  const gl = canvas.getContext('webgl', { antialias: true, powerPreference: 'high-performance' });
  if (!gl) { alert('WebGL not supported'); return; }

  const VS_SRC = `
    attribute vec3 aPos;
    attribute vec3 aNorm;
    attribute vec3 aCol;
    uniform mat4 uProj;
    uniform mat4 uView;
    uniform mat4 uModel;
    uniform vec3 uTint;
    varying vec3 vColor;
    varying float vDist;
    void main() {
      vec4 worldPos = uModel * vec4(aPos, 1.0);
      vec4 viewPos = uView * worldPos;
      gl_Position = uProj * viewPos;
      vec3 n = normalize((uModel * vec4(aNorm, 0.0)).xyz);
      vec3 lightDir = normalize(vec3(0.55, 0.82, 0.35));
      float diff = max(dot(n, lightDir), 0.0);
      float light = 0.42 + diff * 0.62;
      vColor = aCol * uTint * light;
      vDist = -viewPos.z;
    }
  `;

  const FS_SRC = `
    precision mediump float;
    varying vec3 vColor;
    varying float vDist;
    uniform vec3 uFogColor;
    void main() {
      float fog = clamp((vDist - 85.0) / 150.0, 0.0, 1.0);
      vec3 col = mix(vColor, uFogColor, fog);
      gl_FragColor = vec4(col, 1.0);
    }
  `;

  function compileShader(type, src) {
    const s = gl.createShader(type);
    gl.shaderSource(s, src);
    gl.compileShader(s);
    return s;
  }

  const prog = gl.createProgram();
  gl.attachShader(prog, compileShader(gl.VERTEX_SHADER, VS_SRC));
  gl.attachShader(prog, compileShader(gl.FRAGMENT_SHADER, FS_SRC));
  gl.linkProgram(prog);
  gl.useProgram(prog);

  const loc = {
    aPos: gl.getAttribLocation(prog, 'aPos'),
    aNorm: gl.getAttribLocation(prog, 'aNorm'),
    aCol: gl.getAttribLocation(prog, 'aCol'),
    uProj: gl.getUniformLocation(prog, 'uProj'),
    uView: gl.getUniformLocation(prog, 'uView'),
    uModel: gl.getUniformLocation(prog, 'uModel'),
    uTint: gl.getUniformLocation(prog, 'uTint'),
    uFogColor: gl.getUniformLocation(prog, 'uFogColor'),
  };

  gl.enableVertexAttribArray(loc.aPos);
  gl.enableVertexAttribArray(loc.aNorm);
  gl.enableVertexAttribArray(loc.aCol);
  gl.enable(gl.DEPTH_TEST);
  gl.enable(gl.CULL_FACE);

  const FOG_COLOR = [0.56, 0.76, 0.94];
  gl.clearColor(FOG_COLOR[0], FOG_COLOR[1], FOG_COLOR[2], 1.0);
  gl.uniform3fv(loc.uFogColor, FOG_COLOR);

  function mat4Perspective(out, fov, aspect, near, far) {
    const f = 1.0 / Math.tan(fov * 0.5);
    const nf = 1.0 / (near - far);
    out.fill(0);
    out[0] = f / aspect;
    out[5] = f;
    out[10] = (far + near) * nf;
    out[11] = -1;
    out[14] = 2 * far * near * nf;
  }

  function mat4LookAt(out, ex, ey, ez, cx, cy, cz) {
    let fx = cx - ex, fy = cy - ey, fz = cz - ez;
    let fl = Math.hypot(fx, fy, fz) || 1;
    fx /= fl; fy /= fl; fz /= fl;

    let rx = -fz, ry = 0, rz = fx;
    let rl = Math.hypot(rx, ry, rz) || 1;
    rx /= rl; rz /= rl;

    const ux = ry * fz - rz * fy;
    const uy = rz * fx - rx * fz;
    const uz = rx * fy - ry * fx;

    out[0] = rx;  out[1] = ux;  out[2]  = -fx; out[3]  = 0;
    out[4] = ry;  out[5] = uy;  out[6]  = -fy; out[7]  = 0;
    out[8] = rz;  out[9] = uz;  out[10] = -fz; out[11] = 0;
    out[12] = -(rx * ex + ry * ey + rz * ez);
    out[13] = -(ux * ex + uy * ey + uz * ez);
    out[14] =  (fx * ex + fy * ey + fz * ez);
    out[15] = 1;
  }

  function mat4Model(out, x, y, z, ry, sx, sy, sz) {
    const c = Math.cos(ry), s = Math.sin(ry);
    out[0] = c * sx;  out[1] = 0;  out[2]  = -s * sx; out[3]  = 0;
    out[4] = 0;       out[5] = sy; out[6]  = 0;       out[7]  = 0;
    out[8] = s * sz;  out[9] = 0;  out[10] = c * sz;  out[11] = 0;
    out[12] = x;      out[13] = y; out[14] = z;       out[15] = 1;
  }

  const projMat = new Float32Array(16);
  const viewMat = new Float32Array(16);
  const modelMat = new Float32Array(16);
  const identMat = new Float32Array([1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1]);

  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 1.25);
    canvas.width = Math.floor(window.innerWidth * dpr);
    canvas.height = Math.floor(window.innerHeight * dpr);
    gl.viewport(0, 0, canvas.width, canvas.height);
    mat4Perspective(projMat, 60 * Math.PI / 180, canvas.width / Math.max(1, canvas.height), 0.3, 280.0);
    gl.uniformMatrix4fv(loc.uProj, false, projMat);
  }
  window.addEventListener('resize', resize);
  resize();

  function pushBox(arr, cx, cy, cz, sx, sy, sz, r, g, b) {
    const hx = sx * 0.5, hy = sy * 0.5, hz = sz * 0.5;
    const faces = [
      [[cx-hx,cy-hy,cz+hz],[cx+hx,cy-hy,cz+hz],[cx+hx,cy+hy,cz+hz],[cx-hx,cy+hy,cz+hz],[0,0,1]],
      [[cx+hx,cy-hy,cz-hz],[cx-hx,cy-hy,cz-hz],[cx-hx,cy+hy,cz-hz],[cx+hx,cy+hy,cz-hz],[0,0,-1]],
      [[cx+hx,cy-hy,cz+hz],[cx+hx,cy-hy,cz-hz],[cx+hx,cy+hy,cz-hz],[cx+hx,cy+hy,cz+hz],[1,0,0]],
      [[cx-hx,cy-hy,cz-hz],[cx-hx,cy-hy,cz+hz],[cx-hx,cy+hy,cz+hz],[cx-hx,cy+hy,cz-hz],[-1,0,0]],
      [[cx-hx,cy+hy,cz+hz],[cx+hx,cy+hy,cz+hz],[cx+hx,cy+hy,cz-hz],[cx-hx,cy+hy,cz-hz],[0,1,0]],
      [[cx-hx,cy-hy,cz-hz],[cx+hx,cy-hy,cz-hz],[cx+hx,cy-hy,cz+hz],[cx-hx,cy-hy,cz+hz],[0,-1,0]],
    ];
    for (let f = 0; f < 6; f++) {
      const [p0, p1, p2, p3, n] = faces[f];
      const idx = [p0, p1, p2, p0, p2, p3];
      for (let i = 0; i < 6; i++) {
        arr.push(idx[i][0], idx[i][1], idx[i][2], n[0], n[1], n[2], r, g, b);
      }
    }
  }

  function createVBO(floatArr) {
    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(floatArr), gl.STATIC_DRAW);
    return { buf, count: floatArr.length / 9 };
  }

  function bindAndDraw(vbo, mat, tint = [1, 1, 1]) {
    gl.bindBuffer(gl.ARRAY_BUFFER, vbo.buf);
    const stride = 9 * 4;
    gl.vertexAttribPointer(loc.aPos, 3, gl.FLOAT, false, stride, 0);
    gl.vertexAttribPointer(loc.aNorm, 3, gl.FLOAT, false, stride, 12);
    gl.vertexAttribPointer(loc.aCol, 3, gl.FLOAT, false, stride, 24);
    gl.uniformMatrix4fv(loc.uModel, false, mat);
    gl.uniform3fv(loc.uTint, tint);
    gl.drawArrays(gl.TRIANGLES, 0, vbo.count);
  }

  const cubeVerts = [];
  pushBox(cubeVerts, 0, 0, 0, 1, 1, 1, 1, 1, 1);
  const cubeVBO = createVBO(cubeVerts);

  const WORLD_LIMIT = 156;
  const BLOCK_STEP = 44;
  const buildings = [];
  const cityVerts = [];

  pushBox(cityVerts, 0, -0.5, 0, 360, 1.0, 360, 0.24, 0.52, 0.26);

  for (let p = -132; p <= 132; p += BLOCK_STEP) {
    pushBox(cityVerts, 0, 0.02, p, 320, 0.05, 12, 0.20, 0.22, 0.25);
    pushBox(cityVerts, p, 0.025, 0, 12, 0.05, 320, 0.20, 0.22, 0.25);
    for (let d = -140; d <= 140; d += 12) {
      pushBox(cityVerts, d, 0.06, p, 5, 0.02, 0.35, 0.95, 0.85, 0.25);
      pushBox(cityVerts, p, 0.06, d, 0.35, 0.02, 5, 0.95, 0.85, 0.25);
    }
  }

  const palette = [
    [0.82, 0.42, 0.36],
    [0.36, 0.56, 0.78],
    [0.85, 0.72, 0.45],
    [0.52, 0.56, 0.64],
    [0.72, 0.45, 0.68],
    [0.38, 0.72, 0.65],
  ];

  let seed = 1337;
  function rand() {
    seed = (seed * 16807) % 2147483647;
    return (seed - 1) / 2147483646;
  }

  for (let bx = -110; bx <= 110; bx += BLOCK_STEP) {
    for (let bz = -110; bz <= 110; bz += BLOCK_STEP) {
      pushBox(cityVerts, bx, 0.12, bz, 30, 0.24, 30, 0.62, 0.64, 0.66);

      if (Math.abs(bx) < 25 && Math.abs(bz) < 25) {
        for (let t = -8; t <= 8; t += 16) {
          pushBox(cityVerts, bx + t, 1.5, bz + t, 0.8, 3.0, 0.8, 0.45, 0.28, 0.15);
          pushBox(cityVerts, bx + t, 3.8, bz + t, 3.2, 2.6, 3.2, 0.18, 0.62, 0.24);
        }
        continue;
      }

      const subOffsets = [[-6.5, -6.5], [6.5, 6.5]];
      for (const [ox, oz] of subOffsets) {
        const w = 9 + rand() * 4.5;
        const d = 9 + rand() * 4.5;
        const h = 10 + rand() * 24;
        const col = palette[Math.floor(rand() * palette.length)];
        const px = bx + ox, pz = bz + oz;

        pushBox(cityVerts, px, h * 0.5 + 0.24, pz, w, h, d, col[0], col[1], col[2]);
        pushBox(cityVerts, px, h + 0.6, pz, w * 0.6, 0.8, d * 0.6, 0.35, 0.38, 0.42);
        for (let wy = 3.5; wy < h - 1.5; wy += 3.5) {
          pushBox(cityVerts, px, wy, pz, w + 0.12, 1.0, d * 0.7, 0.75, 0.90, 0.98);
        }

        buildings.push({ x: px, z: pz, hw: w * 0.5, hd: d * 0.5 });
      }
    }
  }

  const cityVBO = createVBO(cityVerts);

  const weapons = [
    { name: 'PISTOL', rate: 0.28, dmg: 35, speed: 75, spread: 0.02, pellets: 1, col: [1.0, 0.9, 0.3] },
    { name: 'SMG',    rate: 0.10, dmg: 20, speed: 82, spread: 0.07, pellets: 1, col: [1.0, 0.6, 0.2] },
    { name: 'SHOTGUN',rate: 0.62, dmg: 24, speed: 68, spread: 0.16, pellets: 5, col: [1.0, 0.3, 0.2] },
  ];

  const player = {
    x: 0, y: 0, z: 18,
    vy: 0,
    yaw: 0,
    hp: 100,
    cash: 0,
    wanted: 0,
    weaponIdx: 0,
    fireTimer: 0,
    walkPhase: 0,
    inCar: null,
    onGround: true,
  };

  const cam = { yaw: 0, pitch: 0.28, dist: 10.5 };

  const cars = [
    { x: -16, z: 0, yaw: 0, speed: 0, col: [0.92, 0.18, 0.18], type: 'SPORTS' },
    { x:  22, z: 0, yaw: Math.PI, speed: 0, col: [0.95, 0.78, 0.12], type: 'TAXI' },
    { x:   0, z: -44, yaw: Math.PI * 0.5, speed: 0, col: [0.15, 0.45, 0.92], type: 'MUSCLE' },
    { x: -44, z: 44, yaw: 0, speed: 0, col: [0.12, 0.14, 0.18], type: 'POLICE' },
    { x:  44, z: -44, yaw: -Math.PI * 0.5, speed: 0, col: [0.16, 0.76, 0.45], type: 'SUV' },
    { x:  88, z: 0, yaw: Math.PI, speed: 0, col: [0.85, 0.35, 0.82], type: 'SPORTS' },
    { x: -88, z: -44, yaw: 0, speed: 0, col: [0.95, 0.52, 0.14], type: 'MUSCLE' },
  ];
  for (const c of cars) { c.wheelRot = 0; c.ai = true; c.aiTimer = 0; }

  const npcs = [];
  function spawnNPC(hostile = false) {
    const roadChoices = [-88, -44, 0, 44, 88];
    const r = roadChoices[Math.floor(Math.random() * roadChoices.length)];
    const along = (Math.random() - 0.5) * 200;
    const horiz = Math.random() > 0.5;
    npcs.push({
      x: horiz ? along : r + (Math.random() > 0.5 ? 8 : -8),
      z: horiz ? r + (Math.random() > 0.5 ? 8 : -8) : along,
      yaw: Math.random() * Math.PI * 2,
      hp: hostile ? 90 : 60,
      hostile,
      col: hostile ? [0.15, 0.30, 0.85] : [0.75, 0.55, 0.35],
      shootTimer: 1 + Math.random(),
      phase: Math.random() * 6,
    });
  }
  for (let i = 0; i < 16; i++) spawnNPC(false);

  const bullets = [];
  const particles = [];

  const input = {
    joyX: 0, joyY: 0,
    steerLeft: false, steerRight: false,
    gas: false, brake: false,
    fire: false, jumpPressed: false,
  };

  const joyBase = document.getElementById('joyBase');
  const joyKnob = document.getElementById('joyKnob');
  const steerWrap = document.getElementById('steerWrap');
  const btnLeft = document.getElementById('btnLeft');
  const btnRight = document.getElementById('btnRight');
  const btnFire = document.getElementById('btnFire');
  const btnJumpBrake = document.getElementById('btnJumpBrake');
  const btnGas = document.getElementById('btnGas');
  const btnWeapon = document.getElementById('btnWeapon');
  const btnCar = document.getElementById('btnCar');
  const speedo = document.getElementById('speedo');
  const toastEl = document.getElementById('toast');

  let toastTimeout = null;
  function showToast(msg) {
    toastEl.textContent = msg;
    toastEl.style.opacity = '1';
    clearTimeout(toastTimeout);
    toastTimeout = setTimeout(() => { toastEl.style.opacity = '0'; }, 1600);
  }

  let joyTouchId = null;
  let camTouchId = null;
  let camLastX = 0, camLastY = 0;
  let fireTouchId = null;
  let gasTouchId = null;
  let jumpTouchId = null;
  let leftTouchId = null;
  let rightTouchId = null;

  function insideRect(tx, ty, el, pad = 10) {
    const r = el.getBoundingClientRect();
    if (r.width === 0 || r.height === 0) return false;
    return tx >= r.left - pad && tx <= r.right + pad && ty >= r.top - pad && ty <= r.bottom + pad;
  }

  function updateJoystick(tx, ty) {
    const r = joyBase.getBoundingClientRect();
    const cx = r.left + r.width * 0.5;
    const cy = r.top + r.height * 0.5;
    const maxR = r.width * 0.42;
    let dx = tx - cx;
    let dy = ty - cy;
    const dist = Math.hypot(dx, dy);
    if (dist > maxR) {
      dx = (dx / dist) * maxR;
      dy = (dy / dist) * maxR;
    }
    joyKnob.style.transform = `translate(${dx}px, ${dy}px)`;
    input.joyX = dx / maxR;
    input.joyY = dy / maxR;
  }

  function resetJoystick() {
    joyTouchId = null;
    joyKnob.style.transform = 'translate(0px, 0px)';
    input.joyX = 0;
    input.joyY = 0;
  }

  function toggleCarAction() {
    if (player.inCar) {
      const c = player.inCar;
      player.x = c.x + Math.cos(c.yaw) * 2.6;
      player.z = c.z - Math.sin(c.yaw) * 2.6;
      player.y = 0;
      player.inCar = null;
      showToast('EXITED VEHICLE');
      syncControlMode();
    } else {
      let best = null, bestD = 5.5;
      for (const c of cars) {
        const d = Math.hypot(c.x - player.x, c.z - player.z);
        if (d < bestD) { bestD = d; best = c; }
      }
      if (best) {
        best.ai = false;
        player.inCar = best;
        if (best.type === 'POLICE') {
          player.wanted = Math.min(5, player.wanted + 1);
          spawnNPC(true);
        }
        showToast('VEHICLE STOLEN: ' + best.type);
        syncControlMode();
      }
    }
  }

  function syncControlMode() {
    const inCar = !!player.inCar;
    joyBase.style.display = inCar ? 'none' : 'flex';
    steerWrap.style.display = inCar ? 'flex' : 'none';
    btnGas.style.display = inCar ? 'flex' : 'none';
    speedo.style.display = inCar ? 'block' : 'none';
    btnJumpBrake.textContent = inCar ? 'BRAKE' : 'JUMP';
    if (inCar) resetJoystick();
  }

  window.addEventListener('touchstart', (e) => {
    e.preventDefault();
    for (const t of e.changedTouches) {
      const x = t.clientX, y = t.clientY, id = t.identifier;

      if (insideRect(x, y, btnCar, 6)) {
        btnCar.classList.add('active');
        setTimeout(() => btnCar.classList.remove('active'), 140);
        toggleCarAction();
        continue;
      }
      if (insideRect(x, y, btnWeapon, 6)) {
        btnWeapon.classList.add('active');
        setTimeout(() => btnWeapon.classList.remove('active'), 140);
        player.weaponIdx = (player.weaponIdx + 1) % weapons.length;
        document.getElementById('weaponBadge').textContent = weapons[player.weaponIdx].name;
        showToast('WEAPON: ' + weapons[player.weaponIdx].name);
        continue;
      }
      if (insideRect(x, y, btnFire, 8) && fireTouchId === null) {
        fireTouchId = id;
        input.fire = true;
        btnFire.classList.add('active');
        continue;
      }
      if (insideRect(x, y, btnJumpBrake, 8) && jumpTouchId === null) {
        jumpTouchId = id;
        input.brake = true;
        input.jumpPressed = true;
        btnJumpBrake.classList.add('active');
        continue;
      }
      if (player.inCar && insideRect(x, y, btnGas, 8) && gasTouchId === null) {
        gasTouchId = id;
        input.gas = true;
        btnGas.classList.add('active');
        continue;
      }
      if (player.inCar && insideRect(x, y, btnLeft, 6) && leftTouchId === null) {
        leftTouchId = id;
        input.steerLeft = true;
        btnLeft.classList.add('active');
        continue;
      }
      if (player.inCar && insideRect(x, y, btnRight, 6) && rightTouchId === null) {
        rightTouchId = id;
        input.steerRight = true;
        btnRight.classList.add('active');
        continue;
      }
      if (!player.inCar && joyTouchId === null && (insideRect(x, y, joyBase, 36) || (x < window.innerWidth * 0.32 && y > window.innerHeight * 0.38))) {
        joyTouchId = id;
        updateJoystick(x, y);
        continue;
      }
      if (camTouchId === null) {
        camTouchId = id;
        camLastX = x;
        camLastY = y;
      }
    }
  }, { passive: false });

  window.addEventListener('touchmove', (e) => {
    e.preventDefault();
    for (const t of e.changedTouches) {
      const x = t.clientX, y = t.clientY, id = t.identifier;
      if (id === joyTouchId) {
        updateJoystick(x, y);
      } else if (id === camTouchId) {
        const dx = x - camLastX;
        const dy = y - camLastY;
        camLastX = x;
        camLastY = y;
        cam.yaw -= dx * 0.0065;
        cam.pitch = Math.max(0.08, Math.min(1.05, cam.pitch + dy * 0.0045));
      }
    }
  }, { passive: false });

  function handleTouchEnd(e) {
    e.preventDefault();
    for (const t of e.changedTouches) {
      const id = t.identifier;
      if (id === joyTouchId) resetJoystick();
      if (id === camTouchId) camTouchId = null;
      if (id === fireTouchId) { fireTouchId = null; input.fire = false; btnFire.classList.remove('active'); }
      if (id === jumpTouchId) { jumpTouchId = null; input.brake = false; btnJumpBrake.classList.remove('active'); }
      if (id === gasTouchId) { gasTouchId = null; input.gas = false; btnGas.classList.remove('active'); }
      if (id === leftTouchId) { leftTouchId = null; input.steerLeft = false; btnLeft.classList.remove('active'); }
      if (id === rightTouchId) { rightTouchId = null; input.steerRight = false; btnRight.classList.remove('active'); }
    }
  }
  window.addEventListener('touchend', handleTouchEnd, { passive: false });
  window.addEventListener('touchcancel', handleTouchEnd, { passive: false });

  function resolveBuildingCollision(ent, radius) {
    ent.x = Math.max(-WORLD_LIMIT, Math.min(WORLD_LIMIT, ent.x));
    ent.z = Math.max(-WORLD_LIMIT, Math.min(WORLD_LIMIT, ent.z));
    for (let i = 0; i < buildings.length; i++) {
      const b = buildings[i];
      const dx = ent.x - b.x;
      const dz = ent.z - b.z;
      const ox = b.hw + radius - Math.abs(dx);
      const oz = b.hd + radius - Math.abs(dz);
      if (ox > 0 && oz > 0) {
        if (ox < oz) {
          ent.x += dx > 0 ? ox : -ox;
        } else {
          ent.z += dz > 0 ? oz : -oz;
        }
        if (ent.speed !== undefined) ent.speed *= 0.35;
      }
    }
  }

  function spawnParticles(x, y, z, col, count = 6) {
    for (let i = 0; i < count; i++) {
      particles.push({
        x, y, z,
        vx: (Math.random() - 0.5) * 9,
        vy: 2 + Math.random() * 5,
        vz: (Math.random() - 0.5) * 9,
        life: 0.45,
        col,
      });
    }
  }

  function fireWeapon() {
    const w = weapons[player.weaponIdx];
    const originX = player.inCar ? player.inCar.x : player.x;
    const originY = player.inCar ? 1.35 : player.y + 1.35;
    const originZ = player.inCar ? player.inCar.z : player.z;
    const aimYaw = cam.yaw + Math.PI;

    if (!player.inCar) player.yaw = aimYaw;

    for (let p = 0; p < w.pellets; p++) {
      const a = aimYaw + (Math.random() - 0.5) * w.spread;
      bullets.push({
        x: originX + Math.sin(a) * 1.0,
        y: originY,
        z: originZ + Math.cos(a) * 1.0,
        vx: Math.sin(a) * w.speed,
        vz: Math.cos(a) * w.speed,
        dmg: w.dmg,
        col: w.col,
        fromPlayer: true,
        life: 1.1,
      });
    }
    spawnParticles(originX + Math.sin(aimYaw) * 1.1, originY, originZ + Math.cos(aimYaw) * 1.1, w.col, 3);
  }

  function update(dt) {
    if (player.inCar) {
      const c = player.inCar;
      const steer = (input.steerLeft ? 1 : 0) - (input.steerRight ? 1 : 0);
      const accel = input.gas ? 24 : (input.brake ? -16 : 0);

      c.speed += accel * dt;
      if (!input.gas && !input.brake) {
        c.speed *= Math.pow(0.25, dt);
      }
      c.speed = Math.max(-14, Math.min(34, c.speed));

      if (Math.abs(c.speed) > 0.4) {
        const dir = c.speed >= 0 ? 1 : -1;
        c.yaw += steer * 2.2 * dir * Math.min(1, Math.abs(c.speed) / 8) * dt;
      }

      c.x += Math.sin(c.yaw) * c.speed * dt;
      c.z += Math.cos(c.yaw) * c.speed * dt;
      c.wheelRot += c.speed * dt * 1.5;
      resolveBuildingCollision(c, 1.8);

      player.x = c.x;
      player.z = c.z;
      player.y = 0;
      speedo.textContent = Math.round(Math.abs(c.speed) * 4.2) + ' KM/H';
    } else {
      const mag = Math.hypot(input.joyX, input.joyY);
      if (mag > 0.08) {
        const moveSpeed = 10.5 * Math.min(1, mag);
        const fwdX = -Math.sin(cam.yaw), fwdZ = -Math.cos(cam.yaw);
        const rightX = Math.cos(cam.yaw), rightZ = -Math.sin(cam.yaw);
        const mx = rightX * input.joyX + fwdX * (-input.joyY);
        const mz = rightZ * input.joyX + fwdZ * (-input.joyY);
        const ml = Math.hypot(mx, mz) || 1;
        player.x += (mx / ml) * moveSpeed * dt;
        player.z += (mz / ml) * moveSpeed * dt;
        player.yaw = Math.atan2(mx, mz);
        player.walkPhase += dt * 13;
      } else {
        player.walkPhase = 0;
      }

      if (input.jumpPressed && player.onGround) {
        player.vy = 8.8;
        player.onGround = false;
      }
      input.jumpPressed = false;

      player.vy -= 22 * dt;
      player.y += player.vy * dt;
      if (player.y <= 0) {
        player.y = 0;
        player.vy = 0;
        player.onGround = true;
      }
      resolveBuildingCollision(player, 0.7);
    }

    if (player.inCar) {
      btnCar.style.display = 'flex';
      btnCar.innerHTML = 'EXIT<br>CAR';
    } else {
      let nearCar = false;
      for (const c of cars) {
        if (Math.hypot(c.x - player.x, c.z - player.z) < 5.5) { nearCar = true; break; }
      }
      btnCar.style.display = nearCar ? 'flex' : 'none';
      btnCar.innerHTML = 'ENTER<br>CAR';
    }

    player.fireTimer = Math.max(0, player.fireTimer - dt);
    if (input.fire && player.fireTimer <= 0) {
      fireWeapon();
      player.fireTimer = weapons[player.weaponIdx].rate;
    }

    for (const c of cars) {
      if (c === player.inCar || !c.ai) continue;
      c.aiTimer -= dt;
      if (c.aiTimer <= 0) {
        c.aiTimer = 2 + Math.random() * 4;
        if (Math.random() < 0.35) c.yaw += (Math.random() > 0.5 ? 1 : -1) * Math.PI * 0.5;
      }
      const prevX = c.x, prevZ = c.z;
      c.x += Math.sin(c.yaw) * 7.5 * dt;
      c.z += Math.cos(c.yaw) * 7.5 * dt;
      c.wheelRot += 7.5 * dt * 1.5;
      resolveBuildingCollision(c, 1.8);
      if (Math.hypot(c.x - prevX, c.z - prevZ) < 0.02) c.yaw += Math.PI * 0.5;
    }

    for (let i = npcs.length - 1; i >= 0; i--) {
      const n = npcs[i];
      const dx = player.x - n.x, dz = player.z - n.z;
      const dist = Math.hypot(dx, dz);

      if (n.hostile && dist < 48) {
        n.yaw = Math.atan2(dx, dz);
        if (dist > 10) {
          n.x += Math.sin(n.yaw) * 5.2 * dt;
          n.z += Math.cos(n.yaw) * 5.2 * dt;
          n.phase += dt * 9;
        }
        n.shootTimer -= dt;
        if (n.shootTimer <= 0 && dist < 35) {
          n.shootTimer = 1.1 + Math.random() * 0.6;
          bullets.push({
            x: n.x, y: 1.3, z: n.z,
            vx: Math.sin(n.yaw) * 42,
            vz: Math.cos(n.yaw) * 42,
            dmg: 8,
            col: [1.0, 0.2, 0.2],
            fromPlayer: false,
            life: 1.0,
          });
        }
      } else {
        n.x += Math.sin(n.yaw) * 2.4 * dt;
        n.z += Math.cos(n.yaw) * 2.4 * dt;
        n.phase += dt * 5;
        if (Math.random() < 0.01) n.yaw += (Math.random() - 0.5) * 2.0;
      }
      resolveBuildingCollision(n, 0.6);

      if (player.inCar && Math.abs(player.inCar.speed) > 6 && dist < 2.2) {
        n.hp = 0;
      }

      if (n.hp <= 0) {
        spawnParticles(n.x, 1.0, n.z, [0.9, 0.2, 0.2], 10);
        player.cash += n.hostile ? 150 : 75;
        player.wanted = Math.min(5, player.wanted + (n.hostile ? 0 : 1));
        npcs.splice(i, 1);
        spawnNPC(player.wanted > 0);
      }
    }

    for (let i = bullets.length - 1; i >= 0; i--) {
      const b = bullets[i];
      b.x += b.vx * dt;
      b.z += b.vz * dt;
      b.life -= dt;
      let hit = b.life <= 0;

      if (!hit && b.fromPlayer) {
        for (const n of npcs) {
          if (Math.hypot(b.x - n.x, b.z - n.z) < 0.95) {
            n.hp -= b.dmg;
            n.hostile = true;
            spawnParticles(b.x, b.y, b.z, [1, 0.3, 0.2], 5);
            hit = true;
            break;
          }
        }
      } else if (!hit && !b.fromPlayer) {
        if (Math.hypot(b.x - player.x, b.z - player.z) < (player.inCar ? 1.8 : 0.8)) {
          player.hp = Math.max(0, player.hp - b.dmg);
          spawnParticles(b.x, b.y, b.z, [1, 0.2, 0.2], 4);
          hit = true;
        }
      }

      if (hit) bullets.splice(i, 1);
    }

    for (let i = particles.length - 1; i >= 0; i--) {
      const p = particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.z += p.vz * dt;
      p.vy -= 18 * dt;
      p.life -= dt;
      if (p.life <= 0) particles.splice(i, 1);
    }

    if (player.hp <= 0) {
      player.hp = 100;
      player.wanted = 0;
      player.inCar = null;
      player.x = 0;
      player.z = 18;
      syncControlMode();
      showToast('WASTED! RESPAWNED AT HOSPITAL');
    }

    document.getElementById('hpBarFill').style.width = player.hp + '%';
    document.getElementById('cashText').textContent = '$' + player.cash;
    document.getElementById('starsText').textContent = '★'.repeat(player.wanted) + '☆'.repeat(5 - player.wanted);
  }

  function drawCharacter(x, y, z, yaw, phase, shirtCol, isPlayer) {
    const legSwing = Math.sin(phase) * 0.35;
    mat4Model(modelMat, x, y + 1.05, z, yaw, 0.65, 0.75, 0.38);
    bindAndDraw(cubeVBO, modelMat, shirtCol);
    mat4Model(modelMat, x, y + 1.68, z, yaw, 0.44, 0.44, 0.44);
    bindAndDraw(cubeVBO, modelMat, [0.95, 0.78, 0.64]);
    const rx = Math.cos(yaw) * 0.16, rz = -Math.sin(yaw) * 0.16;
    mat4Model(modelMat, x + rx + Math.sin(yaw)*legSwing, y + 0.36, z + rz + Math.cos(yaw)*legSwing, yaw, 0.24, 0.72, 0.24);
    bindAndDraw(cubeVBO, modelMat, [0.16, 0.20, 0.32]);
    mat4Model(modelMat, x - rx - Math.sin(yaw)*legSwing, y + 0.36, z - rz - Math.cos(yaw)*legSwing, yaw, 0.24, 0.72, 0.24);
    bindAndDraw(cubeVBO, modelMat, [0.16, 0.20, 0.32]);
    if (isPlayer) {
      const gx = x + Math.sin(yaw) * 0.52 + rx * 1.4;
      const gz = z + Math.cos(yaw) * 0.52 + rz * 1.4;
      mat4Model(modelMat, gx, y + 1.12, gz, yaw, 0.12, 0.14, 0.55);
      bindAndDraw(cubeVBO, modelMat, [0.15, 0.15, 0.18]);
    }
  }

  function drawCar(c) {
    mat4Model(modelMat, c.x, 0.65, c.z, c.yaw, 2.1, 0.75, 4.4);
    bindAndDraw(cubeVBO, modelMat, c.col);
    mat4Model(modelMat, c.x - Math.sin(c.yaw)*0.25, 1.32, c.z - Math.cos(c.yaw)*0.25, c.yaw, 1.85, 0.65, 2.3);
    bindAndDraw(cubeVBO, modelMat, c.type === 'POLICE' ? [0.95,0.95,0.98] : [0.22, 0.28, 0.36]);
    if (c.type === 'POLICE') {
      mat4Model(modelMat, c.x - Math.sin(c.yaw)*0.2, 1.72, c.z - Math.cos(c.yaw)*0.2, c.yaw, 1.1, 0.18, 0.35);
      bindAndDraw(cubeVBO, modelMat, [0.95, 0.15, 0.2]);
    }
    const wx = Math.cos(c.yaw) * 1.05, wz = -Math.sin(c.yaw) * 1.05;
    const fx = Math.sin(c.yaw) * 1.35, fz = Math.cos(c.yaw) * 1.35;
    const wheelOffsets = [
      [wx + fx, wz + fz], [-wx + fx, -wz + fz],
      [wx - fx, wz - fz], [-wx - fx, -wz - fz],
    ];
    for (const [ox, oz] of wheelOffsets) {
      mat4Model(modelMat, c.x + ox, 0.38, c.z + oz, c.yaw, 0.34, 0.74, 0.74);
      bindAndDraw(cubeVBO, modelMat, [0.12, 0.12, 0.14]);
    }
  }

  const miniCanvas = document.getElementById('minimap');
  const mctx = miniCanvas.getContext('2d');

  function drawMinimap() {
    mctx.fillStyle = '#0f172a';
    mctx.fillRect(0, 0, 120, 120);
    const scale = 0.75;
    const cx = 60, cy = 60;

    mctx.fillStyle = '#334155';
    for (let p = -132; p <= 132; p += BLOCK_STEP) {
      const rx = cx + (p - player.x) * scale;
      const rz = cy + (p - player.z) * scale;
      mctx.fillRect(rx - 4, 0, 8, 120);
      mctx.fillRect(0, rz - 4, 120, 8);
    }

    mctx.fillStyle = '#38bdf8';
    for (const c of cars) {
      const mx = cx + (c.x - player.x) * scale;
      const mz = cy + (c.z - player.z) * scale;
      mctx.fillRect(mx - 2.5, mz - 2.5, 5, 5);
    }

    for (const n of npcs) {
      mctx.fillStyle = n.hostile ? '#ef4444' : '#facc15';
      const mx = cx + (n.x - player.x) * scale;
      const mz = cy + (n.z - player.z) * scale;
      mctx.fillRect(mx - 2, mz - 2, 4, 4);
    }

    mctx.fillStyle = '#22c55e';
    mctx.beginPath();
    mctx.arc(cx, cy, 4.5, 0, Math.PI * 2);
    mctx.fill();
  }

  function render() {
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);

    const targetX = player.inCar ? player.inCar.x : player.x;
    const targetY = (player.inCar ? 1.5 : player.y + 1.5);
    const targetZ = player.inCar ? player.inCar.z : player.z;
    const dist = player.inCar ? 13.5 : cam.dist;

    const ex = targetX + Math.sin(cam.yaw) * Math.cos(cam.pitch) * dist;
    const ey = targetY + Math.sin(cam.pitch) * dist + 1.2;
    const ez = targetZ + Math.cos(cam.yaw) * Math.cos(cam.pitch) * dist;

    mat4LookAt(viewMat, ex, ey, ez, targetX, targetY, targetZ);
    gl.uniformMatrix4fv(loc.uView, false, viewMat);

    bindAndDraw(cityVBO, identMat, [1, 1, 1]);

    for (const c of cars) drawCar(c);

    if (!player.inCar) {
      drawCharacter(player.x, player.y, player.z, player.yaw, player.walkPhase, [0.18, 0.72, 0.92], true);
    }

    for (const n of npcs) {
      drawCharacter(n.x, 0, n.z, n.yaw, n.phase, n.col, false);
    }

    for (const b of bullets) {
      mat4Model(modelMat, b.x, b.y, b.z, 0, 0.22, 0.22, 0.22);
      bindAndDraw(cubeVBO, modelMat, b.col);
    }

    for (const p of particles) {
      const s = Math.max(0.08, p.life * 0.55);
      mat4Model(modelMat, p.x, p.y, p.z, 0, s, s, s);
      bindAndDraw(cubeVBO, modelMat, p.col);
    }

    drawMinimap();
  }

  let lastTime = performance.now();
  let fpsFrames = 0, fpsTimer = 0;

  function loop(now) {
    const dt = Math.min(0.05, (now - lastTime) * 0.001);
    lastTime = now;

    fpsFrames++;
    fpsTimer += dt;
    if (fpsTimer >= 0.5) {
      document.getElementById('fpsBadge').textContent = Math.round(fpsFrames / fpsTimer) + ' FPS';
      fpsFrames = 0;
      fpsTimer = 0;
    }

    update(dt);
    render();
    requestAnimationFrame(loop);
  }
  requestAnimationFrame(loop);
})();
</script>
</body>
</html>
''';
