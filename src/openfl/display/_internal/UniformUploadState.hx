package openfl.display._internal;

import openfl.utils._internal.Float32Array;

#if !openfl_debug
@:fileXml('tags="haxe,release"')
@:noDebug
#end
@SuppressWarnings("checkstyle:Dynamic")
/** Last values actually written to one uniform location of one program. */
class UniformUploadState
{
	private var values:Array<Float>;
	private var length:Int = -1;
	private var zero:Bool = true;

	public function new()
	{
	}

	public function matchesBool(value:Array<Bool>, hasValue:Bool, length:Int):Bool
	{
		if (!hasValue) return zero && this.length == length;
		if (zero || this.length != length || values == null) return false;

		for (i in 0...length)
		{
			var expected:Float = value[i] ? 1.0 : 0.0;
			if (values[i] != expected) return false;
		}
		return true;
	}

	public function matchesInt(value:Array<Int>, hasValue:Bool, length:Int):Bool
	{
		if (!hasValue) return zero && this.length == length;
		if (zero || this.length != length || values == null) return false;

		for (i in 0...length)
		{
			if (values[i] != value[i]) return false;
		}
		return true;
	}

	public function matchesFloat(value:Array<Float>, hasValue:Bool, length:Int):Bool
	{
		if (!hasValue) return zero && this.length == length;
		if (zero || this.length != length || values == null) return false;

		for (i in 0...length)
		{
			if (values[i] != value[i]) return false;
		}
		return true;
	}

	public function matchesBuffer(buffer:Float32Array, position:Int, length:Int):Bool
	{
		if (zero || this.length != length || values == null) return false;

		for (i in 0...length)
		{
			if (values[i] != buffer[position + i]) return false;
		}
		return true;
	}

	public function saveBool(value:Array<Bool>, hasValue:Bool, length:Int):Void
	{
		this.length = length;
		if (!hasValue)
		{
			zero = true;
			return;
		}

		ensureValues(length);
		for (i in 0...length) values[i] = value[i] ? 1.0 : 0.0;
		zero = false;
	}

	public function saveInt(value:Array<Int>, hasValue:Bool, length:Int):Void
	{
		this.length = length;
		if (!hasValue)
		{
			zero = true;
			return;
		}

		ensureValues(length);
		for (i in 0...length) values[i] = value[i];
		zero = false;
	}

	public function saveFloat(value:Array<Float>, hasValue:Bool, length:Int):Void
	{
		this.length = length;
		if (!hasValue)
		{
			zero = true;
			return;
		}

		ensureValues(length);
		for (i in 0...length) values[i] = value[i];
		zero = false;
	}

	public function saveBuffer(buffer:Float32Array, position:Int, length:Int):Void
	{
		this.length = length;
		ensureValues(length);
		for (i in 0...length) values[i] = buffer[position + i];
		zero = false;
	}

	private function ensureValues(length:Int):Void
	{
		if (values == null) values = new Array<Float>();
		while (values.length < length) values.push(0.0);
	}
}
