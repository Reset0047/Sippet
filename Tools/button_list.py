"""Writes Metadata/Metadata.appintents, the list of widget buttons that iOS reads.

Xcode normally makes this file. xtool can't yet, so this follows the layout that Xcode 26.6 writes for buttons
without parameters. Run it again after changing Sources/SippetWidget/Intents.swift: python3 Tools/button_list.py
"""
import json, pathlib, re

root = pathlib.Path(__file__).resolve().parent.parent
module = "SippetWidget"
source = (root / f"Sources/{module}/Intents.swift").read_text()


def words(name):
    return re.findall(r"[A-Z][a-z0-9]*", name)


def mangled(struct):
    # Swift shortens a name when it repeats a word of the module's name. None of the buttons do, so refuse if one would.
    shared = set(words(module)) & set(words(struct))
    if shared:
        raise SystemExit(f"Rename {struct}: it repeats {shared} from the module name, which this script can't encode.")
    return f"{len(module)}{module}{len(struct)}{struct}V"


actions = {}
for struct, body in re.findall(r"struct (\w+): AppIntent \{(.*?)\n\}", source, re.S):
    if "@Parameter" in body:
        raise SystemExit(f"{struct} has a parameter, which this script doesn't support.")
    title = re.search(r'title: LocalizedStringResource = "([^"]+)"', body).group(1)
    actions[struct] = {
        "assistantDefinedSchemaTraits": [], "assistantDefinedSchemas": [], "authenticationPolicy": 0,
        "availabilityAnnotations": {"LNPlatformNameWildcard": {"introducedVersion": "*"}},
        "effectiveBundleIdentifiers": [], "fullyQualifiedTypeName": f"{module}.{struct}", "identifier": struct,
        "isAuthPolExplicit": False, "isDiscoverable": False,
        "mangledTypeName": mangled(struct), "mangledTypeNameByBundleIdentifier": {},
        "mangledTypeNameByBundleIdentifierV2": {}, "mangledTypeNameV2": mangled(struct),
        "openAppWhenRun": False, "outputFlags": 0, "parameters": [], "presentationStyle": 0,
        "requiredCapabilities": [], "supportedModes": 1, "systemProtocolMetadata": [], "systemProtocolMetadataV2": [],
        "systemProtocols": [], "title": {"alternatives": [], "key": title}, "typeSpecificMetadata": [],
        "visibilityMetadata": {"assistantOnly": False, "isDiscoverable": False},
    }

tools = "17F113"
listing = {
    "actions": actions, "assistantEntities": [], "assistantIntentNegativePhrases": [], "assistantIntents": [],
    "autoShortcuts": [], "entities": {}, "enums": [], "generator": {"name": "xcode-tools", "version": tools},
    "negativePhrases": [], "queries": {}, "shortcutTileColor": 14, "version": 1,
}
out = root / "Metadata/Metadata.appintents"
out.mkdir(parents=True, exist_ok=True)
(out / "extract.actionsdata").write_text(json.dumps(listing, separators=(",", ":"), sort_keys=True))
(out / "version.json").write_text(json.dumps({"version": "3.0", "toolsVersion": tools}, indent=2))
print("Buttons listed:", ", ".join(actions))
