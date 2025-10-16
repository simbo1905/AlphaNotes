#!/usr/bin/env swift

import Foundation

print("🔍 Testing Bundle resource loading...")

let testFiles = [
    "apple-svgrepo-com",
    "banana-svgrepo-com", 
    "coffee-svgrepo-com"
]

for file in testFiles {
    if let url = Bundle.main.url(forResource: file, withExtension: "svg") {
        print("✅ Found: \(file).svg at \(url.path)")
    } else {
        print("❌ Missing: \(file).svg")
    }
}

print("\n📁 Bundle path: \(Bundle.main.bundlePath)")
if let resourcePath = Bundle.main.resourcePath {
    print("📁 Resources path: \(resourcePath)")
    do {
        let files = try FileManager.default.contentsOfDirectory(atPath: resourcePath)
        let svgFiles = files.filter { $0.hasSuffix(".svg") }
        print("📊 Found \(svgFiles.count) SVG files in bundle:")
        for file in svgFiles.sorted() {
            print("   - \(file)")
        }
    } catch {
        print("❌ Error listing bundle: \(error)")
    }
}

print("\n🎯 Test completed")