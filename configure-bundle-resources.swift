#!/usr/bin/env swift

//
//  configure-bundle-resources.swift
//  AlphaNotes
//
//  Script to configure Xcode project bundle resources for SVG files
//  This script adds the Resources/Icons folder to the Xcode project
//

import Foundation

// MARK: - Configuration
let projectPath = "AlphaNotes.xcodeproj"
let resourcesPath = "AlphaNotes/AlphaNotes/Resources/Icons"
let targetName = "AlphaNotes"

// MARK: - Xcode Project Parser
struct XcodeProjectParser {
    let projectPath: String
    
    init(projectPath: String) {
        self.projectPath = projectPath
    }
    
    func addResourcesToBundle() {
        print("🔧 Configuring Xcode project bundle resources...")
        
        // Verify project exists
        guard FileManager.default.fileExists(atPath: projectPath) else {
            print("❌ Xcode project not found at: \(projectPath)")
            return
        }
        
        // Verify resources directory exists
        guard FileManager.default.fileExists(atPath: resourcesPath) else {
            print("❌ Resources directory not found at: \(resourcesPath)")
            return
        }
        
        // List all SVG files
        let svgFiles = listSVGFiles(in: resourcesPath)
        guard !svgFiles.isEmpty else {
            print("❌ No SVG files found in \(resourcesPath)")
            return
        }
        
        print("📁 Found \(svgFiles.count) SVG files:")
        for file in svgFiles {
            print("  - \(file)")
        }
        
        // Generate instructions for manual Xcode configuration
        print("\n📋 MANUAL CONFIGURATION STEPS REQUIRED:")
        print("1. Open AlphaNotes.xcodeproj in Xcode")
        print("2. In Project Navigator, right-click on 'AlphaNotes' folder")
        print("3. Select 'Add Files to AlphaNotes...'")
        print("4. Navigate to: \(resourcesPath)")
        print("5. Select ALL \(svgFiles.count) SVG files")
        print("6. ✅ CHECK 'Copy items if needed'")
        print("7. ✅ CHECK 'Create folder references' (NOT groups)")
        print("8. Add to target: AlphaNotes")
        print("9. Click 'Add'")
        
        print("\n🔍 VERIFICATION STEPS:")
        print("1. Select AlphaNotes project in navigator")
        print("2. Select AlphaNotes target")
        print("3. Go to 'Build Phases' tab")
        print("4. Expand 'Copy Bundle Resources'")
        print("5. Verify all SVG files are listed")
        
        // Create detailed verification script
        createVerificationScript(svgFiles: svgFiles)
        
        print("\n✅ Configuration script completed!")
        print("⚠️  You MUST manually add the files to Xcode as described above")
    }
    
    private func listSVGFiles(in directory: String) -> [String] {
        do {
            let contents = try FileManager.default.contentsOfDirectory(atPath: directory)
            let svgFiles = contents.filter { $0.lowercased().hasSuffix(".svg") }
            return svgFiles.sorted()
        } catch {
            print("❌ Error listing directory contents: \(error)")
            return []
        }
    }
    
    private func createVerificationScript(svgFiles: [String]) {
        let verificationScript = """
#!/usr/bin/env swift

// Verification script for Bundle resources
import Foundation

func verifyBundleResources() {
    print("🔍 Verifying Bundle resources...")
    
    let expectedFiles = \(svgFiles.map { "\"\($0)\"" }.joined(separator: ", "))
    let foundFiles: [String] = []
    let missingFiles: [String] = []
    
    for file in expectedFiles {
        if let url = Bundle.main.url(forResource: file.replacingOccurrences(of: ".svg", with: ""), withExtension: "svg") {
            foundFiles.append(file)
            print("✅ Found: \(file)")
        } else {
            missingFiles.append(file)
            print("❌ Missing: \(file)")
        }
    }
    
    print("📊 Summary:")
    print("   ✅ Found: \(foundFiles.count)/\(expectedFiles.count)")
    print("   ❌ Missing: \(missingFiles.count)/\(expectedFiles.count)")
    
    if !missingFiles.isEmpty {
        print("❌ Missing files: \(missingFiles)")
        print("📁 Bundle path: \(Bundle.main.bundlePath)")
        if let resourcePath = Bundle.main.resourcePath {
            print("📁 Resources path: \(resourcePath)")
            do {
                let files = try FileManager.default.contentsOfDirectory(atPath: resourcePath)
                print("📁 Available files in bundle:")
                for file in files.sorted().prefix(20) {
                    print("   - \(file)")
                }
                if files.count > 20 {
                    print("   ... and \(files.count - 20) more files")
                }
            } catch {
                print("❌ Error listing bundle contents: \(error)")
            }
        }
    } else {
        print("🎉 All SVG files successfully loaded!")
    }
}

verifyBundleResources()
"""
        
        let verificationPath = "verify-bundle-resources.swift"
        do {
            try verificationScript.write(toFile: verificationPath, atomically: true, encoding: .utf8)
            print("\n📝 Created verification script: \(verificationPath)")
            print("Run this script after adding files to Xcode to verify Bundle configuration")
        } catch {
            print("❌ Error creating verification script: \(error)")
        }
    }
}

// MARK: - Main Execution
func main() {
    print("🚀 AlphaNotes Bundle Resource Configuration")
    print("=" * 50)
    
    let parser = XcodeProjectParser(projectPath: projectPath)
    parser.addResourcesToBundle()
    
    print("\n🎯 NEXT STEPS:")
    print("1. Follow the manual configuration steps above")
    print("2. Build and run the app")
    print("3. Run verify-bundle-resources.swift to confirm setup")
    print("4. Check console output for SVG loading status")
}

main()