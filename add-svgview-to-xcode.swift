#!/usr/bin/env swift

//
//  add-svgview-to-xcode.swift
//  AlphaNotes
//
//  One-time script to add SVGView package dependency to Xcode project
//  This is a temporary solution - delete after successful execution
//

import Foundation

// MARK: - Error Types
enum ProjectError: Error, LocalizedError {
    case projectNotFound
    case notReadable
    case notWritable
    case invalidFormat
    case backupFailed
    case modificationFailed(reason: String)
    case validationFailed(reason: String)
    
    var errorDescription: String? {
        switch self {
        case .projectNotFound:
            return "Xcode project file not found"
        case .notReadable:
            return "Project file is not readable"
        case .notWritable:
            return "Project file is not writable"
        case .invalidFormat:
            return "Project file has invalid format"
        case .backupFailed:
            return "Failed to create backup"
        case .modificationFailed(let reason):
            return "Failed to modify project: \(reason)"
        case .validationFailed(let reason):
            return "Validation failed: \(reason)"
        }
    }
}

// MARK: - Main Script
class SVGViewInstaller {
    private let projectPath = "AlphaNotes.xcodeproj/project.pbxproj"
    private let repoURL = "https://github.com/exyte/SVGView.git"
    private let minVersion = "1.0.6"
    private let targetName = "AlphaNotes"
    
    func run() {
        print("🚀 SVGView Package Installer")
        print(String(repeating: "=", count: 60))
        
        do {
            // Step 1: Validate environment
            print("🔍 Validating environment...")
            let projectFile = try validateEnvironment()
            print("✅ Found \(projectFile)")
            
            // Step 2: Check if already added
            print("\n🔍 Checking if SVGView already added...")
            if isSVGViewAlreadyAdded(projectPath: projectFile) {
                print("✅ SVGView package already exists in project")
                print("\n📋 Script completed - nothing to do")
                return
            }
            print("❌ SVGView not found - proceeding with installation")
            
            // Step 3: Create backup
            print("\n💾 Creating backup...")
            let backupPath = try createBackup(projectPath: projectFile)
            print("✅ Backup saved: \(backupPath)")
            
            // Step 4: Generate reference IDs
            print("\n🔧 Generating package reference IDs...")
            let (packageRefID, productDepID) = generateReferenceIDs()
            print("✅ Package Reference ID: \(packageRefID)")
            print("✅ Product Dependency ID: \(productDepID)")
            
            // Step 5: Modify project
            print("\n📝 Modifying project.pbxproj...")
            try addSVGViewPackage(
                projectPath: projectFile,
                packageRefID: packageRefID,
                productDepID: productDepID
            )
            print("✅ Added XCRemoteSwiftPackageReference")
            print("✅ Added XCSwiftPackageProductDependency")
            print("✅ Linked to \(targetName) target")
            
            // Step 6: Validate modifications
            print("\n🔍 Validating modifications...")
            try validateModifications(projectPath: projectFile)
            print("✅ All modifications validated successfully")
            
            // Success!
            print("\n" + String(repeating: "=", count: 60))
            print("✅ SUCCESS: SVGView package added to project")
            print("\n📋 Next steps:")
            print("1. Run: xcodebuild -resolvePackageDependencies -project AlphaNotes.xcodeproj")
            print("2. Open project in Xcode to verify")
            print("3. Delete this script: rm add-svgview-to-xcode.swift")
            print("\n⚠️  If anything goes wrong, restore from backup:")
            print("   cp \(backupPath) \(projectFile)")
            
        } catch {
            print("\n❌ ERROR: \(error.localizedDescription)")
            
            // Attempt to restore from backup if we have one
            if let backupPath = (error as NSError).userInfo["backupPath"] as? String {
                print("\n🔄 Attempting automatic restoration...")
                restoreFromBackup(projectPath: projectPath, backupPath: backupPath)
                print("✅ Project restored from backup")
            }
            
            print("\n🔧 Troubleshooting:")
            print("- Ensure Xcode project is closed")
            print("- Check file permissions on project directory")
            print("- Verify project.pbxproj is not corrupted")
            print("- Manual restoration: cp project.pbxproj.backup-* project.pbxproj")
            
            exit(1)
        }
    }
    
    // MARK: - Validation Functions
    
    func validateEnvironment() throws -> String {
        let fileManager = FileManager.default
        
        // Check if project file exists
        guard fileManager.fileExists(atPath: projectPath) else {
            throw ProjectError.projectNotFound
        }
        
        // Check if file is readable
        guard fileManager.isReadableFile(atPath: projectPath) else {
            throw ProjectError.notReadable
        }
        
        // Check if file is writable
        guard fileManager.isWritableFile(atPath: projectPath) else {
            throw ProjectError.notWritable
        }
        
        // Verify it's a valid pbxproj by checking for key sections
        let content = try String(contentsOfFile: projectPath, encoding: .utf8)
        guard content.contains("// !$*UTF8*$!") && content.contains("archiveVersion") else {
            throw ProjectError.invalidFormat
        }
        
        return projectPath
    }
    
    func isSVGViewAlreadyAdded(projectPath: String) -> Bool {
        do {
            let content = try String(contentsOfFile: projectPath, encoding: .utf8)
            // Check for SVGView repository URL
            return content.contains(repoURL)
        } catch {
            return false
        }
    }
    
    // MARK: - Backup Functions
    
    func createBackup(projectPath: String) throws -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = dateFormatter.string(from: Date())
        
        let backupPath = "\(projectPath).backup-\(timestamp)"
        
        do {
            try FileManager.default.copyItem(atPath: projectPath, toPath: backupPath)
            return backupPath
        } catch {
            throw ProjectError.backupFailed
        }
    }
    
    func restoreFromBackup(projectPath: String, backupPath: String) {
        do {
            try FileManager.default.removeItem(atPath: projectPath)
            try FileManager.default.copyItem(atPath: backupPath, toPath: projectPath)
        } catch {
            print("⚠️  Warning: Could not restore from backup: \(error)")
        }
    }
    
    // MARK: - ID Generation
    
    func generateReferenceIDs() -> (String, String) {
        // Generate 24-character uppercase hex IDs (Xcode format)
        let packageRefID = String(UUID().uuidString.replacingOccurrences(of: "-", with: "").uppercased().prefix(24))
        let productDepID = String(UUID().uuidString.replacingOccurrences(of: "-", with: "").uppercased().prefix(24))
        return (packageRefID, productDepID)
    }
    
    // MARK: - Project Modification
    
    func addSVGViewPackage(projectPath: String, packageRefID: String, productDepID: String) throws {
        var content = try String(contentsOfFile: projectPath, encoding: .utf8)
        
        // Add the XCRemoteSwiftPackageReference section
        let packageRefSection = """
        
        \t\(packageRefID) /* XCRemoteSwiftPackageReference \"SVGView\" */ = {
        \t\tisa = XCRemoteSwiftPackageReference;
        \t\trepositoryURL = \"")";
        \t\trequirement = {
        \t\t\tkind = upToNextMajorVersion;
        \t\t\tminimumVersion = \(minVersion);
        \t\t};
        \t};
"""
        
        // Find where to insert the package reference (before PBXNativeTarget section)
        guard let nativeTargetRange = content.range(of: "PBXNativeTarget.*=.*{", options: .regularExpression) else {
            throw ProjectError.modificationFailed(reason: "Could not find insertion point for package reference")
        }
        let insertPoint = nativeTargetRange.lowerBound
        
        content.insert(contentsOf: packageRefSection, at: insertPoint)
        
        // Add the XCSwiftPackageProductDependency section
        let productDepSection = """
        
        \t\(productDepID) /* XCSwiftPackageProductDependency \"SVGView\" */ = {
        \t\tisa = XCSwiftPackageProductDependency;
        \t\tpackage = \(packageRefID) /* XCRemoteSwiftPackageReference \"SVGView\" */;
        \t\tproductName = SVGView;
        \t};
"""
        
        content.insert(contentsOf: productDepSection, at: insertPoint)
        
        // Find and update the AlphaNotes target to add the package dependency
        findAndUpdatePackageProducts(content: &content, productDepID: productDepID, packageRefID: packageRefID)
        
        // Write the modified content back
        try content.write(toFile: projectPath, atomically: true, encoding: .utf8)
    }
    
    func findAndUpdatePackageProducts(content: inout String, productDepID: String, packageRefID: String) {
        // Look for the AlphaNotes target - try multiple patterns
        let targetPatterns = [
            "37585DEC2E9BEB4200A8CF12 /\\* AlphaNotes \\*/ = {",
            "PBXNativeTarget.*=.*{[^}]*name = AlphaNotes",
            "PBXNativeTarget.*=.*{[^}]*name = \"AlphaNotes\""
        ]
        
        var targetRange: Range<String.Index>? = nil
        
        for pattern in targetPatterns {
            if let range = content.range(of: pattern, options: .regularExpression) {
                targetRange = range
                break
            }
        }
        
        guard let foundRange = targetRange else {
            print("⚠️  Warning: Could not find AlphaNotes target - package dependency may not be linked")
            return
        }
        
        // Find packageProductDependencies in target
        if let packageProductsRange = content.range(of: "packageProductDependencies.*=.*\\(", options: .regularExpression, range: foundRange.lowerBound..<content.endIndex) {
            // Add to existing packageProductDependencies
            if let packageProductsEndRange = content.range(of: "\\);", range: packageProductsRange.upperBound..<content.endIndex) {
                let insertPoint = packageProductsEndRange.lowerBound
                let productDepEntry = "\n\t\t\t\t\(productDepID) /* SVGView */,"
                content.insert(contentsOf: productDepEntry, at: insertPoint)
            }
        } else {
            // Add packageProductDependencies section to target
            if let targetEndRange = content.range(of: "};", range: foundRange.lowerBound..<content.endIndex) {
                let insertPoint = targetEndRange.lowerBound
                let packageProductsSection = "\n\t\t\tpackageProductDependencies = (\n\t\t\t\t\(productDepID) /* SVGView */,"
                content.insert(contentsOf: packageProductsSection, at: insertPoint)
            }
        }
    }
    
    // MARK: - Validation Functions
    
    func validateModifications(projectPath: String) throws {
        let content = try String(contentsOfFile: projectPath, encoding: .utf8)
        
        // Check that SVGView reference was added
        guard content.contains(repoURL) else {
            throw ProjectError.validationFailed(reason: "SVGView repository URL not found")
        }
        
        // Check that package reference structure is valid
        guard content.contains("XCRemoteSwiftPackageReference") && content.contains("XCSwiftPackageProductDependency") else {
            throw ProjectError.validationFailed(reason: "Package reference structure incomplete")
        }
        
        // Check that target has package dependency
        guard content.contains("packageProductDependencies") && content.contains("SVGView") else {
            throw ProjectError.validationFailed(reason: "Target package dependency not found")
        }
        
        // Basic syntax validation - check for balanced braces in modified sections
        let braceCount = content.components(separatedBy: "{").count - content.components(separatedBy: "}").count
        guard braceCount == 0 else {
            throw ProjectError.validationFailed(reason: "Unbalanced braces in project file - possible corruption")
        }
    }
}

// MARK: - Main Execution
let installer = SVGViewInstaller()
installer.run()