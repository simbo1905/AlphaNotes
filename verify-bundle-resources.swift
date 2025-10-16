#!/usr/bin/env swift

//
//  verify-bundle-resources.swift
//  AlphaNotes
//
//  Verification script for Bundle resources
//  Run this after adding SVG files to Xcode to confirm configuration
//

import Foundation

func verifyBundleResources() {
    print("🔍 Verifying Bundle resources...")
    print("=" * 60)
    
    let expectedFiles = [
        "apple-svgrepo-com", "avocado-svgrepo-com", "banana-svgrepo-com",
        "boxing-svgrepo-com", "cherry-svgrepo-com", "coffee-svgrepo-com",
        "dumbbel-svgrepo-com", "fish-svgrepo-com", "grape-svgrepo-com",
        "kiwi-fruit-svgrepo-com", "lemon-svgrepo-com", "milk-svgrepo-com",
        "peach-svgrepo-com", "poached-eggs-svgrepo-com", "running-svgrepo-com",
        "soda-water-svgrepo-com", "steak-svgrepo-com", "watermelon-svgrepo-com",
        "weighing-scale-svgrepo-com", "yogurt-svgrepo-com"
    ]
    
    var foundFiles: [String] = []
    var missingFiles: [String] = []
    
    print("📋 Expected SVG files: \(expectedFiles.count)")
    print("🔍 Checking Bundle.main for each file...")
    
    for file in expectedFiles {
        if let url = Bundle.main.url(forResource: file, withExtension: "svg") {
            foundFiles.append(file)
            print("✅ Found: \(file).svg at \(url.path)")
        } else {
            missingFiles.append(file)
            print("❌ Missing: \(file).svg")
        }
    }
    
    print("\n📊 Summary:")
    print("   ✅ Found: \(foundFiles.count)/\(expectedFiles.count)")
    print("   ❌ Missing: \(missingFiles.count)/\(expectedFiles.count)")
    
    if !missingFiles.isEmpty {
        print("\n❌ Missing files: \(missingFiles)")
        print("\n📁 Bundle Information:")
        print("   Bundle path: \(Bundle.main.bundlePath)")
        
        if let resourcePath = Bundle.main.resourcePath {
            print("   Resources path: \(resourcePath)")
            do {
                let files = try FileManager.default.contentsOfDirectory(atPath: resourcePath)
                print("\n📁 Available files in bundle (first 20):")
                for file in files.sorted().prefix(20) {
                    print("   - \(file)")
                }
                if files.count > 20 {
                    print("   ... and \(files.count - 20) more files")
                }
                
                // Check for SVG files specifically
                let svgFiles = files.filter { $0.lowercased().hasSuffix(".svg") }
                if !svgFiles.isEmpty {
                    print("\n📁 SVG files found in bundle:")
                    for svg in svgFiles.sorted() {
                        print("   - \(svg)")
                    }
                }
            } catch {
                print("❌ Error listing bundle contents: \(error)")
            }
        }
        
        print("\n🔧 SUGGESTED FIXES:")
        print("1. Open AlphaNotes.xcodeproj in Xcode")
        print("2. Add Resources/Icons folder to project (Create folder references)")
        print("3. Ensure all 20 SVG files are in Copy Bundle Resources")
        print("4. Clean build folder and rebuild")
        
        return false
    } else {
        print("🎉 All SVG files successfully loaded!")
        print("✅ Bundle configuration is correct!")
        return true
    }
}

// Additional Bundle debugging
func debugBundleStructure() {
    print("\n🔍 Detailed Bundle Structure Analysis:")
    print("=" * 60)
    
    let bundle = Bundle.main
    print("Bundle identifier: \(bundle.bundleIdentifier ?? "Unknown")")
    print("Bundle version: \(bundle.infoDictionary?["CFBundleShortVersionString"] ?? "Unknown")")
    print("Bundle path: \(bundle.bundlePath)")
    
    if let resourcePath = bundle.resourcePath {
        print("Resources path: \(resourcePath)")
        
        // Check common resource directories
        let directoriesToCheck = ["", "Resources", "Resources/Icons", "Icons"]
        
        for dir in directoriesToCheck {
            let fullPath = dir.isEmpty ? resourcePath : (resourcePath as NSString).appendingPathComponent(dir)
            let exists = FileManager.default.fileExists(atPath: fullPath)
            print("Directory '\(dir)': \(exists ? "EXISTS" : "MISSING")")
            
            if exists {
                do {
                    let contents = try FileManager.default.contentsOfDirectory(atPath: fullPath)
                    let svgCount = contents.filter { $0.lowercased().hasSuffix(".svg") }.count
                    print("  Contains \(contents.count) files (\(svgCount) SVG files)")
                } catch {
                    print("  Error reading directory: \(error)")
                }
            }
        }
    }
}

// Run verification
print("🚀 AlphaNotes Bundle Resource Verification")
print(Date())
print("")

let success = verifyBundleResources()
debugBundleStructure()

print("\n" + "=" * 60)
if success {
    print("✅ VERIFICATION PASSED - Ready to test stickers!")
} else {
    print("❌ VERIFICATION FAILED - Bundle configuration needed")
}

print("\n🎯 Next steps:")
print("1. Fix Bundle resources if verification failed")
print("2. Build and run the app")
print("3. Test sticker picker and draggable stickers")
print("4. Check console for real-time SVG loading messages")