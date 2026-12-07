// swift-tools-version: 5.7
import PackageDescription
let package=Package(name:"LegacyBaseline",platforms:[.macOS(.v13)],targets:[.systemLibrary(name:"SQLite3",pkgConfig:"sqlite3"),.target(name:"SuiteCore",dependencies:["SQLite3"]),.target(name:"ClassPilotCore"),.testTarget(name:"SuiteCoreTests",dependencies:["SuiteCore"]),.testTarget(name:"ClassPilotCoreTests",dependencies:["ClassPilotCore"])])
