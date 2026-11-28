package openfl.text._internal;
import haxe.ds.IntMap;
import haxe.ds.StringMap;

#if !openfl_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end

@:access(openfl.text.TextFormat)
@SuppressWarnings("checkstyle:FieldDocComment")
class ShapeCache
{
	/**
	 * How many shaped words one TextField keeps before the cache is dropped.
	 *
	 * A HUD line is rewritten with a new number on every hit, and every one of those words used
	 * to stay in here for the lifetime of the TextField - the arrays of GlyphPosition objects
	 * alone are ~2 KB per 30 hits on the score line, for a cache that can never be hit again
	 * because the word will never repeat. Past this many entries the maps are dropped; the words
	 * that do repeat ("Score:", "|", the format's static labels) are shaped again, which is
	 * cheap, and memory stays bounded by the number of live texts instead of by the song length.
	 */
	static inline var MAX_ENTRIES:Int = 1024;

	private var __shortWordMap:StringMap<StringMap<#if (html5 && js) Array<Float> #else Array<GlyphPosition> #end >>;
	private var __longWordMap:StringMap<IntMap<CacheMeasurement>>;
	private var __entries:Int = 0;

	public function new()
	{
		__shortWordMap = new StringMap();
		__longWordMap = new StringMap();
	}

	private static function hashFunction(key:String):Int
	{
		var hash = 0, i, chr;
		for (i in 0...key.length)
		{
			chr = key.charCodeAt(i);
			hash = ((hash << 5) - hash) + chr;
			hash |= 0;
		}
		return hash;
	}

	public function cache(formatRange:TextFormatRange, getPositions:#if (js && html5) Void -> Array<Float>, wordKey:String = null):Array<Float> #else TextLayout):Array<GlyphPosition>#end
	{
		if (__entries > MAX_ENTRIES)
		{
			__shortWordMap = new StringMap();
			__longWordMap = new StringMap();
			__entries = 0;
		}

		var formatKey:String = formatRange.format.__cacheKey;
		#if (!js && !html5)
		var wordKey:String = getPositions.text;
		#end
		if (wordKey.length > 15)
		{
			return __cacheLongWord(wordKey, formatKey, getPositions);
		}
		else 
		{
			return __cacheShortWord(wordKey, formatKey, getPositions);
		}
		
	}

	private function __cacheShortWord(wordKey:String, formatKey:String, getPositions:#if (js && html5) Void -> Array<Float>):Array<Float> #else TextLayout):Array<GlyphPosition> #end
	{
		if (__shortWordMap.exists(formatKey))
		{
			var formatMap = __shortWordMap.get(formatKey);
			if (formatMap.exists(wordKey))
			{
				return formatMap.get(wordKey);
			}
			else
			{
				formatMap.set(wordKey, #if (js && html5) getPositions() #else getPositions.positions #end);
				__entries++;
			}
		}
		else
		{
			var formatMap = new StringMap();
			formatMap.set(wordKey, #if (js && html5) getPositions() #else getPositions.positions #end);
			__shortWordMap.set(formatKey, formatMap);
			__entries++;
		}
		return #if (js && html5) getPositions() #else cast getPositions.positions #end;
	}
	
	private function __cacheLongWord(wordKey:String, formatKey:String, getPositions:#if (js && html5) Void -> Array<Float>):Array<Float> #else TextLayout):Array<GlyphPosition> #end
	{
		var hash = hashFunction(wordKey);
		if (__longWordMap.exists(formatKey))
		{
			var formatMap = __longWordMap.get(formatKey);
			if (formatMap.exists(hash))
			{
				var measurement = formatMap.get(hash);
				if (measurement.exists(wordKey))
				{
					return measurement.get(wordKey);
				}
				else
				{
					measurement.set(wordKey, #if (js && html5) getPositions() #else getPositions.positions #end);
					__entries++;
				}
			}
			else
			{
				var measurement = new CacheMeasurement(wordKey, #if (js && html5) getPositions() #else getPositions.positions #end);
				formatMap.set(hash, measurement);
				__entries++;
			}
		}
		else
		{
			var formatMap = new IntMap();
			var measurement = new CacheMeasurement(wordKey, #if (js && html5) getPositions() #else getPositions.positions #end);
			measurement.hash = hash;
			formatMap.set(hash, measurement);
			__longWordMap.set(formatKey, formatMap);
			__entries++;
		}
		return #if (js && html5) getPositions() #else getPositions.positions #end;
	}

}
