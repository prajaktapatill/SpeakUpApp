#!/usr/bin/env python3
"""Generate Speak.xcodeproj/project.pbxproj for the Speak SwiftUI app."""
import os, sys

ROOT = "/Users/Prajakta.Patil/PsApps/Speak"
SPEAK = os.path.join(ROOT, "Speak")

FOLDER_TREE = [
    ("",                ["SpeakApp.swift"]),
    ("Models",          ["PlanTypes.swift", "PlanData.swift"]),
    ("Theme",           ["Theme.swift"]),
    ("Components",      ["Components.swift"]),
    ("Persistence",     ["ProgressStore.swift", "BackupService.swift"]),
    ("Views/Onboarding",["OnboardingView.swift"]),
    ("Views/Today",     ["TodayView.swift"]),
    ("Views/Weeks",     ["WeeksView.swift", "DayDetailView.swift"]),
    ("Views/Library",   ["WarmupView.swift", "RulesView.swift"]),
    ("Views/Settings",  ["SettingsView.swift"]),
]
ASSET_PATHS = ["Resources/Assets.xcassets", "Preview Content/Preview Assets.xcassets"]

def uid(prefix, n): return f"{prefix}{n:020X}"

PROJECT_OBJ     = "AB000000000000000000A001"
MAIN_GROUP      = "AB000000000000000000A002"
PRODUCTS_GROUP  = "AB000000000000000000A003"
SPEAK_GROUP     = "AB000000000000000000A004"
APP_PRODUCT     = "AB000000000000000000A005"
TARGET          = "AB000000000000000000A006"
SOURCES_PHASE   = "AB000000000000000000A007"
RESOURCES_PHASE = "AB000000000000000000A008"
FRAMEWORKS_PH   = "AB000000000000000000A009"
PROJ_CFG_LIST   = "AB00000000000000000A000A"
TARG_CFG_LIST   = "AB00000000000000000A000B"
PROJ_DBG        = "AB00000000000000000A000C"
PROJ_REL        = "AB00000000000000000A000D"
TARG_DBG        = "AB00000000000000000A000E"
TARG_REL        = "AB00000000000000000A000F"

file_refs, group_refs = {}, {}
file_counter, build_counter, group_counter = [1], [1], [1]
def new_file_uuid(): u = uid("FA", file_counter[0]); file_counter[0] += 1; return u
def new_build_uuid(): u = uid("BA", build_counter[0]); build_counter[0] += 1; return u
def new_group_uuid(): u = uid("CA", group_counter[0]); group_counter[0] += 1; return u

def ensure_group(path):
    if path == "": return group_refs[""]
    parts = path.split("/")
    cur_path = ""
    parent = group_refs[""]
    for p in parts:
        cur_path = (cur_path + "/" + p) if cur_path else p
        if cur_path not in group_refs:
            g = {"uuid": new_group_uuid(), "name": p, "path": p, "children": [], "parent": parent}
            group_refs[cur_path] = g
            parent["children"].append(("group", g["uuid"], cur_path))
        parent = group_refs[cur_path]
    return group_refs[path]

group_refs[""] = {"uuid": SPEAK_GROUP, "name": "Speak", "path": "Speak", "children": [], "parent": None}

for group_path, files in FOLDER_TREE:
    g = ensure_group(group_path)
    for fname in files:
        rel = os.path.join(group_path, fname) if group_path else fname
        full = os.path.join(SPEAK, rel)
        if not os.path.isfile(full): print(f"WARN: missing {full}", file=sys.stderr)
        f = {"uuid": new_file_uuid(), "build_uuid": new_build_uuid(),
             "name": fname, "path": fname, "kind": "sourcecode.swift", "buildable": True}
        file_refs[rel] = f
        g["children"].append(("file", f["uuid"], rel))

for ap in ASSET_PATHS:
    folder, fname = os.path.split(ap)
    g = ensure_group(folder) if folder else group_refs[""]
    f = {"uuid": new_file_uuid(), "build_uuid": new_build_uuid(),
         "name": fname, "path": fname, "kind": "folder.assetcatalog", "buildable": False}
    file_refs[ap] = f
    g["children"].append(("file", f["uuid"], ap))

L = []
L += ["// !$*UTF8*$!", "{", "\tarchiveVersion = 1;", "\tclasses = {", "\t};",
      "\tobjectVersion = 56;", "\tobjects = {", ""]

L.append("/* Begin PBXBuildFile section */")
for p, f in file_refs.items():
    L.append(f'\t\t{f["build_uuid"]} /* {f["name"]} in Sources */ = {{isa = PBXBuildFile; fileRef = {f["uuid"]} /* {f["name"]} */; }};')
L.append("/* End PBXBuildFile section */")
L.append("")

L.append("/* Begin PBXFileReference section */")
for p, f in file_refs.items():
    L.append(f'\t\t{f["uuid"]} /* {f["name"]} */ = {{isa = PBXFileReference; lastKnownFileType = {f["kind"]}; path = "{f["path"]}"; sourceTree = "<group>"; }};')
L.append(f'\t\t{APP_PRODUCT} /* Speak.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Speak.app; sourceTree = BUILT_PRODUCTS_DIR; }};')
L.append("/* End PBXFileReference section */")
L.append("")

L += ["/* Begin PBXFrameworksBuildPhase section */",
      f"\t\t{FRAMEWORKS_PH} /* Frameworks */ = {{",
      "\t\t\tisa = PBXFrameworksBuildPhase;",
      "\t\t\tbuildActionMask = 2147483647;",
      "\t\t\tfiles = (",
      "\t\t\t);",
      "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
      "\t\t};",
      "/* End PBXFrameworksBuildPhase section */",
      ""]

L.append("/* Begin PBXGroup section */")
L += [f"\t\t{MAIN_GROUP} = {{",
      "\t\t\tisa = PBXGroup;",
      "\t\t\tchildren = (",
      f"\t\t\t\t{SPEAK_GROUP} /* Speak */,",
      f"\t\t\t\t{PRODUCTS_GROUP} /* Products */,",
      "\t\t\t);",
      "\t\t\tsourceTree = \"<group>\";",
      "\t\t};"]
L += [f"\t\t{PRODUCTS_GROUP} /* Products */ = {{",
      "\t\t\tisa = PBXGroup;",
      "\t\t\tchildren = (",
      f"\t\t\t\t{APP_PRODUCT} /* Speak.app */,",
      "\t\t\t);",
      "\t\t\tname = Products;",
      "\t\t\tsourceTree = \"<group>\";",
      "\t\t};"]
def emit_group(path, g):
    L.append(f"\t\t{g['uuid']} /* {g['name']} */ = {{")
    L.append("\t\t\tisa = PBXGroup;")
    L.append("\t\t\tchildren = (")
    for kind, child_uuid, child_path in g["children"]:
        if kind == "file":
            L.append(f"\t\t\t\t{child_uuid} /* {file_refs[child_path]['name']} */,")
        else:
            L.append(f"\t\t\t\t{child_uuid} /* {group_refs[child_path]['name']} */,")
    L.append("\t\t\t);")
    if path == "": L.append("\t\t\tpath = Speak;")
    else: L.append(f"\t\t\tpath = \"{g['path']}\";")
    L.append("\t\t\tsourceTree = \"<group>\";")
    L.append("\t\t};")
for p, g in group_refs.items():
    emit_group(p, g)
L.append("/* End PBXGroup section */")
L.append("")

L += ["/* Begin PBXNativeTarget section */",
      f"\t\t{TARGET} /* Speak */ = {{",
      "\t\t\tisa = PBXNativeTarget;",
      f"\t\t\tbuildConfigurationList = {TARG_CFG_LIST} /* Build configuration list for PBXNativeTarget \"Speak\" */;",
      "\t\t\tbuildPhases = (",
      f"\t\t\t\t{SOURCES_PHASE} /* Sources */,",
      f"\t\t\t\t{FRAMEWORKS_PH} /* Frameworks */,",
      f"\t\t\t\t{RESOURCES_PHASE} /* Resources */,",
      "\t\t\t);",
      "\t\t\tbuildRules = ();",
      "\t\t\tdependencies = ();",
      "\t\t\tname = Speak;",
      "\t\t\tproductName = Speak;",
      f"\t\t\tproductReference = {APP_PRODUCT} /* Speak.app */;",
      "\t\t\tproductType = \"com.apple.product-type.application\";",
      "\t\t};",
      "/* End PBXNativeTarget section */",
      ""]

L += ["/* Begin PBXProject section */",
      f"\t\t{PROJECT_OBJ} /* Project object */ = {{",
      "\t\t\tisa = PBXProject;",
      "\t\t\tattributes = {",
      "\t\t\t\tBuildIndependentTargetsInParallel = 1;",
      "\t\t\t\tLastSwiftUpdateCheck = 1500;",
      "\t\t\t\tLastUpgradeCheck = 1500;",
      "\t\t\t\tTargetAttributes = {",
      f"\t\t\t\t\t{TARGET} = {{ CreatedOnToolsVersion = 15.0; }};",
      "\t\t\t\t};",
      "\t\t\t};",
      f"\t\t\tbuildConfigurationList = {PROJ_CFG_LIST} /* Build configuration list for PBXProject */;",
      "\t\t\tcompatibilityVersion = \"Xcode 14.0\";",
      "\t\t\tdevelopmentRegion = en;",
      "\t\t\thasScannedForEncodings = 0;",
      "\t\t\tknownRegions = ( en, Base, );",
      f"\t\t\tmainGroup = {MAIN_GROUP};",
      f"\t\t\tproductRefGroup = {PRODUCTS_GROUP} /* Products */;",
      "\t\t\tprojectDirPath = \"\";",
      "\t\t\tprojectRoot = \"\";",
      "\t\t\ttargets = (",
      f"\t\t\t\t{TARGET} /* Speak */,",
      "\t\t\t);",
      "\t\t};",
      "/* End PBXProject section */",
      ""]

L.append("/* Begin PBXResourcesBuildPhase section */")
L.append(f"\t\t{RESOURCES_PHASE} /* Resources */ = {{")
L.append("\t\t\tisa = PBXResourcesBuildPhase;")
L.append("\t\t\tbuildActionMask = 2147483647;")
L.append("\t\t\tfiles = (")
for p, f in file_refs.items():
    if not f["buildable"]:
        L.append(f"\t\t\t\t{f['build_uuid']} /* {f['name']} in Resources */,")
L.append("\t\t\t);")
L.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
L.append("\t\t};")
L.append("/* End PBXResourcesBuildPhase section */")
L.append("")

L.append("/* Begin PBXSourcesBuildPhase section */")
L.append(f"\t\t{SOURCES_PHASE} /* Sources */ = {{")
L.append("\t\t\tisa = PBXSourcesBuildPhase;")
L.append("\t\t\tbuildActionMask = 2147483647;")
L.append("\t\t\tfiles = (")
for p, f in file_refs.items():
    if f["buildable"]:
        L.append(f"\t\t\t\t{f['build_uuid']} /* {f['name']} in Sources */,")
L.append("\t\t\t);")
L.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
L.append("\t\t};")
L.append("/* End PBXSourcesBuildPhase section */")
L.append("")

def common():
    return [
        "\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;",
        "\t\t\t\tASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;",
        "\t\t\t\tCLANG_ANALYZER_NONNULL = YES;",
        "\t\t\t\tCLANG_ENABLE_MODULES = YES;",
        "\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;",
        "\t\t\t\tCOPY_PHASE_STRIP = NO;",
        "\t\t\t\tDEBUG_INFORMATION_FORMAT = \"dwarf-with-dsym\";",
        "\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;",
        "\t\t\t\tENABLE_USER_SCRIPT_SANDBOXING = YES;",
        "\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu17;",
        "\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;",
        "\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;",
        "\t\t\t\tLOCALIZATION_PREFERS_STRING_CATALOGS = YES;",
        "\t\t\t\tMTL_FAST_MATH = YES;",
        "\t\t\t\tSDKROOT = iphoneos;",
        "\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;",
        "\t\t\t\tSWIFT_VERSION = 5.0;",
        "\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";",
    ]

def target_settings():
    return [
        "\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;",
        "\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;",
        "\t\t\t\tCODE_SIGN_STYLE = Automatic;",
        "\t\t\t\tCURRENT_PROJECT_VERSION = 1;",
        "\t\t\t\tDEVELOPMENT_TEAM = BYYVP5ZL2Q;",
        "\t\t\t\tDEVELOPMENT_ASSET_PATHS = \"\\\"Speak/Preview Content/Preview Assets.xcassets\\\"\";",
        "\t\t\t\tENABLE_PREVIEWS = YES;",
        "\t\t\t\tGENERATE_INFOPLIST_FILE = YES;",
        "\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = \"SpeakUp'P!\";",
        "\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;",
        "\t\t\t\tINFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;",
        "\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;",
        "\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = \"UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight\";",
        "\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = \"UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight\";",
        "\t\t\t\tLD_RUNPATH_SEARCH_PATHS = ( \"$(inherited)\", \"@executable_path/Frameworks\", );",
        "\t\t\t\tMARKETING_VERSION = 1.0;",
        "\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.prajakta.speak;",
        "\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";",
        "\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;",
        "\t\t\t\tSWIFT_VERSION = 5.0;",
        "\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";",
    ]

L.append("/* Begin XCBuildConfiguration section */")
L.append(f"\t\t{PROJ_DBG} /* Debug */ = {{")
L.append("\t\t\tisa = XCBuildConfiguration;")
L.append("\t\t\tbuildSettings = {")
for s in common(): L.append(s)
L.append("\t\t\t\tENABLE_TESTABILITY = YES;")
L.append("\t\t\t\tGCC_PREPROCESSOR_DEFINITIONS = (\"DEBUG=1\",\"$(inherited)\");")
L.append("\t\t\t\tONLY_ACTIVE_ARCH = YES;")
L.append("\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG $(inherited)\";")
L.append("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Onone\";")
L.append("\t\t\t};")
L.append("\t\t\tname = Debug;")
L.append("\t\t};")
L.append(f"\t\t{PROJ_REL} /* Release */ = {{")
L.append("\t\t\tisa = XCBuildConfiguration;")
L.append("\t\t\tbuildSettings = {")
for s in common(): L.append(s)
L.append("\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;")
L.append("\t\t\t\tVALIDATE_PRODUCT = YES;")
L.append("\t\t\t};")
L.append("\t\t\tname = Release;")
L.append("\t\t};")
L.append(f"\t\t{TARG_DBG} /* Debug */ = {{")
L.append("\t\t\tisa = XCBuildConfiguration;")
L.append("\t\t\tbuildSettings = {")
for s in target_settings(): L.append(s)
L.append("\t\t\t};")
L.append("\t\t\tname = Debug;")
L.append("\t\t};")
L.append(f"\t\t{TARG_REL} /* Release */ = {{")
L.append("\t\t\tisa = XCBuildConfiguration;")
L.append("\t\t\tbuildSettings = {")
for s in target_settings(): L.append(s)
L.append("\t\t\t};")
L.append("\t\t\tname = Release;")
L.append("\t\t};")
L.append("/* End XCBuildConfiguration section */")
L.append("")

L.append("/* Begin XCConfigurationList section */")
L.append(f"\t\t{PROJ_CFG_LIST} /* Build configuration list for PBXProject */ = {{")
L.append("\t\t\tisa = XCConfigurationList;")
L.append("\t\t\tbuildConfigurations = (")
L.append(f"\t\t\t\t{PROJ_DBG} /* Debug */,")
L.append(f"\t\t\t\t{PROJ_REL} /* Release */,")
L.append("\t\t\t);")
L.append("\t\t\tdefaultConfigurationIsVisible = 0;")
L.append("\t\t\tdefaultConfigurationName = Release;")
L.append("\t\t};")
L.append(f"\t\t{TARG_CFG_LIST} /* Build configuration list for PBXNativeTarget \"Speak\" */ = {{")
L.append("\t\t\tisa = XCConfigurationList;")
L.append("\t\t\tbuildConfigurations = (")
L.append(f"\t\t\t\t{TARG_DBG} /* Debug */,")
L.append(f"\t\t\t\t{TARG_REL} /* Release */,")
L.append("\t\t\t);")
L.append("\t\t\tdefaultConfigurationIsVisible = 0;")
L.append("\t\t\tdefaultConfigurationName = Release;")
L.append("\t\t};")
L.append("/* End XCConfigurationList section */")
L.append("")

L.append("\t};")
L.append(f"\trootObject = {PROJECT_OBJ} /* Project object */;")
L.append("}")

xcodeproj = os.path.join(ROOT, "Speak.xcodeproj")
os.makedirs(xcodeproj, exist_ok=True)
with open(os.path.join(xcodeproj, "project.pbxproj"), "w") as f:
    f.write("\n".join(L) + "\n")
print(f"Wrote {xcodeproj}/project.pbxproj")
print(f"  Files: {len(file_refs)}  Groups: {len(group_refs)}")
