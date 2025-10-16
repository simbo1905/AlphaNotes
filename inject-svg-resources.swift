#!/usr/bin/env swift

//
//  inject-svg-resources.swift
//  Injects SVG files into Xcode project Bundle Resources
//

import Foundation

let svgFiles = [
    "apple-svgrepo-com.svg", "avocado-svgrepo-com.svg", "banana-svgrepo-com.svg",
    "boxing-svgrepo-com.svg", "cherry-svgrepo-com.svg", "coffee-svgrepo-com.svg",
    "dumbbel-svgrepo-com.svg", "fish-svgrepo-com.svg", "grape-svgrepo-com.svg",
    "kiwi-fruit-svgrepo-com.svg", "lemon-svgrepo-com.svg", "milk-svgrepo-com.svg",
    "peach-svgrepo-com.svg", "poached-eggs-svgrepo-com.svg", "running-svgrepo-com.svg",
    "soda-water-svgrepo-com.svg", "steak-svgrepo-com.svg", "watermelon-svgrepo-com.svg",
    "weighing-scale-svgrepo-com.svg", "yogurt-svgrepo-com.svg"
]

let projectPath = "AlphaNotes/AlphaNotes.xcodeproj/project.pbxproj"
let timestamp = Int(Date().timeIntervalSince1970)
let backupPath = "/tmp/project.pbxproj.backup-\(timestamp)"

// Read project content
guard let content = try? String(contentsOfFile: projectPath, encoding: .utf8) else {
    print("❌ Failed to read project.pbxproj")
    exit(1)
}

// Create backup in /tmp
do {
    try content.write(toFile: backupPath, atomically: true, encoding: .utf8)
    print("💾 Backup created: \(backupPath)")
} catch {
    print("❌ Failed to create backup: \(error)")
    exit(1)
}

var modified = content

// MARK: - Generate File References
print("🔧 Generating file references...")
var fileRefsSection = ""
for (index, svgFile) in svgFiles.enumerated() {
    let fileRefID = String(format: "SVG%02dFREF%010d", index, timestamp % 1000000000)
    
    fileRefsSection += """
    \t\t\(fileRefID) /* \(svgFile) */ = {isa = PBXFileReference; lastKnownFileType = text.xml; name = "\(svgFile)"; path = "Resources/Icons/\(svgFile)"; sourceTree = "<group>"; };
    
    """
}

// MARK: - Generate Build Phase Files
print("🔧 Generating build phase files...")
var buildFilesSection = ""
for (index, svgFile) in svgFiles.enumerated() {
    let fileRefID = String(format: "SVG%02dFREF%010d", index, timestamp % 1000000000)
    let buildFileID = String(format: "SVG%02dBLDF%010d", index, timestamp % 1000000000)
    
    buildFilesSection += """
    \t\t\(buildFileID) /* \(svgFile) in Resources */ = {isa = PBXBuildFile; fileRef = \(fileRefID) /* \(svgFile) */; };
    
    """
}

// MARK: - Inject File References
print("📥 Injecting file references...")
if let fileRefEndRange = modified.range(of: "/* End PBXFileReference section */") {
    modified.insert(contentsOf: fileRefsSection, at: fileRefEndRange.lowerBound)
    print("✅ Injected \(svgFiles.count) file references")
} else {
    print("❌ Could not find PBXFileReference section")
    exit(1)
}

// MARK: - Create PBXBuildFile Section (if needed)
print("📥 Creating PBXBuildFile section...")
if modified.range(of: "/* Begin PBXBuildFile section */") == nil {
    // This project uses the new format without PBXBuildFile section
    print("ℹ️  Project uses new format - no PBXBuildFile section needed")
} else {
    if let buildFileSectionStart = modified.range(of: "/* Begin PBXBuildFile section */") {
        let insertPoint = modified.index(buildFileSectionStart.upperBound, offsetBy: 1)
        modified.insert(contentsOf: buildFilesSection, at: insertPoint)
        print("✅ Injected build files section")
    } else {
        print("❌ Could not find PBXBuildFile section")
        exit(1)
    }
}

// MARK: - Add to Resources Build Phase (New Format)
print("📥 Adding to Resources build phase...")
let resourcesPhasePattern = "37585DEB2E9BEB4200A8CF12 /\\* Resources \\*/ = {[^}]*files = \\(
\\s*\\);
[^}]*}"
if let resourcesRange = modified.range(of: resourcesPhasePattern, options: .regularExpression) {
    // Find the empty files = () section and add our files
    if let filesStartRange = modified.range(of: "files = \\(", range: resourcesRange.lowerBound..<resourcesRange.upperBound) {
        let insertPoint = filesStartRange.upperBound
        var fileRefsList = ""
        for (index, svgFile) in svgFiles.enumerated() {
            let fileRefID = String(format: "SVG%02dFREF%010d", index, timestamp % 1000000000)
            fileRefsList += "\n\t\t\t\t\(fileRefID) /* \(svgFile) in Resources */,"
        }
        modified.insert(contentsOf: fileRefsList, at: insertPoint)
        print("✅ Added files to Resources build phase")
    } else {
        print("❌ Could not find files array in Resources phase")
        exit(1)
    }
} else {
    print("❌ Could not find Resources build phase")
    exit(1)
}

// MARK: - Add to Resources Group
print("📥 Adding to Resources group...")
if let resourcesGroupRange = modified.range(of: "37585DEF2E9BEB4200A8CF12 /\\* AlphaNotes \\*/ = {", options: .regularExpression) {
    if let childrenRange = modified.range(of: "children = \\(", range: resourcesGroupRange.upperBound..<modified.endIndex) {
        if let childrenEndRange = modified.range(of: "\\);", range: childrenRange.upperBound..<modified.endIndex) {
            let insertPoint = childrenEndRange.lowerBound
            var groupRefsList = ""
            for (index, svgFile) in svgFiles.enumerated() {
                let fileRefID = String(format: "SVG%02dFREF%010d", index, timestamp % 1000000000)
                groupRefsList += "\n\t\t\t\t\(fileRefID) /* \(svgFile) */,"
            }
            modified.insert(contentsOf: groupRefsList, at: insertPoint)
            print("✅ Added files to Resources group")
        } else {
            print("❌ Could not find children array end in Resources group")
            exit(1)
        }
    } else {
        print("❌ Could not find children array in Resources group")
        exit(1)
    }
} else {
    print("❌ Could not find Resources group")
    exit(1)
}

// MARK: - Write Modified Project
do {
    try modified.write(toFile: projectPath, atomically: true, encoding: .utf8)
    print("✅ Successfully injected \(svgFiles.count) SVG files into Bundle Resources")
} catch {
    print("❌ Failed to write modified project: \(error)")
    print("🔄 Attempting to restore from backup...")
    do {
        try FileManager.default.removeItem(atPath: projectPath)
        try FileManager.default.copyItem(atPath: backupPath, toPath: projectPath)
        print("✅ Project restored from backup")
    } catch {
        print("❌ Failed to restore from backup: \(error)")
    }
    exit(1)
}

// MARK: - Verification
print("\n📊 VERIFICATION:")
let svgCount = (try? String(contentsOfFile: projectPath, encoding: .utf8))?.components(separatedBy: "svg in Resources").count ?? 0
print("📋 Found \(svgCount - 1) SVG files in Resources build phase")

print("\n🔍 MANUAL VERIFICATION STEPS:")
print("1. grep -c 'svg in Resources' AlphaNotes.xcodeproj/project.pbxproj")
print("2. xcodebuild -resolvePackageDependencies -project AlphaNotes.xcodeproj")
print("3. Build project in Xcode")
print("4. Check console for '✅ Found:' messages")

print("\n🎯 ACCEPTANCE CRITERIA:")
print("✅ All 20 SVG files in PBXFileReference section")
print("✅ All 20 SVG files in PBXResourcesBuildPhase section")
print("✅ Bundle.main.url(forResource: 'apple-svgrepo-com', withExtension: 'svg') returns URL")
print("✅ Console shows '✅ Found:' messages (not '❌ Missing:')")
print("✅ StickerPickerView displays actual SVG icons (not triangles)")
print("✅ Total loaded: 20/20 in debug output")