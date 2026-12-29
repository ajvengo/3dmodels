#!/usr/bin/env python3
"""Export ironing_calibration.scad to an OrcaSlicer/Bambu Studio project 3MF.

OpenSCAD exports each top-level object as a separate, unnamed 3MF object;
OrcaSlicer then treats the touching pads as separate prints that may collide.
This repacks them the way Orca saves the reference calibration model: one
object whose parts are "plate" plus one "<speed>_<flow>" part per pad, each
pad part carrying its own ironing speed and flow, and the object itself set
to no ironing (so the plate and corner pad stay unironed).
"""
import json
import pathlib
import re
import subprocess
import tempfile
import zipfile

OPENSCAD = "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
OBJECT_NAME = "ironing_calibration"
BED_CENTER = (128, 128)  # ponytail: Bambu 256 mm bed; Orca re-arranges on other beds.

here = pathlib.Path(__file__).resolve().parent
scad = here / "ironing_calibration.scad"
out = here / "ironing_calibration.3mf"


def export_meshes():
    """Run OpenSCAD; return [(name, vertices, triangles)] in export order."""
    with tempfile.TemporaryDirectory() as tmp:
        raw = pathlib.Path(tmp) / "raw.3mf"
        log = subprocess.run(
            [OPENSCAD, "--enable=lazy-union", "-o", str(raw), str(scad)],
            capture_output=True, text=True, check=True,
        ).stderr
        xml = zipfile.ZipFile(raw).read("3D/3dmodel.model").decode()
    m = re.search(r"ECHO: object_names = (\[.*\])", log)
    assert m, "object_names echo not found in OpenSCAD output"
    names = json.loads(m.group(1))
    bodies = re.findall(r"<object [^>]*>(.*?)</object>", xml, re.S)
    assert len(bodies) == len(names), f"{len(bodies)} objects in 3MF, {len(names)} names"
    meshes = []
    for name, body in zip(names, bodies):
        verts = [tuple(map(float, v)) for v in
                 re.findall(r'<vertex x="([^"]+)" y="([^"]+)" z="([^"]+)"', body)]
        tris = re.findall(r'<triangle v1="(\d+)" v2="(\d+)" v3="(\d+)"', body)
        meshes.append((name, verts, tris))
    return meshes


def mesh_xml(oid, verts, tris, dx, dy):
    v = "".join(f'<vertex x="{x - dx:.6f}" y="{y - dy:.6f}" z="{z:.6f}"/>\n' for x, y, z in verts)
    t = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>\n' for a, b, c in tris)
    return (f'<object id="{oid}" type="model"><mesh>\n<vertices>\n{v}</vertices>\n'
            f'<triangles>\n{t}</triangles>\n</mesh></object>\n')


def main():
    meshes = export_meshes()
    xs = [x for _, vs, _ in meshes for x, _, _ in vs]
    ys = [y for _, vs, _ in meshes for _, y, _ in vs]
    dx, dy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    obj_id = len(meshes) + 1
    ns = ('xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
          'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
          'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" '
          'requiredextensions="p"')
    head = '<?xml version="1.0" encoding="UTF-8"?>\n'

    parts_model = (head + f'<model unit="millimeter" xml:lang="en-US" {ns}>\n'
                   '<metadata name="BambuStudio:3mfVersion">1</metadata>\n<resources>\n'
                   + "".join(mesh_xml(i, vs, ts, dx, dy) for i, (_, vs, ts) in enumerate(meshes, 1))
                   + '</resources>\n<build/>\n</model>\n')

    components = "".join(
        f'<component p:path="/3D/Objects/object_1.model" objectid="{i}" '
        'transform="1 0 0 0 1 0 0 0 1 0 0 0"/>\n' for i in range(1, obj_id))
    main_model = (head + f'<model unit="millimeter" xml:lang="en-US" {ns}>\n'
                  # No "Application" tag: tagged as BambuStudio, Orca also demands the
                  # author's full printer profile (project_settings.config).
                  '<metadata name="BambuStudio:3mfVersion">1</metadata>\n'
                  f'<metadata name="Title">{OBJECT_NAME}</metadata>\n<resources>\n'
                  f'<object id="{obj_id}" type="model">\n<components>\n{components}'
                  '</components>\n</object>\n</resources>\n'
                  f'<build><item objectid="{obj_id}" transform="1 0 0 0 1 0 0 0 1 '
                  f'{BED_CENTER[0]} {BED_CENTER[1]} 0" printable="1"/></build>\n</model>\n')

    def meta(k, v):
        return f'    <metadata key="{k}" value="{v}"/>\n'

    parts = ""
    for i, (name, _, _) in enumerate(meshes, 1):
        parts += f'  <part id="{i}" subtype="normal_part">\n' + meta("name", name)
        parts += meta("matrix", "1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1") + meta("extruder", "1")
        if name != "plate":
            speed, flow = name.split("_")
            parts += (meta("ironing_type", "top") + meta("ironing_speed", speed)
                      + meta("ironing_flow", f"{flow}%"))
        parts += "  </part>\n"
    settings = (head + '<config>\n'
                f'  <object id="{obj_id}">\n' + meta("name", OBJECT_NAME) + meta("extruder", "1")
                + meta("ironing_type", "no ironing") + parts + '  </object>\n'
                '  <plate>\n' + meta("plater_id", "1") + meta("plater_name", "")
                + meta("locked", "false") + '    <model_instance>\n'
                + meta("object_id", obj_id) + meta("instance_id", "0")
                + '    </model_instance>\n  </plate>\n</config>\n')

    content_types = (head + '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">\n'
                     '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>\n'
                     '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>\n'
                     '</Types>\n')

    def rels(target):
        return (head + '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
                f'<Relationship Target="{target}" Id="rel-1" '
                'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n</Relationships>\n')

    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", rels("/3D/3dmodel.model"))
        z.writestr("3D/3dmodel.model", main_model)
        z.writestr("3D/_rels/3dmodel.model.rels", rels("/3D/Objects/object_1.model"))
        z.writestr("3D/Objects/object_1.model", parts_model)
        z.writestr("Metadata/model_settings.config", settings)

    print(f"{out.name}: 1 object, {len(meshes)} parts "
          f"({meshes[0][0]}, {meshes[1][0]} .. {meshes[-1][0]}), "
          f"{max(xs) - min(xs):.1f} x {max(ys) - min(ys):.1f} mm")


main()
