package openfl.display._internal;

import openfl.display3D.Program3D;
import haxe.ds.ObjectMap;
#if (sys && !openfl_disable_uniform_upload_cache)
import Sys;
#end

/**
 * Per-program cache of the values last written to each GLSL uniform location.
 *
 * A uniform value belongs to the linked GL program, not to a Shader instance, and it
 * survives switching to another program and back. Keeping the value snapshot per program
 * therefore lets different Shader instances that share a Program3D skip identical uploads.
 * Program recreation/disposal invalidates the whole program entry.
 *
 * Separate non-generic class because ShaderParameter is @:generic and cannot hold static
 * fields.
**/
#if !openfl_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end
@SuppressWarnings("checkstyle:Dynamic")
class ShaderParameterUploadCache
{
	/** Runtime escape switch: FNF_UNIFORM_UPLOAD_CACHE=0 disables caching. */
	public static var enabled:Bool = true;
	#if sys
	private static var envChecked:Bool = false;
	#end

	#if !openfl_disable_uniform_upload_cache
	private static var programCaches:ObjectMap<Program3D, ProgramUniformCache> = new ObjectMap<Program3D, ProgramUniformCache>();
	#end

	#if (sys && !openfl_disable_uniform_upload_cache)
	/** Reads the environment variable once on first ShaderParameter creation. */
	public static function checkEnv():Void
	{
		if (!envChecked)
		{
			envChecked = true;

			if (Sys.getEnv("FNF_UNIFORM_UPLOAD_CACHE") == "0")
			{
				enabled = false;
			}
		}
	}
	#end

	#if !openfl_disable_uniform_upload_cache
	/** Returns the cache for `program`, creating it on first use. */
	public static function getProgram(program:Program3D):ProgramUniformCache
	{
		if (program == null) return null;

		var cache = programCaches.get(program);
		if (cache == null)
		{
			cache = new ProgramUniformCache();
			programCaches.set(program, cache);
		}

		return cache;
	}

	/** The GL program was recreated or disposed; its old location cache is stale. */
	public static function invalidateProgram(program:Program3D):Void
	{
		if (program != null) programCaches.remove(program);
	}
	#end
}
