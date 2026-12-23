/** Keep macOS AppleDouble metadata out of the Heaps resource converter. */
class ResourceConfig {
	#if macro
	public static function ignoreMacMetadata():Void {
		var root = haxe.macro.Context.definedValue("resourcesPath");
		if (root == null) root = "res";
		scan(root);
	}

	static function scan(directory:String):Void {
		for (name in sys.FileSystem.readDirectory(directory)) {
			var path = directory + "/" + name;
			if (sys.FileSystem.isDirectory(path)) {
				if (!hxd.res.FileTree.ignoreDirectory(name)) scan(path);
			} else if (StringTools.startsWith(name, "._") || name == ".DS_Store") {
				// Heaps treats everything after the first dot as the extension.
				var extension = name.substr(name.indexOf(".") + 1).toLowerCase();
				hxd.res.Config.ignoredExtensions.set(extension, true);
			}
		}
	}
	#end
}
