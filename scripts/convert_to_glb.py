"""Turn TripoSR's textured OBJ output into one binary glTF (.glb) file that a web viewer can open.

Usage: python scripts/convert_to_glb.py output/0/mesh.obj teapot.glb
(texture.png must sit next to mesh.obj, which is where TripoSR writes it.)
"""
import sys
import trimesh


def main(src: str, dst: str) -> None:
    scene = trimesh.load(src, force="scene")
    scene.export(dst)
    mesh = trimesh.load(dst, force="mesh")
    print(f"wrote {dst}: {len(mesh.vertices):,} vertices, {len(mesh.faces):,} triangles")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
