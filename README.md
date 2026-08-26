# 🛑 Error Model Replacer — Never See A Red ERROR Again

Are your new players instantly disconnecting because their screen is blocked by giant, flashing red **ERROR** models while they download your server content?

**Error Model Replacer** is the ultimate, production-ready solution to this iconic Garry's Mod problem.

Instead of forcing players to stare at huge red ERROR models, this script **procedurally reconstructs missing models on the fly** using lightweight, server-sent geometry.

If a player hasn't downloaded a car, weapon, or prop yet, they will see a clean **gray procedural mesh** (or a bounding box) instead of an `ERROR`.

Once the download finishes, the real model **seamlessly appears**.

## ✨ Features

### 🔷 Procedural Mesh Rendering

Reconstructs the exact shape of the missing model dynamically on the client.

### ⚡ Zero Configuration Required

Drop it into your `addons` folder and it works instantly.

No setup.
No FastDL changes.
No configuration required.

### 📦 Dynamic OBB Fallback

If a model is too complex to send over the network, the addon automatically falls back to a clean **Oriented Bounding Box (OBB)**.

The OBB perfectly matches the original entity's:

* Scale
* Rotation
* Position
* Parenting

### 🔄 Seamless Transition

The procedural mesh automatically disappears and restores the original entity rendering **the moment the client finishes downloading the actual `.mdl` file**.

### 🧩 Bodygroup Support

Properly reads and applies bodygroup structures to procedural meshes.

# 🛠️ For Developers & Technicians

We know server owners are concerned about **network usage, server performance, RAM consumption and memory leaks**.

That's why this addon was engineered with **extreme performance and security** in mind.

It is designed to work on **large servers with 100+ players**.

### 📡 LZMA Payload Compression & Float Truncation

Server-side geometry is rounded to **3 decimal places** and heavily compressed using **LZMA** before transmission.

This can reduce the network footprint by **up to 80%**.

### 🛡️ Strict PVS Checking — Anti-Wallhack

Geometry is only sent when the requesting client has the entity inside their **Potential Visibility Set (`TestPVS`)**.

This prevents clients from abusing the system to retrieve geometry for entities they shouldn't be able to see.

### 🚦 Aggressive Rate-Limiting

Built-in network rate limiters prevent malicious clients from spamming requests and potentially causing:

* Net choke
* Excessive CPU usage
* Server performance issues

### 🧠 RAM Protection — Anti-Zip Bomb

The client strictly limits decompressed payload sizes.

If a payload is suspiciously large, it is rejected **before it can cause an Out-Of-Memory (OOM) crash**.

### 🚀 Modern Lua Standards

The addon makes no use of the slow:

```lua
ents.GetAll()
```

Instead, it fully relies on Garry's Mod's modern and high-performance:

```lua
ents.Iterator()
```

### 🧹 Garbage Collection Safety

Aggressive reference counting ensures that `IMesh` objects are properly released when an entity is:

* Removed
* No longer tracked
* No longer required

This helps prevent **VRAM leaks** and unnecessary memory usage.

# ❓ FAQ

### Does this require players to download anything?

**No!**

The entire purpose of this addon is to fix visual clutter **while players are downloading your actual server content**, or when they have missing textures/models.

The addon itself is tiny and downloads in a fraction of a second.

### Will this cause server lag?

**Absolutely not.**

The server caches the compressed geometry the first time it is requested.

Subsequent requests for the same model require **virtually zero CPU time**.

### Does it work with customized scales or parented entities?

**Yes.**

The procedural mesh is rendered through the entity's **global spatial matrix**, meaning it fully respects:

* `SetModelScale()`
* Entity parenting
* Position
* Rotation
* Scale

## 📦 Installation

Simply place the addon inside your Garry's Mod `addons` folder:

```text
garrysmod/
└── addons/
    └── error_model_replacer/
```

Restart your server and you're done.

**No additional configuration is required.**

## 📜 License

See the repository's license file for the terms of use.
