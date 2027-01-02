package;

import openfl.desktop.Clipboard;
import openfl.desktop.ClipboardFormats;
import openfl.utils.ByteArray;
import utest.Assert;
import utest.Test;

// TODO: Requires a running Application to work
class ClipboardRTFTest extends Test
{
	// Security sandbox rules for Flash Player require `Clipboard.getData` to occur
	// only within a "paste" event from the user
	#if (flash && !air)
	@Ignored
	#elseif hl
	// TODO: fix test on HashLink
	@Ignored
	#end
	public function test_getData()
	{
		// Read synchronously: Lime's Future callbacks are delivered on the main
		// thread and require an Application loop, which hxp tests do not run.
		var richTextFormatData = ByteArray.fromFile("hello.rtf");
		if (richTextFormatData == null)
		{
			Assert.fail("Could not load hello.rtf");
			return;
		}

		var textFormatData = 'Text Format Data';
		var clipboard = Clipboard.generalClipboard;

		clipboard.setData(ClipboardFormats.TEXT_FORMAT, textFormatData);

		Assert.equals(textFormatData, clipboard.getData(ClipboardFormats.TEXT_FORMAT));

		clipboard.setData(ClipboardFormats.RICH_TEXT_FORMAT, richTextFormatData);

		#if !flash
		Assert.notEquals(textFormatData, clipboard.getData(ClipboardFormats.TEXT_FORMAT));
		// Assert.areEqual (richTextFormatData, clipboard.getData (ClipboardFormats.TEXT_FORMAT));
		#end

		// TODO
		// Assert.areEqual (richTextFormatData, clipboard.getData (ClipboardFormats.RICH_TEXT_FORMAT));
	}
}
