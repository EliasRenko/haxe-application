package display;

import DisplayObject;
import Renderer;
import data.Vertices;
import data.Indices;
import data.Shader;
import shaders.LineShader;

class ColoredBatch extends DisplayObject {
    private var vertexCount:Int = 0;
    private var indexCount:Int = 0;
    private var needsUpdate:Bool = true;
    public var useIndices:Bool = false;

    public function new(renderer:Renderer) {
        super(renderer, new Vertices([]), new Indices([]));
        mode = GL.TRIANGLES;
    }

    public function addVertex(x:Float, y:Float, z:Float, color:Array<Float>):Void {
        vertices.push(x);
        vertices.push(y);
        vertices.push(z);
        vertices.push(color[0]);
        vertices.push(color[1]);
        vertices.push(color[2]);
        vertices.push(color[3]);
        vertexCount++;
        needsUpdate = true;
    }

    public function addIndex(index:UInt):Void {
        indices.push(index);
        indexCount++;
        needsUpdate = true;
    }

    public function clear():Void {
        vertices.dispose();
        indices.dispose();
        vertexCount = 0;
        indexCount = 0;
        needsUpdate = true;
    }

    override public function updateBuffers(renderer:Renderer):Void {
        if (!needsUpdate) return;
        renderer.uploadData(__bufferId, vertices, indices);
        needsUpdate = false;
    }

    public function render(renderer:Renderer):Void {
        if (!visible || vertexCount == 0) return;
        if (needsUpdate) updateBuffers(renderer);

        shader.setUniform("uMatrix", renderer.matrix.data);
        var programInfo = renderer.getProgramInfo(shader.programInfoIndex);

        if (useIndices && indexCount > 0) {
            renderer.submit(
                programInfo,
                shader,
                __bufferId,
                mode,
                indexCount,
                blending.source,
                blending.destination
            );
        } else {
            renderer.submit(
                programInfo,
                shader,
                __bufferId,
                mode,
                vertexCount,
                blending.source,
                blending.destination,
                false,
                0
            );
        }
    }

    private function assignShader():Shader {
        return new LineShader();
    }
}
