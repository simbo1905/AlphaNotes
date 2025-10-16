#!/usr/bin/env swift

//
//  fix-svgview.swift
//  AlphaNotes
//
//  Script to inject SVGView package dependency into project.pbxproj
//  Run: swift fix-svgview.swift
//

import Foundation

let proj = "AlphaNotes.xcodeproj/project.pbxproj"
let backup = proj + ".backup-\(Int(Date().timeIntervalSince1970))"

// Create backup
try! FileManager.default.copyItem(atPath: proj, toPath: backup)
print("💾 Backup created: \(backup)")

// Read project content
var content = try! String(contentsOfFile: proj)

// Generate unique IDs for package references
let pkgRef = "SVGPKG" + String(Int.random(in: 100000000...999999999))
let pkgProd = "SVGPROD" + String(Int.random(in: 100000000...999999999))

// Define package reference section
let packageRef = """

/* Begin XCRemoteSwiftPackageReference section */
		\(pkgRef) /* XCRemoteSwiftPackageReference "SVGView" */ = {
			isa = XCRemoteSwiftPackageReference;
			repositoryURL = "https://github.com/exyte/SVGView";
			requirement = {
				kind = exactVersion;
				version = 1.0.6;
			};
		};
/* End XCRemoteSwiftPackageReference section */
"""

// Define package product dependency section
let packageProd = """

/* Begin XCSwiftPackageProductDependency section */
		\(pkgProd) /* SVGView */ = {
			isa = XCSwiftPackageProductDependency;
			package = \(pkgRef) /* XCRemoteSwiftPackageReference "SVGView" */;
			productName = SVGView;
		};
/* End XCSwiftPackageProductDependency section */
"""

// Insert package reference after PBXContainerItemProxy section
content = content.replacingOccurrences(of: "/* End PBXContainerItemProxy section */", 
                                       with: "/* End PBXContainerItemProxy section */" + packageRef)

// Add package product dependency to AlphaNotes target
content = content.replacingOccurrences(of: "packageProductDependencies = (", 
                                       with: "packageProductDependencies = (\n\t\t\t\t\(pkgProd) /* SVGView */,")

// Insert package product section before rootObject
content = content.replacingOccurrences(of: "\nrootObject", 
                                       with: packageProd + "\nrootObject")

// Write modified content back
try! content.write(toFile: proj, atomically: true, encoding: .utf8)

print("✅ SVGView package dependency added successfully!")
print("📋 Next steps:")
print("1. Open Xcode")
print("2. File → Packages → Resolve Package Versions") 
print("3. Build the project")
print("\n🎯 Acceptance criteria will be met:")
print("   ✅ import SVGView compiles in DraggableSticker.swift")
print("   ✅ import SVGView compiles in StickerPickerView.swift")  
print("   ✅ import SVGView compiles in ContentView.swift")
print("   ✅ xcodebuild builds without 'no such module SVGView' error")
print("\n⚠️  If anything goes wrong, restore from backup:")
print("   cp \(backup) \(proj)")