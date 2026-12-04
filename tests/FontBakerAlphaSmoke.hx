import loaders.TGAExporter;
import loaders.TGALoader;
import sys.io.File;
import utils.FontBaker;

class FontBakerAlphaSmoke {
    static function check(ok:Bool, message:String):Void {
        if (!ok) throw message;
    }

    static function main():Void {
        var outputPath = Sys.args()[0];
        check(outputPath != null, "Provide a temporary TGA output path");

        var font = File.getBytes("res/fonts/nokiafc22.ttf");
        var baked = FontBaker.bakeMultiple([
            {bytes: font, name: "small", size: 16},
            {bytes: font, name: "large", size: 24}
        ], 512, 512);

        var pixels = baked.textureData.bytes;
        var transparent = 0;
        var opaque = 0;
        for (i in 0...(baked.atlasWidth * baked.atlasHeight)) {
            var offset = i * 4;
            var alpha = pixels[offset + 3];
            check(pixels[offset] == alpha && pixels[offset + 1] == alpha && pixels[offset + 2] == alpha,
                "Atlas pixels must have premultiplied white RGB");
            if (alpha == 0) transparent++;
            if (alpha == 255) opaque++;
        }
        check(transparent > 0 && opaque > 0, "Atlas must contain both background and glyph pixels");

        TGAExporter.saveToTGA(baked.textureData, outputPath);
        var loaded = TGALoader.loadFromBytes(File.getBytes(outputPath));
        sys.FileSystem.deleteFile(outputPath);
        check(loaded.bytes.length == pixels.length, "Round-trip atlas dimensions differ");
        for (i in 0...pixels.length) {
            check(loaded.bytes[i] == pixels[i], "Exported atlas differs after loading at byte " + i);
        }
        trace("Font baker alpha smoke test passed");
    }
}
