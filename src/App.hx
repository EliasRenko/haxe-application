package;

import Logger;
import Logger.LogCategory;
import ds.SlotArray;
import PostProcessing;

class App extends Runtime {
    // Publics
    public var active(get, null):Bool;
    public var audio(get, null):Audio;
    public var input(get, null):Input;
    public var resources(get, null):Resources;
    public var renderer(get, null):Renderer;
    public var postProcessing(get, null):PostProcessing;
    public var states(get, null):SlotArray<State>;
    public var currentState:State = null;

    // Privates
    private var __active:Bool = false;
    private var __audio:Audio;
    private var __input:Input;
    private var __resources:Resources;
    private var __renderer:Renderer;
    private var __postProcessing:PostProcessing;
    private var __states:SlotArray<State> = new SlotArray<State>();
    private var __lastTime:Float = 0.0;
    private var __currentTime:Float = 0.0;

    public function new() {
        super();
    }

    override function init():Void {
        super.init();

        __audio = new Audio(this);
        __resources = new Resources(this);
        __input = new Input(this);
        __renderer = new __Renderer(this);

        Logger.logDebug(LogCategory.APP, "App initialized");

        preloadResources();

        // Initialize timing
        __lastTime = getTicks() / 1000.0;
        
        __postProcessing = new PostProcessing(__renderer);
        __active = true;
    }

    override function release():Void {
        for (state in __states) {
            state.release();
            state.clearEntities(__renderer);
        }

        __states = null;
        currentState = null;

        saveBytes("output.txt", Logger.logHistory);

        __audio.release();
        __audio = null;
        __input.release();
        __input = null;
        __resources.release();
        __resources = null;
        __postProcessing.release();
        __postProcessing = null;
        __renderer.release();
        __renderer = null;
        Logger.release();

        super.release();
    }

    public function addState(state:State):State {
        if (state == null) {
            Logger.logWarn(LogCategory.APP,"Warning: Attempted to add null state");
            return null;
        }
        
        var id = __states.add(state);
        @:privateAccess state.__id = id;
        Logger.logInfo(LogCategory.APP,"Added state '" + state.name + "' to app");
        state.init();
        
        // If no current state, make this the current one
        if (currentState == null) {
            switchToState(state);
        }
        
        return state;
    }
    
    public function removeState(state:State):Bool {
        if (state == null) return false;

        var id = @:privateAccess state.__id;
        if (id < 0) return false;
        
        __states.remove(id);
        Logger.logInfo(LogCategory.APP, "Removed state '" + state.name + "' from app");
        
        // Deactivate if it was the current state
        if (currentState == state) {
            currentState.onDeactivate();
            currentState = null;
            
            // Switch to first available state if any
            if (__states.count > 0) {
                var firstState:State = null;
                for (s in __states) { 
                    firstState = s;
                    break; 
                }
                if (firstState != null) switchToState(firstState);
            }
        }
        
        // Destroy the state
        state.release();
        state.clearEntities(__renderer);
        return true;
    }
    
    public function removeStateByName(name:String):Bool {
        for (state in __states) {
            if (state.name == name) {
                var id = @:privateAccess state.__id;
                if (id >= 0) return removeState(state);
            }
        }
        return false;
    }

    public function switchToState(state:State):Bool {
        if (state == null) {
            return false;
        }
        
        // Check if state exists in our states array
        var stateExists = false;
        for (s in __states) {
            if (s == state) {
                stateExists = true;
                break;
            }
        }
        
        if (!stateExists) {
            Logger.logWarn(LogCategory.APP, "Warning: Attempted to switch to state '" + state.name + "' that is not in states array");
            return false;
        }
        
        // Deactivate current state (do NOT release it)
        if (currentState != null) {
            currentState.onDeactivate();
        }
        
        // Activate new state (do NOT re-init it)
        currentState = state;
        currentState.onActivate();

        Logger.logInfo(LogCategory.APP, "Switched to state '" + state.name + "'");

        return true;
    }
    
    public function switchToStateByName(name:String):Bool {
        for (state in __states) {
            if (state.name == name) {
                return switchToState(state);
            }
        }
        Logger.logWarn(LogCategory.APP, "Warning: State '" + name + "' not found");
        return false;
    }
    
    public function getState(name:String):State {
        for (state in __states) {
            if (state.name == name) {
                return state;
            }
        }
        return null;
    }

    override function update():Void {
        // Calculate actual deltaTime based on elapsed time
        __currentTime = getTicks() / 1000.0; // Convert milliseconds to seconds
        var deltaTime:Float = __currentTime - __lastTime;
        __lastTime = __currentTime;
        
        // Clamp deltaTime to prevent huge jumps (e.g., when debugging or window dragging)
        if (deltaTime > 0.1) {
            deltaTime = 1.0 / 60.0; // Cap at ~60 FPS
        }
        
        // Update input system
        if (__input != null) {
            __input.update();
        }
        // Update current state if one is active
        if (currentState != null && currentState.active) {
            currentState.update(deltaTime);
        }
        
        // Post-update input (clear pressed/released states)
        if (__input != null) {
            __input.postUpdate();
        }
    }

    override function render():Void {
        __renderer.render();
        __postProcessing.render(__renderer, function():Void {
            if (currentState != null && currentState.active) {
                currentState.preRender(__renderer);
                try {
                    currentState.render(__renderer);
                } catch (error:Dynamic) {
            __renderer.resetViewport();
                    throw error;
                }
        __renderer.resetViewport();
            }
        });
    }

    // Keyboard event handlers
    override function onKeyDown(keycode:Int, scancode:Int, repeat:Bool, mod:Int, windowId:Int):Void {
        #if use_keycode
        @:privateAccess __input.keyboard.onKeyDown(keycode, repeat, mod);
        Logger.logInfo(LogCategory.INPUT, "Key down: " + keycode);
        #else
        @:privateAccess __input.keyboard.onKeyDown(scancode, repeat, mod);
        Logger.logInfo(LogCategory.INPUT, "Key down: " + scancode);
        #end
    }

    override function onKeyUp(keycode:Int, scancode:Int, repeat:Bool, mod:Int, windowId:Int):Void {
        #if use_keycode
        @:privateAccess __input.keyboard.onKeyUp(keycode, repeat, mod);
        Logger.logInfo(LogCategory.INPUT, "Key up: " + keycode);
        #else
        @:privateAccess __input.keyboard.onKeyUp(scancode, repeat, mod);
        Logger.logInfo(LogCategory.INPUT, "Key up: " + scancode);
        #end
    }

    #if js
    override function onTextInput(text:String, timestamp:Float):Void {
        @:privateAccess __input.keyboard.onTextInput(text);
    }
    #else
    override function onTextInput(text:String, timestamp:Float, windowId:Int):Void {
        @:privateAccess __input.keyboard.onTextInput(text);
    }
    #end

    override function onTextEditing(text:String, start:Int, length:Int, windowId:Int) {
        @:privateAccess __input.keyboard.onTextEditing(text, start, length);
    }

    // Mouse event handlers
    override function onMouseButtonDown(x:Float, y:Float, button:Int, windowId:Int):Void {
        // SDL3 uses 1-based button indices (1 = left, 2 = middle, 3 = right).
        // Normalize to 0-based to match the DOM MouseEvent convention used on web.
        #if !js
        button -= 1;
        #end
        @:privateAccess __input.mouse.onButtonDown(x, y, button);
        Logger.logInfo(LogCategory.INPUT, "Mouse button " + button + " down at (" + x + ", " + y + ")");
    }

    override function onMouseButtonUp(x:Float, y:Float, button:Int, windowId:Int):Void {
        #if !js
        button -= 1;
        #end
        @:privateAccess __input.mouse.onButtonUp(x, y, button);
        Logger.logInfo(LogCategory.INPUT, "Mouse button " + button + " up at (" + x + ", " + y + ")");
    }

    override function onMouseMotion(x:Float, y:Float, xrel:Float, yrel:Float, windowId:Int):Void {
        @:privateAccess __input.mouse.onMouseMotion(x, y, xrel, yrel);
    }

    override function onMouseWheel(x:Float, y:Float, windowId:Int):Void {
        @:privateAccess __input.mouse.onMouseWheel(y);
    }

    public function enableTextInput():Void {
        #if !js
        startTextInput(window.ptr);
        #end
    }

    public function disableTextInput():Void {
        #if !js
        stopTextInput(window.ptr);
        #end
    }

    // Window event handlers
    override function onWindowResized(windowId:Int, width:Int, height:Int):Void {
        for (state in states) {
            state.onWindowResized(width, height);
        }
    }

    override function onWindowPixelSizeChanged(windowId:Int, pixelWidth:Int, pixelHeight:Int):Void {
        renderer.updateRenderTargetSize(pixelWidth, pixelHeight);
        postProcessing.resize(pixelWidth, pixelHeight);
    }

    // DLL API methods - expose frame control for external callers
    public function processEvents():Void {
        handleEvents();
    }

    public function updateFrame(deltaTime:Float):Void {
        __input.update();
        
        if (currentState != null) {
            currentState.update(deltaTime);
        }
        
        __input.postUpdate();
    }

    private function preloadResources():Void {
		resources.loadText("preload.txt").then(function(source:String) {
			var files:Array<Promise<Dynamic>> = new Array<Promise<Dynamic>>();
			var lines:Array<String> = source.split("\n");
			var regex:EReg = ~/[^\s]+/;

			for (line in lines) {
				// Skip empty lines and comments
				line = StringTools.trim(line);
				if (line.length == 0 || line.charAt(0) == "#") {
					continue;
				}

				if (regex.match(line)) {
					var path:String = regex.matched(0);
					var ext = haxe.io.Path.extension(path);
					switch (ext) {
						case "tga":
							{
								files.push(__resources.loadTexture(path));
							}
						case "ogg" | "wav" | "mp3" | "flac":
							{
								files.push(__resources.loadSound(path));
							}
						case "vert" | "frag" | "json":
							{
								files.push(__resources.loadText(path));
							}
						default:
							{
								throw 'Unsupported resource type: ' + ext + ' for file: ' + path;
							}
					}
				}
			}

			Promise.all(files).then(function(results:Array<Dynamic>) {
				Logger.logInfo(LogCategory.APP, "Successfully preloaded " + results.length + " assets");
			}).onError(function(error:String) {
				Logger.logError(LogCategory.APP, "Failed to preload some assets: " + error);
			});

		}).onError(function(error:String) {
			Logger.logError(LogCategory.APP, "Failed to load preload.txt: " + error);
		});
	}

	// Getters and setters
    public function get_active():Bool {
        return __active;
    }

	private function get_audio():Audio {
		return __audio;
	}

    private function get_input():Input {
        return __input;
    }

    private function get_resources():Resources {
        return __resources;
    }

    private function get_renderer():Renderer {
        return __renderer;
    }

    private function get_postProcessing():PostProcessing {
        return __postProcessing;
    }

    private function get_states():SlotArray<State> {
        return __states;
    }
}

private class __Renderer extends Renderer {
    // Publics
    //public var app(get, null):App;

    // Privates
    //private var __app:App;

    public function new(app:App) {
        //__app = app;
        super(app);
    }

    // Getters and setters
    // private function get_app():App {
    //     return __app;
    // }
}