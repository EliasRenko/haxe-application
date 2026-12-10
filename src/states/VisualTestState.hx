package states;

import gui.Button;
import gui.Canvas;
import gui.Label;
import gui.Panel;
import gui.ScrollableContainer;
import gui.ControlEventType;
import display.ColoredBatch;
import display.LineBatch;
import display.TileManager;
import loaders.FontLoader;
import GL;
import ScanCode;
import sys.io.File;

/**
 * Visual test state for the initial OpenGL window and frame catalog.
 *
 * Controls:
 *   Q / E  - previous / next test
 *   C      - cycle solid clear colors
 *   ESCAPE - return to MenuState
 */
class VisualTestState extends State {

    private static final TEST_NAMES:Array<String> = [
        "WIN-01 Solid clear",
        "WIN-02 Window resize",
        "WIN-03 Minimize / restore",
        "WIN-04 HiDPI scale",
        "WIN-05 Frame timing",
        "CLR-01 Full clear",
        "CLR-02 Color-only clear",
        "CLR-03 Depth-only clear",
        "CLR-04 Clear under scissor",
        "GEO-01 Points",
        "GEO-02 Lines",
        "GEO-03 Line strip",
        "GEO-04 Line loop",
        "GEO-05 Single triangle",
        "GEO-06 Triangle strip",
        "GEO-07 Triangle fan",
        "GEO-08 Quad",
        "GEO-09 Indexed vs arrays",
        "GEO-10 Degenerate geometry",
        "SHD-01 Solid-color shader",
        "SHD-02 Vertex colors",
        "SHD-03 Position-only layout",
        "SHD-04 Position/UV layout",
        "SHD-05 Alternate strides",
        "SHD-06 Scalar/vector uniforms",
        "SHD-07 Matrix uniform",
        "SHD-08 Uniform arrays",
        "SHD-09 Invalid shader",
        "SHD-10 Program switching",
        "T2D-01 Translation",
        "T2D-02 Scale",
        "T2D-03 Rotation",
        "T2D-04 Pivot/origin",
        "T2D-05 Nested transforms",
        "T2D-06 Negative scale",
        "T2D-07 Matrix cache",
        "T2D-08 Pixel snap",
        "BLN-01 Blending disabled",
        "BLN-02 Standard alpha",
        "BLN-03 Additive",
        "BLN-04 Blend factor matrix",
        "BLN-05 Premultiplied alpha",
        "BLN-06 Overlapping alpha",
        "BLN-07 Per-draw blending switch",
        "DEP-01 Depth disabled",
        "DEP-02 Depth less",
        "DEP-03 Depth writes enabled",
        "DEP-04 Depth writes disabled",
        "DEP-05 Depth-clear interaction",
        "DEP-06 Z-fighting",
        "SCI-01 Full-window clip",
        "SCI-02 Half-window clip",
        "SCI-03 Nested clips",
        "SCI-04 Disjoint clips",
        "SCI-05 Pop clip",
        "SCI-06 Empty clip",
        "SCI-07 Offscreen clipping",
        "SCI-08 Clip resize",
        "SCI-09 Clip + clear",
        "SCI-10 Clip + blend",
        "VP-01 Full viewport",
        "VP-02 Split viewport",
        "VP-03 Offset viewport",
        "VP-04 Y-axis convention",
        "VP-05 Render-target viewport",
        "VP-06 HiDPI viewport",
        "TEX-01 1x1/2x2 textures",
        "TEX-02 Checkerboard",
        "TEX-03 Texture atlas",
        "TEX-04 Sprite UV update",
        "TEX-05 Nearest filtering",
        "TEX-06 Linear filtering",
        "TEX-07 Repeat wrapping",
        "TEX-08 Clamp to edge",
        "TEX-09 Mirrored repeat",
        "TEX-10 1/2/3/4 channels",
        "TEX-11 Odd-width alignment",
        "TEX-12 NPOT texture",
        "TEX-13 Texture resize/reupload",
        "TEX-14 Texture disposal",
        "TEX-15 Multiple texture units",
        "IMG-01 Full image",
        "IMG-02 Resized image",
        "IMG-03 Partial UV",
        "IMG-04 Tinted image",
        "IMG-05 Rotated image",
        "IMG-06 Mirrored image",
        "BAT-01 Static batch",
        "BAT-02 Dynamic batch",
        "BAT-03 Streamed batch",
        "BAT-04 Capacity growth",
        "BAT-05 Empty batch",
        "BAT-06 Atlas tile regions",
        "BAT-07 Mixed tile alpha",
        "BAT-08 Batch state switch",
        "FBO-01 Render to texture",
        "FBO-02 Unbind restore",
        "FBO-03 Target clear",
        "FBO-04 Target depth",
        "FBO-05 MRT",
        "FBO-06 Resize",
        "FBO-07 Dispose",
        "FBO-08 Stale handle",
        "FBO-09 Incomplete target",
        "FBO-10 Feedback loop",
        "PIX-01 1x1 readback",
        "PIX-02 Pixel grid",
        "PIX-03 Point samples",
        "PIX-04 Alpha readback",
        "PIX-05 Texture readback",
        "PP-01 Passthrough",
        "PP-02 Grayscale",
        "PP-03 Invert",
        "PP-04 Scanlines",
        "PP-05 Blur",
        "PP-06 Color grading",
        "PP-07 Vignette",
        "PP-08 Ping-pong chain",
        "PP-09 Post-process resize",
        "PP-10 Disabled pipeline",
        "PP-11 Empty pipeline",
        "GUI-01 Solid panel",
        "GUI-02 Textured panel",
        "GUI-03 Nested panels",
        "GUI-04 Panel clipping",
        "GUI-05 Draw ordering",
        "GUI-06 Font atlas",
        "GUI-07 Cursor and focus",
        "GUI-08 HiDPI UI",
        "RES-01 Double dispose",
        "RES-02 Stale handle",
        "RES-03 Disposal while bound",
        "RES-04 Use after release",
        "RES-05 Cross-renderer use",
        "RES-06 Allocation failure",
        "RES-07 Resize failure",
        "RES-08 Shutdown ordering",
        "DBG-01 Draw-call count",
        "DBG-02 Primitive counts",
        "DBG-03 Upload counts",
        "DBG-04 State-change count",
        "DBG-05 Live resource count",
        "DBG-06 Diagnostics toggle",
        "P2-01 Dynamic/Stream benchmark"
    ];

    private static final CLEAR_NAMES:Array<String> = ["Red", "Green", "Blue", "Black", "White"];
    private static final CLEAR_COLORS:Array<Array<Float>> = [
        [1.0, 0.0, 0.0, 1.0],
        [0.0, 1.0, 0.0, 1.0],
        [0.0, 0.0, 1.0, 1.0],
        [0.0, 0.0, 0.0, 1.0],
        [1.0, 1.0, 1.0, 1.0]
    ];

    private var canvas:Canvas;
    private var lineBatch:LineBatch;
    private var geometryBatch:ColoredBatch;
    private var benchmarkDynamic:TileManager;
    private var benchmarkStream:TileManager;
    private var benchmarkEnabled:Bool = false;
    private var benchmarkElapsed:Float = 0.0;
    private var benchmarkFrames:Int = 0;
    private var benchmarkMode:Int = 0;
    private var benchmarkDynamicFrames:Int = 0;
    private var benchmarkStreamFrames:Int = 0;
    private var benchmarkDynamicCpuMs:Float = 0.0;
    private var benchmarkStreamCpuMs:Float = 0.0;
    private var benchmarkLastPhase:Int = -1;
    private var benchmarkLog:String = "";
    private var testIndex:Int = 0;
    private var clearIndex:Int = 0;
    private var titleLabel:Label;
    private var detailLabel:Label;
    private var frameLabel:Label;
    private var elapsed:Float = 0.0;
    private var testButtons:Array<Button> = [];

    public function new(app:App) {
        super("VisualTest", app);
    }

    override public function init():Void {
        super.init();
        camera.ortho = true;

        var renderer = app.renderer;
        var spriteTexture = renderer.uploadTexture(app.resources.getTexture("textures/gui.tga"));
        var fontTexture = renderer.uploadTexture(app.resources.getTexture("textures/font_atlas.tga"));
        var fontData = FontLoader.load(app.resources.getText("fonts/gohu14.json"));

        var size = app.window.size;
        canvas = new Canvas(this, size.x, size.y);
        canvas.initializeGraphics(renderer, spriteTexture, fontTexture, fontData);
        canvas.addFontFace(FontLoader.load(app.resources.getText("fonts/nokia.json")));
        canvas.setTint(0.588, 0.690, 0.518);
        canvas.importSets(app.resources.getText("textures/gui.json"));
        addEntity(canvas);

        lineBatch = new LineBatch(renderer, false);
        geometryBatch = new ColoredBatch(renderer);

        benchmarkDynamic = new TileManager(renderer, spriteTexture, 1000, Dynamic);
        benchmarkStream = new TileManager(renderer, spriteTexture, 1000, Stream);
        var dynamicRegion = benchmarkDynamic.defineRegion(0, 0, 32, 32);
        var streamRegion = benchmarkStream.defineRegion(0, 0, 32, 32);
        for (i in 0...1000) {
            var x = 280 + (i % 40) * 10;
            var y = 115 + Std.int(i / 40) * 10;
            benchmarkDynamic.addTile(x, y, 8, 8, dynamicRegion);
            benchmarkStream.addTile(x, y, 8, 8, streamRegion);
        }

        buildUI();
        showTest(0);
    }

    private function buildUI():Void {
        var left = new Panel(220, canvas.height - 40, 20, 20);
        canvas.addControl(left);
        left.addControl(new Label("OpenGL Visual Tests", 8, 8));

        var testList = new ScrollableContainer(204, canvas.height - 112, 8, 32);
        left.addControl(testList);

        for (i in 0...TEST_NAMES.length) {
            var button = new Button(TEST_NAMES[i], 188, 0, i * 32);
            var testIndexForButton = i;
            button.addListener(function(_, _) showTest(testIndexForButton), LEFT_CLICK);
            testList.addControl(button);
            testButtons.push(button);
        }

        left.addControl(new Label("Q/E: test   ESC: menu", 8, canvas.height - 68));

        var rightX = 260;
        var rightWidth = Std.int(canvas.width - rightX - 20);
        var right = new Panel(rightWidth, canvas.height - 40, rightX, 20);
        canvas.addControl(right);

        titleLabel = new Label(TEST_NAMES[0], 12, 10);
        detailLabel = new Label("", 12, 34);
        frameLabel = new Label("", 12, 58);
        right.addControl(titleLabel);
        right.addControl(detailLabel);
        right.addControl(frameLabel);

        var presetY = 82;
        var preset800 = new Button("800 x 600", 96, 12, presetY);
        preset800.addListener(function(_, _) app.window.size = {x: 800, y: 600}, LEFT_CLICK);
        right.addControl(preset800);

        var preset1024 = new Button("1024 x 768", 96, 116, presetY);
        preset1024.addListener(function(_, _) app.window.size = {x: 1024, y: 768}, LEFT_CLICK);
        right.addControl(preset1024);

        var preset1280 = new Button("1280 x 720", 96, 220, presetY);
        preset1280.addListener(function(_, _) app.window.size = {x: 1280, y: 720}, LEFT_CLICK);
        right.addControl(preset1280);
    }

    private function showTest(index:Int):Void {
        testIndex = (index + TEST_NAMES.length) % TEST_NAMES.length;
        titleLabel.text = TEST_NAMES[testIndex];
        elapsed = 0;
        if (testIndex == 143) {
            trace("P2 benchmark selected");
            app.renderer.diagnostics.enabled = true;
            benchmarkEnabled = true;
            benchmarkElapsed = 0;
            benchmarkFrames = 0;
            benchmarkMode = 0;
            benchmarkDynamicFrames = 0;
            benchmarkStreamFrames = 0;
            benchmarkDynamicCpuMs = 0;
            benchmarkStreamCpuMs = 0;
            benchmarkLastPhase = -1;
            benchmarkLog = "P2-01 Dynamic/Stream renderer diagnostics\n";
            File.saveContent("renderer-output.txt", benchmarkLog);
        } else {
            app.renderer.diagnostics.enabled = false;
            benchmarkEnabled = false;
        }

        switch (testIndex) {
            case 0:
                detailLabel.text = "Clear color: " + CLEAR_NAMES[clearIndex] + "  (press C)";
            case 1:
                detailLabel.text = "Use buttons below; the preview follows logical and pixel size.";
            case 2:
                detailLabel.text = "Minimize and restore the window, then check for stale frames.";
            case 3:
                detailLabel.text = "Check the grid and fixed 64 px frame across window scaling.";
            case 4:
                detailLabel.text = "Fixed scene: compare frame stability and renderer diagnostics.";
            case 5:
                detailLabel.text = "C: cycle clear color; this test clears color and depth.";
            case 6:
                detailLabel.text = "C: cycle clear color; depth remains unchanged.";
            case 7:
                detailLabel.text = "C: cycle preview color; clear depth only.";
            case 8:
                detailLabel.text = "C: cycle scissor clear color; only the half-window region changes.";
            case 9:
                detailLabel.text = "Points of several colors and sizes; compare exact centers.";
            case 10:
                detailLabel.text = "Horizontal, vertical, and diagonal colored line coverage.";
            case 11:
                detailLabel.text = "Open connected line strip; no edge closes the polygon.";
            case 12:
                detailLabel.text = "Closed line loop; first and last points are connected.";
            case 13:
                detailLabel.text = "Red/green/blue vertex-colored triangle.";
            case 14:
                detailLabel.text = "Four alternating triangle-strip vertices.";
            case 15:
                detailLabel.text = "Triangle fan around the shared center vertex.";
            case 16:
                detailLabel.text = "Quad rendered as two indexed triangles.";
            case 17:
                detailLabel.text = "Same quad shown with indexed and array draw paths.";
            case 18:
                detailLabel.text = "Duplicate and zero-area primitives should produce no extra pixels.";
            default:
                detailLabel.text = catalogDescription(testIndex);
        }
        updateFrameLabel();
    }

    private function cycleClear():Void {
        clearIndex = (clearIndex + 1) % CLEAR_COLORS.length;
        if (testIndex == 0) {
            detailLabel.text = "Clear color: " + CLEAR_NAMES[clearIndex] + "  (press C)";
        } else if (testIndex >= 5) {
            detailLabel.text = "Clear color: " + CLEAR_NAMES[clearIndex] + "  (press C)";
        }
    }

    override public function preRender(renderer:Renderer):Void {
        super.preRender(renderer);

        if (testIndex == 0) {
            var color = CLEAR_COLORS[clearIndex];
            GL.glClearColor(color[0], color[1], color[2], color[3]);
            GL.glClear(GL.COLOR_BUFFER_BIT | GL.DEPTH_BUFFER_BIT);
        } else if (testIndex == 5) {
            var color = CLEAR_COLORS[clearIndex];
            GL.glClearColor(color[0], color[1], color[2], color[3]);
            GL.glClear(GL.COLOR_BUFFER_BIT | GL.DEPTH_BUFFER_BIT);
        } else if (testIndex == 6) {
            var color = CLEAR_COLORS[clearIndex];
            GL.glClearColor(color[0], color[1], color[2], color[3]);
            GL.glDepthMask(false);
            GL.glClear(GL.COLOR_BUFFER_BIT);
            GL.glDepthMask(true);
        } else if (testIndex == 7) {
            GL.glClear(GL.DEPTH_BUFFER_BIT);
        } else if (testIndex == 8) {
            GL.glClearColor(0.08, 0.08, 0.12, 1.0);
            GL.glClear(GL.COLOR_BUFFER_BIT | GL.DEPTH_BUFFER_BIT);

            var pixels = app.window.pixelSize;
            renderer.setScissor(0, 0, Std.int(pixels.x / 2), pixels.y);
            var color = CLEAR_COLORS[clearIndex];
            GL.glClearColor(color[0], color[1], color[2], color[3]);
            GL.glClear(GL.COLOR_BUFFER_BIT);
            renderer.disableScissor();
        }
    }

    override public function update(deltaTime:Float):Void {
        super.update(deltaTime);
        elapsed += deltaTime;

        if (app.input.keyboard.released(ScanCode.ESCAPE)) {
            app.switchToStateByName("Menu");
            return;
        }
        if (app.input.keyboard.released(ScanCode.Q)) {
            showTest(testIndex - 1);
        }
        if (app.input.keyboard.released(ScanCode.E)) {
            showTest(testIndex + 1);
        }
        if (app.input.keyboard.released(ScanCode.C)) {
            cycleClear();
        }

        if (testIndex == 143) updateBenchmark(deltaTime, app.renderer);
        updateFrameLabel();
    }

    private function updateBenchmark(deltaTime:Float, renderer:Renderer):Void {
        var cpuStart = haxe.Timer.stamp();
        benchmarkElapsed += deltaTime;
        benchmarkFrames++;
        var phaseFrames = 180;
        benchmarkMode = Std.int(benchmarkFrames / phaseFrames) % 2;
        if (benchmarkMode != benchmarkLastPhase) {
            benchmarkLastPhase = benchmarkMode;
            var modeName = benchmarkMode == 0 ? "Dynamic" : "Stream";
            var diagnostic = renderer.diagnostics;
            trace("P2 benchmark phase=" + modeName
                + " frames=" + benchmarkFrames
                + " draws=" + diagnostic.drawCalls
                + " uploads=" + diagnostic.bufferUploads
                + " orphan=" + diagnostic.orphanUploads
                + " vertexBytes=" + diagnostic.uploadedVertexBytes
                + " indexBytes=" + diagnostic.uploadedIndexBytes);
            exportBenchmarkSnapshot(renderer);
        }
        if (benchmarkMode == 0) benchmarkDynamicFrames++;
        else benchmarkStreamFrames++;

        var time = benchmarkElapsed;
        var manager = benchmarkMode == 0 ? benchmarkDynamic : benchmarkStream;
        var i = 0;
        for (tile in manager.getTiles()) {
            tile.x = 280 + (i % 40) * 10 + Math.sin(time * 2 + i * 0.01) * 2;
            tile.y = 115 + Std.int(i / 40) * 10 + Math.cos(time * 2 + i * 0.01) * 2;
            i++;
        }
        manager.markDirty();
        var cpuEnd = haxe.Timer.stamp();
        var cpuMs = (cpuEnd - cpuStart) * 1000.0;
        if (benchmarkMode == 0) benchmarkDynamicCpuMs += cpuMs;
        else benchmarkStreamCpuMs += cpuMs;
        if (benchmarkFrames % 60 == 0) exportBenchmarkSnapshot(renderer);
    }

    private function exportBenchmarkSnapshot(renderer:Renderer):Void {
        var diagnostic = renderer.diagnostics;
        var modeName = benchmarkMode == 0 ? "Dynamic" : "Stream";
        var cpuTotal = benchmarkMode == 0 ? benchmarkDynamicCpuMs : benchmarkStreamCpuMs;
        var cpuFrames = benchmarkMode == 0 ? benchmarkDynamicFrames : benchmarkStreamFrames;
        var cpuAvg = cpuFrames > 0 ? cpuTotal / cpuFrames : 0;
        benchmarkLog += "frame=" + benchmarkFrames
            + " mode=" + modeName
            + " cpuAvgMs=" + Std.string(Math.round(cpuAvg * 100) / 100)
            + " drawCalls=" + diagnostic.drawCalls
            + " bufferUploads=" + diagnostic.bufferUploads
            + " orphanUploads=" + diagnostic.orphanUploads
            + " vertexBytes=" + diagnostic.uploadedVertexBytes
            + " indexBytes=" + diagnostic.uploadedIndexBytes
            + " liveBuffers=" + diagnostic.liveBuffers
            + " liveTextures=" + diagnostic.liveTextures
            + "\n";
        File.saveContent("renderer-output.txt", benchmarkLog);
        diagnostic.export("renderer-snapshot.txt");
    }

    private function updateFrameLabel():Void {
        if (frameLabel == null) return;

        var size = app.window.size;
        var pixels = app.window.pixelSize;
        var scale = app.window.getWindowScale();
        var diagnostic = app.renderer.diagnostics;

        switch (testIndex) {
            case 143:
                var modeName = benchmarkMode == 0 ? "Dynamic" : "Stream";
                var cpuTotal = benchmarkMode == 0 ? benchmarkDynamicCpuMs : benchmarkStreamCpuMs;
                var cpuFrames = benchmarkMode == 0 ? benchmarkDynamicFrames : benchmarkStreamFrames;
                var cpuAvg = cpuFrames > 0 ? cpuTotal / cpuFrames : 0;
                frameLabel.text = "mode=" + modeName
                    + "  elapsed=" + Std.string(Math.round(benchmarkElapsed * 10) / 10) + "s"
                    + "  cpuAvg=" + Std.string(Math.round(cpuAvg * 100) / 100) + "ms"
                    + "  draws=" + diagnostic.drawCalls
                    + "  uploads=" + diagnostic.bufferUploads
                    + "  bytes=" + (diagnostic.uploadedVertexBytes + diagnostic.uploadedIndexBytes);
            case 1:
                frameLabel.text = "logical " + size.x + "x" + size.y
                    + "  backing " + pixels.x + "x" + pixels.y
                    + "  scale " + Std.string(Math.round(scale * 100) / 100);
            case 3:
                frameLabel.text = "scale " + Std.string(Math.round(scale * 100) / 100)
                    + "  logical " + size.x + "x" + size.y
                    + "  backing " + pixels.x + "x" + pixels.y;
            case 4:
                frameLabel.text = "frame " + app.frameCount
                    + "  elapsed " + Std.string(Math.round(elapsed * 10) / 10) + "s"
                    + "  draws " + diagnostic.drawCalls;
            case 5:
            case 6:
            case 7:
            case 8:
                frameLabel.text = "mask: " + (testIndex == 6
                    ? "COLOR"
                    : testIndex == 7
                        ? "DEPTH"
                        : testIndex == 8
                            ? "SCISSOR + COLOR"
                            : "COLOR + DEPTH")
                    + "  clear=" + CLEAR_NAMES[clearIndex]
                    + "  draws=" + diagnostic.drawCalls;
            case 9:
            case 10:
            case 11:
            case 12:
            case 13:
            case 14:
            case 15:
            case 16:
            case 17:
            case 18:
                frameLabel.text = "mode=" + geometryModeName(testIndex)
                    + "  draws=" + diagnostic.drawCalls
                    + "  triangles=" + diagnostic.trianglesSubmitted;
            default:
                frameLabel.text = "category=" + catalogCategory(testIndex)
                    + "  logical=" + size.x + "x" + size.y
                    + "  backing=" + pixels.x + "x" + pixels.y
                    + "  draws=" + diagnostic.drawCalls;
        }
    }

    override public function render(renderer:Renderer):Void {
        if (!active) return;

        super.render(renderer);

        lineBatch.clear();
        var size = app.window.size;
        var previewX = 280;
        var previewY = 115;
        var previewW = Std.int(size.x - previewX - 40);
        var previewH = Std.int(size.y - previewY - 40);
        if (previewW < 16 || previewH < 16) return;

        var color:Array<Float> = [0.75, 0.82, 0.62, 1.0];

        switch (testIndex) {
            case 0:
                drawRect(previewX, previewY, previewW, previewH, [0.0, 0.0, 0.0, 0.0]);
            case 1:
                drawRect(previewX, previewY, previewW, previewH, color);
                drawRect(previewX + previewW / 2 - 4, previewY + previewH / 2 - 4, 8, 8, [1.0, 1.0, 1.0, 1.0]);
            case 2:
                drawRect(previewX, previewY, previewW, previewH, color);
                drawLine(0, previewX + previewW / 2, previewY, previewX + previewW / 2, previewY + previewH, [1.0, 0.5, 0.5, 1.0]);
                drawLine(1, previewX, previewY + previewH / 2, previewX + previewW, previewY + previewH / 2, [1.0, 0.5, 0.5, 1.0]);
            case 3:
                drawGrid(previewX, previewY, previewW, previewH, 8, [0.6, 0.8, 0.6, 1.0]);
                drawRect(previewX + 20, previewY + 20, 64, 64, [1.0, 1.0, 1.0, 1.0]);
            case 4:
                drawRect(previewX, previewY, previewW, previewH, color);
                var inset = 24;
                drawRect(previewX + inset, previewY + inset, previewW - inset * 2, previewH - inset * 2, [0.4, 0.5, 0.7, 1.0]);
            case 5:
                drawGrid(previewX, previewY, previewW, previewH, 32, [1.0, 1.0, 1.0, 0.8]);
                drawRect(previewX + 32, previewY + 32, previewW - 64, previewH - 64, [1.0, 1.0, 1.0, 1.0]);
            case 6:
                drawRect(previewX, previewY, previewW / 2, previewH, [0.15, 0.55, 0.15, 1.0]);
                drawRect(previewX + previewW / 2, previewY, previewW / 2, previewH, [0.55, 0.15, 0.15, 1.0]);
                drawRect(previewX + previewW / 2 - 32, previewY + previewH / 2 - 32, 64, 64, [1.0, 1.0, 1.0, 1.0]);
            case 7:
                drawRect(previewX, previewY, previewW, previewH, [0.15, 0.15, 0.55, 1.0]);
                drawRect(previewX + 24, previewY + 24, previewW - 48, previewH - 48, [0.75, 0.75, 0.75, 1.0]);
                drawRect(previewX + previewW / 2 - 12, previewY + previewH / 2 - 12, 24, 24, [0.15, 0.15, 0.55, 1.0]);
            case 8:
                var half = Std.int(previewW / 2);
                drawRect(previewX, previewY, half, previewH, [0.15, 0.15, 0.15, 1.0]);
                drawRect(previewX + half, previewY, previewW - half, previewH, CLEAR_COLORS[clearIndex]);
                drawRect(previewX + half - 2, previewY - 2, 4, previewH + 4, [1.0, 1.0, 1.0, 1.0]);
            case 9:
                GL.glPointSize(1);
                geometryBatch.clear();
                geometryBatch.mode = GL.POINTS;
                geometryBatch.useIndices = false;
                geometryBatch.addVertex(previewX + 40, previewY + previewH / 2, 0, [1.0, 0.2, 0.2, 1.0]);
                geometryBatch.render(renderer);
                GL.glPointSize(5);
                geometryBatch.clear();
                geometryBatch.addVertex(previewX + previewW / 2, previewY + previewH / 2, 0, [0.2, 1.0, 0.2, 1.0]);
                geometryBatch.render(renderer);
                GL.glPointSize(9);
                geometryBatch.clear();
                geometryBatch.addVertex(previewX + previewW - 40, previewY + previewH / 2, 0, [0.2, 0.4, 1.0, 1.0]);
                geometryBatch.render(renderer);
                GL.glPointSize(1);
            case 10:
                drawLine(0, previewX + 20, previewY + 40, previewX + previewW - 20, previewY + 40, [1.0, 0.2, 0.2, 1.0]);
                drawLine(0, previewX + previewW / 2, previewY + 20, previewX + previewW / 2, previewY + previewH - 20, [0.2, 1.0, 0.2, 1.0]);
                drawLine(0, previewX + 20, previewY + previewH - 20, previewX + previewW - 20, previewY + 20, [0.2, 0.4, 1.0, 1.0]);
            case 11:
                geometryBatch.clear();
                geometryBatch.mode = GL.LINE_STRIP;
                geometryBatch.useIndices = false;
                geometryBatch.addVertex(previewX + 20, previewY + previewH - 20, 0, [1.0, 0.6, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW * 0.35, previewY + 30, 0, [1.0, 0.6, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW * 0.65, previewY + previewH - 30, 0, [1.0, 0.6, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 20, previewY + 40, 0, [1.0, 0.6, 0.2, 1.0]);
                geometryBatch.render(renderer);
            case 12:
                geometryBatch.clear();
                geometryBatch.mode = GL.LINE_LOOP;
                geometryBatch.useIndices = false;
                geometryBatch.addVertex(previewX + 40, previewY + 40, 0, [0.5, 0.8, 1.0, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 40, previewY + 40, 0, [0.5, 0.8, 1.0, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 40, previewY + previewH - 40, 0, [0.5, 0.8, 1.0, 1.0]);
                geometryBatch.addVertex(previewX + 40, previewY + previewH - 40, 0, [0.5, 0.8, 1.0, 1.0]);
                geometryBatch.render(renderer);
            case 13:
                geometryBatch.clear();
                geometryBatch.mode = GL.TRIANGLES;
                geometryBatch.useIndices = false;
                geometryBatch.addVertex(previewX + previewW / 2, previewY + 30, 0, [1.0, 0.0, 0.0, 1.0]);
                geometryBatch.addVertex(previewX + 30, previewY + previewH - 30, 0, [0.0, 1.0, 0.0, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 30, previewY + previewH - 30, 0, [0.0, 0.0, 1.0, 1.0]);
                geometryBatch.render(renderer);
            case 14:
                geometryBatch.clear();
                geometryBatch.mode = GL.TRIANGLE_STRIP;
                geometryBatch.useIndices = false;
                geometryBatch.addVertex(previewX + 30, previewY + previewH - 30, 0, [1.0, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + 30, previewY + 30, 0, [0.2, 1.0, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW / 2, previewY + previewH - 30, 0, [0.2, 0.2, 1.0, 1.0]);
                geometryBatch.addVertex(previewX + previewW / 2, previewY + 30, 0, [1.0, 1.0, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 30, previewY + previewH - 30, 0, [1.0, 0.2, 1.0, 1.0]);
                geometryBatch.render(renderer);
            case 15:
                geometryBatch.clear();
                geometryBatch.mode = 0x0006;
                geometryBatch.useIndices = false;
                var cx = previewX + previewW / 2;
                var cy = previewY + previewH / 2;
                geometryBatch.addVertex(cx, cy, 0, [1.0, 1.0, 1.0, 1.0]);
                geometryBatch.addVertex(cx + previewW * 0.35, cy, 0, [1.0, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(cx + previewW * 0.25, cy - previewH * 0.35, 0, [1.0, 0.8, 0.2, 1.0]);
                geometryBatch.addVertex(cx - previewW * 0.25, cy - previewH * 0.35, 0, [0.2, 1.0, 0.2, 1.0]);
                geometryBatch.addVertex(cx - previewW * 0.35, cy, 0, [0.2, 0.4, 1.0, 1.0]);
                geometryBatch.render(renderer);
            case 16:
                geometryBatch.clear();
                geometryBatch.mode = GL.TRIANGLES;
                geometryBatch.useIndices = true;
                geometryBatch.addVertex(previewX + 40, previewY + 40, 0, [0.8, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 40, previewY + 40, 0, [0.2, 0.8, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 40, previewY + previewH - 40, 0, [0.2, 0.2, 0.8, 1.0]);
                geometryBatch.addVertex(previewX + 40, previewY + previewH - 40, 0, [0.8, 0.8, 0.2, 1.0]);
                geometryBatch.addIndex(0);
                geometryBatch.addIndex(1);
                geometryBatch.addIndex(2);
                geometryBatch.addIndex(0);
                geometryBatch.addIndex(2);
                geometryBatch.addIndex(3);
                geometryBatch.render(renderer);
            case 17:
                geometryBatch.clear();
                geometryBatch.mode = GL.TRIANGLES;
                geometryBatch.useIndices = false;
                var split = previewX + previewW / 2;
                geometryBatch.addVertex(previewX + 30, previewY + 30, 0, [0.8, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(split - 20, previewY + 30, 0, [0.2, 0.8, 0.2, 1.0]);
                geometryBatch.addVertex(split - 20, previewY + previewH - 30, 0, [0.2, 0.2, 0.8, 1.0]);
                geometryBatch.addVertex(previewX + 30, previewY + 30, 0, [0.8, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(split - 20, previewY + previewH - 30, 0, [0.2, 0.2, 0.8, 1.0]);
                geometryBatch.addVertex(previewX + 30, previewY + previewH - 30, 0, [0.8, 0.8, 0.2, 1.0]);
                geometryBatch.render(renderer);

                geometryBatch.clear();
                geometryBatch.useIndices = true;
                geometryBatch.addVertex(split + 20, previewY + 30, 0, [0.8, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 30, previewY + 30, 0, [0.2, 0.8, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 30, previewY + previewH - 30, 0, [0.2, 0.2, 0.8, 1.0]);
                geometryBatch.addVertex(split + 20, previewY + previewH - 30, 0, [0.8, 0.8, 0.2, 1.0]);
                geometryBatch.addIndex(0); geometryBatch.addIndex(1); geometryBatch.addIndex(2);
                geometryBatch.addIndex(0); geometryBatch.addIndex(2); geometryBatch.addIndex(3);
                geometryBatch.render(renderer);
            case 18:
                geometryBatch.clear();
                geometryBatch.mode = GL.TRIANGLES;
                geometryBatch.useIndices = false;
                geometryBatch.addVertex(previewX + 50, previewY + 50, 0, [1.0, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + 50, previewY + 50, 0, [1.0, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + 50, previewY + 50, 0, [1.0, 0.2, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 50, previewY + previewH - 50, 0, [0.2, 0.8, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 50, previewY + previewH - 50, 0, [0.2, 0.8, 0.2, 1.0]);
                geometryBatch.addVertex(previewX + previewW - 30, previewY + previewH - 50, 0, [0.2, 0.8, 0.2, 1.0]);
                geometryBatch.render(renderer);
            default:
                drawCatalogPreview(renderer, previewX, previewY, previewW, previewH);
        }

        lineBatch.render(renderer);
    }

    private function drawGrid(x:Int, y:Int, width:Int, height:Int, spacing:Int, color:Array<Float>):Void {
        var px = 0;
        while (px <= width) {
            drawLine(0, x + px, y, x + px, y + height, color);
            px += spacing;
        }
        var py = 0;
        while (py <= height) {
            drawLine(0, x, y + py, x + width, y + py, color);
            py += spacing;
        }
    }

    private function drawRect(x:Float, y:Float, width:Float, height:Float, color:Array<Float>):Void {
        drawLine(0, x, y, x + width, y, color);
        drawLine(0, x + width, y, x + width, y + height, color);
        drawLine(0, x + width, y + height, x, y + height, color);
        drawLine(0, x, y + height, x, y, color);
    }

    private function drawLine(_:Int, x0:Float, y0:Float, x1:Float, y1:Float, color:Array<Float>):Void {
        lineBatch.addLine(x0, y0, 0, x1, y1, 0, color, color);
    }

    private function drawCatalogPreview(renderer:Renderer, x:Int, y:Int, width:Int, height:Int):Void {
        var category = catalogCategory(testIndex);

        drawGrid(x, y, width, height, 16, [0.35, 0.38, 0.42, 1.0]);

        if (testIndex == 143) {
            var manager = benchmarkMode == 0 ? benchmarkDynamic : benchmarkStream;
            manager.render(renderer);
        } else if (testIndex >= 19 && testIndex <= 28) {
            geometryBatch.clear();
            geometryBatch.mode = testIndex == 28 ? GL.LINE_STRIP : GL.TRIANGLES;
            geometryBatch.useIndices = false;
            geometryBatch.addVertex(x + 30, y + height - 30, 0, [1.0, 0.25, 0.25, 1.0]);
            geometryBatch.addVertex(x + width / 2, y + 30, 0, [0.25, 1.0, 0.25, 1.0]);
            geometryBatch.addVertex(x + width - 30, y + height - 30, 0, [0.25, 0.25, 1.0, 1.0]);
            geometryBatch.render(renderer);
        } else if (testIndex >= 29 && testIndex <= 36) {
            for (i in 0...5) {
                var offset = i * 18;
                drawRect(x + 30 + offset, y + 40 + offset / 2, 72, 72, [0.7, 0.4 + i * 0.08, 0.4, 1.0]);
            }
        } else if (testIndex >= 37 && testIndex <= 43) {
            drawRect(x + 30, y + 30, width - 60, height - 60, [0.2, 0.5, 0.9, 0.35]);
            drawRect(x + width / 2 - 50, y + height / 2 - 50, 100, 100, [1.0, 0.6, 0.2, 0.7]);
        } else if (testIndex >= 44 && testIndex <= 49) {
            drawRect(x + 40, y + 40, width - 80, height - 80, [0.25, 0.25, 0.9, 1.0]);
            drawRect(x + width / 2 - 55, y + height / 2 - 55, 110, 110, [0.9, 0.25, 0.25, 1.0]);
        } else if (testIndex >= 50 && testIndex <= 59) {
            var half = Std.int(width / 2);
            drawRect(x, y, half, height, [0.25, 0.25, 0.25, 1.0]);
            drawRect(x + half, y, width - half, height, [0.75, 0.35, 0.25, 1.0]);
            drawRect(x + width / 2 - 2, y - 2, 4, height + 4, [1.0, 1.0, 1.0, 1.0]);
        } else if (testIndex >= 60 && testIndex <= 65) {
            drawRect(x + 20, y + 20, width / 2, height / 2, [0.2, 0.8, 0.2, 1.0]);
            drawRect(x + width / 2, y + height / 2, width / 2 - 20, height / 2 - 20, [0.8, 0.2, 0.2, 1.0]);
        } else if (testIndex >= 66 && testIndex <= 80 || testIndex >= 81 && testIndex <= 86) {
            for (row in 0...8) {
                for (col in 0...8) {
                    var checker = (row + col) % 2 == 0;
                    var size = 12;
                    drawRect(x + 20 + col * size, y + 20 + row * size, size, size,
                        checker ? [0.15, 0.15, 0.15, 1.0] : [0.8, 0.8, 0.7, 1.0]);
                }
            }
        } else if (testIndex >= 87 && testIndex <= 94) {
            for (row in 0...6) {
                for (col in 0...10) {
                    drawRect(x + 20 + col * 32, y + 20 + row * 32, 24, 24,
                        [(row + col) % 3 == 0 ? 1.0 : 0.3, (row + col) % 3 == 1 ? 1.0 : 0.3, 0.5, 1.0]);
                }
            }
        } else if (testIndex >= 95 && testIndex <= 104) {
            drawRect(x + 30, y + 30, width - 60, height - 60, [0.15, 0.25, 0.35, 1.0]);
            drawRect(x + width / 2 - 70, y + height / 2 - 50, 140, 100, [0.3, 0.7, 0.5, 1.0]);
        } else if (testIndex >= 105 && testIndex <= 109) {
            var size = 24;
            for (row in 0...Std.int(height / size) - 2) {
                for (col in 0...Std.int(width / size) - 2) {
                    var value = ((row * 5 + col * 3) % 5) / 4;
                    drawRect(x + 20 + col * size, y + 20 + row * size, size - 1, size - 1,
                        [value, 1 - value, (row + col) % 2 == 0 ? 1.0 : 0.0, 1.0]);
                }
            }
        } else if (testIndex >= 110 && testIndex <= 120) {
            drawRect(x + 30, y + 30, width - 60, height - 60, [0.7, 0.7, 0.7, 1.0]);
            if (testIndex == 113) {
                for (i in 0...Std.int(height / 12)) {
                    drawLine(0, x + 30, y + 30 + i * 12, x + width - 30, y + 30 + i * 12,
                        [0.1, 0.1, 0.1, 0.8]);
                }
            }
        } else if (testIndex >= 121 && testIndex <= 128) {
            drawRect(x + 30, y + 30, width - 60, height - 60, [0.55, 0.65, 0.45, 1.0]);
            drawRect(x + 60, y + 70, width - 120, 70, [0.25, 0.35, 0.25, 1.0]);
            drawRect(x + 60, y + 160, width - 120, height - 220, [0.75, 0.75, 0.65, 1.0]);
        } else if (testIndex >= 129 && testIndex <= 136) {
            drawRect(x + 40, y + 40, width - 80, height - 80, [0.25, 0.25, 0.25, 1.0]);
            drawRect(x + width / 2 - 30, y + height / 2 - 30, 60, 60, [1.0, 0.3, 0.3, 1.0]);
        } else {
            var diagnostic = renderer.diagnostics;
            detailLabel.text = "Draw calls=" + diagnostic.drawCalls
                + "  uploads=" + diagnostic.bufferUploads
                + "  live textures=" + diagnostic.liveTextures;
        }
    }

    private function catalogCategory(index:Int):String {
        if (index <= 18) return "Window / Clear / Geometry";
        if (index <= 28) return "Vertex layouts and shaders";
        if (index <= 36) return "2D transforms";
        if (index <= 43) return "Blending and alpha";
        if (index <= 49) return "Depth testing";
        if (index <= 59) return "Scissor and clipping";
        if (index <= 65) return "Viewport and coordinates";
        if (index <= 80) return "Textures";
        if (index <= 86) return "Images and UV regions";
        if (index <= 94) return "Batched 2D tiles";
        if (index <= 104) return "Framebuffers";
        if (index <= 109) return "Readback";
        if (index <= 120) return "Post-processing";
        if (index <= 128) return "GUI and display";
        if (index <= 136) return "Resource lifecycle";
        return "Diagnostics";
    }

    private function catalogDescription(index:Int):String {
        var category = catalogCategory(index);
        return TEST_NAMES[index] + "  |  " + category
            + "  |  use Q/E or the test list";
    }

    private function geometryModeName(index:Int):String {
        return switch (index) {
            case 9: "GL_POINTS";
            case 10: "GL_LINES";
            case 11: "GL_LINE_STRIP";
            case 12: "GL_LINE_LOOP";
            case 13: "GL_TRIANGLES";
            case 14: "GL_TRIANGLE_STRIP";
            case 15: "GL_TRIANGLE_FAN";
            case 16: "GL_TRIANGLES / GL_ELEMENTS";
            case 17: "GL_TRIANGLES / GL_ELEMENTS";
            case 18: "DEGENERATE";
            default: "UNKNOWN";
        };
    }

    override public function onWindowResized(width:Int, height:Int):Void {
        super.onWindowResized(width, height);
        if (canvas != null) canvas.resize(width, height);
    }
}
