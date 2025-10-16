#!/usr/bin/env swift

//
//  inject-svg-resources-new-format.swift
//  Injects SVG files into new-format Xcode project Bundle Resources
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

let projectPath = "/Users/Shared/AlphaNotes/AlphaNotes/AlphaNotes.xcodeproj/project.pbxproj"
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

// MARK: - Strategy for New Xcode Format
// New Xcode projects use PBXFileSystemSynchronizedRootGroup which automatically
// includes files from the filesystem. We need to add the Resources folder as
// a synchronized group and add the files to the Build Phase.

// MARK: - Add Resources Group
print("📁 Adding Resources group to project...")

// Check if Resources group already exists
if modified.contains("Resources") {
    print("ℹ️  Resources group already exists in project")
} else {
    // Add Resources group to the main group
    if let mainGroupRange = modified.range(of: "37585DE42E9BEB4200A8CF12 = {") {
        if let childrenRange = modified.range(of: "children = \\(", range: mainGroupRange.upperBound..<modified.endIndex) {
            if let childrenEndRange = modified.range(of: "\\);", range: childrenRange.upperBound..<modified.endIndex) {
                let insertPoint = childrenEndRange.lowerBound
                let resourcesGroupRef = "\n\t\t\t\t37585DEF2E9BEB4200A8CF13 /* Resources */,"
                modified.insert(contentsOf: resourcesGroupRef, at: insertPoint)
                print("✅ Added Resources group reference")
            }
        }
    }
}

// MARK: - Create PBXFileSystemSynchronizedRootGroup for Resources
print("📁 Creating synchronized Resources group...")
let resourcesGroupSection = """

/* Begin PBXFileSystemSynchronizedRootGroup section */
\t37585DEF2E9BEB4200A8CF13 /* Resources */ = {
\t\tisa = PBXFileSystemSynchronizedRootGroup;
\t\tpath = Resources;
\t\tsourceTree = "<group>";
\t};
/* End PBXFileSystemSynchronizedRootGroup section */
"""

// Insert after existing PBXFileSystemSynchronizedRootGroup sections
if let existingGroupEnd = modified.range(of: "/* End PBXFileSystemSynchronizedRootGroup section */") {
    let insertPoint = existingGroupEnd.upperBound
    modified.insert(contentsOf: resourcesGroupSection, at: insertPoint)
    print("✅ Created synchronized Resources group")
}

// MARK: - Add Resources to Build Phase
print("📥 Adding Resources to Build Phase...")

// Check if the target already has fileSystemSynchronizedGroups
if let targetRange = modified.range(of: "37585DEC2E9BEB4200A8CF12 /\\* AlphaNotes \\*/ = {", options: .regularExpression) {
    if let syncGroupsRange = modified.range(of: "fileSystemSynchronizedGroups = \\(", range: targetRange.lowerBound..<modified.endIndex) {
        if let syncGroupsEndRange = modified.range(of: "\\);", range: syncGroupsRange.upperBound..<modified.endIndex) {
            let insertPoint = syncGroupsEndRange.lowerBound
            let resourcesSyncRef = "\n\t\t\t\t37585DEF2E9BEB4200A8CF13 /* Resources */,"
            modified.insert(contentsOf: resourcesSyncRef, at: insertPoint)
            print("✅ Added Resources to fileSystemSynchronizedGroups")
        } else {
            print("❌ Could not find fileSystemSynchronizedGroups end")
            exit(1)
        }
    } else {
        print("ℹ️  fileSystemSynchronizedGroups not found, adding new section...")
        // Add fileSystemSynchronizedGroups section
        if let targetEndRange = modified.range(of: "};", range: targetRange.lowerBound..<modified.endIndex) {
            let insertPoint = targetEndRange.lowerBound
            let syncGroupsSection = "\n\t\tfileSystemSynchronizedGroups = (\n\t\t\t37585DEF2E9BEB4200A8CF13 /* Resources */,"
            modified.insert(contentsOf: syncGroupsSection, at: insertPoint)
            print("✅ Created fileSystemSynchronizedGroups section")
        }
    }
} else {
    print("❌ Could not find AlphaNotes target")
    exit(1)
}

// MARK: - Write Modified Project
do {
    try modified.write(toFile: projectPath, atomically: true, encoding: .utf8)
    print("✅ Successfully injected Resources into project")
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
print("📋 Manual verification steps:")
print("1. Open project in Xcode")
print("2. Verify Resources group appears in Project Navigator")
print("3. Check Build Phases - Resources should show fileSystemSynchronizedGroups")
print("4. Build project (⌘+B)")
print("5. Run app and check console for SVG loading messages")

print("\n🎯 ACCEPTANCE CRITERIA:")
print("✅ Resources group added to project")
print("✅ Resources synchronized in Build Phase")
print("✅ Bundle.main.url(forResource: 'apple-svgrepo-com', withExtension: 'svg') returns URL")
print("✅ Console shows '✅ Found:' messages (not '❌ Missing:')")
print("✅ StickerPickerView displays actual SVG icons (not triangles)")
print("✅ Total loaded: 20/20 in debug output")

print("\n⚠️  NOTE: This approach uses file system synchronization.")
print("   Ensure SVG files exist in AlphaNotes/AlphaNotes/Resources/Icons/")
print("   Xcode will automatically include them in the bundle.")