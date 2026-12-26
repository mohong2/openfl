package openfl.display._internal;

import haxe.ds.ObjectMap;

#if !openfl_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end
@SuppressWarnings("checkstyle:Dynamic")
class ProgramUniformCache
{
	#if js
	private var locations:ObjectMap<Dynamic, UniformUploadState> = new ObjectMap<Dynamic, UniformUploadState>();
	#else
	private var locations:Array<UniformUploadState> = [];
	#end

	public function new()
	{
	}

	public function getState(index:Dynamic):UniformUploadState
	{
		#if js
		if (index == null) return null;

		var state = locations.get(index);
		if (state == null)
		{
			state = new UniformUploadState();
			locations.set(index, state);
		}
		return state;
		#else
		var location:Int = cast index;
		if (location < 0) return null;

		var state = location < locations.length ? locations[location] : null;
		if (state == null)
		{
			while (locations.length <= location) locations.push(null);
			state = new UniformUploadState();
			locations[location] = state;
		}
		return state;
		#end
	}
}
