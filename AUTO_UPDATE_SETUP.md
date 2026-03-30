# Sparkle Auto-Update Setup Guide

This guide explains how to set up automatic updates for ClipBridge using the [Sparkle 2](https://github.com/sparkle-project/Sparkle) framework.

## 📋 What is Sparkle?

Sparkle is the de-facto standard framework for macOS app updates. It provides:
- Automatic update checks
- Silent/background updates
- Delta updates (smaller downloads)
- User notifications for new versions
- Customizable update intervals

## 🚀 Quick Setup

### Step 1: Add Sparkle Package Dependency

Add this to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/sparkle-project/Sparkle.git", from: "2.0.0"),
    // ... other dependencies
],
targets: [
    .target(
        name: "ClipBridge",
        dependencies: [
            .product(name: "Sparkle", package: "Sparkle"),
            // ... other dependencies
        ]
    ),
]
```

### Step 2: Generate Ed25519 Signing Keys

```bash
# Install Sparkle tools
brew install sparkle

# Generate keys
bin/generate_keys

# This creates:
# - appcast.pem (public key) - embed in app
# - appcast_private.pem (private key) - keep secret, sign updates
```

**Important:** Never commit `appcast_private.pem` to git!

### Step 3: Create Update Manager Service

Create `ClipBridge/Services/UpdateManager.swift`:

```swift
import Foundation
import Sparkle

class UpdateManager {
    static let shared = UpdateManager()

    private let updaterController: SPUStandardUpdaterController

    init() {
        updaterController = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
    }

    func checkForUpdates() {
        updaterController.checkForUpdates(nil)
    }

    var canCheckForUpdates: Bool {
        updaterController.canCheckForUpdates
    }
}
```

### Step 4: Add Update Button to Menu

Update `MenuBarView.swift`:

```swift
Button(action: {
    UpdateManager.shared.checkForUpdates()
}) {
    HStack {
        Image(systemName: "arrow.down.circle")
        Text("Check for Updates...")
        Spacer()
    }
    .padding(.horizontal, 16)
    .padding(.vertical, 8)
    .contentShape(Rectangle())
}
```

### Step 5: Configure Sparkle in Info.plist

Add to your `Info.plist`:

```xml
<!-- Sparkle Configuration -->
<key>SUFeedURL</key>
<string>https://yourdomain.com/clipbridge/appcast.xml</string>
<key>SUPublicEDKey</key>
<string>YOUR_PUBLIC_ED25519_KEY_HERE</string>
<key>SUScheduledCheckInterval</key>
<integer>86400</integer>  <!-- Check daily (in seconds) -->
<key>SUEnableAutomaticChecks</key>
<true/>
<key>SUAutomaticallyUpdate</key>
<false/>  <!-- Let user choose to install -->
<key>SUShowReleaseNotes</key>
<true/>
<key>SUAllowsAutomaticUpdates</key>
<false/>
```

### Step 6: Create Appcast (Update Feed)

Create `appcast.xml` on your server:

```xml
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle" xmlns:dc="http://purl.org/dc/elements/1.1/">
  <channel>
    <title>ClipBridge Appcast</title>
    <link>https://yourdomain.com/clipbridge/appcast.xml</link>
    <description>Most recent updates</description>
    <language>en</language>

    <item>
      <title>Version 1.0.0</title>
      <link>https://yourdomain.com/clipbridge/</link>
      <sparkle:version>1.0.0</sparkle:version>
      <sparkle:shortVersionString>1.0.0</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>11.0</sparkle:minimumSystemVersion>
      <description>
        <![CDATA[
          <h2>ClipBridge 1.0.0</h2>
          <ul>
            <li>Initial release</li>
            <li>Automatic clipboard monitoring</li>
            <li>Searchable history</li>
          </ul>
        ]]>
      </description>
      <pubDate>Sun, 30 Mar 2026 12:00:00 +0000</pubDate>
      <enclosure
        url="https://yourdomain.com/releases/ClipBridge-1.0.0.dmg"
        sparkle:edSignature="SIGNATURE_HERE"
        sparkle:version="1.0.0"
        sparkle:shortVersionString="1.0.0"
        length="12345678"
        type="application/octet-stream"
      />
    </item>
  </channel>
</rss>
```

### Step 7: Sign and Publish Updates

```bash
# Sign the DMG with private key
bin/sign_update path/to/ClipBridge-1.0.0.dmg \
  ~/appcast_private.pem

# This outputs the signature to add to appcast.xml
# Add it as: sparkle:edSignature="SIGNATURE_HERE"
```

### Step 8: GitHub Actions Integration

Update `.github/workflows/build.yml` to generate signed appcast:

```yaml
- name: Sign DMG for Sparkle
  run: |
    # Generate appcast entry
    VERSION=${GITHUB_REF#refs/tags/v}
    DMG_SIZE=$(stat -f%z "build/ClipBridge-$VERSION.dmg")
    DMG_DATE=$(date -u +"%a, %d %b %Y %H:%M:%S GMT")

    # Sign the DMG (requires private key as secret)
    if [ -n "$SPARKLE_PRIVATE_KEY" ]; then
      echo "$SPARKLE_PRIVATE_KEY" > appcast_private.pem
      SIGNATURE=$(bin/sign_update "build/ClipBridge-$VERSION.dmg" appcast_private.pem)
      rm appcast_private.pem
    fi

    # Create new appcast entry
    cat > appcast_entry.xml << EOF
  <item>
    <title>Version $VERSION</title>
    <link>https://github.com/yourusername/clipbridge/releases/tag/$VERSION</link>
    <sparkle:version>$VERSION</sparkle:version>
    <sparkle:shortVersionString>$VERSION</sparkle:shortVersionString>
    <sparkle:minimumSystemVersion>11.0</sparkle:minimumSystemVersion>
    <description>
      <![CDATA[
        <h2>ClipBridge $VERSION</h2>
        <p>See release notes for changes.</p>
      ]]>
    </description>
    <pubDate>$DMG_DATE</pubDate>
    <enclosure
      url="https://github.com/yourusername/clipbridge/releases/download/$VERSION/ClipBridge-$VERSION.dmg"
      sparkle:edSignature="$SIGNATURE"
      sparkle:version="$VERSION"
      sparkle:shortVersionString="$VERSION"
      length="$DMG_SIZE"
      type="application/octet-stream"
    />
  </item>
EOF

    # Upload appcast entry as artifact
```

## 🔧 Configuration Options

### Update Frequency

In `Info.plist`:

```xml
<key>SUScheduledCheckInterval</key>
<integer>86400</integer>  <!-- Daily -->
<!-- 3600 = hourly -->
<!-- 604800 = weekly -->
```

### Automatic Updates

```xml
<key>SUAutomaticallyUpdate</key>
<true/>  <!-- Download and install automatically -->
```

### Beta Updates

Create separate channel:

```xml
<key>SUFeedURL</key>
<string>https://yourdomain.com/clipbridge/appcast-beta.xml</string>
```

## 📊 Hosting the Appcast

### Option 1: GitHub Pages

1. Create `gh-pages` branch
2. Add `appcast.xml` and DMG files
3. Enable GitHub Pages

### Option 2: Your Own Server

```bash
# Upload to server
scp appcast.xml user@server:/var/www/html/clipbridge/
scp ClipBridge-*.dmg user@server:/var/www/html/clipbridge/releases/

# Set proper permissions
ssh user@server
chmod 644 /var/www/html/clipbridge/appcast.xml
chmod 644 /var/www/html/clipbridge/releases/*.dmg
```

### Option 3: CDN (Recommended)

Use CloudFlare, AWS CloudFront, or similar for better performance.

## 🔐 Security Best Practices

1. **Never commit private key** - Keep `appcast_private.pem` secure
2. **Use HTTPS** - Host appcast on HTTPS URL
3. **Sign every update** - Always sign DMG files
4. **Verify signatures** - Sparkle verifies signatures automatically
5. **Limit key access** - Only main maintainer needs private key
6. **Backup keys** - Store private key in secure location

## 🧪 Testing Updates

1. **Build test version:**
   ```bash
   ./build_dmg.sh
   ```

2. **Create local appcast:**
   ```bash
   # Use file:// URL for testing
   # In Info.plist: <string>file:///path/to/appcast.xml</string>
   ```

3. **Test update flow:**
   - Run older version
   - Click "Check for Updates"
   - Should prompt to install new version

## 📝 Maintenance

### When Releasing a New Version

1. Update version in Info.plist
2. Build and sign DMG
3. Sign DMG with Sparkle
4. Add entry to appcast.xml
5. Upload DMG and appcast.xml
6. Tag release in git

### Example Release Script

```bash
#!/bin/bash
VERSION="1.1.0"

# Build
swift build -c release
./build_dmg.sh

# Sign for Sparkle
SIGNATURE=$(bin/sign_update build/ClipBridge-$VERSION.dmg ~/appcast_private.pem)

# Update appcast.xml
# (Add new entry with signature)

# Upload
./upload_release.sh $VERSION
```

## 🆚 Sparkle 2 vs Sparkle 1

This guide uses Sparkle 2. Key differences:

- **Ed25519 signatures** (more secure than DSA)
- **Swift Package Manager** support
- **Simpler API**
- **Better Swift integration**

## 📚 Additional Resources

- [Sparkle Documentation](https://sparkle-project.org/documentation/)
- [Sparkle GitHub](https://github.com/sparkle-project/Sparkle)
- [Signing Updates Guide](https://sparkle-project.org/documentation/#signing-updates)
- [Best Practices](https://sparkle-project.org/documentation/#best-practices)

## 🐛 Troubleshooting

### Updates not showing

- Check feed URL is accessible
- Verify XML is valid
- Check signature is correct
- View Console.app logs

### Signature verification failed

- Ensure public key in Info.plist matches private key
- Verify DMG wasn't modified after signing
- Check signing command executed successfully

### "Update not found"

- Verify enclosure URL is correct
- Check DMG file exists at URL
- Ensure version numbers match

---

**Need Help?** Check the [Sparkle FAQ](https://sparkle-project.org/faq/) or [GitHub Issues](https://github.com/sparkle-project/Sparkle/issues).
