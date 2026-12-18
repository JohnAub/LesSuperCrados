"""Construit le .blend éditable à partir des lots de géométrie de l'atelier.
Chaque quartier est un objet distinct. Une collection contient les modèles animés."""
import bpy, json, os, struct, numpy as np
from math import radians
from mathutils import Vector
from pathlib import Path
src=Path(os.environ["TMPDIR"])
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system="METRIC"
scene.unit_settings.scale_length=1
scene.world=bpy.data.worlds.new("Ciel d’été")
scene.world.color=(.24,.42,.67)
collections={}
for name in ["Bourg","Détails des façades","Campagne","Mobilier","Modèles animés","Mise en scène"]:
    col=bpy.data.collections.new(name)
    scene.collection.children.link(col)
    collections[name]=col
material=bpy.data.materials.new("Montcrottin • couleurs de l’atelier")
material.use_nodes=True
node=material.node_tree.nodes.new('ShaderNodeVertexColor')
node.layer_name='Pigment'
bsdf=material.node_tree.nodes.get('Principled BSDF')
node.location=(-380,270)
material.node_tree.links.new(node.outputs['Color'],bsdf.inputs['Base Color'])
bsdf.inputs['Roughness'].default_value=.79
plan=json.loads((src/"village.json").read_text())
models={}
with (src/"village.raw").open("rb") as f:
    for key in plan["lots"]:
        n,m=struct.unpack("<II",f.read(8))
        points=np.fromfile(f,'<f4',n*3).reshape(n,3)
        normals=np.fromfile(f,'<f4',n*3).reshape(n,3)
        colors=np.fromfile(f,'<f4',n*4).reshape(n,4)
        indices=np.fromfile(f,'<i4',m).reshape(-1,3)
        mesh=bpy.data.meshes.new(key)
        coords=points[:,[0,2,1]].copy()
        coords[:,1]*=-1
        mesh.vertices.add(n)
        mesh.vertices.foreach_set('co',coords.ravel())
        mesh.loops.add(m)
        mesh.loops.foreach_set("vertex_index",indices[:,[0,2,1]].copy().ravel())
        mesh.polygons.add(m//3)
        mesh.polygons.foreach_set('loop_start',np.arange(0,m,3,dtype=np.int32))
        mesh.update(calc_edges=True)
        layer=mesh.color_attributes.new(name="Pigment",type="FLOAT_COLOR",domain="POINT")
        types=colors[:,3].copy()
        colors[:,:3]=np.power(colors[:,:3],2.2);colors[:,3]=1
        layer.data.foreach_set("color",colors.ravel())
        mat=mesh.attributes.new("Type de surface","INT","POINT")
        mat.data.foreach_set("value",np.rint(types*255).astype(np.int32))
        mesh.materials.append(material)
        obj=bpy.data.objects.new(key,mesh)
        col={"lot_d":"Détails des façades","lot_m":"Mobilier","lot_p":"Bourg","lot_f":"Campagne"}.get(key[:5],"Modèles animés")
        collections[col].objects.link(obj)
        if key.startswith("modele_"):models[key[7:]]=mesh
        else:
            obcentre=Vector(coords.mean(axis=0))
            obj.location=obcentre
            for v in mesh.vertices:v.co -= obcentre
collections['Modèles animés'].hide_viewport=True
collections['Modèles animés'].hide_render=True
def instance(p,a,model):
    if model not in models:return
    obj=bpy.data.objects.new(model,models[model])
    collections["Mise en scène"].objects.link(obj)
    obj.location=(p[0],-p[2],p[1])
    obj.rotation_euler.z=a
for p,a,model,*rest in plan["cars"]+plan["actions"]+plan["motion"]:instance(p,a,model)
for p,a,text,size,color in plan["signs"]:
    crv=bpy.data.curves.new(text,type="FONT");crv.body=text;crv.align_x="CENTER";crv.align_y="CENTER";crv.size=size
    obj=bpy.data.objects.new(text,crv)
    obj.location=(p[0],-p[2],p[1]);obj.rotation_euler=(radians(90),0,a)
    collections["Mise en scène"].objects.link(obj)
sun=bpy.data.lights.new("Soleil des vacances","SUN");sun.energy=3.0;sun.angle=.032
obj=bpy.data.objects.new("Soleil",sun);scene.collection.objects.link(obj)
obj.rotation_euler=(radians(38),radians(-17),radians(29))
cam=bpy.data.cameras.new("Grand angle");cam.lens=25
scene.camera=bpy.data.objects.new("Place du village",cam)
scene.camera.location=(3,-11,3.8);scene.camera.rotation_euler=(Vector((0,5,3))-scene.camera.location).to_track_quat('-Z','Y').to_euler()
scene.collection.objects.link(scene.camera)
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=="VIEW_3D":
            area.spaces.active.shading.color_type="VERTEX"
            area.spaces.active.region_3d.view_distance=43.0
            area.spaces.active.clip_end=1400.
scene.render.resolution_x=1600
scene.render.resolution_y=1000
# Blender conserve les octets après la fin du chemin dans le fichier .blend.
# Écraser le chemin entier avant de choisir le dossier relatif du projet.
for screen in bpy.data.screens:
    for area in screen.areas:
        for space in area.spaces:
            if space.type == "FILE_BROWSER" and space.params:
                space.params.directory = b"/" * len(space.params.directory)
                space.params.directory = b"//"
bpy.ops.wm.save_as_mainfile(filepath=str(src/"Montcrottin.blend"),compress=True)
