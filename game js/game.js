const FRAME_URLS = {
  objects: "/generated-assets/bounce_object_atlas-transparent.frames.json",
  skinsA: "/generated-assets/panda_skins_a_sheet-transparent.frames.json",
  skinsC: "/generated-assets/panda_skins_c_sheet-transparent.frames.json",
  skinsB: "/generated-assets/panda_skins_b_sheet-transparent.frames.json",
  zombie: "/generated-assets/panda_zombie_sheet-transparent.frames.json",
  platforms: "/generated-assets/level_platform_atlas-transparent.frames.json",
  enemies: "/generated-assets/level_enemy_atlas-transparent.frames.json",
};

const FALLBACK_ASSETS = {
  BOUNCE_OBJECT_ATLAS: "/generated-assets/bounce_object_atlas-transparent.webp",
  PANDA_SKINS_A_SHEET: "/generated-assets/panda_skins_a_sheet-transparent.webp",
  PANDA_SKINS_C_SHEET: "/generated-assets/panda_skins_c_sheet-transparent.webp",
  PANDA_SKINS_B_SHEET: "/generated-assets/panda_skins_b_sheet-transparent.webp",
  PANDA_ZOMBIE_SHEET: "/generated-assets/panda_zombie_sheet-transparent.webp",
  LEVEL_PLATFORM_ATLAS: "/generated-assets/level_platform_atlas-transparent.webp",
  LEVEL_ENEMY_ATLAS: "/generated-assets/level_enemy_atlas-transparent.webp",
  LEVEL_BG_1: "/generated-assets/level_bg_1.webp",
  LEVEL_BG_2: "/generated-assets/level_bg_2.webp",
  LEVEL_BG_3: "/generated-assets/level_bg_3.webp",
  LEVEL_BG_4: "/generated-assets/level_bg_4.webp",
  LEVEL_BG_5: "/generated-assets/level_bg_5.webp",
  LEVEL_BG_6: "/generated-assets/level_bg_6.webp",
  LEVEL_BG_7: "/generated-assets/level_bg_7.webp",
  LEVEL_BG_8: "/generated-assets/level_bg_8.webp",
  LEVEL_BG_9: "/generated-assets/level_bg_9.webp",
  LEVEL_BG_10: "/generated-assets/level_bg_10.webp",
};

const SAVE_VERSION = 3;
const LEVEL_COUNT = 10;
const LEVEL_STEP = 1000;

const SKINS = [
  { id: "classic", name: "Classic", short: "CL", cost: 0, buff: "Balance", skill: "Leaf Shield", chargeRate: 1, scoreMul: 1, speedMul: 1, jumpMul: 1, mistMul: 1, comboMul: 1, platformMul: 1, power: "shield" },
  { id: "sprout", name: "Sprout", short: "SP", cost: 80, buff: "+Wide", skill: "Root Calm", chargeRate: 1, scoreMul: 1, speedMul: 1, jumpMul: 1, mistMul: 0.92, comboMul: 1, platformMul: 1.09, power: "mist" },
  { id: "ginger", name: "Ginger", short: "GI", cost: 140, buff: "+Score", skill: "Snack Rush", chargeRate: 1, scoreMul: 1.2, speedMul: 1.03, jumpMul: 1, mistMul: 1, comboMul: 1, platformMul: 1, power: "score" },
  { id: "ninja", name: "Ninja", short: "NJ", cost: 220, buff: "+Speed", skill: "Shadow Dash", chargeRate: 1.08, scoreMul: 1, speedMul: 1.16, jumpMul: 1.02, mistMul: 1, comboMul: 1, platformMul: 0.96, power: "dash" },
  { id: "moon", name: "Moon", short: "MO", cost: 300, buff: "Slow Mist", skill: "Moon Bubble", chargeRate: 1, scoreMul: 1, speedMul: 0.97, jumpMul: 1, mistMul: 0.82, comboMul: 1.1, platformMul: 1, power: "shield" },
  { id: "blossom", name: "Blossom", short: "BL", cost: 380, buff: "+Combo", skill: "Petal Magnet", chargeRate: 1, scoreMul: 1.05, speedMul: 1, jumpMul: 1, mistMul: 1, comboMul: 1.55, platformMul: 1, power: "magnet" },
  { id: "storm", name: "Storm", short: "ST", cost: 480, buff: "+Charge", skill: "Thunder Pop", chargeRate: 1.35, scoreMul: 1, speedMul: 1, jumpMul: 1.02, mistMul: 1.02, comboMul: 1, platformMul: 1, power: "clear" },
  { id: "moss", name: "Moss", short: "MS", cost: 560, buff: "+Landing", skill: "Grow Perch", chargeRate: 0.95, scoreMul: 1, speedMul: 0.95, jumpMul: 1, mistMul: 0.96, comboMul: 1, platformMul: 1.18, power: "platform" },
  { id: "royal", name: "Royal", short: "RY", cost: 720, buff: "+Royal", skill: "Golden Combo", chargeRate: 0.92, scoreMul: 1.35, speedMul: 1, jumpMul: 1, mistMul: 1.05, comboMul: 1.2, platformMul: 1, power: "combo" },
  { id: "fire", name: "Fire", short: "FI", cost: 820, buff: "+Jump", skill: "Ember Wave", chargeRate: 1.05, scoreMul: 1.1, speedMul: 1.04, jumpMul: 1.09, mistMul: 1.08, comboMul: 1, platformMul: 0.96, power: "fire" },
  { id: "zombie", name: "Zombie", short: "ZO", cost: 1000, buff: "Free Revive", skill: "Grave Bounce", chargeRate: 1, scoreMul: 1.05, speedMul: 0.98, jumpMul: 1.05, mistMul: 0.94, comboMul: 1, platformMul: 1.04, power: "zombie" },
];

const HP_PRICE = 160;
const FULL_SKILL_PRICE = 120;

const LEVEL_NAMES = ["Emerald", "Rain", "Gold", "Moon", "Sakura", "Storm", "Thorn", "Temple", "Frost", "Ember"];
const ENEMY_TYPES = ["wasp", "beetle", "moth", "thorn_orb", "spike_bamboo"];

function clamp(value, min, max) {
  return Math.min(max, Math.max(min, value));
}

function lerp(from, to, amount) {
  return from + (to - from) * amount;
}

function distance(a, b) {
  return Math.hypot(a.x - b.x, a.y - b.y);
}

function frameByName(manifest, name) {
  return manifest.frames.find((frame) => frame.name === name) || manifest.frames[0];
}

function animationByName(manifest, name) {
  return manifest.animations?.find((animation) => animation.name === name)?.frames || manifest.frames.slice(0, 4);
}

function drawFrameInCell(ctx, image, frame, cellX, cellY, cellW, cellH) {
  const source = frame.source;
  const crop = frame.content || source;
  const scaleX = cellW / source.w;
  const scaleY = cellH / source.h;
  ctx.drawImage(
    image,
    crop.x,
    crop.y,
    crop.w,
    crop.h,
    cellX + (crop.x - source.x) * scaleX,
    cellY + (crop.y - source.y) * scaleY,
    crop.w * scaleX,
    crop.h * scaleY,
  );
}

function drawAnchoredFrame(ctx, image, frame, anchorX, anchorY, scale, rotation = 0) {
  const crop = frame.content || frame.source;
  ctx.save();
  ctx.translate(anchorX, anchorY);
  ctx.rotate(rotation);
  ctx.drawImage(
    image,
    crop.x,
    crop.y,
    crop.w,
    crop.h,
    -(frame.anchor.x - crop.x) * scale,
    -(frame.anchor.y - crop.y) * scale,
    crop.w * scale,
    crop.h * scale,
  );
  ctx.restore();
}

function loadImage(url) {
  return new Promise((resolve, reject) => {
    const image = new Image();
    image.decoding = "async";
    image.onload = () => resolve(image);
    image.onerror = () => reject(new Error(`Unable to load ${url}`));
    image.src = url;
  });
}

async function loadJson(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`Unable to load ${url}`);
  return response.json();
}

export function createGame({ mount, sdk, tweaks, assets }) {
  let root;
  let canvas;
  let ctx;
  let overlay;
  let overlayTitle;
  let overlayCopy;
  let overlayScore;
  let scoreValue;
  let scoreLabel;
  let comboValue;
  let levelValue;
  let coinValue;
  let heartValue;
  let skillButton;
  let skillFill;
  let skillText;
  let skillStatus;
  let skinSelector;
  let buyHpButton;
  let buySkillButton;
  let toast;
  let resizeObserver;
  let rafId = 0;
  let lastTime = 0;
  let width = 0;
  let height = 0;
  let dpr = 1;
  let destroyed = false;
  let assetsReady = false;
  let loadingError = false;
  let started = false;
  let gameOver = false;
  let runEnded = false;
  let bestScore = 0;
  let score = 0;
  let heightScore = 0;
  let bambooScore = 0;
  let combo = 1;
  let comboTimer = 0;
  let cameraY = 0;
  let mistY = 0;
  let highestPlatformY = 0;
  let currentLevel = 0;
  let lastAnnouncedLevel = 0;
  let shake = 0;
  let toastTimer = 0;
  let skillCharge = 0;
  let shieldTimer = 0;
  let slowMistTimer = 0;
  let magnetTimer = 0;
  let goldenTimer = 0;
  let selectedSkinIndex = 0;
  let bambooCoins = 0;
  let runCoins = 0;
  let heartsOwned = 1;
  let runHp = 1;
  let fullSkillBoost = false;
  let zombieReviveAvailable = false;
  let purchasedSkinIds = new Set(["classic"]);
  let player;
  let images = {};
  let frames = {};
  let skinRows = new Map();
  let platforms = [];
  let pickups = [];
  let enemies = [];
  let particles = [];
  let unsubscribers = [];

  const pointer = { active: false, id: null, x: 0 };
  const settings = {
    gravity: readTweak("gravity", 1900),
    launchPower: readTweak("launchPower", 820),
    moveSpeed: readTweak("moveSpeed", 620),
    platformGap: readTweak("platformGap", 156),
    mistRiseSpeed: readTweak("mistRiseSpeed", 34),
    waspChance: readTweak("waspChance", 0.33),
    juiceIntensity: readTweak("juiceIntensity", 1),
  };

  function readTweak(key, fallback) {
    const value = tweaks?.get?.(key);
    return typeof value === "number" && Number.isFinite(value) ? value : fallback;
  }

  function skin() {
    return SKINS[selectedSkinIndex] || SKINS[0];
  }

  function assetUrl(key) {
    return assets?.get?.(key) || FALLBACK_ASSETS[key];
  }

  function subscribeTweaks() {
    Object.keys(settings).forEach((key) => {
      const unsubscribe = tweaks?.subscribe?.(key, (value) => {
        if (typeof value === "number" && Number.isFinite(value)) settings[key] = value;
      });
      if (typeof unsubscribe === "function") unsubscribers.push(unsubscribe);
    });
  }

  async function preloadAssets() {
    try {
      const levelKeys = Array.from({ length: LEVEL_COUNT }, (_, index) => `LEVEL_BG_${index + 1}`);
      const [objects, skinA, skinC, skinB, zombieSkin, platformAtlas, enemyAtlas, objectFrames, skinAFrames, skinCFrames, skinBFrames, zombieFrames, platformFrames, enemyFrames, ...levelBgs] = await Promise.all([
        loadImage(assetUrl("BOUNCE_OBJECT_ATLAS")),
        loadImage(assetUrl("PANDA_SKINS_A_SHEET")),
        loadImage(assetUrl("PANDA_SKINS_C_SHEET")),
        loadImage(assetUrl("PANDA_SKINS_B_SHEET")),
        loadImage(assetUrl("PANDA_ZOMBIE_SHEET")),
        loadImage(assetUrl("LEVEL_PLATFORM_ATLAS")),
        loadImage(assetUrl("LEVEL_ENEMY_ATLAS")),
        loadJson(FRAME_URLS.objects),
        loadJson(FRAME_URLS.skinsA),
        loadJson(FRAME_URLS.skinsC),
        loadJson(FRAME_URLS.skinsB),
        loadJson(FRAME_URLS.zombie),
        loadJson(FRAME_URLS.platforms),
        loadJson(FRAME_URLS.enemies),
        ...levelKeys.map((key) => loadImage(assetUrl(key))),
      ]);

      images = { objects, skinA, skinC, skinB, zombieSkin, platformAtlas, enemyAtlas, levelBgs };
      frames = { objects: objectFrames, skinsA: skinAFrames, skinsC: skinCFrames, skinsB: skinBFrames, zombie: zombieFrames, platforms: platformFrames, enemies: enemyFrames };
      skinRows = new Map([
        ...skinAFrames.animations.map((row) => [row.name, { image: skinA, frames: row.frames }]),
        ...skinCFrames.animations.map((row) => [row.name, { image: skinC, frames: row.frames }]),
        ...skinBFrames.animations.map((row) => [row.name, { image: skinB, frames: row.frames }]),
        ["zombie", { image: zombieSkin, frames: zombieFrames.frames }],
      ]);
      assetsReady = true;
      loadingError = false;
      resetWorld();
      updateSkinSelector();
      updateOverlay("ready");
    } catch {
      loadingError = true;
      updateOverlay("error");
    }
  }

  async function loadSave() {
    try {
      const saved = await sdk.gameState.load();
      if (saved?.version === SAVE_VERSION || saved?.version === 2 || saved?.version === 1) {
        bestScore = Number.isFinite(saved.bestScore) ? Math.max(0, Math.floor(saved.bestScore)) : 0;
        if (Number.isInteger(saved.selectedSkinIndex)) selectedSkinIndex = clamp(saved.selectedSkinIndex, 0, SKINS.length - 1);
        bambooCoins = Number.isFinite(saved.bambooCoins) ? Math.max(0, Math.floor(saved.bambooCoins)) : 0;
        heartsOwned = Number.isFinite(saved.heartsOwned) ? clamp(Math.floor(saved.heartsOwned), 1, 3) : 1;
        fullSkillBoost = Boolean(saved.fullSkillBoost);
        if (Array.isArray(saved.purchasedSkinIds)) {
          purchasedSkinIds = new Set(saved.purchasedSkinIds.filter((id) => SKINS.some((skinData) => skinData.id === id)));
        }
        purchasedSkinIds.add("classic");
        purchasedSkinIds.add(SKINS[selectedSkinIndex].id);
        updateHud();
        updateSkinSelector();
      }
    } catch {
      bestScore = 0;
    }
  }

  function saveState() {
    void sdk.gameState.save({
      version: SAVE_VERSION,
      bestScore,
      selectedSkinIndex,
      bambooCoins,
      heartsOwned,
      fullSkillBoost,
      purchasedSkinIds: [...purchasedSkinIds],
    }).catch(() => {});
  }

  function saveAndSubmit(runScore) {
    if (!Number.isFinite(runScore)) return;
    const finalScore = Math.max(0, Math.floor(runScore));
    bestScore = Math.max(bestScore, finalScore);
    updateHud();
    saveState();
    void sdk.leaderboard.submit(finalScore).catch(() => {});
  }

  function haptic(pattern) {
    try {
      if (sdk.device?.haptics?.isSupported?.()) void sdk.device.haptics.vibrate(pattern).catch(() => {});
    } catch {
      // Optional device feedback.
    }
  }

  function lane() {
    const laneWidth = Math.min(width * 0.96, 520);
    return { left: (width - laneWidth) / 2, right: (width + laneWidth) / 2, width: laneWidth };
  }

  function playerRadius() {
    return clamp(width * 0.092, 30, 52);
  }

  function platformHeight(platform) {
    return clamp(platform.w * 0.28, 34, 76);
  }

  function levelFromScore(value) {
    return clamp(Math.floor(value / LEVEL_STEP), 0, LEVEL_COUNT - 1);
  }

  function levelDifficulty() {
    return currentLevel / (LEVEL_COUNT - 1);
  }

  function resetWorld() {
    if (width <= 0 || height <= 0) return;
    const playLane = lane();
    const radius = playerRadius();
    player = { x: width / 2, y: -radius, previousY: -radius, vx: 0, vy: 0, radius, squash: 0, tilt: 0 };
    platforms = [];
    pickups = [];
    enemies = [];
    particles = [];
    heightScore = 0;
    bambooScore = 0;
    runCoins = 0;
    score = 0;
    combo = 1;
    comboTimer = 0;
    skillCharge = 0;
    runHp = heartsOwned;
    zombieReviveAvailable = false;
    shieldTimer = 0;
    slowMistTimer = 0;
    magnetTimer = 0;
    goldenTimer = 0;
    shake = 0;
    toastTimer = 0;
    currentLevel = 0;
    lastAnnouncedLevel = 0;
    highestPlatformY = 0;
    cameraY = -height * 0.62;
    mistY = cameraY + height * 1.22;
    runEnded = false;
    addPlatform(width / 2, 0, clamp(playLane.width * 0.56, 170, 285), true);
    while (highestPlatformY > cameraY - height * 1.45) addNextPlatform();
    updateHud();
    updateSkillButton();
  }

  function addPlatform(x, y, w, safe = false) {
    const levelIndex = clamp(Math.floor(Math.max(0, -y) / 900), 0, LEVEL_COUNT - 1);
    platforms.push({ x, y, w: w * skin().platformMul, safe, levelIndex });
    highestPlatformY = Math.min(highestPlatformY, y);

    if (safe) return;

    const platformDifficulty = Math.min(1, Math.max(0, -y / 2600));
    const pickupX = x + (Math.random() < 0.52 ? -1 : 1) * w * clamp(0.32 + Math.random() * 0.2, 0.28, 0.52);
    pickups.push({
      x: clamp(pickupX, lane().left + 26, lane().right - 26),
      y: y - clamp(width * 0.17, 56, 82),
      r: clamp(width * 0.046, 18, 28),
      taken: false,
      phase: Math.random() * Math.PI * 2,
    });

    const enemyChance = settings.waspChance * 0.75 + levelIndex * 0.075 + platformDifficulty * 0.2;
    const enemyCount = Math.random() < enemyChance ? 1 + (levelIndex > 5 && Math.random() < 0.32 ? 1 : 0) : 0;
    for (let i = 0; i < enemyCount; i += 1) spawnEnemyNearPlatform(x, y, w, levelIndex, i);
  }

  function spawnEnemyNearPlatform(x, y, w, levelIndex, offset) {
    const maxType = clamp(Math.floor(levelIndex / 2) + 1, 1, ENEMY_TYPES.length);
    const type = ENEMY_TYPES[Math.floor(Math.random() * maxType)];
    const side = Math.random() < 0.5 ? -1 : 1;
    const baseX = clamp(x + side * w * (0.72 + offset * 0.22), lane().left + 38, lane().right - 38);
    enemies.push({
      type,
      baseX,
      x: baseX,
      y: y - clamp(width * (type === "spike_bamboo" ? 0.03 : 0.12), 24, 66),
      amp: type === "spike_bamboo" ? 0 : clamp(width * (0.06 + Math.random() * 0.08 + levelIndex * 0.006), 22, 70),
      speed: 1.05 + Math.random() * 0.78 + levelIndex * 0.12,
      phase: Math.random() * Math.PI * 2,
      r: clamp(width * (type === "spike_bamboo" ? 0.06 : 0.052), 20, 34),
      stunned: 0,
    });
  }

  function addNextPlatform() {
    const playLane = lane();
    const difficulty = Math.min(1, Math.max(0, -highestPlatformY / 3200));
    const gapScale = clamp(width / 390, 0.86, 1.08);
    const gap = settings.platformGap * gapScale + Math.random() * 24 + difficulty * 38;
    const y = highestPlatformY - gap;
    const w = clamp(playLane.width * (0.47 - difficulty * 0.18), 104, 245);
    const x = playLane.left + w / 2 + Math.random() * (playLane.width - w);
    addPlatform(x, y, w);
  }

  function updateHud() {
    const previousLevel = currentLevel;
    score = Math.max(0, Math.floor(heightScore + bambooScore));
    currentLevel = levelFromScore(score);
    if (started && currentLevel !== previousLevel && currentLevel > lastAnnouncedLevel) {
      lastAnnouncedLevel = currentLevel;
      showToast(`Level ${currentLevel + 1}: ${LEVEL_NAMES[currentLevel]}`, 1.5);
      shake = Math.max(shake, 5 * settings.juiceIntensity);
    }
    if (scoreValue) scoreValue.textContent = String(score);
    if (scoreLabel) scoreLabel.textContent = `Best ${bestScore}`;
    if (comboValue) comboValue.textContent = `×${combo}`;
    if (levelValue) levelValue.textContent = String(currentLevel + 1);
    if (coinValue) coinValue.textContent = String(bambooCoins);
    if (heartValue) heartValue.textContent = "♥".repeat(Math.max(1, runHp || heartsOwned));
    updateSkillButton();
    updateShopUI();
  }

  function updateSkinSelector() {
    if (!skinSelector) return;
    skinSelector.querySelectorAll(".skin-button").forEach((button, index) => {
      const isOwned = purchasedSkinIds.has(SKINS[index].id);
      button.classList.toggle("is-selected", index === selectedSkinIndex);
      button.classList.toggle("is-locked", !isOwned);
      button.classList.toggle("is-affordable", !isOwned && bambooCoins >= SKINS[index].cost);
      button.disabled = started && !gameOver;
      const price = button.querySelector("[data-price]");
      if (price) price.textContent = isOwned ? SKINS[index].buff : `${SKINS[index].cost} bamboo`;
    });
    updateSkillButton();
    updateShopUI();
  }

  function updateShopUI() {
    if (buyHpButton) {
      const canBuyHp = heartsOwned < 3 && bambooCoins >= HP_PRICE && (!started || gameOver);
      buyHpButton.disabled = !canBuyHp;
      buyHpButton.querySelector("span").textContent = heartsOwned >= 3 ? "Max HP" : `HP ${heartsOwned}/3 · ${HP_PRICE}`;
    }
    if (buySkillButton) {
      const canBuySkill = !fullSkillBoost && bambooCoins >= FULL_SKILL_PRICE && (!started || gameOver);
      buySkillButton.disabled = !canBuySkill;
      buySkillButton.querySelector("span").textContent = fullSkillBoost ? "Full Skill Ready" : `Full Skill · ${FULL_SKILL_PRICE}`;
    }
  }

  function updateSkillButton() {
    if (!skillButton) return;
    const activeSkin = skin();
    const ready = skillCharge >= 100;
    skillFill.style.setProperty("--charge", `${clamp(skillCharge, 0, 100)}%`);
    skillText.textContent = ready ? "SKILL" : `${Math.floor(skillCharge)}%`;
    skillStatus.textContent = activeSkin.skill;
    skillButton.classList.toggle("is-ready", ready);
    skillButton.disabled = !started || gameOver || !ready;
  }

  function showToast(message, seconds = 1.35) {
    toast.textContent = message;
    toast.hidden = false;
    toastTimer = seconds;
  }

  function updateOverlay(state, reason = "") {
    if (!overlay) return;
    if (state === "loading") {
      overlay.hidden = false;
      overlayTitle.textContent = "Zombie Shop";
      overlayCopy.textContent = "Loading skins…";
      overlayScore.textContent = "";
      return;
    }
    if (state === "error" || loadingError) {
      overlay.hidden = false;
      overlayTitle.textContent = "Zombie Shop";
      overlayCopy.textContent = "Art failed — tap to retry";
      overlayScore.textContent = "";
      return;
    }
    if (state === "gameover") {
      overlay.hidden = false;
      overlayTitle.textContent = reason || "Mist caught you";
      overlayCopy.textContent = "Tap to retry";
      overlayScore.textContent = `Score ${score} · +${runCoins} bamboo · Best ${bestScore}`;
      return;
    }
    overlay.hidden = false;
    overlayTitle.textContent = "Zombie Shop";
    overlayCopy.textContent = `Tap to start · ${skin().name}: ${skin().buff}`;
    overlayScore.textContent = bestScore > 0 ? `Best ${bestScore}` : "Choose a skin below";
  }

  function beginRun() {
    if (!assetsReady) return;
    resetWorld();
    started = true;
    gameOver = false;
    runEnded = false;
    runHp = heartsOwned;
    zombieReviveAvailable = skin().id === "zombie";
    if (fullSkillBoost) {
      skillCharge = 100;
      fullSkillBoost = false;
      saveState();
    }
    player.vy = -settings.launchPower * skin().jumpMul * 0.92;
    overlay.hidden = true;
    updateSkinSelector();
    showToast(`${skin().name}: ${skin().skill}`, 1.2);
    haptic(25);
  }

  function endRun(reason) {
    if (runEnded) return;
    runEnded = true;
    gameOver = true;
    started = false;
    pointer.active = false;
    shake = Math.max(shake, 16 * settings.juiceIntensity);
    haptic([55, 30, 75]);
    saveAndSubmit(score);
    updateSkinSelector();
    updateOverlay("gameover", reason);
  }

  function respawnPlayer(reason, free = false) {
    const safeY = cameraY + height * 0.58;
    const playLane = lane();
    addPlatform(width / 2, safeY + player.radius * 1.1, clamp(playLane.width * 0.56, 175, 285), true);
    player.x = width / 2;
    player.y = safeY - player.radius;
    player.previousY = player.y;
    player.vx = 0;
    player.vy = -settings.launchPower * skin().jumpMul * 0.88;
    mistY = Math.max(mistY, player.y + height * 0.88);
    enemies = enemies.filter((enemy) => Math.abs(enemy.y - player.y) > height * 0.45);
    shieldTimer = Math.max(shieldTimer, 2.4);
    shake = Math.max(shake, 10 * settings.juiceIntensity);
    spawnBurst(player.x, player.y, free ? "#89ff9a" : "#ff8d8d", 22);
    showToast(free ? `${reason} · zombie revive` : `${reason} · HP ${runHp}`, 1.2);
    haptic([35, 25, 35]);
    updateHud();
  }

  function handleDeath(reason) {
    if (runEnded || gameOver) return;
    if (runHp > 1) {
      runHp -= 1;
      respawnPlayer(reason);
      return;
    }
    if (skin().id === "zombie" && zombieReviveAvailable) {
      zombieReviveAvailable = false;
      respawnPlayer(reason, true);
      return;
    }
    endRun(reason);
  }

  function spawnBurst(x, y, color = "#ffe87a", amount = 10) {
    const intensity = settings.juiceIntensity;
    for (let i = 0; i < amount * intensity; i += 1) {
      const angle = Math.random() * Math.PI * 2;
      const speed = 55 + Math.random() * 135;
      particles.push({ x, y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed - 45, life: 0.55 + Math.random() * 0.32, maxLife: 0.8, size: 3 + Math.random() * 5, color, leaf: Math.random() < 0.28, rot: Math.random() * Math.PI * 2 });
    }
  }

  function useSkill() {
    if (!started || gameOver || skillCharge < 100) return;
    const activeSkin = skin();
    skillCharge = 0;
    shake = Math.max(shake, 6 * settings.juiceIntensity);
    haptic([28, 22, 28]);

    if (activeSkin.power === "shield") {
      shieldTimer = 4.2;
      showToast(`${activeSkin.name} shield`, 1);
    } else if (activeSkin.power === "mist") {
      slowMistTimer = 5.5;
      mistY += height * 0.18;
      showToast("Mist pushed back", 1);
    } else if (activeSkin.power === "score") {
      bambooScore += 120 + combo * 25;
      combo = clamp(combo + 2, 1, 9);
      showToast("Snack Rush +score", 1);
    } else if (activeSkin.power === "dash") {
      player.vy = -settings.launchPower * activeSkin.jumpMul * 1.45;
      player.y -= 34;
      shieldTimer = Math.max(shieldTimer, 1.1);
      showToast("Shadow Dash", 0.9);
    } else if (activeSkin.power === "magnet") {
      magnetTimer = 6;
      showToast("Petal Magnet", 1);
    } else if (activeSkin.power === "clear") {
      enemies.forEach((enemy) => { enemy.stunned = 3.6; });
      enemies = enemies.filter((enemy) => Math.abs(enemy.y - player.y) > height * 0.52);
      spawnBurst(player.x, player.y, "#95e7ff", 22);
      showToast("Thunder clears path", 1);
    } else if (activeSkin.power === "platform") {
      addPlatform(player.x, player.y + player.radius * 1.35, clamp(lane().width * 0.5, 155, 260), true);
      showToast("Perch grown", 1);
    } else if (activeSkin.power === "combo") {
      goldenTimer = 6;
      combo = 9;
      comboTimer = 6;
      showToast("Golden combo ×9", 1);
    } else if (activeSkin.power === "fire") {
      enemies = enemies.filter((enemy) => distance(player, enemy) > width * 0.55);
      player.vy = Math.min(player.vy, -settings.launchPower * activeSkin.jumpMul * 1.2);
      spawnBurst(player.x, player.y, "#ff9e47", 26);
      showToast("Ember Wave", 1);
    } else if (activeSkin.power === "zombie") {
      zombieReviveAvailable = true;
      shieldTimer = Math.max(shieldTimer, 3.2);
      mistY += height * 0.12;
      player.vy = Math.min(player.vy, -settings.launchPower * activeSkin.jumpMul * 1.08);
      spawnBurst(player.x, player.y, "#83ff8f", 24);
      showToast("Grave Bounce ready", 1);
    }
    updateHud();
  }

  function update(dt, time) {
    const activeSkin = skin();
    player.previousY = player.y;

    const dir = pointer.active ? (pointer.x < width * 0.5 ? -1 : 1) : 0;
    const targetVx = dir * settings.moveSpeed * activeSkin.speedMul;
    player.vx = lerp(player.vx, targetVx, pointer.active ? 0.22 : 0.08);
    player.vy += settings.gravity * dt;
    player.x += player.vx * dt;
    player.y += player.vy * dt;
    player.squash = lerp(player.squash, 0, 0.14);
    player.tilt = lerp(player.tilt, clamp(player.vx / (settings.moveSpeed * activeSkin.speedMul), -1, 1) * 0.18, 0.12);

    const playLane = lane();
    const minX = playLane.left + player.radius * 0.58;
    const maxX = playLane.right - player.radius * 0.58;
    if (player.x < minX || player.x > maxX) {
      player.x = clamp(player.x, minX, maxX);
      player.vx *= -0.4;
      shake = Math.max(shake, 2 * settings.juiceIntensity);
    }

    if (magnetTimer > 0) {
      pickups.forEach((pickup) => {
        if (pickup.taken) return;
        const dx = player.x - pickup.x;
        const dy = player.y - pickup.y;
        const pull = clamp(1 - Math.hypot(dx, dy) / 260, 0, 1) * 6.2;
        pickup.x += dx * pull * dt;
        pickup.y += dy * pull * dt;
      });
    }

    if (player.vy > 0) {
      platforms.forEach((platform) => {
        const previousBottom = player.previousY + player.radius;
        const bottom = player.y + player.radius;
        const withinX = player.x > platform.x - platform.w / 2 - player.radius * 0.3
          && player.x < platform.x + platform.w / 2 + player.radius * 0.3;
        if (previousBottom <= platform.y && bottom >= platform.y && withinX) {
          player.y = platform.y - player.radius;
          player.vy = -settings.launchPower * activeSkin.jumpMul * (1 + Math.min(combo - 1, 8) * 0.024);
          player.squash = 1;
          skillCharge = clamp(skillCharge + 8 * activeSkin.chargeRate, 0, 100);
          shake = Math.max(shake, 3.2 * settings.juiceIntensity);
          spawnBurst(player.x, platform.y - 4, "#d9f97d", 6);
          haptic(18);
        }
      });
    }

    pickups.forEach((pickup) => {
      if (pickup.taken) return;
      pickup.phase += dt * 3.2;
      if (distance(player, pickup) < player.radius + pickup.r * 0.82) {
        pickup.taken = true;
        combo = clamp(combo + 1, 1, 9);
        comboTimer = 4.8 * activeSkin.comboMul;
        const scoreGain = Math.floor((10 * combo + currentLevel * 4) * activeSkin.scoreMul * (goldenTimer > 0 ? 1.4 : 1));
        const coinGain = Math.max(1, Math.floor((4 + currentLevel + combo * 0.6) * (activeSkin.id === "ginger" ? 1.25 : 1)));
        bambooScore += scoreGain;
        bambooCoins += coinGain;
        runCoins += coinGain;
        skillCharge = clamp(skillCharge + 16 * activeSkin.chargeRate, 0, 100);
        player.vy -= 34 + combo * 5;
        shake = Math.max(shake, 4.5 * settings.juiceIntensity);
        spawnBurst(pickup.x, pickup.y, "#ffe778", 14);
        showToast(`+${coinGain} bamboo · ×${combo}`, 0.9);
        haptic(20);
      }
    });

    enemies.forEach((enemy) => {
      if (enemy.stunned > 0) {
        enemy.stunned -= dt;
      } else if (enemy.type === "thorn_orb") {
        enemy.x = enemy.baseX + Math.sin(time * enemy.speed + enemy.phase) * enemy.amp * 0.7;
        enemy.y += Math.sin(time * 2.4 + enemy.phase) * dt * 14;
      } else if (enemy.type === "spike_bamboo") {
        enemy.x = enemy.baseX;
      } else {
        enemy.x = enemy.baseX + Math.sin(time * enemy.speed + enemy.phase) * enemy.amp;
      }
      if (shieldTimer <= 0 && distance(player, enemy) < player.radius * 0.72 + enemy.r * 0.62) {
        handleDeath(`${enemy.type === "spike_bamboo" ? "Bamboo spike" : "Enemy hit"}`);
      }
    });

    comboTimer -= dt;
    shieldTimer = Math.max(0, shieldTimer - dt);
    slowMistTimer = Math.max(0, slowMistTimer - dt);
    magnetTimer = Math.max(0, magnetTimer - dt);
    goldenTimer = Math.max(0, goldenTimer - dt);
    if (comboTimer <= 0) combo = 1;

    heightScore = Math.max(heightScore, Math.floor(Math.max(0, -player.y) / 10));
    const targetCameraY = player.y - height * 0.46;
    if (targetCameraY < cameraY) cameraY = lerp(cameraY, targetCameraY, 0.11);

    const difficulty = levelDifficulty();
    const mistMul = activeSkin.mistMul * (slowMistTimer > 0 ? 0.45 : 1);
    const mistSpeed = settings.mistRiseSpeed * mistMul * (1 + Math.min(heightScore / 220, 1.5) + difficulty * 0.85);
    mistY -= mistSpeed * dt;
    mistY = Math.min(mistY, cameraY + height + 92);

    while (highestPlatformY > cameraY - height * 0.8) addNextPlatform();

    const lowerCull = cameraY + height + 250;
    platforms = platforms.filter((platform) => platform.y < lowerCull);
    pickups = pickups.filter((pickup) => pickup.y < lowerCull && !pickup.taken);
    enemies = enemies.filter((enemy) => enemy.y < lowerCull);
    particles.forEach((particle) => {
      particle.life -= dt;
      particle.x += particle.vx * dt;
      particle.y += particle.vy * dt;
      particle.vy += 240 * dt;
    });
    particles = particles.filter((particle) => particle.life > 0);
    if (toastTimer > 0) {
      toastTimer -= dt;
      if (toastTimer <= 0) toast.hidden = true;
    }
    shake = Math.max(0, shake - dt * 24);
    updateHud();
    if (player.y + player.radius * 0.82 > mistY) handleDeath("Mist caught you");
  }

  function drawBackground() {
    const image = images.levelBgs?.[currentLevel];
    if (!image) return;
    const scale = Math.max(width / image.width, height / image.height);
    const drawW = image.width * scale;
    const drawH = image.height * scale;
    const sway = Math.sin(cameraY * 0.003) * 8;
    ctx.drawImage(image, (width - drawW) / 2 + sway, (height - drawH) / 2, drawW, drawH);
    const haze = ctx.createLinearGradient(0, 0, 0, height);
    haze.addColorStop(0, currentLevel >= 8 ? "rgba(255, 225, 190, 0.13)" : "rgba(178, 255, 184, 0.12)");
    haze.addColorStop(0.55, "rgba(7, 43, 35, 0.04)");
    haze.addColorStop(1, currentLevel >= 6 ? "rgba(54, 18, 36, 0.26)" : "rgba(5, 25, 28, 0.24)");
    ctx.fillStyle = haze;
    ctx.fillRect(0, 0, width, height);
  }

  function drawPlatformSprite(platform, screenY) {
    const frame = frameByName(frames.platforms, `level_${clamp(platform.levelIndex + 1, 1, LEVEL_COUNT)}`);
    const crop = frame.content || frame.source;
    const h = platformHeight(platform);
    ctx.drawImage(images.platformAtlas, crop.x, crop.y, crop.w, crop.h, platform.x - platform.w / 2, screenY - h * 0.55, platform.w, h);
  }

  function drawPlatforms() {
    platforms.forEach((platform) => {
      const screenY = platform.y - cameraY;
      if (screenY < -90 || screenY > height + 100) return;
      ctx.save();
      ctx.globalAlpha = platform.safe ? 1 : 0.98;
      drawPlatformSprite(platform, screenY);
      ctx.restore();
    });
  }

  function drawPickups(time) {
    const frame = frameByName(frames.objects, "golden_shoot");
    pickups.forEach((pickup) => {
      const y = pickup.y - cameraY + Math.sin(time * 4 + pickup.phase) * 4;
      if (y < -80 || y > height + 80) return;
      const size = pickup.r * 2.25;
      ctx.save();
      ctx.globalAlpha = 0.9;
      const glow = ctx.createRadialGradient(pickup.x, y, 4, pickup.x, y, size * 1.1);
      glow.addColorStop(0, magnetTimer > 0 ? "rgba(255, 170, 225, 0.58)" : "rgba(255, 238, 119, 0.55)");
      glow.addColorStop(1, "rgba(255, 205, 68, 0)");
      ctx.fillStyle = glow;
      ctx.beginPath();
      ctx.arc(pickup.x, y, size * 1.1, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
      drawFrameInCell(ctx, images.objects, frame, pickup.x - size / 2, y - size / 2, size, size);
    });
  }

  function drawEnemies(time) {
    enemies.forEach((enemy) => {
      const y = enemy.y - cameraY;
      if (y < -100 || y > height + 100) return;
      const frame = frameByName(frames.enemies, enemy.type);
      const pulse = enemy.stunned > 0 ? 0.28 : 0.5 + Math.sin(time * 8 + enemy.phase) * 0.18;
      ctx.save();
      ctx.globalAlpha = enemy.stunned > 0 ? 0.55 : 0.88;
      ctx.strokeStyle = `rgba(255, 94, 61, ${pulse})`;
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.arc(enemy.x, y, enemy.r * 1.35, 0, Math.PI * 2);
      ctx.stroke();
      ctx.restore();
      const size = enemy.r * (enemy.type === "spike_bamboo" ? 2.75 : 2.45);
      drawFrameInCell(ctx, images.enemyAtlas, frame, enemy.x - size / 2, y - size / 2, size, size);
    });
  }

  function skinFrameForVelocity(time) {
    const row = skinRows.get(skin().id) || { image: images.skinA, frames: animationByName(frames.skinsA, "classic") };
    const phase = player.vy > 160 ? [2, 3] : player.vy < -360 ? [1, 2] : [0, 1];
    return { image: row.image, frame: row.frames[phase[Math.floor(time * 8) % phase.length]] };
  }

  function drawPanda(time) {
    if (!player) return;
    const { image, frame } = skinFrameForVelocity(time);
    const idleBob = !started && !gameOver ? Math.sin(time * 3.2) * 7 : 0;
    const screenY = player.y - cameraY + idleBob;
    const squash = player.squash * 0.06 * settings.juiceIntensity;
    const scale = (player.radius * (2.45 + squash)) / frame.source.w;
    if (shieldTimer > 0 || goldenTimer > 0) {
      ctx.save();
      ctx.globalAlpha = 0.52;
      ctx.strokeStyle = goldenTimer > 0 ? "#ffe777" : "#d7f5ff";
      ctx.lineWidth = 5;
      ctx.beginPath();
      ctx.arc(player.x, screenY + player.radius * 0.18, player.radius * 1.25, 0, Math.PI * 2);
      ctx.stroke();
      ctx.restore();
    }
    drawAnchoredFrame(ctx, image, frame, player.x, screenY + player.radius * 0.95, scale, player.tilt);
  }

  function drawParticles() {
    const leafFrame = frames.objects ? frameByName(frames.objects, "leaf_burst") : null;
    particles.forEach((particle) => {
      const y = particle.y - cameraY;
      const alpha = clamp(particle.life / particle.maxLife, 0, 1);
      ctx.save();
      ctx.globalAlpha = alpha;
      if (particle.leaf && leafFrame) {
        const size = particle.size * 4.4 * alpha;
        ctx.translate(particle.x, y);
        ctx.rotate(particle.rot + alpha * 1.2);
        drawFrameInCell(ctx, images.objects, leafFrame, -size / 2, -size / 2, size, size);
      } else {
        ctx.fillStyle = particle.color;
        ctx.beginPath();
        ctx.arc(particle.x, y, particle.size * alpha, 0, Math.PI * 2);
        ctx.fill();
      }
      ctx.restore();
    });
  }

  function drawMist(time) {
    const screenY = mistY - cameraY;
    const top = clamp(screenY, height * 0.08, height + 80);
    const gradient = ctx.createLinearGradient(0, top - 80, 0, height);
    gradient.addColorStop(0, "rgba(72, 221, 206, 0)");
    gradient.addColorStop(0.28, currentLevel >= 8 ? "rgba(255, 112, 78, 0.32)" : "rgba(72, 221, 206, 0.35)");
    gradient.addColorStop(1, currentLevel >= 8 ? "rgba(215, 68, 62, 0.82)" : "rgba(36, 174, 188, 0.88)");
    ctx.fillStyle = gradient;
    ctx.fillRect(0, top - 80, width, height - top + 80);
    const puffFrame = frameByName(frames.objects, "mist_puff");
    const puffSize = clamp(width * 0.38, 120, 210);
    for (let x = -puffSize * 0.35; x < width + puffSize; x += puffSize * 0.64) {
      const bob = Math.sin(time * 1.8 + x * 0.013) * 9;
      ctx.save();
      ctx.globalAlpha = 0.34;
      drawFrameInCell(ctx, images.objects, puffFrame, x, top - puffSize * 0.42 + bob, puffSize, puffSize * 0.78);
      ctx.restore();
    }
  }

  function render(time) {
    if (!ctx || width <= 0 || height <= 0) return;
    ctx.clearRect(0, 0, width, height);
    if (!assetsReady) {
      ctx.fillStyle = "#12382f";
      ctx.fillRect(0, 0, width, height);
      return;
    }
    ctx.save();
    if (shake > 0) {
      const amount = shake * settings.juiceIntensity;
      ctx.translate((Math.random() - 0.5) * amount, (Math.random() - 0.5) * amount);
    }
    drawBackground();
    drawPickups(time);
    drawEnemies(time);
    drawPlatforms();
    drawParticles();
    drawPanda(time);
    drawMist(time);
    ctx.restore();
  }

  function loop(now) {
    if (destroyed) return;
    const dt = Math.min(0.034, Math.max(0, (now - lastTime) / 1000 || 0));
    lastTime = now;
    const time = now / 1000;
    if (started && !gameOver && player) update(dt, time);
    else if (toastTimer > 0) {
      toastTimer -= dt;
      if (toastTimer <= 0) toast.hidden = true;
    }
    render(time);
    rafId = requestAnimationFrame(loop);
  }

  function resize() {
    const rect = root.getBoundingClientRect();
    if (rect.width <= 0 || rect.height <= 0) return;
    const oldWidth = width || rect.width;
    width = rect.width;
    height = rect.height;
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.max(1, Math.floor(width * dpr));
    canvas.height = Math.max(1, Math.floor(height * dpr));
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    if (player && oldWidth > 0) {
      const scaleX = width / oldWidth;
      player.x *= scaleX;
      platforms.forEach((platform) => { platform.x *= scaleX; platform.w *= scaleX; });
      pickups.forEach((pickup) => { pickup.x *= scaleX; });
      enemies.forEach((enemy) => { enemy.x *= scaleX; enemy.baseX *= scaleX; });
    }
    if (!started) resetWorld();
  }

  function setPointer(event) {
    const rect = root.getBoundingClientRect();
    pointer.active = true;
    pointer.id = event.pointerId;
    pointer.x = event.clientX - rect.left;
    root.setPointerCapture?.(event.pointerId);
  }

  function onPointerDown(event) {
    if (event.pointerType === "mouse" && event.button !== 0) return;
    if (event.target.closest?.(".skin-button, .skill-button, .shop-button")) return;
    event.preventDefault();
    if (loadingError) {
      loadingError = false;
      updateOverlay("loading");
      void preloadAssets();
      return;
    }
    if (!assetsReady) return;
    if (!started || gameOver) beginRun();
    setPointer(event);
  }

  function onPointerMove(event) {
    if (!pointer.active || pointer.id !== event.pointerId) return;
    const rect = root.getBoundingClientRect();
    pointer.x = event.clientX - rect.left;
  }

  function onPointerUp(event) {
    if (pointer.id !== event.pointerId) return;
    pointer.active = false;
    pointer.id = null;
  }

  function selectSkin(index) {
    if (started && !gameOver) return;
    const nextSkin = SKINS[index];
    if (!purchasedSkinIds.has(nextSkin.id)) {
      if (bambooCoins < nextSkin.cost) {
        showToast(`Need ${nextSkin.cost - bambooCoins} bamboo`, 1);
        return;
      }
      bambooCoins -= nextSkin.cost;
      purchasedSkinIds.add(nextSkin.id);
      showToast(`${nextSkin.name} bought`, 1.1);
    }
    selectedSkinIndex = index;
    saveState();
    resetWorld();
    updateSkinSelector();
    updateOverlay("ready");
    showToast(`${SKINS[index].name}: ${SKINS[index].skill}`, 1.1);
  }

  function buyHp() {
    if ((started && !gameOver) || heartsOwned >= 3) return;
    if (bambooCoins < HP_PRICE) {
      showToast(`Need ${HP_PRICE - bambooCoins} bamboo`, 1);
      return;
    }
    bambooCoins -= HP_PRICE;
    heartsOwned = clamp(heartsOwned + 1, 1, 3);
    runHp = heartsOwned;
    saveState();
    updateHud();
    showToast(`HP upgraded ${heartsOwned}/3`, 1.1);
  }

  function buyFullSkill() {
    if ((started && !gameOver) || fullSkillBoost) return;
    if (bambooCoins < FULL_SKILL_PRICE) {
      showToast(`Need ${FULL_SKILL_PRICE - bambooCoins} bamboo`, 1);
      return;
    }
    bambooCoins -= FULL_SKILL_PRICE;
    fullSkillBoost = true;
    saveState();
    updateHud();
    showToast("Next run starts full skill", 1.2);
  }

  function buildDom() {
    root = document.createElement("section");
    root.className = "game-root";
    root.setAttribute("aria-label", "Bamboo Belly Bounce Zombie Shop game");
    canvas = document.createElement("canvas");
    canvas.className = "game-canvas game-surface";
    ctx = canvas.getContext("2d");

    const hud = document.createElement("div");
    hud.className = "hud";
    hud.innerHTML = `
      <div class="hud-badge"><strong data-score>0</strong><span data-score-label>Best 0</span></div>
      <div class="hud-badge hud-level"><strong data-level>1</strong><span>Level</span></div>
      <div class="hud-badge"><strong data-hearts>♥</strong><span>HP</span></div>
      <div class="hud-badge"><strong data-combo>×1</strong><span data-coins>0 bamboo</span></div>
    `;
    scoreValue = hud.querySelector("[data-score]");
    scoreLabel = hud.querySelector("[data-score-label]");
    comboValue = hud.querySelector("[data-combo]");
    levelValue = hud.querySelector("[data-level]");
    heartValue = hud.querySelector("[data-hearts]");
    coinValue = hud.querySelector("[data-coins]");

    skillButton = document.createElement("button");
    skillButton.className = "skill-button";
    skillButton.type = "button";
    skillButton.innerHTML = `<span class="skill-fill"></span><strong>0%</strong><em>Skill</em>`;
    skillFill = skillButton.querySelector(".skill-fill");
    skillText = skillButton.querySelector("strong");
    skillStatus = skillButton.querySelector("em");
    skillButton.addEventListener("pointerdown", (event) => { event.preventDefault(); event.stopPropagation(); useSkill(); });

    skinSelector = document.createElement("div");
    skinSelector.className = "skin-selector";
    skinSelector.innerHTML = `
      <div class="shop-controls">
        <div class="coin-pill"><strong data-shop-coins>0</strong><span>bamboo</span></div>
        <button class="shop-button" type="button" data-buy-hp><span>HP 1/3 · ${HP_PRICE}</span></button>
        <button class="shop-button" type="button" data-buy-skill><span>Full Skill · ${FULL_SKILL_PRICE}</span></button>
      </div>
      <div class="skin-row">
        ${SKINS.map((skinData, index) => `
          <button class="skin-button" type="button" data-index="${index}">
            <span>${skinData.short}</span><strong>${skinData.name}</strong><em data-price>${skinData.cost ? `${skinData.cost} bamboo` : skinData.buff}</em>
          </button>
        `).join("")}
      </div>
    `;
    coinValue = hud.querySelector("[data-coins]");
    buyHpButton = skinSelector.querySelector("[data-buy-hp]");
    buySkillButton = skinSelector.querySelector("[data-buy-skill]");
    const shopCoinValue = skinSelector.querySelector("[data-shop-coins]");
    skinSelector.addEventListener("pointerdown", (event) => {
      const button = event.target.closest(".skin-button");
      if (!button) return;
      event.preventDefault();
      event.stopPropagation();
      selectSkin(Number(button.dataset.index));
    });
    buyHpButton.addEventListener("pointerdown", (event) => { event.preventDefault(); event.stopPropagation(); buyHp(); });
    buySkillButton.addEventListener("pointerdown", (event) => { event.preventDefault(); event.stopPropagation(); buyFullSkill(); });
    coinValue = {
      set textContent(value) {
        hud.querySelector("[data-coins]").textContent = `${value} bamboo`;
        shopCoinValue.textContent = value;
      },
    };

    toast = document.createElement("div");
    toast.className = "toast";
    toast.hidden = true;
    overlay = document.createElement("div");
    overlay.className = "overlay";
    overlay.innerHTML = `
      <div class="overlay-panel">
        <h1 class="overlay-title"></h1>
        <p class="overlay-copy"></p>
        <p class="overlay-score"></p>
      </div>
    `;
    overlayTitle = overlay.querySelector(".overlay-title");
    overlayCopy = overlay.querySelector(".overlay-copy");
    overlayScore = overlay.querySelector(".overlay-score");
    root.append(canvas, hud, skillButton, toast, overlay, skinSelector);
    mount.replaceChildren(root);
  }

  return {
    start() {
      destroyed = false;
      buildDom();
      subscribeTweaks();
      updateOverlay("loading");
      resizeObserver = new ResizeObserver(resize);
      resizeObserver.observe(root);
      resize();
      root.addEventListener("pointerdown", onPointerDown);
      root.addEventListener("pointermove", onPointerMove);
      root.addEventListener("pointerup", onPointerUp);
      root.addEventListener("pointercancel", onPointerUp);
      void loadSave();
      void preloadAssets();
      lastTime = performance.now();
      rafId = requestAnimationFrame(loop);
    },
    destroy() {
      destroyed = true;
      cancelAnimationFrame(rafId);
      resizeObserver?.disconnect();
      unsubscribers.forEach((unsubscribe) => unsubscribe());
      unsubscribers = [];
      root?.removeEventListener("pointerdown", onPointerDown);
      root?.removeEventListener("pointermove", onPointerMove);
      root?.removeEventListener("pointerup", onPointerUp);
      root?.removeEventListener("pointercancel", onPointerUp);
      mount.replaceChildren();
    },
  };
}
